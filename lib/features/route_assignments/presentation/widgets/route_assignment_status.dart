import 'package:flutter/material.dart';

import '../../../../core/api_error.dart';
import '../../../../core/brand_colors.dart';
import '../../../../widgets/app_feedback.dart';
import '../../../../widgets/app_status_badge.dart';
import '../../data/route_assignments_api.dart';
import '../../models/route_assignment_models.dart' show VisibleCoverage;
import '../route_assignment_strings.dart';
import 'route_state_illustration.dart';

class RouteStatusContent extends StatelessWidget {
  const RouteStatusContent({
    super.key,
    required this.state,
    this.initialSearch = false,
    this.compact = false,
    this.description,
  });

  final RouteIllustrationState state;
  final bool initialSearch;
  final bool compact;
  final String? description;

  static RouteIllustrationState resolve(VisibleCoverage coverage) {
    if (coverage.isMaintenance) {
      return RouteIllustrationState.maintenance;
    }

    if (coverage.notFullFilled || coverage.isInactive) {
      return RouteIllustrationState.incomplete;
    }

    if (coverage.hasAssignments) {
      return RouteIllustrationState.assigned;
    }

    return RouteIllustrationState.awaitingAssignment;
  }

  String get _title {
    if (initialSearch) {
      return RouteAssignmentStrings.findVehicleTitle;
    }

    return switch (state) {
      RouteIllustrationState.maintenance =>
        RouteAssignmentStrings.maintenanceTitle,
      RouteIllustrationState.incomplete =>
        RouteAssignmentStrings.incompleteTitle,
      RouteIllustrationState.awaitingAssignment =>
        RouteAssignmentStrings.noAssignmentsTitle,
      RouteIllustrationState.assigned => RouteAssignmentStrings.assignedTitle,
    };
  }

  String get _description {
    if (description != null) return description!;

    if (initialSearch) {
      return RouteAssignmentStrings.findVehicleDescription;
    }

    return switch (state) {
      RouteIllustrationState.maintenance =>
        RouteAssignmentStrings.maintenanceDescription,
      RouteIllustrationState.incomplete =>
        RouteAssignmentStrings.incompleteDescription,
      RouteIllustrationState.awaitingAssignment =>
        RouteAssignmentStrings.noAssignmentsDescription,
      RouteIllustrationState.assigned =>
        RouteAssignmentStrings.assignedDescription,
    };
  }

  Color get _titleColor {
    return switch (state) {
      RouteIllustrationState.maintenance ||
      RouteIllustrationState.incomplete => EportBrandColors.warning,
      RouteIllustrationState.assigned => EportBrandColors.success,
      RouteIllustrationState.awaitingAssignment => EportBrandColors.textPrimary,
    };
  }

  @override
  Widget build(BuildContext context) {
    return RouteStatusPanel(
      illustration: RouteStateIllustration(
        state: state,
        width: compact ? 190 : 240,
      ),
      title: _title,
      description: _description,
      titleColor: _titleColor,
      compact: compact,
      topPadding: initialSearch ? 36 : 12,
    );
  }
}

class RouteStatusPanel extends StatelessWidget {
  const RouteStatusPanel({
    super.key,
    required this.illustration,
    required this.title,
    required this.description,
    this.titleColor = EportBrandColors.textPrimary,
    this.compact = false,
    this.topPadding = 12,
  });

  final Widget illustration;
  final String title;
  final String description;
  final Color titleColor;
  final bool compact;
  final double topPadding;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Padding(
      padding: EdgeInsets.fromLTRB(12, topPadding, 12, 24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          FittedBox(fit: BoxFit.scaleDown, child: illustration),
          const SizedBox(height: 16),
          Text(
            title,
            textAlign: TextAlign.center,
            style: theme.textTheme.titleMedium?.copyWith(
              color: titleColor,
              fontSize: compact ? 17 : 19,
              fontWeight: FontWeight.w800,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 9),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 300),
            child: Text(
              description,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: EportBrandColors.textSecondary,
                fontSize: 13,
                fontWeight: FontWeight.w500,
                height: 1.7,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class RouteFailureMessage extends StatelessWidget {
  const RouteFailureMessage({
    super.key,
    required this.failure,
    required this.builder,
  });

  final RouteRequestFailure failure;
  final Widget Function(String message) builder;

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<String>(
      key: ValueKey(RouteAssignmentStrings.languageCode),
      future: failure.localizedMessage(),
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return builder(ApiError.unexpectedError());
        }

        if (!snapshot.hasData) {
          return const Padding(
            padding: EdgeInsets.symmetric(vertical: 12),
            child: AppLoading(),
          );
        }

        return builder(snapshot.data!);
      },
    );
  }
}

class RouteFailureView extends StatelessWidget {
  const RouteFailureView({
    super.key,
    required this.failure,
    required this.onRetry,
    this.searchedPlate = '',
  });

  final RouteRequestFailure failure;
  final VoidCallback onRetry;
  final String searchedPlate;

