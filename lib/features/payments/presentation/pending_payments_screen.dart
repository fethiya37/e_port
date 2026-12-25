import 'dart:async';

import 'package:flutter/material.dart';

import '../../../core/brand_colors.dart';
import '../../../layout/feature_layout.dart';
import '../../../widgets/app_brand_header.dart';
import '../../../widgets/app_feedback.dart';
import '../../../widgets/app_status_badge.dart';
import '../data/payments_api.dart';
import '../models/payment_transaction.dart';
import '../models/payment_models.dart';
import 'chapa_checkout_screen.dart';
import 'payment_strings.dart';
import 'widgets/payment_actions.dart';
import 'widgets/payment_state.dart';
import 'widgets/pending_payment_card.dart';

enum _Action { resume, check, cancel }

class PendingPaymentsScreen extends StatefulWidget {
  const PendingPaymentsScreen({
    super.key,
    required this.initialPending,
    this.initialResult,
    this.blockedDriver,
  });

  final List<PaymentTransaction> initialPending;
  final PaymentTransaction? initialResult;
  final DriverSummary? blockedDriver;

  @override
  State<PendingPaymentsScreen> createState() => _PendingPaymentsScreenState();
}

class _PendingPaymentsScreenState extends State<PendingPaymentsScreen> {
  late List<PaymentTransaction> _pending;
  final Map<int, PaymentTransaction> _results = {};
  final Map<int, PaymentRequestException> _errors = {};
  final Map<int, String> _notices = {};
  PaymentRequestException? _listError;
  bool _loading = false;
  int? _workingId;
  bool _blocked = false;

  bool get _busy => _loading || _workingId != null;

  @override
  void initState() {
    super.initState();
    _pending = List.of(widget.initialPending);
    final result = widget.initialResult;
    if (result != null && result.isTerminal) _results[result.id] = result;
    _blocked = widget.blockedDriver != null;
    unawaited(_refresh(checkBlocked: false));
  }

