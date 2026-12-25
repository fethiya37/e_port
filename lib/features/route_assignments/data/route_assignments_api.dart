import 'dart:convert';

import 'package:http/http.dart' as http;

import '../../../core/api_error.dart';
import '../../auth/data/auth_service.dart';
import '../models/route_assignment_models.dart' show VisibleCoverage;

class RouteRequestFailure {
  const RouteRequestFailure({required this.code, this.statusCode, this.body});

  final String code;
  final int? statusCode;
  final String? body;

  bool get isVehicleNotFound => code == 'VEHICLE_NOT_FOUND';

  bool get isAssignmentIssue =>
      code == 'DRIVER_NOT_ASSIGNED' || code == 'DRIVER_HAS_NO_VEHICLE';

  Future<String> localizedMessage() async {
    if (statusCode != null) {
      return ApiError.fromResponse(statusCode!, body ?? '');
    }

    if (code == 'NETWORK_ERROR') {
      return ApiError.networkError();
    }

    return ApiError.unexpectedError();
  }
}

class ApiResult<T> {
  const ApiResult._(this.success, this.data, this.error, this.failure);

  const ApiResult.success(T data) : this._(true, data, null, null);

  const ApiResult.error(
    String error, {
    RouteRequestFailure? failure,
    T? partialData,
  }) : this._(false, partialData, error, failure);

  final bool success;
  final T? data;
  final String? error;
  final RouteRequestFailure? failure;
}

VisibleCoverage? _extractPartialCoverage(RouteRequestFailure failure) {
  if (!failure.isAssignmentIssue) return null;

  final decoded = ApiError.decodeResponse(failure.body ?? '');

  final params = decoded['params'];

  if (params is! Map) return null;

  final data = Map<String, dynamic>.from(params);

  if (!data.containsKey('association_name') &&
      !data.containsKey('plate_number') &&
      !data.containsKey('driver_name')) {
    return null;
  }

  return VisibleCoverage.fromJson({
    ...data,
    'assignments': [],
    'not_full_filled': true,
    'maintenance':
        data['maintenance'] == true || data['vehicle_status'] == 'MAINTENANCE',
  });
}

Future<ApiResult<VisibleCoverage>> _failureResult(
  RouteRequestFailure failure,
) async {
  return ApiResult.error(
    await failure.localizedMessage(),
    failure: failure,
    partialData: _extractPartialCoverage(failure),
  );
}

Future<ApiResult<VisibleCoverage>> _fetchCoverage(
  Map<String, String> query,
) async {
  http.Response response;

  try {
    final queryString = Uri(queryParameters: query).query;

    response = await authGet(
      '/route-assignments/visible-coverage?$queryString',
    );
  } catch (_) {
    return _failureResult(const RouteRequestFailure(code: 'NETWORK_ERROR'));
  }

  try {
    if (response.statusCode == 200) {
      final decoded = jsonDecode(response.body);

      if (decoded is! Map ||
          decoded['assignments'] is! List ||
          decoded['not_full_filled'] is! bool ||
          decoded['payment_coverage_valid'] is! bool) {
        return await _failureResult(
          const RouteRequestFailure(code: 'UNKNOWN_ERROR'),
        );
      }

      return ApiResult.success(
        VisibleCoverage.fromJson(Map<String, dynamic>.from(decoded)),
      );
    }

    return await _failureResult(
      RouteRequestFailure(
        code: ApiError.codeFromResponse(response.body) ?? 'REQUEST_FAILED',
        statusCode: response.statusCode,
        body: response.body,
      ),
    );
  } catch (_) {
    return _failureResult(const RouteRequestFailure(code: 'UNKNOWN_ERROR'));
  }
}

Future<ApiResult<VisibleCoverage>> fetchVisibleCoverageByPlate({
  required String plateNumber,
}) {
  return _fetchCoverage({'plate_number': plateNumber.trim().toUpperCase()});
}

Future<ApiResult<VisibleCoverage>> fetchVisibleCoverageByDriverId({
  required int driverId,
}) {
  return _fetchCoverage({'driver_id': driverId.toString()});
}
