import 'package:e_port/features/payments/models/payment_preview.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  Map<String, dynamic> preview({required bool canPay, required num fine}) => {
    'driver_id': 21, 'vehicle_id': 22, 'driver_name': 'Driver',
    'plate_number': 'TEST-123', 'fee_plan': 'WEEKLY',
    'active_until_before': '2026-12-27',
    'covered_start_date': '2026-12-27', 'covered_end_date': '2026-12-27',
    'can_pay': canPay, 'has_membership_periods': false,
    'base_fee': 100, 'overdue_periods': 0, 'overdue_amount': 0,
    'interest_amount': 0, 'prepaid_qty': 0, 'prepaid_amount': 0,
    'fine_amount': fine,
    'fine_items': fine > 0 ? [
      {'fine_id': 1, 'amount': fine, 'reason': 'Penalty'},
    ] : [],
    'total_amount': fine,
  };

  test('A confirmed payable fine does not require an advance period', () {
    final result = PaymentPreview.fromJson(preview(canPay: true, fine: 200));
    expect(result.isPayable, isTrue);
    expect(result.toPaymentRequest()['prepaid_qty'], 0);
    expect(result.toPaymentRequest()['amount'], 200);
    expect(result.toPaymentRequest()['covered_end_date'], '2026-12-27');
  });

  test('A nothing-due preview cannot start a payment', () {
    final result = PaymentPreview.fromJson(preview(canPay: false, fine: 0));
    expect(result.isPayable, isFalse);
    expect(result.toPaymentRequest, throwsStateError);
  });
}
