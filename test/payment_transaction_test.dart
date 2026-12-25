import 'package:e_port/features/payments/models/payment_transaction.dart';
import 'package:flutter_test/flutter_test.dart';

Map<String, dynamic> transactionJson({
  String status = 'PENDING',
  String? url = 'https://checkout.chapa.co/checkout/payment/example',
}) => {
  'id': 12,
  'transaction_id': 12,
  'tx_ref': 'eport-test-reference',
  'status': status,
  'amount': 10,
  'currency': 'ETB',
  'checkout_url': url,
  'can_resume': true,
  'can_reconcile': true,
  'can_request_cancellation': true,
};

Map<String, dynamic> verificationJson(
  String status, {
  bool recorded = false,
  String? reason,
}) => {
  'transaction_id': 12,
  'tx_ref': 'eport-test-reference',
  'status': status.toLowerCase(),
  'transaction_status': status,
  'recorded': recorded,
  'reason': reason,
};

void main() {
  test('Local pending status wins over a failed Chapa attempt', () {
    final transaction = PaymentTransaction.fromJson({
      ...transactionJson(),
      'gateway_status': 'failed/cancelled',
      'can_resume': false,
    });
    expect(transaction.state, PaymentStatus.pending);
    expect(transaction.isUnresolved, isTrue);
    expect(transaction.checkoutUri, isNull);
  });

  test('Only the four local states are understood (with legacy compatibility)', () {
    for (final state in PaymentStatus.values) {
      expect(
        PaymentTransaction.fromJson(transactionJson(status: state.name)).state,
        state,
      );
    }
    expect(
      PaymentTransaction.fromJson(
        transactionJson(status: 'REQUIRES_RECONCILIATION'),
      ).isUnresolved,
      isTrue,
    );
    expect(
      () => PaymentTransaction.fromJson(transactionJson(status: 'unknown')),
      throwsFormatException,
    );
  });

  test('Terminal states cannot resume, verify or cancel', () {
    for (final state in ['SUCCESS', 'FAILED', 'CANCELLED']) {
      final transaction = PaymentTransaction.fromJson(
        transactionJson(status: state),
      );
      expect(transaction.isTerminal, isTrue);
      expect(transaction.isUnresolved, isFalse);
      expect(transaction.canResume, isFalse);
      expect(transaction.canCheckStatus, isFalse);
      expect(transaction.canCancel, isFalse);
      expect(transaction.checkoutUri, isNull);
    }
  });

  test('Pending list does not need to expose a hosted checkout link', () {
    final transaction = PaymentTransaction.fromJson(transactionJson(url: null));
    expect(transaction.canResume, isTrue);
    expect(transaction.checkoutUri, isNull);
  });

  test('Only valid HTTPS Chapa checkout URLs are accepted', () {
    expect(
      PaymentTransaction.fromJson(transactionJson()).checkoutUri?.host,
      'checkout.chapa.co',
    );
    for (final url in [
      'http://checkout.chapa.co/example',
      'https://checkout.chapa.co.example.org/example',
      'https://example.org@checkout.chapa.co/example',
      'https://checkout.chapa.co@example.org/example',
    ]) {
      expect(
        PaymentTransaction.fromJson(transactionJson(url: url)).checkoutUri,
        isNull,
      );
    }
  });

  test('Recorded verification success preserves transaction identity', () {
    final current = PaymentTransaction.fromJson(transactionJson());
    final verified = current.withVerification(
      verificationJson('SUCCESS', recorded: true),
    );
    expect(verified.isSuccessful, isTrue);
    expect(verified.id, current.id);
    expect(verified.reference, current.reference);
    expect(verified.amount, current.amount);
    expect(verified.isUnresolved, isFalse);
  });

  test('Insufficient balance becomes failed only after local confirmation', () {
    final current = PaymentTransaction.fromJson(transactionJson());
    final failed = current.withVerification(
      verificationJson('FAILED', reason: 'Sorry, your telebirr balance is insufficient'),
    );
    expect(failed.isFailed, isTrue);
    expect(failed.failureReason, contains('insufficient'));
    expect(failed.isUnresolved, isFalse);
    expect(failed.canResume, isFalse);
  });

  test('Confirmed cancellation is terminal even if Chapa still says pending', () {
    final cancelled = PaymentTransaction.fromJson({
      ...transactionJson(status: 'CANCELLED'),
      'gateway_status': 'pending',
      'cancelled': true,
    });
    expect(cancelled.isCancelled, isTrue);
    expect(cancelled.isUnresolved, isFalse);
    expect(cancelled.checkoutUri, isNull);
  });

  test('Unconfirmed verification preserves pending without a stale link', () {
    final pending = PaymentTransaction.fromJson(transactionJson())
        .withVerification(verificationJson('PENDING'));
    expect(pending.isUnresolved, isTrue);
    expect(pending.canCheckStatus, isTrue);
    expect(pending.canCancel, isTrue);
    expect(pending.checkoutUri, isNull);
  });

  test('Unrecorded success and mismatched references are never accepted', () {
    final current = PaymentTransaction.fromJson(transactionJson());
    expect(
      () => current.withVerification(verificationJson('SUCCESS')),
      throwsFormatException,
    );
    expect(
      () => current.withVerification({
        ...verificationJson('SUCCESS', recorded: true),
        'tx_ref': 'another-payment',
      }),
      throwsFormatException,
    );
    expect(
      () => current.withVerification({
        ...verificationJson('FAILED'),
        'transaction_id': 99,
      }),
      throwsFormatException,
    );
  });
}
