import 'package:flutter/material.dart';

import '../../../../core/brand_colors.dart';
import '../../../../widgets/app_detail_row.dart';
import '../../../../widgets/app_feedback.dart';
import '../../../../widgets/app_status_badge.dart';
import '../../../route_assignments/presentation/widgets/route_assignment_cards.dart';
import '../../models/payment_transaction.dart';
import '../payment_strings.dart';
import 'payment_breakdown_card.dart';
import 'payment_form_card.dart';

class PendingPaymentCard extends StatelessWidget {
  const PendingPaymentCard({
    super.key,
    required this.transaction,
    required this.busy,
    required this.onResume,
    required this.onVerify,
    required this.onCancel,
  });

  final PaymentTransaction transaction;
  final bool busy;
  final VoidCallback onResume;
  final VoidCallback onVerify;
  final VoidCallback onCancel;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final breakdown = transaction.breakdown;

    return RouteSurface(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                width: 43,
                height: 43,
                decoration: BoxDecoration(
                  color: EportBrandColors.primaryLight,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(
                  Icons.receipt_long_outlined,
                  color: EportBrandColors.primary,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      transaction.plateNumber ?? PaymentStrings.pendingPayment,
                      style: theme.textTheme.titleMedium,
                    ),
                    if (transaction.driverName != null)
                      Text(
                        transaction.driverName!,
                        style: theme.textTheme.bodySmall,
                      ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Align(
            alignment: Alignment.centerLeft,
            child: AppStatusBadge(
              label: PaymentStrings.status(transaction.status),
              status: AppStatus.warning,
            ),
          ),
          if (transaction.checkoutClosed) ...[
            const SizedBox(height: 10),
            AppFeedback(message: PaymentStrings.checkoutClosedPending, status: AppStatus.info),
          ],
          const Divider(height: 24),
          AppDetailRow(
            label: PaymentStrings.paymentReference,
            value: transaction.reference,
          ),
          if (transaction.hasMembershipPeriods && transaction.coveredStart != null &&
              transaction.coveredEnd != null) ...[
            const SizedBox(height: 8),
            PaymentCoveragePanel(
              start: transaction.coveredStart!,
              end: transaction.coveredEnd!,
            ),
          ],
          const SizedBox(height: 12),
          if (breakdown != null)
            PaymentBreakdownCard(breakdown: breakdown, embedded: true)
          else
            AppDetailRow(
              label: PaymentStrings.total,
              value: PaymentStrings.money(transaction.amount),
              emphasized: true,
              valueColor: EportBrandColors.darkBlue,
            ),
          const SizedBox(height: 16),
          if (transaction.canResume)
            PaymentPrimaryButton(
              label: PaymentStrings.resumePayment,
              onPressed: busy ? null : onResume,
            ),
          if (transaction.canCheckStatus) ...[
            const SizedBox(height: 8),
            OutlinedButton.icon(
              onPressed: busy ? null : onVerify,
              icon: const Icon(Icons.verified_outlined, size: 20),
              label: Text(PaymentStrings.verifyPayment),
            ),
          ],
          if (transaction.canCancel) ...[
            const SizedBox(height: 6),
            TextButton(
              onPressed: busy ? null : onCancel,
              style: TextButton.styleFrom(
                foregroundColor: EportBrandColors.danger,
              ),
              child: Text(PaymentStrings.cancelPayment),
            ),
          ],
        ],
      ),
    );
  }
}
