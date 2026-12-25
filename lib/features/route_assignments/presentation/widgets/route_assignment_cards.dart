import 'package:flutter/material.dart';

import '../../../../core/brand_colors.dart';
import '../../../../widgets/app_status_badge.dart';
import '../../models/route_assignment_models.dart';
import '../route_assignment_strings.dart';

class RouteSurface extends StatelessWidget {
  const RouteSurface({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: EportBrandColors.surface,
        borderRadius: BorderRadius.circular(13),
        border: Border.all(color: EportBrandColors.border),
      ),
      child: child,
    );
  }
}

class RouteVehicleCard extends StatelessWidget {
  const RouteVehicleCard({
    super.key,
    required this.coverage,
    required this.onRefresh,
    this.isOwnVehicle = false,
    this.issueMessage,
  });

  final VisibleCoverage coverage;
  final VoidCallback onRefresh;
  final bool isOwnVehicle;
  final String? issueMessage;

  AppStatus get _vehicleStatus {
    if (coverage.isMaintenance) {
      return AppStatus.warning;
    }

    if (coverage.isActive) {
      return AppStatus.success;
    }

    if (coverage.isInactive) {
      return AppStatus.danger;
    }

    return AppStatus.neutral;
  }

  IconData get _vehicleStatusIcon {
    if (coverage.isMaintenance) {
      return Icons.build_outlined;
    }

    if (coverage.isActive) {
      return Icons.check_circle_outline_rounded;
    }

    return Icons.info_outline_rounded;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return RouteSurface(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  RouteAssignmentStrings.plateNumber,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: EportBrandColors.textSecondary,
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
              if (isOwnVehicle)
                AppStatusBadge(
                  label: RouteAssignmentStrings.myVehicle,
                  status: AppStatus.info,
                ),
              const SizedBox(width: 4),
              IconButton(
                onPressed: onRefresh,
                tooltip: RouteAssignmentStrings.refresh,
                color: EportBrandColors.primary,
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(minWidth: 40, minHeight: 40),
                icon: const Icon(Icons.refresh_rounded, size: 21),
              ),
            ],
          ),
          Row(
            children: [
              Expanded(
                flex: 3,
                child: Text(
                  coverage.plateNumber ??
                      RouteAssignmentStrings.noVehicleAssigned,
                  style: theme.textTheme.headlineMedium?.copyWith(
                    color: EportBrandColors.textPrimary,
                    fontSize: coverage.plateNumber != null ? 25 : 17,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.3,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Flexible(
                flex: 2,
                child: AppStatusBadge(
                  label: RouteAssignmentStrings.vehicleStatusLabel(coverage),
                  status: _vehicleStatus,
                  icon: _vehicleStatusIcon,
                  fontSize: 14,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          RouteDriverInformation(
            driverName:
                coverage.driverName ?? RouteAssignmentStrings.noDriverAssigned,
            associationName:
                coverage.associationName ?? RouteAssignmentStrings.unavailable,
          ),
          const SizedBox(height: 14),
          if (issueMessage != null) ...[
            RouteVehicleStatusBanner(
              icon: Icons.info_outline_rounded,
              message: issueMessage!,
            ),
            const SizedBox(height: 10),
          ],
          RoutePaymentValidityCard(coverage: coverage),
        ],
      ),
    );
  }
}

class RouteDriverInformation extends StatelessWidget {
  const RouteDriverInformation({
    super.key,
    required this.driverName,
    required this.associationName,
  });

  final String driverName;
  final String associationName;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Container(
          width: 43,
          height: 43,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: EportBrandColors.primaryLight,
            borderRadius: BorderRadius.circular(10),
          ),
          child: const Icon(
            Icons.person_outline_rounded,
            size: 24,
            color: EportBrandColors.primary,
          ),
        ),
        const SizedBox(width: 11),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                driverName,
                style: theme.textTheme.titleMedium?.copyWith(
                  color: EportBrandColors.textPrimary,
                  fontSize: 15,
                  fontWeight: FontWeight.w800,
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                associationName,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: EportBrandColors.textSecondary,
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                  height: 1.5,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class RouteVehicleStatusBanner extends StatelessWidget {
  const RouteVehicleStatusBanner({
    super.key,
    required this.icon,
    required this.message,
  });

  final IconData icon;
  final String message;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 10),
      decoration: BoxDecoration(
        color: EportBrandColors.warningLight,
        borderRadius: BorderRadius.circular(9),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Icon(icon, size: 18, color: EportBrandColors.warning),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              message,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: EportBrandColors.warning,
                fontSize: 12,
                fontWeight: FontWeight.w600,
                height: 1.5,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class RoutePaymentValidityCard extends StatelessWidget {
  const RoutePaymentValidityCard({super.key, required this.coverage});

  final VisibleCoverage coverage;

  @override
  Widget build(BuildContext context) {
    final payment = coverage.paymentCoverage;

    final (foreground, background, icon) = switch (payment) {
      RoutePaymentCoverage.valid => (
        EportBrandColors.success,
        EportBrandColors.successLight,
        Icons.check_circle_outline_rounded,
      ),
      RoutePaymentCoverage.expired || RoutePaymentCoverage.missingDate => (
        EportBrandColors.danger,
        EportBrandColors.dangerLight,
        Icons.info_outline_rounded,
      ),
      RoutePaymentCoverage.unavailable => (
        EportBrandColors.textSecondary,
        EportBrandColors.background,
        Icons.info_outline_rounded,
      ),
    };

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 11),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(9),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Icon(icon, size: 19, color: foreground),
          const SizedBox(width: 9),
          Expanded(
            child: Text(
              RouteAssignmentStrings.paidUntilMessage(coverage),
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: foreground,
                fontSize: 12,
                fontWeight: FontWeight.w700,
                height: 1.5,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class RouteAssignmentCard extends StatelessWidget {
  const RouteAssignmentCard({super.key, required this.assignment});

  final RouteAssignmentItem assignment;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    final title = RouteAssignmentStrings.assignmentTitle(assignment);

    final isCurrent = title == RouteAssignmentStrings.currentRoute;

    final titleColor = isCurrent
        ? EportBrandColors.primary
        : EportBrandColors.textSecondary;

    return RouteSurface(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 7,
                height: 7,
                decoration: BoxDecoration(
                  color: titleColor,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  title,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: titleColor,
                    fontWeight: FontWeight.w800,
                    fontSize: 12,
                    height: 1.4,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 15),
          RoutePath(
            departure: assignment.route.departure,
            arrival: assignment.route.arrival,
          ),
          const SizedBox(height: 13),
          const Divider(height: 1, color: EportBrandColors.divider),
          const SizedBox(height: 11),
          RouteAssignmentPeriod(
            startDate: assignment.startDate,
            endDate: assignment.endDate,
          ),
        ],
      ),
    );
  }
}

class RoutePath extends StatelessWidget {
  const RoutePath({super.key, required this.departure, required this.arrival});

  final String departure;
  final String arrival;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(
                width: 20,
                child: Column(
                  children: [
                    SizedBox(height: 3),
                    RouteJourneyMarker(isDeparture: true),
                    Expanded(
                      child: SizedBox(
                        width: 20,
                        child: CustomPaint(painter: _RouteConnectorPainter()),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 11),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.only(bottom: 16),
                  child: RouteDate(
                    label: RouteAssignmentStrings.departure,
                    value: departure,
                    large: true,
                  ),
                ),
              ),
            ],
          ),
        ),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(
              width: 20,
              child: Column(
                children: [
                  SizedBox(height: 3),
                  RouteJourneyMarker(isDeparture: false),
                ],
              ),
            ),
            const SizedBox(width: 11),
            Expanded(
              child: RouteDate(
                label: RouteAssignmentStrings.arrival,
                value: arrival,
                large: true,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class RouteJourneyMarker extends StatelessWidget {
  const RouteJourneyMarker({super.key, required this.isDeparture});

  final bool isDeparture;

  @override
  Widget build(BuildContext context) {
    if (isDeparture) {
      return Container(
        width: 12,
        height: 12,
        decoration: BoxDecoration(
          color: EportBrandColors.surface,
          shape: BoxShape.circle,
          border: Border.all(color: EportBrandColors.primary, width: 2),
        ),
      );
    }

    return Container(
      width: 12,
      height: 12,
      decoration: BoxDecoration(
        color: EportBrandColors.primary,
        borderRadius: BorderRadius.circular(3),
      ),
    );
  }
}

class _RouteConnectorPainter extends CustomPainter {
  const _RouteConnectorPainter();

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;

    final x = size.width / 2;

    final paint = Paint()
      ..color = EportBrandColors.primary.withValues(alpha: 0.38)
      ..strokeWidth = 1.6
      ..strokeCap = StrokeCap.round;

    for (double y = 3; y < size.height; y += 7) {
      final endY = y + 3 > size.height ? size.height : y + 3;

      canvas.drawLine(Offset(x, y), Offset(x, endY), paint);
    }
  }

  @override
  bool shouldRepaint(covariant _RouteConnectorPainter oldDelegate) {
    return false;
  }
}

class RouteAssignmentPeriod extends StatelessWidget {
  const RouteAssignmentPeriod({
    super.key,
    required this.startDate,
    required this.endDate,
  });

  final DateTime startDate;
  final DateTime endDate;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.only(top: 1),
          child: Icon(
            Icons.date_range_outlined,
            size: 17,
            color: EportBrandColors.textSecondary,
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            RouteAssignmentStrings.formatDateRange(startDate, endDate),
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: EportBrandColors.textSecondary,
              fontSize: 12,
              fontWeight: FontWeight.w600,
              height: 1.5,
            ),
          ),
        ),
      ],
    );
  }
}

class RouteDate extends StatelessWidget {
  const RouteDate({
    super.key,
    required this.label,
    required this.value,
    this.large = false,
  });

  final String label;
  final String value;
  final bool large;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: theme.textTheme.bodySmall?.copyWith(
            color: EportBrandColors.textSecondary,
            fontSize: 11,
            fontWeight: FontWeight.w500,
            height: 1.3,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: theme.textTheme.bodyMedium?.copyWith(
            color: EportBrandColors.textPrimary,
            fontSize: large ? 15 : 12,
            fontWeight: large ? FontWeight.w800 : FontWeight.w700,
            height: 1.4,
          ),
        ),
      ],
    );
  }
}
