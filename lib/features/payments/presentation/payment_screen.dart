import 'dart:async';

import 'package:flutter/material.dart';

import '../../../layout/feature_layout.dart';
import '../../../widgets/app_brand_header.dart';
import '../../../widgets/app_feedback.dart';
import '../../../widgets/app_status_badge.dart';
import '../../auth/data/auth_service.dart';
import '../../route_assignments/models/route_assignment_models.dart';
import '../../route_assignments/presentation/widgets/route_assignment_cards.dart';
import '../../route_assignments/presentation/widgets/route_assignment_search.dart';
import '../data/payments_api.dart';
import '../models/payment_models.dart';
import '../models/payment_preview.dart';
import '../models/payment_transaction.dart';
import 'chapa_checkout_screen.dart';
import 'payment_providers_screen.dart';
import 'payment_strings.dart';
import 'widgets/payment_actions.dart';
import 'widgets/pending_payment_card.dart';
import 'widgets/payment_form_card.dart';
import 'widgets/payment_state.dart';

class PaymentScreen extends StatefulWidget {
  const PaymentScreen({super.key});

  @override
  State<PaymentScreen> createState() => _PaymentScreenState();
}

enum _PaymentAction { resume, check, cancel }

class _PaymentScreenState extends State<PaymentScreen>
    with WidgetsBindingObserver {
  final _searchController = TextEditingController();

  DriverSummary? _driver;
  PaymentPreview? _preview;
  PaymentRequestException? _error;

  List<PaymentTransaction> _pending = [];

  String? _ownPlate;
  String? _requestedPlate;

  bool _requestedOwn = true;
  bool _loading = false;
  bool _previewLoading = false;
  bool _recoveryLoading = false;
  bool _checkoutOpen = false;
  bool _checkedPending = false;

  int _quantity = 0;

  PaymentTransaction? _outcome;
  _PaymentAction? _pendingNotice;

  bool get _busy =>
      _loading || _previewLoading || _recoveryLoading || _checkoutOpen;

  bool get _isOwnVehicle =>
      _driver != null && _driver!.driverId == currentUser?.driverId;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    unawaited(_load(own: true));
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed &&
        mounted &&
        !_busy &&
        ModalRoute.of(context)?.isCurrent == true) {
      unawaited(_refresh());
    }
  }

  String _normalize(String value) {
    return value.trim().toUpperCase();
  }

  bool get _matchesSelectedPlate {
    final plate = _driver?.plateNumber;

    return plate != null &&
        _normalize(_searchController.text) == _normalize(plate);
  }

  Future<void> _load({
    String? plate,
    bool own = false,
    bool reconcile = true,
  }) async {
    if (_busy) return;

    final driverId = own ? currentUser?.driverId : null;
    final requestedPlate = own ? null : plate;

    setState(() {
      _requestedOwn = own;
      _requestedPlate = requestedPlate;
      _loading = true;
      _checkedPending = false;
      _driver = null;
      _preview = null;
      _pending = [];
      _quantity = 0;
      _error = null;
      _outcome = null;
      _pendingNotice = null;
    });

    try {
      if (driverId != null || (requestedPlate != null && requestedPlate.isNotEmpty)) {
        final result = await resolveDriver(driverId: driverId, plate: requestedPlate);
        if (!mounted) return;
        if (!result.success || result.data == null) {
          setState(() {
            _error = result.failure ?? PaymentRequestException(
              result.error ?? PaymentStrings.t(
                'Vehicle information unavailable.',
                'የተሽከርካሪ መረጃ አልተገኘም።',
              ),
            );
          });
        } else {
          final driver = result.data!;
          final plateNumber = driver.plateNumber;
          setState(() {
            _driver = driver;
            if (driver.driverId == currentUser?.driverId) _ownPlate = plateNumber;
            if (plateNumber == null || plateNumber.isEmpty) {
              _error = PaymentRequestException(
                PaymentStrings.t('No vehicle is assigned.', 'ተሽከርካሪ አልተመደበም።'),
                code: 'DRIVER_HAS_NO_VEHICLE',
              );
            }
          });
          if (plateNumber != null && plateNumber.isNotEmpty) {
            _searchController.text = plateNumber;
          }
        }
      }

      // Render vehicle information immediately, even if the gateway is slow.
      setState(() {
        _loading = false;
        _previewLoading = true;
      });
      final pending = await fetchPendingPayments(reconcile: reconcile);
      if (!mounted) return;
      setState(() {
        _pending = pending;
        _checkedPending = true;
      });

      final driver = _driver;
      if (driver == null || driver.plateNumber == null ||
          driver.plateNumber!.isEmpty ||
          pending.any((item) => item.driverId == driver.driverId)) {
        return;
      }
      final preview = await _requestPreview(driver: driver, quantity: 0);
      if (!mounted) return;
      setState(() {
        _preview = preview;
        _quantity = preview.breakdown.prepaidQuantity;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() => _error = paymentFailure(error));
    } finally {
      if (mounted) {
        setState(() {
          _loading = false;
          _previewLoading = false;
        });
      }
    }
  }

  Future<PaymentPreview> _requestPreview({
    required DriverSummary driver,
    required int quantity,
  }) async {
    final result = await previewPayment(
      driverId: driver.driverId,
      plateNumber: driver.plateNumber!,
      feePlan: driver.feePlan,
      prepaidQuantity: quantity,
    );

    if (result.driverId != driver.driverId ||
        result.vehicleId != driver.vehicleId ||
        _normalize(result.plateNumber) != _normalize(driver.plateNumber!)) {
      throw PaymentRequestException(
        PaymentStrings.t(
          'Vehicle information has changed. Refresh and try again.',
          'የተሽከርካሪው መረጃ ተቀይሯል። አድሰው እንደገና ይሞክሩ።',
        ),
        code: 'PAYMENT_CONCURRENT_MODIFICATION',
      );
    }

    return result;
  }

  Future<void> _search() async {
    if (_busy) return;

    final plate = _normalize(_searchController.text);

    if (plate.isEmpty) return;

    FocusScope.of(context).unfocus();

    await _load(plate: plate, reconcile: false);
  }

  Future<void> _returnToOwnVehicle() async {
    if (_busy) return;

    FocusScope.of(context).unfocus();

    _searchController.text = _ownPlate ?? '';

    await _load(own: true, reconcile: false);
  }

  Future<void> _refresh() async {
    if (_busy) return;

    await _load(own: _requestedOwn, plate: _requestedPlate);
  }

  Future<void> _changeQuantity(int quantity) async {
    final driver = _driver;

    if (_busy ||
        driver == null ||
        driver.plateNumber == null ||
        !_matchesSelectedPlate ||
        !_checkedPending ||
        _pending.any((item) => item.driverId == driver.driverId) ||
        quantity < 0 ||
        quantity > 2147483647) {
      return;
    }

    setState(() {
      _quantity = quantity;
      _preview = null;
      _previewLoading = true;
      _error = null;
      _outcome = null;
      _pendingNotice = null;
    });

    try {
      final preview = await _requestPreview(driver: driver, quantity: quantity);

      if (!mounted) return;

      setState(() {
        _preview = preview;
        _quantity = preview.breakdown.prepaidQuantity;
      });
    } catch (error) {
      if (!mounted) return;

      setState(() {
        _error = paymentFailure(error);
      });
    } finally {
      if (mounted) {
        setState(() => _previewLoading = false);
      }
    }
  }

  Future<void> _startPayment() async {
    final preview = _preview;

    if (_busy ||
        preview == null ||
        !preview.isPayable ||
        !_matchesSelectedPlate ||
        !_checkedPending ||
        _pending.isNotEmpty) {
      return;
    }

    FocusScope.of(context).unfocus();

    setState(() {
      _checkoutOpen = true;
      _error = null;
      _outcome = null;
    });

    PaymentTransaction? result;
    PaymentRequestException? failure;
    try {
      result = await Navigator.of(context).push<PaymentTransaction>(
        MaterialPageRoute(
          builder: (_) => PaymentProvidersScreen(preview: preview),
        ),
      );
    } catch (error) {
      failure = paymentFailure(error);
    } finally {
      if (mounted) setState(() => _checkoutOpen = false);
    }
    if (!mounted) return;
    await _finishAction(result, failure: failure);
  }

  Future<void> _recover(
    PaymentTransaction transaction,
    _PaymentAction action,
  ) async {
    if (_busy) return;
    if (action == _PaymentAction.cancel) {
      if (!await confirmPaymentCancellation(context) || !mounted || _busy) {
        return;
      }
    }

    setState(() {
      _recoveryLoading = true;
      _error = null;
      _outcome = null;
      _pendingNotice = null;
    });

    PaymentRequestException? failure;
    PaymentTransaction? result;
    try {
      final response = switch (action) {
        _PaymentAction.resume => await resumePayment(transaction.id),
        _PaymentAction.check => await checkPaymentStatus(transaction),
        _PaymentAction.cancel => await cancelPayment(transaction.id),
      };
      result = response;
      if (!mounted) return;
      if (action == _PaymentAction.resume &&
          !response.isTerminal &&
          response.canResume) {
        result = await openChapaCheckout(context, response);
      }
    } catch (error) {
      failure = paymentFailure(error);
    } finally {
      if (mounted) setState(() => _recoveryLoading = false);
    }
    if (!mounted) return;

    // If the request timed out, preserve the previous transaction identity
    // and reload. Never assume a failed HTTP request closed a payment.
    await _finishAction(
      result ?? transaction,
      action: action,
      failure: failure,
    );
  }

  Future<void> _finishAction(
    PaymentTransaction? transaction, {
    _PaymentAction? action,
    PaymentRequestException? failure,
  }) async {
    await _load(own: _requestedOwn, plate: _requestedPlate, reconcile: false);
    if (!mounted) return;

    var latest = transaction;
    if (latest != null && latest.isUnresolved && _checkedPending) {
      final transactionId = latest.id;
      final pendingMatches = _pending.where((item) => item.id == transactionId);
      if (pendingMatches.isNotEmpty) {
        latest = pendingMatches.first;
      } else {
        // The pending-list check may itself have closed the transaction.
        // Fetch its final status instead of guessing from disappearance.
        setState(() => _recoveryLoading = true);
        try {
          final confirmed = await fetchPaymentTransaction(transactionId);
          latest = confirmed;
          if (!mounted) return;
          if (confirmed.isUnresolved) {
            setState(() {
              _pending = [..._pending, confirmed];
              _preview = null;
            });
          }
        } catch (error) {
          failure ??= paymentFailure(error);
          if (!mounted) return;
          // Block new payments until an uncertain outcome is checked again.
          setState(() {
            _checkedPending = false;
            _preview = null;
          });
        } finally {
          if (mounted) setState(() => _recoveryLoading = false);
        }
      }
    }

    if (!mounted) return;
    final outcome = latest;
    setState(() {
      if (outcome?.isTerminal == true) {
        _outcome = outcome;
        _pendingNotice = null;
      } else if (action != null && _pending.isNotEmpty) {
        _pendingNotice = action;
      }
      if (failure != null && _error == null && outcome?.isTerminal != true) {
        _error = failure;
      }
    });
  }

  VisibleCoverage _toCoverage(DriverSummary driver) {
    return VisibleCoverage(
      associationName: driver.associationName.isEmpty
          ? null
          : driver.associationName,
      plateNumber: driver.plateNumber,
      driverName: driver.driverName.isEmpty ? null : driver.driverName,
      driverActiveUntil: driver.activeUntilDate,
      assignments: const [],
      notFullFilled: false,
      vehicleStatus: driver.vehicleStatus,
      paymentCoverageValid: driver.paymentCoverageValid,
    );
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final driver = _driver;
    final error = _error;
    final outcome = _outcome;
    final selectedPending = _pending.where((item) =>
        driver != null && item.driverId == driver.driverId).toList();
    final otherPending = _pending.where((item) =>
        driver == null || item.driverId != driver.driverId).toList();

    return FeatureLayout(
      title: PaymentStrings.title,
      showHeaderLogo: true,
      useBrandHeader: true,
      headerActions: const AppBrandLanguageMenu(),
      headerChild: RouteAssignmentSearch(
        controller: _searchController,
        loading: _busy,
        onSearch: _search,
        ownPlate: _ownPlate,
        showReturnToOwnVehicle: !_requestedOwn && !_isOwnVehicle,
        onReturnToOwnVehicle: _returnToOwnVehicle,
      ),
      bodyPadding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (_loading)
            const AppLoading()
          else ...[
            if (otherPending.isNotEmpty) ...[
              for (final transaction in otherPending) ...[
                Card(
                  margin: EdgeInsets.zero,
                  child: ExpansionTile(
                    key: ValueKey(transaction.id),
                    title: Text(PaymentStrings.otherPendingPayment),
                    subtitle: Text(
                      '${transaction.plateNumber ?? transaction.reference}\n${PaymentStrings.resolveOtherPayment}',
                    ),
                    children: [
                      PendingPaymentCard(
                        transaction: transaction,
                        busy: _busy,
                        onResume: () => _recover(transaction, _PaymentAction.resume),
                        onVerify: () => _recover(transaction, _PaymentAction.check),
                        onCancel: () => _recover(transaction, _PaymentAction.cancel),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
              ],
            ],
            if (driver != null) ...[
              RouteVehicleCard(
                coverage: _toCoverage(driver),
                isOwnVehicle: _isOwnVehicle,
                onRefresh: _refresh,
              ),
              const SizedBox(height: 14),
            ],
            if (outcome != null) ...[
              PaymentResultPanel(transaction: outcome),
              const SizedBox(height: 8),
            ],
            if (error != null) ...[
              PaymentErrorPanel(
                failure: error,
                onRetry: _busy ? null : _refresh,
                showIllustration: driver == null || error.isTargetPending,
              ),
              const SizedBox(height: 12),
            ],
            if (_previewLoading && !_checkedPending) const AppLoading(),
            if (_recoveryLoading) ...[
              const AppLoading(),
              const SizedBox(height: 8),
            ],
            if (_pendingNotice != null && _pending.isNotEmpty && error == null) ...[
                AppFeedback(
                  message: switch (_pendingNotice!) {
                    _PaymentAction.cancel => PaymentStrings.cancellationPending,
                    _PaymentAction.resume => _pending.any((item) => item.canResume)
                        ? PaymentStrings.stillPending
                        : PaymentStrings.checkoutUnavailable,
                    _PaymentAction.check => PaymentStrings.stillPending,
                  },
                  status: AppStatus.info,
                ),
                const SizedBox(height: 10),
            ],
            if (selectedPending.isNotEmpty) ...[
              PaymentStatePanel(
                state: PaymentIllustrationState.pending,
                title: PaymentStrings.pendingPayment,
                description: PaymentStrings.pendingDescription,
              ),
              for (final transaction in selectedPending) ...[
                PendingPaymentCard(
                  transaction: transaction,
                  busy: _busy,
                  onResume: () => _recover(transaction, _PaymentAction.resume),
                  onVerify: () => _recover(transaction, _PaymentAction.check),
                  onCancel: () => _recover(transaction, _PaymentAction.cancel),
                ),
                const SizedBox(height: 12),
              ],
            ] else if (driver != null &&
                driver.plateNumber != null &&
                _checkedPending &&
                error?.isTargetPending != true) ...[
              ValueListenableBuilder<TextEditingValue>(
                valueListenable: _searchController,
                builder: (context, value, child) {
                  final matches = _matchesSelectedPlate;

                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (!matches) ...[
                        AppFeedback(
                          message: PaymentStrings.t(
                            'Search the entered plate before continuing.',
                            'ከመቀጠልዎ በፊት ያስገቡትን ሰሌዳ ቁጥር ይፈልጉ።',
                          ),
                          status: AppStatus.info,
                        ),
                        const SizedBox(height: 12),
                      ],
                      PaymentFormCard(
                        driver: driver,
                        quantity: _quantity,
                        preview: _preview,
                        loading: _previewLoading,
                        onQuantityChanged: _busy || !matches
                            ? null
                            : _changeQuantity,
                        onPay: _busy || !matches || _pending.isNotEmpty || _preview?.isPayable != true
                            ? null
                            : _startPayment,
                      ),
                    ],
                  );
                },
              ),
            ] else if (driver == null && error == null)
              PaymentStatePanel(
                state: PaymentIllustrationState.search,
                title: PaymentStrings.searchTitle,
                description: PaymentStrings.searchDescription,
              ),
          ],
          const SizedBox(height: 8),
        ],
      ),
    );
  }
}
