import '../../../core/app_locale.dart';
import '../../route_assignments/presentation/route_assignment_strings.dart';
import '../models/payment_transaction.dart';

abstract final class PaymentStrings {
  static String t(String en, String am) {
    return AppLocale.translate(en: en, am: am);
  }

  static String get title => t('Payments', 'ክፍያ');

  static String get paymentDetails => t('Payment details', 'የክፍያ ዝርዝር');

  static String get paymentSummary => t('Payment summary', 'የክፍያ ማጠቃለያ');

  static String get weekly => t('Weekly', 'ሳምንታዊ');

  static String get monthly => t('Monthly', 'ወርሃዊ');

  static String get advancePayment => t('Advance payment', 'ቅድሚያ ክፍያ');

  static String advanceDescription(bool weekly) => weekly
      ? t('Additional weeks', 'ተጨማሪ ሳምንታት')
      : t('Additional months', 'ተጨማሪ ወራት');

  static String get feePerPeriod => t('Fee per period', 'የአንድ ጊዜ ክፍያ');

  static String get overdue => t('Overdue payment', 'ያለፈ ክፍያ');

  static String get interest => t('Interest', 'ወለድ');

  static String get fines => t('Outstanding fines', 'ያልተከፈሉ ቅጣቶች');

  static String get fineDetails => t('Fine details', 'የቅጣት ዝርዝር');

  static String get total => t('Total payment', 'ጠቅላላ ክፍያ');

  static String get coverage => t('Payment coverage', 'የክፍያ ጊዜ ክልል');

  static String get continuePayment => t('Continue to payment', 'ወደ ክፍያ ይቀጥሉ');

  static String get resumePayment => t('Continue payment', 'ክፍያውን ይቀጥሉ');

  static String get verifyPayment => t('Check payment status', 'የክፍያ ሁኔታ ያረጋግጡ');

  static String get cancelPayment =>
      t('Cancel payment', 'ክፍያ ሰርዝ');

  static String get onlinePayment => t('Chapa', 'ቻፓ');

  static String get cancellingPayment => t('Cancelling payment…', 'ክፍያው በመሰረዝ ላይ ነው…');

  static String get pendingPayments => t('Pending payments', 'ያልተጠናቀቁ ክፍያዎች');

  static String get backToPayments => t('Back to payments', 'ወደ ክፍያዎች ተመለስ');

  static String get noPendingPayments => t('No pending payments', 'ያልተጠናቀቀ ክፍያ የለም');

  static String get paymentResult => t('Payment result', 'የክፍያ ውጤት');

  static String get checkoutClosedPending => t(
    'Checkout closed. Waiting for final payment confirmation.',
    'የክፍያ ገጹ ተዘግቷል። የመጨረሻ የክፍያ ማረጋገጫ በመጠባበቅ ላይ ነው።',
  );

  static String get targetPaymentPending => t(
    'This vehicle has a pending payment. Only the person who started it can manage it.',
    'ለዚህ ተሽከርካሪ ያልተጠናቀቀ ክፍያ አለ። ክፍያውን የጀመረው ሰው ብቻ ማስተዳደር ይችላል።',
  );

  static String get pendingPayment => t('Pending payment', 'ያልተጠናቀቀ ክፍያ');

  static String get paymentReference => t('Payment reference', 'የክፍያ መለያ');

  static String get searchTitle => t('Find a vehicle', 'ተሽከርካሪ ይፈልጉ');

  static String get searchDescription => t(
    'Enter the plate number of your vehicle or another vehicle.',
    'የእርስዎን ወይም የሌላ ተሽከርካሪ ሰሌዳ ቁጥር ያስገቡ።',
  );

  static String get nothingDue =>
      t('No payment is due', 'በአሁኑ ጊዜ መክፈል ያለብዎት ክፍያ የለም');

  static String get nothingDueDescription => t(
    'Select additional periods above if you would like to pay in advance.',
    'በቅድሚያ መክፈል ከፈለጉ ከላይ ተጨማሪ የክፍያ ጊዜ ይምረጡ።',
  );

  static String get selectPeriod =>
      t('Select a payment period', 'የክፍያ ጊዜ ይምረጡ');

  static String get selectPeriodDescription => t(
    'Select at least one advance payment period to include the outstanding charges in your payment.',
    'ያልተከፈሉትን ክፍያዎች ለማካተት ቢያንስ አንድ የቅድሚያ ክፍያ ጊዜ ይምረጡ።',
  );

