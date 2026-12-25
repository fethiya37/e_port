import 'package:flutter/material.dart';

import '../../../../core/brand_colors.dart';
import '../../../../widgets/app_feedback.dart';
import '../../../../widgets/app_status_badge.dart';
import '../../../route_assignments/presentation/widgets/route_assignment_cards.dart';
import '../../models/payment_models.dart';
import '../../models/payment_preview.dart';
import '../payment_strings.dart';
import 'payment_breakdown_card.dart';
import 'payment_state.dart';

class PaymentFormCard extends StatelessWidget {
  const PaymentFormCard({
    super.key,
    required this.driver,
    required this.quantity,
    required this.preview,
    required this.loading,
    required this.onQuantityChanged,
    required this.onPay,
  });

  final DriverSummary driver;
  final int quantity;
  final PaymentPreview? preview;
  final bool loading;
  final ValueChanged<int>? onQuantityChanged;
  final VoidCallback? onPay;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final result = preview;

    return RouteSurface(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const Icon(
                Icons.account_balance_wallet_outlined,
                color: EportBrandColors.primary,
                size: 23,
              ),
              const SizedBox(width: 9),
              Expanded(
                child: Text(
                  PaymentStrings.paymentDetails,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              AppStatusBadge(
                label: driver.isWeekly
                    ? PaymentStrings.weekly
                    : PaymentStrings.monthly,
                status: AppStatus.info,
              ),
            ],
          ),
          const SizedBox(height: 16),
          PaymentQuantitySelector(
            quantity: quantity,
            isWeekly: driver.isWeekly,
            enabled: !loading && onQuantityChanged != null,
            onChanged: onQuantityChanged,
          ),
          const Divider(height: 28, color: EportBrandColors.divider),
          if (loading)
            const AppLoading()
          else if (result != null) ...[
            if (result.hasMembershipPeriods && result.coveredStart != null && result.coveredEnd != null) ...[
              PaymentCoveragePanel(
                start: result.coveredStart!,
                end: result.coveredEnd!,
              ),
              const SizedBox(height: 14),
            ],
            if (result.breakdown.totalAmount > 0 || result.hasMembershipPeriods)
              PaymentBreakdownCard(
                breakdown: result.breakdown,
                embedded: true,
                periodLabel: driver.isWeekly
                    ? PaymentStrings.t('weeks', 'ሳምንት')
                    : PaymentStrings.t('months', 'ወር'),
              ),
            if (!result.isPayable) ...[
              const SizedBox(height: 12),
              PaymentStatePanel(
                state: PaymentIllustrationState.cleared,
                title: result.breakdown.totalAmount > 0
                    ? PaymentStrings.selectPeriod
                    : PaymentStrings.nothingDue,
                description: result.breakdown.totalAmount > 0
                    ? PaymentStrings.selectPeriodDescription
                    : PaymentStrings.nothingDueDescription,
              ),
            ] else ...[
              const SizedBox(height: 14),
              PaymentPrimaryButton(
                label: PaymentStrings.continuePayment,
                icon: Icons.arrow_forward_rounded,
                onPressed: onPay,
              ),
            ],
          ],
        ],
      ),
    );
  }
}

class PaymentQuantitySelector extends StatelessWidget {
  const PaymentQuantitySelector({
    super.key,
    required this.quantity,
    required this.isWeekly,
    required this.enabled,
    required this.onChanged,
  });

  final int quantity;
  final bool isWeekly;
  final bool enabled;
  final ValueChanged<int>? onChanged;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      padding: const EdgeInsets.all(11),
      decoration: BoxDecoration(
        color: EportBrandColors.background,
        border: Border.all(color: EportBrandColors.border),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  PaymentStrings.advancePayment,
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  PaymentStrings.advanceDescription(isWeekly),
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: EportBrandColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          _QuantityButton(
            icon: Icons.remove_rounded,
            tooltip: PaymentStrings.t('Decrease quantity', 'የክፍያ ጊዜውን ቀንስ'),
            onPressed: enabled && quantity > 0
                ? () => onChanged?.call(quantity - 1)
                : null,
          ),
          SizedBox(
            width: 42,
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                '$quantity',
                textAlign: TextAlign.center,
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w800,
                  fontSize: 19,
                ),
              ),
            ),
          ),
          _QuantityButton(
            icon: Icons.add_rounded,
            filled: true,
            tooltip: PaymentStrings.t('Increase quantity', 'የክፍያ ጊዜውን ጨምር'),
            onPressed: enabled && quantity < 2147483647
                ? () => onChanged?.call(quantity + 1)
                : null,
          ),
        ],
      ),
    );
  }
}

class _QuantityButton extends StatelessWidget {
  const _QuantityButton({
    required this.icon,
    required this.tooltip,
    required this.onPressed,
    this.filled = false,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback? onPressed;
  final bool filled;

  @override
  Widget build(BuildContext context) {
    final available = onPressed != null;

    return IconButton(
      onPressed: onPressed,
      tooltip: tooltip,
      icon: Icon(icon, size: 20),
      style: IconButton.styleFrom(
        backgroundColor: filled ? EportBrandColors.primary : Colors.white,
        foregroundColor: filled ? Colors.white : EportBrandColors.primary,
        disabledBackgroundColor: EportBrandColors.divider,
        disabledForegroundColor: EportBrandColors.textSecondary.withValues(
          alpha: 0.4,
        ),
        fixedSize: const Size(40, 40),
        padding: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
          side: BorderSide(
            color: filled && available
                ? EportBrandColors.primary
                : EportBrandColors.border,
          ),
        ),
      ),
    );
  }
}

class PaymentCoveragePanel extends StatelessWidget {
  const PaymentCoveragePanel({
    super.key,
    required this.start,
    required this.end,
  });

  final String start;
  final String end;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      padding: const EdgeInsets.all(11),
      decoration: BoxDecoration(
        color: EportBrandColors.primaryLight,
        borderRadius: BorderRadius.circular(9),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.calendar_month_outlined,
            color: EportBrandColors.primary,
            size: 25,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  PaymentStrings.coverage,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: EportBrandColors.darkBlue,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  PaymentStrings.formatRange(start, end),
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: EportBrandColors.darkBlue,
                    fontWeight: FontWeight.w800,
                    height: 1.5,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class PaymentPrimaryButton extends StatelessWidget {
  const PaymentPrimaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon = Icons.arrow_forward_rounded,
    this.loading = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData icon;
  final bool loading;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: FilledButton(
        onPressed: loading ? null : onPressed,
        style: FilledButton.styleFrom(
          backgroundColor: EportBrandColors.primary,
          foregroundColor: Colors.white,
          disabledBackgroundColor: EportBrandColors.border,
          minimumSize: const Size(0, 48),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
        ),
        child: Row(
          children: [
            const SizedBox(width: 22),
            Expanded(child: Text(label, textAlign: TextAlign.center)),
            if (loading)
              const SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: EportBrandColors.primary,
                ),
              )
            else
              Icon(icon, size: 22),
          ],
        ),
      ),
    );
  }
}
