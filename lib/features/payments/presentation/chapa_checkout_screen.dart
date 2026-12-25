import 'dart:async';

import 'package:flutter/material.dart';
import 'package:webview_flutter/webview_flutter.dart';

import '../../../core/brand_colors.dart';
import '../../../core/config.dart';
import '../../../widgets/app_feedback.dart';
import '../../../widgets/app_status_badge.dart';
import '../data/payments_api.dart';
import '../models/payment_transaction.dart';
import 'payment_strings.dart';
import 'widgets/payment_actions.dart';
import 'widgets/payment_form_card.dart';
import 'widgets/payment_state.dart';

/// Returns the server-confirmed transaction, not a boolean inferred from a
/// WebView navigation or a gateway's checkout page.
Future<PaymentTransaction> openChapaCheckout(
  BuildContext context,
  PaymentTransaction transaction,
) async {
  if (transaction.isTerminal || !transaction.canResume) return transaction;
  final uri = transaction.checkoutUri;
  if (uri == null) {
    throw PaymentRequestException(PaymentStrings.checkoutUnavailable);
  }

  final result = await Navigator.of(context).push<PaymentTransaction>(
    MaterialPageRoute(
      builder: (_) => ChapaCheckoutScreen(
        checkoutUri: uri,
        transaction: transaction,
      ),
    ),
  );
  if (result?.isTerminal == true) return result!;

  // Back navigation is not a cancellation. The GET performs on-demand
  // backend recovery and returns the latest authorized local transaction.
  return fetchPaymentTransaction(transaction.id);
}

class ChapaCheckoutScreen extends StatefulWidget {
  const ChapaCheckoutScreen({
    super.key,
    required this.checkoutUri,
    required this.transaction,
  });

  final Uri checkoutUri;
  final PaymentTransaction transaction;

  @override
  State<ChapaCheckoutScreen> createState() => _ChapaCheckoutScreenState();
}