  Future<void> _refresh({bool checkBlocked = true}) async {
    if (_busy) return;
    setState(() {
      _loading = true;
      _listError = null;
    });
    try {
      final list = await fetchPendingPayments(reconcile: false);
      if (!mounted) return;
      // A disappearing pending row is not proof of terminal success.
      final missing = _pending.where((old) => !list.any((item) => item.id == old.id));
      final results = <int, PaymentTransaction>{};
      final retained = <PaymentTransaction>[...list];
      final failures = <int, PaymentRequestException>{};
      for (final old in missing) {
        try {
          final fresh = await fetchPaymentTransaction(old.id);
          if (fresh.isTerminal) {
            results[fresh.id] = fresh;
          } else {
            retained.add(fresh);
          }
        } catch (error) {
          retained.add(old);
          failures[old.id] = paymentFailure(error);
        }
      }
      final driver = widget.blockedDriver;
      if (checkBlocked && _blocked && driver != null && driver.plateNumber != null) {
        try {
          await previewPayment(
            plateNumber: driver.plateNumber!,
            feePlan: driver.feePlan,
            prepaidQuantity: 0,
            driverId: driver.driverId,
          );
          if (mounted) setState(() => _blocked = false);
        } catch (error) {
          final failure = paymentFailure(error);
          if (!failure.isTargetPending && mounted) {
            setState(() => _listError = failure);
          }
        }
      }
      if (!mounted) return;
      setState(() {
        _pending = retained;
        _results.addAll(results);
        _errors.addAll(failures);
      });
    } catch (error) {
      if (mounted) setState(() => _listError = paymentFailure(error));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _act(PaymentTransaction transaction, _Action action) async {
    if (_busy) return;
    if (action == _Action.cancel) {
      if (!await confirmPaymentCancellation(context) || !mounted || _busy) return;
    }
    setState(() {
      _workingId = transaction.id;
      _errors.remove(transaction.id);
      _notices.remove(transaction.id);
    });
    PaymentTransaction? latest;
    try {
      final response = switch (action) {
        _Action.resume => await resumePayment(transaction.id),
        _Action.check => await checkPaymentStatus(transaction),
        _Action.cancel => await cancelPayment(transaction.id),
      };
      latest = response;
      if (!mounted) return;
      final actionResult = action == _Action.resume && response.canResume && !response.isTerminal
          ? await openChapaCheckout(context, response)
          : response;
      latest = actionResult;
      if (!mounted) return;
      if (!actionResult.isTerminal) {
        // Read current permissions from the persisted row without a second
        // reconciliation request. Use the action outcome if list is unavailable.
        final stored = await fetchPendingPayments(reconcile: false);
        final matches = stored.where((item) => item.id == transaction.id);
        latest = matches.isNotEmpty
            ? matches.first
            : await fetchPaymentTransaction(transaction.id);
      }
    } catch (error) {
      if (mounted) setState(() => _errors[transaction.id] = paymentFailure(error));
    } finally {
      if (mounted) {
        final outcome = latest;
        setState(() {
          _workingId = null;
          if (outcome != null) {
            _pending = _pending.where((item) => item.id != outcome.id).toList();
            if (outcome.isTerminal) {
              _results[outcome.id] = outcome;
              _errors.remove(outcome.id);
            } else {
              _pending.add(outcome);
              _notices[outcome.id] = outcome.checkoutClosed
                  ? PaymentStrings.checkoutClosedPending
                  : action == _Action.cancel
                      ? PaymentStrings.cancellationPending
                      : PaymentStrings.stillPending;
            }
          }
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return PopScope<void>(
      canPop: !_busy,
      child: Scaffold(
        backgroundColor: EportBrandColors.background,
        body: FeatureLayout(
          title: PaymentStrings.pendingPayments,
          useBrandHeader: true,
          headerActions: const AppBrandLanguageMenu(),
          headerChild: Align(
            alignment: Alignment.centerLeft,
            child: TextButton.icon(
              onPressed: _busy ? null : () => Navigator.of(context).pop(),
              style: TextButton.styleFrom(foregroundColor: Colors.white),
              icon: const Icon(Icons.arrow_back_rounded, size: 20),
              label: Text(PaymentStrings.backToPayments),
            ),
          ),
          body: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      '${PaymentStrings.pendingPayments} (${_pending.length})',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                  ),
                  IconButton(
                    onPressed: _busy ? null : () => _refresh(),
                    tooltip: PaymentStrings.refresh,
                    icon: const Icon(Icons.refresh_rounded),
                  ),
                ],
              ),
              if (_loading) const AppLoading(),
              if (_listError != null)
                PaymentErrorPanel(failure: _listError!, onRetry: _busy ? null : () => _refresh()),
              if (_blocked) ...[
                AppFeedback(
                  message: '${widget.blockedDriver?.plateNumber ?? ""}\n${PaymentStrings.targetPaymentPending}',
                  status: AppStatus.warning,
                ),
                const SizedBox(height: 12),
              ],
              if (_pending.isEmpty && _results.isEmpty && !_blocked && !_loading)
                AppFeedback(message: PaymentStrings.noPendingPayments, status: AppStatus.success),
              for (final result in _results.values) ...[
                PaymentResultPanel(transaction: result),
                const SizedBox(height: 12),
              ],
              for (final transaction in _pending) ...[
                PendingPaymentCard(
                  key: ValueKey(transaction.id),
                  transaction: transaction,
                  busy: _busy,
                  onResume: () => _act(transaction, _Action.resume),
                  onVerify: () => _act(transaction, _Action.check),
                  onCancel: () => _act(transaction, _Action.cancel),
                ),
                if (_workingId == transaction.id) const AppLoading(),
                if (_errors[transaction.id] != null)
                  PaymentErrorPanel(failure: _errors[transaction.id]!, showIllustration: false),
                if (!transaction.checkoutClosed && _notices[transaction.id] != null)
                  AppFeedback(message: _notices[transaction.id]!, status: AppStatus.info),
                const SizedBox(height: 14),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
