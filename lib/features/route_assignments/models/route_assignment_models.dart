enum RoutePaymentCoverage { valid, expired, missingDate, unavailable }

class RouteInfo {
  final int id;
  final String departure;
  final String arrival;

  const RouteInfo({
    required this.id,
    required this.departure,
    required this.arrival,
  });

  factory RouteInfo.fromJson(Map<String, dynamic> json) {
    return RouteInfo(
      id: json['id'] as int,
      departure: json['departure'] as String,
      arrival: json['arrival'] as String,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'departure': departure,
    'arrival': arrival,
  };
}

class RouteAssignmentItem {
  final String status;
  final DateTime startDate;
  final DateTime endDate;
  final RouteInfo route;

  const RouteAssignmentItem({
    required this.status,
    required this.startDate,
    required this.endDate,
    required this.route,
  });

  factory RouteAssignmentItem.fromJson(Map<String, dynamic> json) {
    return RouteAssignmentItem(
      status: json['status'] as String,
      startDate: DateTime.parse(json['start_date_gc'] as String),
      endDate: DateTime.parse(json['end_date_gc'] as String),
      route: RouteInfo.fromJson(
        Map<String, dynamic>.from(json['route'] as Map),
      ),
    );
  }

  Map<String, dynamic> toJson() => {
    'status': status,
    'start_date_gc': startDate.toIso8601String(),
    'end_date_gc': endDate.toIso8601String(),
    'route': route.toJson(),
  };
}

class VisibleCoverage {
  final String? associationName;
  final String? plateNumber;
  final String? driverName;
  final String? driverActiveUntil;
  final List<RouteAssignmentItem> assignments;
  final bool notFullFilled;
  final bool? maintenance;
  final String? vehicleStatus;
  final bool? paymentCoverageValid;

  const VisibleCoverage({
    required this.associationName,
    required this.plateNumber,
    required this.driverName,
    required this.driverActiveUntil,
    required this.assignments,
    required this.notFullFilled,
    this.maintenance,
    this.vehicleStatus,
    this.paymentCoverageValid,
  });

  static String? _text(dynamic value) {
    if (value == null) return null;

    final text = value.toString().trim();

    return text.isEmpty ? null : text;
  }

  String? get normalizedVehicleStatus => vehicleStatus?.trim().toUpperCase();

  bool get isMaintenance =>
      maintenance == true || normalizedVehicleStatus == 'MAINTENANCE';

  bool get isActive => normalizedVehicleStatus == 'ACTIVE';

  bool get isInactive => normalizedVehicleStatus == 'INACTIVE';

  bool get hasAssignments => assignments.isNotEmpty;

  bool get hasPaymentDate =>
      driverActiveUntil != null && driverActiveUntil!.trim().isNotEmpty;

  DateTime? get paidUntilDate =>
      hasPaymentDate ? DateTime.tryParse(driverActiveUntil!) : null;

  RoutePaymentCoverage get paymentCoverage {
    if (driverName == null && !hasPaymentDate) {
      return RoutePaymentCoverage.unavailable;
    }

    if (!hasPaymentDate) {
      return RoutePaymentCoverage.missingDate;
    }

    if (paymentCoverageValid == true) {
      return RoutePaymentCoverage.valid;
    }

    if (paymentCoverageValid == false) {
      return RoutePaymentCoverage.expired;
    }

    return RoutePaymentCoverage.unavailable;
  }

  factory VisibleCoverage.fromJson(Map<String, dynamic> json) {
    final rawAssignments = json['assignments'] as List<dynamic>? ?? [];

    return VisibleCoverage(
      associationName: _text(json['association_name']),
      plateNumber: _text(json['plate_number']),
      driverName: _text(json['driver_name']),
      driverActiveUntil: _text(json['driver_active_until']),
      assignments: rawAssignments
          .map(
            (item) => RouteAssignmentItem.fromJson(
              Map<String, dynamic>.from(item as Map),
            ),
          )
          .toList(),
      notFullFilled: json['not_full_filled'] == true,
      maintenance: json['maintenance'] as bool?,
      vehicleStatus: _text(json['vehicle_status']),
      paymentCoverageValid: json['payment_coverage_valid'] as bool?,
    );
  }

  Map<String, dynamic> toJson() => {
    'association_name': associationName,
    'plate_number': plateNumber,
    'driver_name': driverName,
    'driver_active_until': driverActiveUntil,
    'assignments': assignments.map((item) => item.toJson()).toList(),
    'not_full_filled': notFullFilled,
    'maintenance': maintenance,
    'vehicle_status': vehicleStatus,
    'payment_coverage_valid': paymentCoverageValid,
  };
}

class ApiResult<T> {
  final bool success;
  final T? data;
  final String? error;

  const ApiResult.success(this.data) : success = true, error = null;

  const ApiResult.error(this.error) : success = false, data = null;
}