class _ChapaCheckoutScreenState extends State<ChapaCheckoutScreen>
    with WidgetsBindingObserver {
  late final WebViewController _controller;
  late PaymentTransaction _transaction;
  Timer? _timer;
  bool _checking = false;
  bool _cancelling = false;
  bool _pageLoading = true;
  bool _foreground = true;
  bool _reportedPending = false;
  bool _reportedCancellationPending = false;
  PaymentRequestException? _error;

  @override
  void initState() {
    super.initState();
    _transaction = widget.transaction;
    WidgetsBinding.instance.addObserver(this);
    _foreground =
        WidgetsBinding.instance.lifecycleState == null ||
        WidgetsBinding.instance.lifecycleState == AppLifecycleState.resumed;
    _controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setNavigationDelegate(
        NavigationDelegate(
          onPageStarted: (_) {
            if (mounted) setState(() => _pageLoading = true);
          },
          onPageFinished: (url) {
            if (!mounted) return;
            setState(() => _pageLoading = false);
            // Returning from Chapa is a trigger, not proof of payment.
            if (_isPaymentReturn(url)) unawaited(_checkStatus());
          },
          onWebResourceError: (error) {
            if (mounted && error.isForMainFrame == true) {
              setState(() => _pageLoading = false);
            }
          },
        ),
      )
      ..loadRequest(widget.checkoutUri);

    _startForegroundChecks();
  }

  bool _isPaymentReturn(String value) {
    final uri = Uri.tryParse(value);
    if (uri == null) return false;
    final allowed = [AppConfig.baseUrl, AppConfig.productionBaseUrl];
    return allowed.any((base) {
      final endpoint = Uri.tryParse('$base/payments/online/return');
      return endpoint != null &&
          uri.scheme == endpoint.scheme &&
          uri.host == endpoint.host &&
          uri.port == endpoint.port &&
          uri.path == endpoint.path &&
          uri.userInfo.isEmpty;
    });
  }

  void _startForegroundChecks() {
    _timer?.cancel();
    if (!_foreground || _transaction.isTerminal) return;

    // Preserve the existing checkout-only polling; never run in background.
    _timer = Timer.periodic(
      const Duration(seconds: 10),
      (_) => unawaited(_checkStatus()),
    );
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    _foreground = state == AppLifecycleState.resumed;
    if (!_foreground) {
      _timer?.cancel();
      return;
    }
    if (_transaction.isTerminal) {
      _returnIfSuccessful();
      return;
    }
    _startForegroundChecks();
    unawaited(_checkStatus());
  }

  bool get _isVisible =>
      mounted && _foreground && ModalRoute.of(context)?.isCurrent == true;

  void _returnIfSuccessful() {
    if ((_transaction.isSuccessful || _transaction.checkoutClosed) && _isVisible) {
      Navigator.of(context).pop(_transaction);
    }
  }

  Future<void> _checkStatus({bool explicit = false}) async {
    if (!_isVisible || _checking || _transaction.isTerminal) return;
    await _runRequest(
      () => explicit
          ? checkPaymentStatus(_transaction)
          : fetchPaymentTransaction(_transaction.id),
      reportPending: explicit,
    );
  }

  Future<void> _cancel() async {
    if (_checking || _transaction.isTerminal || !_isVisible) return;
    if (!await confirmPaymentCancellation(context) || !mounted) return;
    if (_checking || _transaction.isTerminal || !_isVisible) return;
    await _runRequest(
      () => cancelPayment(_transaction.id),
      reportPending: true,
      cancelling: true,
    );
  }

  Future<void> _runRequest(
    Future<PaymentTransaction> Function() request, {
    required bool reportPending,
    bool cancelling = false,
  }) async {
    if (!mounted || _checking) return;
    setState(() {
      _checking = true;
      _cancelling = cancelling;
      if (reportPending) {
        _error = null;
        _reportedPending = false;
        _reportedCancellationPending = false;
      }
    });

    try {
      final transaction = await request();
      if (!mounted) return;
      if (transaction.id != _transaction.id ||
          transaction.reference != _transaction.reference) {
        throw const FormatException('Unexpected payment reference');
      }
      setState(() {
        _transaction = transaction;
        _error = null;
        if (transaction.isTerminal) {
          _timer?.cancel();
          _reportedPending = false;
          _reportedCancellationPending = false;
        } else if (reportPending) {
          _reportedPending = true;
          _reportedCancellationPending = cancelling;
        }
      });
      _returnIfSuccessful();
    } catch (error) {
      if (mounted && reportPending) {
        setState(() => _error = paymentFailure(error));
      }
      // A failed request never makes a transaction failed or cancelled.
    } finally {
      if (mounted) {
        setState(() {
          _checking = false;
          _cancelling = false;
        });
      }
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final terminal = _transaction.isTerminal;
    return Scaffold(
      backgroundColor: EportBrandColors.background,
      appBar: AppBar(
        title: Text(PaymentStrings.onlinePayment),
        actions: [
          if (!terminal)
            IconButton(
              onPressed: _checking ? null : () => _controller.reload(),
              icon: const Icon(Icons.refresh_rounded),
              tooltip: PaymentStrings.refresh,
            ),
        ],
      ),
      body: terminal
          ? Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    PaymentResultPanel(transaction: _transaction),
                    const SizedBox(height: 12),
                    PaymentPrimaryButton(
                      label: PaymentStrings.returnToPayments,
                      onPressed: () => Navigator.of(context).pop(_transaction),
                    ),
                  ],
                ),
              ),
            )
          : Column(
              children: [
                if (_pageLoading)
                  const LinearProgressIndicator(color: EportBrandColors.primary),
                Expanded(child: WebViewWidget(controller: _controller)),
                SafeArea(
                  top: false,
                  child: Container(
                    padding: const EdgeInsets.all(12),
                    decoration: const BoxDecoration(
                      color: Colors.white,
                      border: Border(
                        top: BorderSide(color: EportBrandColors.border),
                      ),
                    ),
                    child: Column(
                      children: [
                        if (_error != null) ...[
                          PaymentErrorPanel(
                            failure: _error!,
                            showIllustration: false,
                          ),
                          const SizedBox(height: 8),
                        ],
                        if (_reportedPending && _error == null) ...[
                          AppFeedback(
                            message: _reportedCancellationPending
                                ? PaymentStrings.cancellationPending
                                : PaymentStrings.stillPending,
                            status: AppStatus.info,
                          ),
                          const SizedBox(height: 8),
                        ],
                        PaymentPrimaryButton(
                          label: PaymentStrings.verifyPayment,
                          icon: Icons.verified_outlined,
                          loading: _checking,
                          onPressed: _checking
                              ? null
                              : () => _checkStatus(explicit: true),
                        ),
                        if (_transaction.canCancel)
                          TextButton(
                            onPressed: _checking ? null : _cancel,
                            style: TextButton.styleFrom(
                              foregroundColor: EportBrandColors.danger,
                            ),
                            child: Text(_cancelling
                                ? PaymentStrings.cancellingPayment
                                : PaymentStrings.cancelPayment),
                          ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
    );
  }
}
