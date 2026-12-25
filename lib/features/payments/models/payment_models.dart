num _readNumber(dynamic value) {
  if (value is num) return value;

  return num.tryParse(value?.toString() ?? '') ?? 0;
}

class DriverPolicy {
  const DriverPolicy({required this.planFee, required this.dailyFinePercent});

  final num planFee;
  final num dailyFinePercent;

  factory DriverPolicy.fromJson(Map<String, dynamic> json) {
    return DriverPolicy(
      planFee: _readNumber(json['plan_fee'] ?? json['planFee']),
      dailyFinePercent: _readNumber(
        json['daily_fine_percent'] ?? json['dailyFinePercent'],
      ),
    );
  }

  Map<String, dynamic> toJson() {
    return {'plan_fee': planFee, 'daily_fine_percent': dailyFinePercent};
  }
}

class DriverSummary {
  const DriverSummary({
    required this.driverId,
    required this.vehicleId,
    required this.associationName,
    required this.driverName,
    required this.plateNumber,
    required this.isWeekly,
    required this.activeUntilDate,
    required this.interestAccrued,
    required this.policy,
    this.vehicleStatus,
    this.paymentCoverageValid,
    this.fineCount = 0,
    this.fineAmount = 0,
  });

  final int driverId;
  final int vehicleId;
  final String associationName;
  final String driverName;
  final String? plateNumber;
  final bool isWeekly;
  final String? activeUntilDate;
  final String? vehicleStatus;
  final bool? paymentCoverageValid;
  final num interestAccrued;
  final DriverPolicy policy;
  final int fineCount;
  final num fineAmount;

  String get feePlan => isWeekly ? 'WEEKLY' : 'MONTHLY';

  bool get isMaintenance => vehicleStatus?.toUpperCase() == 'MAINTENANCE';

  factory DriverSummary.fromJson(Map<String, dynamic> json) {
    return DriverSummary(
      driverId: (json['driver_id'] as num).toInt(),
      vehicleId: (json['vehicle_id'] as num).toInt(),
      associationName: json['association_name']?.toString() ?? '',
      driverName: json['driver_name']?.toString() ?? '',
      plateNumber: json['plate_number']?.toString(),
      isWeekly: json['is_weekly'] == true,
      activeUntilDate: (json['active_until_date'] ?? json['activeUntilDate'])
          ?.toString(),
      vehicleStatus: json['vehicle_status']?.toString(),
      paymentCoverageValid: json['payment_coverage_valid'] as bool?,
      interestAccrued: _readNumber(
        json['interest_accrued'] ?? json['interestAccrued'],
      ),
      policy: DriverPolicy.fromJson(
        Map<String, dynamic>.from((json['policy'] ?? {}) as Map),
      ),
      fineCount: _readNumber(json['fine_count']).toInt(),
      fineAmount: _readNumber(json['fine_amount']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'driver_id': driverId,
      'vehicle_id': vehicleId,
      'association_name': associationName,
      'driver_name': driverName,
      'plate_number': plateNumber,
      'is_weekly': isWeekly,
      'active_until_date': activeUntilDate,
      'vehicle_status': vehicleStatus,
      'payment_coverage_valid': paymentCoverageValid,
      'interest_accrued': interestAccrued,
      'policy': policy.toJson(),
      'fine_count': fineCount,
      'fine_amount': fineAmount,
    };
  }
}

class ApplyPaymentResult {
  const ApplyPaymentResult({required this.success, this.error, this.body});

  final bool success;
  final String? error;
  final Map<String, dynamic>? body;

  factory ApplyPaymentResult.success(Map<String, dynamic>? body) {
    return ApplyPaymentResult(success: true, body: body);
  }

  factory ApplyPaymentResult.error(String message) {
    return ApplyPaymentResult(success: false, error: message);
  }
}