  static String get pendingDescription => t(
    'Check or cancel a pending payment before paying again for the same vehicle.',
    'ለዚሁ ተሽከርካሪ እንደገና ከመክፈልዎ በፊት ክፍያውን ያረጋግጡ ወይም ይሰርዙ።',
  );

  static String get paymentSuccess => t('Payment successful', 'ክፍያው ተሳክቷል');

  static String get successDescription =>
      t('The payment has been verified successfully.', 'ክፍያው በተሳካ ሁኔታ ተረጋግጧል።');

  static String get paymentFailed => t('Payment failed', 'ክፍያው አልተሳካም');

  static String get cancelled => t('Payment cancelled', 'ክፍያው ተሰርዟል');

  static String get stillPending => t(
    'Payment is still pending. Check again shortly.',
    'ክፍያው ገና አልተጠናቀቀም። ከጥቂት ጊዜ በኋላ ያረጋግጡ።',
  );

  static String get cancellationPending => t(
    'Cancellation is not yet confirmed. The payment remains pending.',
    'መሰረዙ ገና አልተረጋገጠም። ክፍያው በመጠባበቅ ላይ ነው።',
  );

  static String get checkoutUnavailable => t(
    'Checkout is unavailable. Check the payment status or cancel it.',
    'የክፍያ ገጹ አይገኝም። የክፍያውን ሁኔታ ያረጋግጡ ወይም ይሰርዙ።',
  );

  static String get returnToPayments => t(
    'Return to payments',
    'ወደ ክፍያ ገጹ ተመለስ',
  );

  static String resultDescription(PaymentTransaction transaction) {
    if (transaction.isSuccessful) return successDescription;
    if (transaction.isCancelled) {
      return t(
        'Payment cancelled. You can start a new payment.',
        'ክፍያው ተሰርዟል። አዲስ ክፍያ መጀመር ይችላሉ።',
      );
    }
    if (transaction.isFailed) {
      final reason = transaction.failureReason?.toLowerCase() ?? '';
      if (reason.contains('insufficient') || reason.contains('not enough balance')) {
        return t(
          'Insufficient balance. Add funds or use another payment method.',
          'በቂ ቀሪ ሂሳብ የለም። ሂሳብዎን ይሙሉ ወይም ሌላ የክፍያ ዘዴ ይጠቀሙ።',
        );
      }
      if (reason.contains('ussd push') && reason.contains('cancel')) {
        return t(
          'Payment authorization was cancelled. You can start a new payment.',
          'የክፍያ ፈቃዱ ተሰርዟል። አዲስ ክፍያ መጀመር ይችላሉ።',
        );
      }
      if (reason == 'payment_checkout_expired') {
        return t(
          'The checkout expired. You can start a new payment.',
          'የክፍያ ጊዜው አልፏል። አዲስ ክፍያ መጀመር ይችላሉ።',
        );
      }
      return t(
        'The payment was not completed. You can start a new payment.',
        'ክፍያው አልተጠናቀቀም። አዲስ ክፍያ መጀመር ይችላሉ።',
      );
    }
    return stillPending;
  }

  static String get refresh => t('Refresh', 'አድስ');

  static String get retry => t('Try again', 'እንደገና ይሞክሩ');

  static String status(String status) {
    return switch (status) {
      'SUCCESS' => paymentSuccess,
      'PENDING' => t('Pending', 'በመጠባበቅ ላይ'),
      'FAILED' => paymentFailed,
      'CANCELLED' => cancelled,
      _ => t('Status unavailable', 'የሁኔታ መረጃ አልተገኘም'),
    };
  }

  static String money(num amount) {
    return '${amount.toStringAsFixed(2)} ${t('ETB', 'ብር')}';
  }

  static String formatDate(String value) {
    final date = DateTime.tryParse(value);

    return date == null ? value : RouteAssignmentStrings.formatDate(date);
  }

  static String formatRange(String start, String end) {
    final startDate = DateTime.tryParse(start);
    final endDate = DateTime.tryParse(end);

    if (startDate == null || endDate == null) {
      return '${formatDate(start)} – ${formatDate(end)}';
    }

    return RouteAssignmentStrings.formatDateRange(startDate, endDate);
  }
}