  @override
  Widget build(BuildContext context) {
    return RouteFailureMessage(
      failure: failure,
      builder: (message) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (failure.isVehicleNotFound)
              RouteStatusPanel(
                illustration: const VehicleNotFoundIllustration(),
                title: message,
                description: RouteAssignmentStrings.vehicleNotFoundDescription(
                  searchedPlate,
                ),
                topPadding: 32,
              )
            else if (failure.isAssignmentIssue)
              RouteStatusContent(
                state: RouteIllustrationState.incomplete,
                description: message,
              )
            else ...[
              AppFeedback(message: message, status: AppStatus.danger),
              const SizedBox(height: 16),
            ],
            OutlinedButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh_rounded, size: 20),
              label: Text(RouteAssignmentStrings.retry),
              style: OutlinedButton.styleFrom(
                foregroundColor: EportBrandColors.primary,
                minimumSize: const Size(0, 46),
                side: const BorderSide(color: EportBrandColors.border),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

class VehicleNotFoundIllustration extends StatelessWidget {
  const VehicleNotFoundIllustration({super.key, this.width = 240});

  final double width;

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: SizedBox(
        width: width,
        height: width * 175 / 260,
        child: const CustomPaint(painter: _VehicleNotFoundPainter()),
      ),
    );
  }
}

class _VehicleNotFoundPainter extends CustomPainter {
  const _VehicleNotFoundPainter();

  Paint _paint(Color color) {
    return Paint()
      ..color = color
      ..isAntiAlias = true;
  }

  void _line(
    Canvas canvas,
    Offset start,
    Offset end,
    Color color,
    double width,
  ) {
    canvas.drawLine(
      start,
      end,
      _paint(color)
        ..strokeWidth = width
        ..strokeCap = StrokeCap.round,
    );
  }

  void _text(
    Canvas canvas,
    String value,
    Offset center, {
    required double fontSize,
    required Color color,
  }) {
    final painter = TextPainter(
      text: TextSpan(
        text: value,
        style: TextStyle(
          color: color,
          fontSize: fontSize,
          fontWeight: FontWeight.w800,
          fontFamily: 'Manrope',
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();

    painter.paint(
      canvas,
      Offset(center.dx - painter.width / 2, center.dy - painter.height / 2),
    );

    painter.dispose();
  }

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;

    canvas.save();

    canvas.scale(size.width / 260, size.height / 175);

    const blue = EportBrandColors.primary;
    const darkBlue = EportBrandColors.darkBlue;

    canvas.drawOval(
      const Rect.fromLTWH(31, 143, 198, 16),
      _paint(const Color(0xFFDFE9FA)),
    );

    canvas.drawCircle(
      const Offset(130, 83),
      77,
      _paint(const Color(0xFFEFF5FF)),
    );

    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(25, 44, 166, 86),
        const Radius.circular(12),
      ),
      _paint(const Color(0xFFDFE9FA)),
    );

    final plate = RRect.fromRectAndRadius(
      const Rect.fromLTWH(23, 39, 166, 86),
      const Radius.circular(12),
    );

    canvas.drawRRect(plate, _paint(Colors.white));

    canvas.save();
    canvas.clipRRect(plate);

    canvas.drawRect(const Rect.fromLTWH(23, 39, 25, 86), _paint(blue));

    canvas.restore();

    canvas.drawRRect(
      plate,
      _paint(const Color(0xFFA5C0FB))
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2,
    );

    _text(
      canvas,
      'ET',
      const Offset(35, 83),
      fontSize: 10,
      color: Colors.white,
    );

    for (final point in const [
      Offset(57, 50),
      Offset(177, 50),
      Offset(57, 113),
      Offset(177, 113),
    ]) {
      canvas.drawCircle(point, 2.5, _paint(const Color(0xFFCBD5E1)));
    }

    _text(
      canvas,
      'AA 123',
      const Offset(114, 81),
      fontSize: 22,
      color: darkBlue,
    );

    _line(canvas, const Offset(178, 111), const Offset(211, 144), darkBlue, 12);

    canvas.drawCircle(
      const Offset(164, 96),
      34,
      _paint(const Color(0xFFEFF6FF)),
    );

    canvas.drawCircle(
      const Offset(164, 96),
      34,
      _paint(blue)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 8,
    );

    final shine = Path()
      ..moveTo(148, 82)
      ..quadraticBezierTo(158, 71, 170, 76);

    canvas.drawPath(
      shine,
      _paint(Colors.white)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 4
        ..strokeCap = StrokeCap.round,
    );

    canvas.drawCircle(const Offset(208, 46), 24, _paint(Colors.white));

    canvas.drawCircle(
      const Offset(208, 46),
      22,
      _paint(EportBrandColors.dangerLight),
    );

    _line(
      canvas,
      const Offset(201, 39),
      const Offset(215, 53),
      EportBrandColors.danger,
      4,
    );

    _line(
      canvas,
      const Offset(215, 39),
      const Offset(201, 53),
      EportBrandColors.danger,
      4,
    );

    canvas.drawCircle(const Offset(25, 25), 3, _paint(const Color(0xFFBFD4FA)));

    canvas.drawCircle(
      const Offset(237, 102),
      4,
      _paint(const Color(0xFFBFD4FA)),
    );

    _line(
      canvas,
      const Offset(225, 14),
      const Offset(225, 28),
      const Color(0xFFA5C0FB),
      2,
    );

    _line(
      canvas,
      const Offset(218, 21),
      const Offset(232, 21),
      const Color(0xFFA5C0FB),
      2,
    );

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _VehicleNotFoundPainter oldDelegate) => false;
}
