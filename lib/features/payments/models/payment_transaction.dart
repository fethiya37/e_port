import 'payment_preview.dart';

/// E-Port's local transaction state, not the Chapa attempt or HTTP status.
enum PaymentStatus {
  pending,
  success,
  failed,
  cancelled;

  static PaymentStatus parse(dynamic value) {
    return switch (value?.toString().trim().toUpperCase()) {
      'PENDING' => pending,
      'SUCCESS' => success,
      'FAILED' => failed,
      'CANCELLED' => cancelled,
      // A device may briefly encounter an older backend during deployment.
      'REQUIRES_RECONCILIATION' => pending,
      _ => throw const FormatException('Unknown payment transaction status'),
    };
  }

  bool get isTerminal => this != pending;
}

class PaymentTransaction {
  const PaymentTransaction({
    required this.id,
    required this.reference,
    required this.state,
    required this.amount,
    required this.currency,
    required this.checkoutUrl,
    required this.canResume,
    required this.canCheckStatus,
    required this.canCancel,
    required this.breakdown,
    this.driverId,
    this.vehicleId,
    this.driverName,
    this.plateNumber,
    this.feePlan,
    this.coveredStart,
    this.coveredEnd,
    this.failureReason,
    this.checkoutClosed = false,
  });

  final int id;
  final String reference;
  final PaymentStatus state;
  final num amount;
  final String currency;
  final String? checkoutUrl;

  final int? driverId;
  final int? vehicleId;
  final String? driverName;
  final String? plateNumber;
  final String? feePlan;
  final String? coveredStart;
  final String? coveredEnd;
  final String? failureReason;
  final bool checkoutClosed;

  final bool canResume;
  final bool canCheckStatus;
  final bool canCancel;
  final PaymentBreakdown? breakdown;

  String get status => state.name.toUpperCase();

  bool get isSuccessful => state == PaymentStatus.success;
  bool get isCancelled => state == PaymentStatus.cancelled;
  bool get isFailed => state == PaymentStatus.failed;
  bool get isTerminal => state.isTerminal;
  bool get isUnresolved => !isTerminal;
  bool get isWeekly => feePlan == 'WEEKLY';
  bool get hasMembershipPeriods => breakdown == null ||
      breakdown!.overduePeriods + breakdown!.prepaidQuantity > 0;

  /// Only a checkout URL furnished by the authenticated E-Port API can be used.
  Uri? get checkoutUri {
    if (isTerminal || checkoutClosed || !canResume || checkoutUrl == null) return null;
    final uri = Uri.tryParse(checkoutUrl!);
    if (uri == null ||
        uri.scheme != 'https' ||
        uri.userInfo.isNotEmpty ||
        (uri.host != 'chapa.co' && !uri.host.endsWith('.chapa.co'))) {
      return null;
    }
    return uri;
  }

  factory PaymentTransaction.fromJson(Map<String, dynamic> json) {
    final breakdown = json['breakdown'];
    final state = PaymentStatus.parse(json['transaction_status'] ?? json['status']);
    final id = ((json['transaction_id'] ?? json['id']) as num).toInt();
    final reference = json['tx_ref'] as String;
    final amount = (json['amount'] ?? json['expected_amount']) as num;
    if (id < 1 || reference.isEmpty || !amount.isFinite || amount < 0) {
      throw const FormatException('Invalid payment transaction');
    }
    return PaymentTransaction(
      id: id,
      reference: reference,
      state: state,
      amount: amount,
      currency: json['currency']?.toString() ?? 'ETB',
      checkoutUrl: state.isTerminal ? null : json['checkout_url'] as String?,
      driverId: (json['driver_id'] as num?)?.toInt(),
      vehicleId: (json['vehicle_id'] as num?)?.toInt(),
      driverName: json['driver_name']?.toString(),
      plateNumber: json['plate_number']?.toString(),
      feePlan: json['fee_plan']?.toString(),
      coveredStart: json['covered_start_date']?.toString(),
      coveredEnd: json['covered_end_date']?.toString(),
      failureReason: json['failure_reason']?.toString(),
      checkoutClosed: json['checkout_closed'] == true,
      canResume: !state.isTerminal && json['checkout_closed'] != true && json['can_resume'] == true,
      canCheckStatus: !state.isTerminal && json['can_reconcile'] != false,
      canCancel: !state.isTerminal && json['checkout_closed'] != true && json['can_request_cancellation'] == true,
      breakdown: breakdown is Map
          ? PaymentBreakdown.fromJson(Map<String, dynamic>.from(breakdown))
          : null,
    );
  }

  /// The explicit verification endpoint returns a short status response, not
  /// the full transaction. Merge it without issuing another gateway request.
  PaymentTransaction withVerification(Map<String, dynamic> json) {
    if (json['transaction_id'] != id || json['tx_ref'] != reference) {
      throw const FormatException('Payment verification reference mismatch');
    }
    final verifiedState = PaymentStatus.parse(
      json['transaction_status'] ?? json['status'],
    );
    if (verifiedState == PaymentStatus.success && json['recorded'] != true) {
      throw const FormatException('Payment success is not recorded');
    }

    // A pending verification is not proof that the checkout remains usable.
    // The next resume/pending-list request obtains fresh permissions.
    return PaymentTransaction(
      id: id,
      reference: reference,
      state: verifiedState,
      amount: amount,
      currency: currency,
      checkoutUrl: null,
      canResume: false,
      canCheckStatus: !verifiedState.isTerminal,
      canCancel: !verifiedState.isTerminal && canCancel && json['checkout_closed'] != true,
      checkoutClosed: checkoutClosed || json['checkout_closed'] == true,
      driverId: driverId,
      vehicleId: vehicleId,
      driverName: driverName,
      plateNumber: plateNumber,
      feePlan: feePlan,
      coveredStart: coveredStart,
      coveredEnd: coveredEnd,
      failureReason: json['reason']?.toString() ?? failureReason,
      breakdown: breakdown,
    );
  }
}
