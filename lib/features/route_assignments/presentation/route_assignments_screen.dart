import 'package:flutter/material.dart';

import '../../../core/app_locale.dart';
import '../../../core/brand_colors.dart';
import '../../../layout/feature_layout.dart';
import '../../../widgets/app_brand_header.dart';
import '../../../widgets/app_feedback.dart';
import '../../auth/data/auth_service.dart';
import '../data/route_assignments_api.dart';
import '../models/route_assignment_models.dart' show VisibleCoverage;
import 'route_assignment_strings.dart';
import 'widgets/route_assignment_cards.dart';
import 'widgets/route_assignment_search.dart';
import 'widgets/route_assignment_status.dart';
import 'widgets/route_state_illustration.dart';

class RouteAssignmentsScreen extends StatefulWidget {
  const RouteAssignmentsScreen({super.key, this.initialPlate});

  final String? initialPlate;

  @override
  State<RouteAssignmentsScreen> createState() => _RouteAssignmentsScreenState();
}

class _RouteAssignmentsScreenState extends State<RouteAssignmentsScreen> {
  final _searchController = TextEditingController();

  VisibleCoverage? _coverage;
  RouteRequestFailure? _failure;

  String? _ownPlate;
  String? _lastRequestedPlate;
  int? _lastRequestedDriverId;

  bool _loading = false;
  bool _viewingOwnVehicle = false;

  int? get _ownDriverId {
    final user = currentUser;

    if (user?.userType != 'Driver') {
      return null;
    }

    return user?.driverId;
  }

  @override
  void initState() {
    super.initState();

    final driverId = _ownDriverId;
    final initialPlate = widget.initialPlate?.trim();

    if (driverId != null) {
      _load(driverId: driverId);
    } else if (initialPlate != null && initialPlate.isNotEmpty) {
      _searchController.text = initialPlate.toUpperCase();

      _load(plate: initialPlate);
    }
  }

  Future<void> _load({int? driverId, String? plate}) async {
    if (_loading) return;

    final requestedPlate = plate?.trim().toUpperCase();

    if (driverId == null &&
        (requestedPlate == null || requestedPlate.isEmpty)) {
      return;
    }

    setState(() {
      _loading = true;
      _coverage = null;
      _failure = null;

      _lastRequestedPlate = requestedPlate;
      _lastRequestedDriverId = driverId;

      _viewingOwnVehicle = driverId != null && driverId == _ownDriverId;
    });

    try {
      final result = driverId != null
          ? await fetchVisibleCoverageByDriverId(driverId: driverId)
          : await fetchVisibleCoverageByPlate(plateNumber: requestedPlate!);

      if (!mounted) return;

      setState(() {
        _loading = false;
        _coverage = result.data;

        if (!result.success) {
          _failure =
              result.failure ??
              const RouteRequestFailure(code: 'UNKNOWN_ERROR');
        }

        final returnedPlate = result.data?.plateNumber?.trim().toUpperCase();

        if (returnedPlate != null && returnedPlate.isNotEmpty) {
          _searchController.text = returnedPlate;

          if (driverId != null && driverId == _ownDriverId) {
            _ownPlate = returnedPlate;
          }
        } else if (driverId != null &&
            driverId == _ownDriverId &&
            _failure?.code == 'DRIVER_HAS_NO_VEHICLE') {
          _ownPlate = null;
          _searchController.clear();
        }

        _viewingOwnVehicle =
            _viewingOwnVehicle ||
            (_ownPlate != null && returnedPlate == _ownPlate);
      });
    } catch (_) {
      if (!mounted) return;

      setState(() {
        _loading = false;

        _failure = const RouteRequestFailure(code: 'UNKNOWN_ERROR');
      });
    }
  }

  Future<void> _search() async {
    if (_loading) return;

    final plate = _searchController.text.trim().toUpperCase();

    if (plate.isEmpty) return;

    FocusScope.of(context).unfocus();

    _searchController.text = plate;

    await _load(plate: plate);
  }

  Future<void> _returnToOwnVehicle() async {
    if (_loading) return;

    final driverId = _ownDriverId;

    if (driverId == null) return;

    FocusScope.of(context).unfocus();

    _searchController.text = _ownPlate ?? '';

    await _load(driverId: driverId);
  }

  Future<void> _refresh() async {
    if (_loading) return;

    FocusScope.of(context).unfocus();

    if (_lastRequestedDriverId != null) {
      await _load(driverId: _lastRequestedDriverId);

      return;
    }

    if (_lastRequestedPlate != null) {
      _searchController.text = _lastRequestedPlate!;

      await _load(plate: _lastRequestedPlate);

      return;
    }

    if (_ownDriverId != null) {
      await _returnToOwnVehicle();
    } else {
      await _search();
    }
  }

  bool _isOwnVehicle(VisibleCoverage coverage) {
    if (_ownDriverId == null || coverage.plateNumber == null) {
      return false;
    }

    return _viewingOwnVehicle ||
        (_ownPlate != null &&
            coverage.plateNumber?.trim().toUpperCase() == _ownPlate);
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<Locale>(
      valueListenable: AppLocale.notifier,
      builder: (context, locale, child) {
        return FeatureLayout(
          title: RouteAssignmentStrings.title,
          useBrandHeader: true,
          showHeaderLogo: true,
          headerActions: const AppBrandLanguageMenu(),
          headerChild: RouteAssignmentSearch(
            controller: _searchController,
            loading: _loading,
            ownPlate: _ownPlate,
            onSearch: _search,
            onReturnToOwnVehicle: _ownDriverId != null
                ? _returnToOwnVehicle
                : null,
            showReturnToOwnVehicle: !_viewingOwnVehicle || _failure != null,
          ),
          bodyPadding: const EdgeInsets.fromLTRB(16, 16, 16, 20),
          body: _buildContent(),
        );
      },
    );
  }

  Widget _buildContent() {
    if (_loading) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 32),
        child: AppLoading(),
      );
    }

    final coverage = _coverage;
    final failure = _failure;

    if (coverage != null) {
      if (failure != null) {
        return RouteFailureMessage(
          failure: failure,
          builder: (message) {
            return _buildCoverage(coverage, issueMessage: message);
          },
        );
      }

      return _buildCoverage(coverage);
    }

    if (failure != null) {
      return RouteFailureView(
        failure: failure,
        onRetry: _refresh,
        searchedPlate: _lastRequestedPlate ?? _searchController.text.trim(),
      );
    }

    return const RouteStatusContent(
      state: RouteIllustrationState.awaitingAssignment,
      initialSearch: true,
    );
  }

  Widget _buildCoverage(VisibleCoverage coverage, {String? issueMessage}) {
    final state = RouteStatusContent.resolve(coverage);

    final showRoutes = state == RouteIllustrationState.assigned;

    final description = state == RouteIllustrationState.incomplete
        ? issueMessage ?? RouteAssignmentStrings.incompleteReason(coverage)
        : null;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        RouteVehicleCard(
          coverage: coverage,
          isOwnVehicle: _isOwnVehicle(coverage),
          onRefresh: _refresh,
          issueMessage: issueMessage,
        ),
        const SizedBox(height: 16),
        if (showRoutes) ...[
          Text(
            RouteAssignmentStrings.assignedRoutes,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              color: EportBrandColors.textPrimary,
              fontSize: 17,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 10),
          for (final assignment in coverage.assignments) ...[
            RouteAssignmentCard(assignment: assignment),
            const SizedBox(height: 10),
          ],
        ],
        RouteStatusContent(
          state: state,
          compact: showRoutes,
          description: description,
        ),
      ],
    );
  }
}
