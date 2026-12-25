import 'package:flutter/material.dart';

import '../../../../core/brand_colors.dart';
import '../payment_strings.dart';

Future<bool> confirmPaymentCancellation(BuildContext context) async {
  final result = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(PaymentStrings.t('Cancel payment?', 'ክፍያው ይሰረዝ?')),
      content: Text(
        PaymentStrings.t(
          'The system will check whether the payment can be safely cancelled.',
          'ክፍያውን በአስተማማኝ ሁኔታ መሰረዝ መቻሉን ስርዓቱ ያረጋግጣል።',
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: Text(PaymentStrings.t('Keep payment', 'ክፍያውን ያቆዩ')),
        ),
        TextButton(
          onPressed: () => Navigator.of(context).pop(true),
          style: TextButton.styleFrom(
            foregroundColor: EportBrandColors.danger,
          ),
          child: Text(PaymentStrings.cancelPayment),
        ),
      ],
    ),
  );
  return result == true;
}
