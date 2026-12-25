class PaymentFine {
  const PaymentFine({
    required this.id,
    required this.amount,
    required this.reason,
  });

  final int id;
  final num amount;
  final String reason;

  factory PaymentFine.fromJson(Map<String, dynamic> json) {
    return PaymentFine(
      id: (json['fine_id'] as num).toInt(),
      amount: json['amount'] as num,
      reason: json['reason']?.toString() ?? '',
    );
  }
}

class PaymentBreakdown {
  const PaymentBreakdown({
    required this.baseFee,
    required this.overduePeriods,
    required this.overdueAmount,
    required this.interestAmount,
    required this.prepaidQuantity,
    required this.prepaidAmount,
    required this.fineAmount,
    required this.fines,
    required this.totalAmount,
  });

  final num baseFee;
  final int overduePeriods;
  final num overdueAmount;
  final num interestAmount;
  final int prepaidQuantity;
  final num prepaidAmount;
  final num fineAmount;
  final List<PaymentFine> fines;
  final num totalAmount;

  factory PaymentBreakdown.fromJson(Map<String, dynamic> json) {
    final items = json['fine_items'] as List<dynamic>? ?? [];

    return PaymentBreakdown(
      baseFee: json['base_fee'] as num,
      overduePeriods: (json['overdue_periods'] as num).toInt(),
      overdueAmount: json['overdue_amount'] as num,
      interestAmount: json['interest_amount'] as num,
      prepaidQuantity: (json['prepaid_qty'] as num).toInt(),
      prepaidAmount: json['prepaid_amount'] as num,
      fineAmount: json['fine_amount'] as num,
      fines: items
          .map(
            (item) =>
                PaymentFine.fromJson(Map<String, dynamic>.from(item as Map)),
          )
          .toList(growable: false),
      totalAmount: json['total_amount'] as num,
    );
  }
}

class PaymentPreview {
  const PaymentPreview({
    required this.driverId,
    required this.vehicleId,
    required this.driverName,
    required this.plateNumber,
    required this.feePlan,
    required this.activeUntilBefore,
    required this.coveredStart,
    required this.coveredEnd,
    required this.canPay,
    required this.hasMembershipPeriods,
    required this.breakdown,
  });

  final int driverId;
  final int vehicleId;
  final String driverName;
  final String plateNumber;
  final String feePlan;
  final String? activeUntilBefore;
  final String? coveredStart;
  final String? coveredEnd;
  final bool canPay;
  final bool hasMembershipPeriods;
  final PaymentBreakdown breakdown;

  bool get isWeekly => feePlan == 'WEEKLY';

  bool get isPayable =>
      canPay &&
      coveredStart != null &&
      coveredEnd != null &&
      breakdown.totalAmount > 0;

  factory PaymentPreview.fromJson(Map<String, dynamic> json) {
    return PaymentPreview(
      driverId: (json['driver_id'] as num).toInt(),
      vehicleId: (json['vehicle_id'] as num).toInt(),
      driverName: json['driver_name'] as String,
      plateNumber: json['plate_number'] as String,
      feePlan: json['fee_plan'] as String,
      activeUntilBefore: json['active_until_before'] as String?,
      coveredStart: json['covered_start_date'] as String?,
      coveredEnd: json['covered_end_date'] as String?,
      canPay: json['can_pay'] == true,
      hasMembershipPeriods: json['has_membership_periods'] == true,
      breakdown: PaymentBreakdown.fromJson(json),
    );
  }

  Map<String, dynamic> toPaymentRequest() {
    if (!isPayable) {
      throw StateError('Payment preview is not payable.');
    }

    return {
      'driver_id': driverId,
      'plate_number': plateNumber,
      'fee_plan': feePlan,
      'prepaid_qty': breakdown.prepaidQuantity,
      'covered_start_date': coveredStart!,
      'covered_end_date': coveredEnd!,
      'amount': breakdown.totalAmount,
      'payment_method': 'MOBILE',
    };
  }
}
