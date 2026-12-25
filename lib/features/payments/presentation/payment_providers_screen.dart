import 'package:flutter/material.dart';

import '../../../core/brand_colors.dart';
import '../../../layout/feature_layout.dart';
import '../../../widgets/app_brand_header.dart';
import '../../../widgets/app_status_badge.dart';
import '../../route_assignments/presentation/widgets/route_assignment_cards.dart';
import '../data/payments_api.dart';
import '../models/payment_preview.dart';
import '../models/payment_transaction.dart';
import 'chapa_checkout_screen.dart';
import 'payment_strings.dart';
import 'widgets/payment_breakdown_card.dart';
import 'widgets/payment_form_card.dart';
import 'widgets/payment_state.dart';

class PaymentProvidersScreen extends StatefulWidget {
  const PaymentProvidersScreen({super.key, required this.preview});

  final PaymentPreview preview;

  @override
  State<PaymentProvidersScreen> createState() => _PaymentProvidersScreenState();
}

class _PaymentProvidersScreenState extends State<PaymentProvidersScreen> {
  bool _loading = false;
  PaymentRequestException? _error;
  bool _requiresRefresh = false;

  Future<void> _startChapa() async {
    if (_loading || _requiresRefresh || !widget.preview.isPayable) return;

    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      final transaction = await initiateChapaPayment(widget.preview);

      if (!mounted) return;

      final result = await openChapaCheckout(context, transaction);

      if (!mounted) return;

      Navigator.of(context).pop<PaymentTransaction>(result);
    } catch (error) {
      if (!mounted) return;

      setState(() {
        _error = paymentFailure(error);
        _requiresRefresh = true;
      });
    } finally {
      if (mounted) {
        setState(() => _loading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final preview = widget.preview;
    final error = _error;

    return PopScope<PaymentTransaction>(
      canPop: !_loading,
      child: Scaffold(
        backgroundColor: EportBrandColors.background,
        body: FeatureLayout(
          title: PaymentStrings.t('Payment method', 'የክፍያ ዘዴ'),
          useBrandHeader: true,
          showHeaderLogo: true,
          headerActions: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const AppBrandLanguageMenu(),
              IconButton(
                onPressed: _loading
                    ? null
                    : () => Navigator.of(context).pop(),
                color: Colors.white,
                icon: const Icon(Icons.close_rounded),
                tooltip: PaymentStrings.t('Close', 'ዝጋ'),
              ),
            ],
          ),
          body: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              RouteSurface(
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
                            Icons.directions_car_outlined,
                            color: EportBrandColors.primary,
                            size: 25,
                          ),
                        ),
                        const SizedBox(width: 11),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                preview.plateNumber,
                                style: theme.textTheme.titleLarge?.copyWith(
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              Text(
                                preview.driverName,
                                style: theme.textTheme.bodySmall,
                              ),
                            ],
                          ),
                        ),
                        AppStatusBadge(
                          label: preview.isWeekly
                              ? PaymentStrings.weekly
                              : PaymentStrings.monthly,
                          status: AppStatus.info,
                        ),
                      ],
                    ),
                    if (preview.hasMembershipPeriods && preview.coveredStart != null &&
                        preview.coveredEnd != null) ...[
                      const SizedBox(height: 14),
                      PaymentCoveragePanel(
                        start: preview.coveredStart!,
                        end: preview.coveredEnd!,
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 14),
              PaymentBreakdownCard(
                breakdown: preview.breakdown,
                periodLabel: preview.isWeekly
                    ? PaymentStrings.t('weeks', 'ሳምንት')
                    : PaymentStrings.t('months', 'ወር'),
              ),
              const SizedBox(height: 20),
              if (error != null) ...[
                PaymentErrorPanel(failure: error, showIllustration: false),
                const SizedBox(height: 12),
                OutlinedButton(
                  onPressed: _loading ? null : () => Navigator.of(context).pop(),
                  child: Text(PaymentStrings.returnToPayments),
                ),
                const SizedBox(height: 12),
              ],
              Text(
                PaymentStrings.t('Choose payment method', 'የክፍያ ዘዴ ይምረጡ'),
                style: theme.textTheme.titleMedium,
              ),
              const SizedBox(height: 12),
              RouteSurface(
                child: InkWell(
                  borderRadius: BorderRadius.circular(10),
                  onTap: _loading || _requiresRefresh ? null : _startChapa,
                  child: Row(
                    children: [
                      Image.asset(
                        'assets/icons/chapa.png',
                        width: 48,
                        height: 48,
                        fit: BoxFit.contain,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(PaymentStrings.onlinePayment, style: theme.textTheme.titleMedium),

                          ],
                        ),
                      ),
                      if (_loading)
                        const SizedBox(
                          width: 22,
                          height: 22,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: EportBrandColors.primary,
                          ),
                        )
                      else
                        const Icon(
                          Icons.chevron_right_rounded,
                          color: EportBrandColors.primary,
                        ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 10),
              RouteSurface(
                child: Row(
                  children: [
                    Image.asset(
                      'assets/icons/telebirr.png',
                      width: 48,
                      height: 48,
                      fit: BoxFit.contain,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        'Telebirr',
                        style: theme.textTheme.titleMedium?.copyWith(
                          color: EportBrandColors.textSecondary,
                        ),
                      ),
                    ),
                    AppStatusBadge(
                      label: PaymentStrings.t('Coming soon', 'በቅርቡ'),
                      status: AppStatus.neutral,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }
}
