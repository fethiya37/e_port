import 'package:e_port/features/payments/models/payment_transaction.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('Expired checkout is not a terminal payment', () {
    final transaction = PaymentTransaction.fromJson({
      'id': 22, 'tx_ref': 'EP-example', 'status': 'PENDING',
      'amount': 70, 'currency': 'ETB', 'checkout_closed': true,
      'can_resume': false, 'can_reconcile': true,
      'can_request_cancellation': false,
    });
    expect(transaction.checkoutClosed, isTrue);
    expect(transaction.isUnresolved, isTrue);
    expect(transaction.canCancel, isFalse);
    expect(transaction.canResume, isFalse);
    expect(transaction.canCheckStatus, isTrue);
    expect(transaction.checkoutUri, isNull);
  });
}
