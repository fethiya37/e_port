import 'dart:async';

import 'package:flutter/material.dart';

import '../../../layout/feature_layout.dart';
import '../../../core/brand_colors.dart';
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
import 'payment_providers_screen.dart';
import 'payment_strings.dart';
import 'pending_payments_screen.dart';
import 'widgets/payment_form_card.dart';
import 'widgets/payment_state.dart';

class PaymentScreen extends StatefulWidget {
  const PaymentScreen({super.key});

  @override
  State<PaymentScreen> createState() => _PaymentScreenState();
}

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
  bool _checkoutOpen = false;
  bool _checkedPending = false;

  int _quantity = 0;

  bool _targetPending = false;

  bool get _busy =>
      _loading || _previewLoading || _checkoutOpen;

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
      _quantity = 0;
      _error = null;
      _targetPending = false;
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
      final pending = await fetchPendingPayments(reconcile: false);
      if (!mounted) return;
      setState(() {
        _pending = pending;
        _checkedPending = true;
      });

      final driver = _driver;
      if (driver == null || driver.plateNumber == null ||
          driver.plateNumber!.isEmpty) {
        return;
      }
      try {
        final preview = await _requestPreview(driver: driver, quantity: 0);
        if (!mounted) return;
        setState(() {
          _preview = preview;
          _quantity = preview.breakdown.prepaidQuantity;
        });
      } catch (error) {
        final failure = paymentFailure(error);
        if (!failure.isTargetPending) rethrow;
        if (!mounted) return;
        setState(() => _targetPending = true);
      }
      // Only the selected vehicle was reconciled by preview. Refresh the
      // payer's stored list so a resolved transaction disappears immediately.
      if (_targetPending || pending.any((item) => item.driverId == driver.driverId)) {
        final latest = await fetchPendingPayments(reconcile: false);
        if (!mounted) return;
        setState(() => _pending = latest);
      }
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

    await _load(plate: plate);
  }

  Future<void> _returnToOwnVehicle() async {
    if (_busy) return;

    FocusScope.of(context).unfocus();

    _searchController.text = _ownPlate ?? '';

    await _load(own: true);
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
        _targetPending ||
        quantity < 0 ||
        quantity > 2147483647) {
      return;
    }

    setState(() {
      _quantity = quantity;
      _preview = null;
      _previewLoading = true;
      _error = null;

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

      final failure = paymentFailure(error);
      setState(() {
        if (failure.isTargetPending) {
          _targetPending = true;
        } else {
          _error = failure;
        }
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
        _targetPending) {
      return;
    }

    FocusScope.of(context).unfocus();

    setState(() {
      _checkoutOpen = true;
      _error = null;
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
    await _refresh();
    if (!mounted) return;
    if (result?.isTerminal == true) {
      await _openPendingPayments(result: result);
    } else if (failure != null) {
      final problem = failure;
      setState(() {
        if (problem.isTargetPending) {
          _targetPending = true;
        } else {
          _error = problem;
        }
      });
    }
  }

  Future<void> _openPendingPayments({PaymentTransaction? result}) async {
    if (_busy) return;
    FocusScope.of(context).unfocus();
    final driver = _driver;
    final externalPlate = _targetPending &&
        !_pending.any((item) => item.driverId == driver?.driverId)
        ? driver?.plateNumber
        : null;
    setState(() => _checkoutOpen = true);
    try {
      await Navigator.of(context, rootNavigator: true).push<void>(
        MaterialPageRoute(
          builder: (_) => PendingPaymentsScreen(
            initialPending: _pending,
            initialResult: result,
            blockedDriver: externalPlate != null ? driver : null,
          ),
        ),
      );
    } finally {
      if (mounted) setState(() => _checkoutOpen = false);
    }
    if (mounted) await _refresh();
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
    final showPending = _pending.isNotEmpty || _targetPending;
    final pendingLabel = _pending.isEmpty
        ? PaymentStrings.pendingPayment
        : '${PaymentStrings.pendingPayments} (${_pending.length})';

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
            if (showPending) ...[
              Material(
                color: EportBrandColors.dangerLight,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                  side: BorderSide(color: EportBrandColors.danger.withValues(alpha: 0.25)),
                ),
                child: InkWell(
                  borderRadius: BorderRadius.circular(12),
                  onTap: _busy ? null : () => _openPendingPayments(),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
                    child: Row(
                      children: [
                        const Icon(Icons.warning_amber_rounded,
                            color: EportBrandColors.danger, size: 24),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(pendingLabel,
                            style: Theme.of(context).textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.w700,
                              color: EportBrandColors.danger,
                            ),
                          ),
                        ),
                        const Icon(Icons.chevron_right_rounded,
                            color: EportBrandColors.danger),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 14),
            ],
            if (driver != null) ...[
              RouteVehicleCard(
                coverage: _toCoverage(driver),
                isOwnVehicle: _isOwnVehicle,
                onRefresh: _refresh,
              ),
              const SizedBox(height: 14),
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
            if (!_targetPending && driver != null &&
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
                        onPay: _busy || !matches || _targetPending || _preview?.isPayable != true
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
