import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../../../core/api_error.dart';
import '../../../core/app_locale.dart';
import '../../auth/data/auth_service.dart';
import '../models/payment_models.dart';
import '../models/payment_preview.dart';
import '../models/payment_transaction.dart';

class PxResult<T> {
  const PxResult._(this.success, this.data, this.error, this.failure);

  const PxResult.success(T data) : this._(true, data, null, null);

  const PxResult.error(String error, {PaymentRequestException? failure})
    : this._(false, null, error, failure);

  final bool success;
  final T? data;
  final String? error;
  final PaymentRequestException? failure;
}

class PaymentRequestException implements Exception {
  const PaymentRequestException(
    this.message, {
    this.code,
    this.statusCode,
    this.responseBody,
  });

  final String message;
  final String? code;
  final int? statusCode;
  final String? responseBody;

  bool get isTargetPending {
    if (code != 'PAYMENT_PENDING' || responseBody == null) {
      return false;
    }

    final params = ApiError.decodeResponse(responseBody!)['params'];

    return params is Map && params['target_pending'] == true;
  }

  bool get isVehicleNotFound =>
      code == 'VEHICLE_NOT_FOUND' || code == 'DRIVER_OR_VEHICLE_NOT_FOUND';

  bool get isAssignmentIssue =>
      code == 'DRIVER_NOT_ASSIGNED' ||
      code == 'DRIVER_HAS_NO_VEHICLE' ||
      code == 'DRIVER_NOT_FOUND';

  Future<String> localizedMessage() async {
    if (isTargetPending) {
      return AppLocale.translate(
        en: 'This vehicle has a pending payment. The person who started it can check or cancel it. Please try again after the payment is resolved.',
        am: 'ለዚህ ተሽከርካሪ ያልተጠናቀቀ ክፍያ አለ። ክፍያውን የጀመረው ሰው ማረጋገጥ ወይም መሰረዝ ይችላል። ክፍያው ከተጠናቀቀ በኋላ ይሞክሩ።',
      );
    }

    if (code == 'NETWORK_ERROR') {
      return ApiError.networkError();
    }

    if (code == 'UNEXPECTED_ERROR') {
      return ApiError.unexpectedError();
    }

    if (statusCode != null && responseBody != null) {
      return ApiError.fromResponse(statusCode!, responseBody!);
    }

    return message;
  }

  @override
  String toString() => message;
}

PaymentRequestException paymentFailure(Object error) {
  if (error is PaymentRequestException) {
    return error;
  }

  if (error is http.ClientException || error is TimeoutException) {
    return PaymentRequestException(
      ApiError.networkError(),
      code: 'NETWORK_ERROR',
    );
  }

  return PaymentRequestException(
    ApiError.unexpectedError(),
    code: 'UNEXPECTED_ERROR',
  );
}

String paymentErrorMessage(Object error) {
  return paymentFailure(error).message;
}

Future<Map<String, dynamic>> _readResponse(http.Response response) async {
  if (response.statusCode >= 200 && response.statusCode < 300) {
    final decoded = jsonDecode(response.body);

    if (decoded is Map) {
      return Map<String, dynamic>.from(decoded);
    }

    throw PaymentRequestException(
      ApiError.unexpectedError(),
      code: 'UNEXPECTED_ERROR',
    );
  }

  final failure = PaymentRequestException(
    await ApiError.fromResponse(response.statusCode, response.body),
    code: ApiError.codeFromResponse(response.body),
    statusCode: response.statusCode,
    responseBody: response.body,
  );

  throw failure;
}

// Payment endpoints may verify, close the checkout, and verify again.
const _paymentTimeout = Duration(seconds: 180);

Future<Map<String, dynamic>> _get(String path) async {
  return _readResponse(
    await authGet(
      path,
      timeout: path.startsWith('/payments/')
          ? _paymentTimeout
          : const Duration(seconds: 30),
    ),
  );
}

Future<Map<String, dynamic>> _post(
  String path,
  Map<String, dynamic> body,
) async {
  return _readResponse(await authPost(path, body, timeout: _paymentTimeout));
}

Future<PxResult<DriverSummary>> resolveDriver({
  String? plate,
  int? driverId,
}) async {
  try {
    final normalizedPlate = plate?.trim().toUpperCase();

    if ((normalizedPlate == null || normalizedPlate.isEmpty) &&
        driverId == null) {
      return PxResult.error(
        AppLocale.translate(
          en: 'Enter a vehicle plate number.',
          am: 'የተሽከርካሪ ሰሌዳ ቁጥር ያስገቡ።',
        ),
      );
    }

    final query = Uri(
      queryParameters: {
        if (normalizedPlate != null && normalizedPlate.isNotEmpty)
          'plate': normalizedPlate,
        if (driverId != null) 'driver_id': driverId.toString(),
      },
    ).query;

    final data = await _get('/vehicles/resolve?$query');
    final inner = data['vehicle_payment'] ?? data;

    return PxResult.success(
      DriverSummary.fromJson(Map<String, dynamic>.from(inner as Map)),
    );
  } catch (error) {
    final failure = paymentFailure(error);

    return PxResult.error(await failure.localizedMessage(), failure: failure);
  }
}

Future<PaymentPreview> previewPayment({
  required String plateNumber,
  required String feePlan,
  required int prepaidQuantity,
  int? driverId,
}) async {
  final result = await _post('/payments/preview', {
    if (driverId != null) 'driver_id': driverId,
    'plate_number': plateNumber,
    'fee_plan': feePlan,
    'prepaid_qty': prepaidQuantity,
    'payment_method': 'MOBILE',
  });

  return PaymentPreview.fromJson(result);
}

Future<PaymentTransaction> initiateChapaPayment(PaymentPreview preview) async {
  final result = await _post(
    '/payments/online/init',
    preview.toPaymentRequest(),
  );

  return PaymentTransaction.fromJson(result);
}

Future<List<PaymentTransaction>> fetchPendingPayments({bool reconcile = true}) async {
  final result = await _get('/payments/online/pending?reconcile=$reconcile');

  final transactions = (result['transactions'] as List<dynamic>)
      .map(
        (item) =>
            PaymentTransaction.fromJson(Map<String, dynamic>.from(item as Map)),
      )
      .toList(growable: false);
  if (result['has_unresolved_payment'] != transactions.isNotEmpty ||
      transactions.any((item) => item.isTerminal)) {
    throw const FormatException('Invalid pending payment response');
  }
  return transactions;
}

Future<PaymentTransaction> fetchPaymentTransaction(int transactionId) async {
  final result = await _get('/payments/online/transactions/$transactionId');

  return _expectedTransaction(result, transactionId);
}

Future<PaymentTransaction> resumePayment(int transactionId) async {
  final result = await _post('/payments/online/resume', {
    'transaction_id': transactionId,
  });

  return _expectedTransaction(result, transactionId);
}

Future<PaymentTransaction> checkPaymentStatus(
  PaymentTransaction transaction,
) async {
  final result = await _post('/payments/online/reconcile', {
    'transaction_id': transaction.id,
  });
  return transaction.withVerification(result);
}

Future<PaymentTransaction> cancelPayment(int transactionId) async {
  final result = await _post('/payments/online/cancel', {
    'transaction_id': transactionId,
  });
  return _expectedTransaction(result, transactionId);
}

PaymentTransaction _expectedTransaction(
  Map<String, dynamic> json,
  int transactionId,
) {
  final transaction = PaymentTransaction.fromJson(json);
  if (transaction.id != transactionId) {
    throw const FormatException('Unexpected payment transaction');
  }
  return transaction;
}
