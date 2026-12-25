import 'package:flutter/material.dart';

import '../../../../core/brand_colors.dart';
import '../../../route_assignments/presentation/widgets/route_assignment_cards.dart';
import '../../models/payment_preview.dart';
import '../payment_strings.dart';

class PaymentBreakdownCard extends StatelessWidget {
  const PaymentBreakdownCard({
    super.key,
    required this.breakdown,
    this.periodLabel,
    this.embedded = false,
  });

  final PaymentBreakdown breakdown;
  final String? periodLabel;
  final bool embedded;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    final content = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (!embedded) ...[
          Row(
            children: [
              const Icon(
                Icons.receipt_long_outlined,
                color: EportBrandColors.primary,
                size: 22,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  PaymentStrings.paymentSummary,
                  style: theme.textTheme.titleMedium,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
        ],
        PaymentAmountRow(
          label: PaymentStrings.feePerPeriod,
          amount: breakdown.baseFee,
        ),
        PaymentAmountRow(
          label:
              '${PaymentStrings.overdue} '
              '(${breakdown.overduePeriods}'
              '${periodLabel == null ? '' : ' $periodLabel'})',
          amount: breakdown.overdueAmount,
          color: breakdown.overdueAmount > 0 ? EportBrandColors.danger : null,
        ),
        PaymentAmountRow(
          label: PaymentStrings.interest,
          amount: breakdown.interestAmount,
          color: breakdown.interestAmount > 0 ? EportBrandColors.warning : null,
        ),
        PaymentAmountRow(
          label:
              '${PaymentStrings.advancePayment} '
              '(${breakdown.prepaidQuantity})',
          amount: breakdown.prepaidAmount,
        ),
        PaymentAmountRow(
          label: PaymentStrings.fines,
          amount: breakdown.fineAmount,
          color: breakdown.fineAmount > 0 ? EportBrandColors.danger : null,
        ),
        if (breakdown.fines.isNotEmpty) ...[
          const SizedBox(height: 4),
          Container(
            decoration: BoxDecoration(
              color: EportBrandColors.dangerLight.withValues(alpha: 0.45),
              borderRadius: BorderRadius.circular(9),
            ),
            child: ExpansionTile(
              tilePadding: const EdgeInsets.symmetric(horizontal: 10),
              childrenPadding: const EdgeInsets.fromLTRB(12, 0, 12, 8),
              shape: const Border(),
              collapsedShape: const Border(),
              leading: const Icon(
                Icons.receipt_outlined,
                color: EportBrandColors.danger,
                size: 19,
              ),
              title: Text(
                '${PaymentStrings.fineDetails} '
                '(${breakdown.fines.length})',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: EportBrandColors.danger,
                  fontWeight: FontWeight.w700,
                ),
              ),
              children: [
                for (final fine in breakdown.fines)
                  PaymentAmountRow(
                    label: fine.reason.isEmpty
                        ? '${PaymentStrings.t('Fine', 'ቅጣት')} #${fine.id}'
                        : fine.reason,
                    amount: fine.amount,
                  ),
              ],
            ),
          ),
        ],
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
          decoration: BoxDecoration(
            color: EportBrandColors.primaryLight,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  PaymentStrings.total,
                  style: theme.textTheme.titleSmall?.copyWith(
                    color: EportBrandColors.darkBlue,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Flexible(
                child: Text(
                  PaymentStrings.money(breakdown.totalAmount),
                  textAlign: TextAlign.end,
                  style: theme.textTheme.titleLarge?.copyWith(
                    color: EportBrandColors.darkBlue,
                    fontSize: 21,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );

    if (embedded) return content;

    return RouteSurface(child: content);
  }
}

class PaymentAmountRow extends StatelessWidget {
  const PaymentAmountRow({
    super.key,
    required this.label,
    required this.amount,
    this.color,
  });

  final String label;
  final num amount;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 7),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Text(
              label,
              style: theme.textTheme.bodySmall?.copyWith(
                color: EportBrandColors.textSecondary,
                fontSize: 12,
                fontWeight: FontWeight.w500,
                height: 1.5,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Flexible(
            child: Text(
              PaymentStrings.money(amount),
              textAlign: TextAlign.end,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: color ?? EportBrandColors.textPrimary,
                fontSize: 13,
                fontWeight: FontWeight.w700,
                height: 1.4,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
