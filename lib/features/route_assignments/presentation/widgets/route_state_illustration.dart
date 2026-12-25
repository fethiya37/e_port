import 'package:flutter/material.dart';

import '../../../../core/brand_colors.dart';

enum RouteIllustrationState {
  maintenance,
  incomplete,
  awaitingAssignment,
  assigned,
}

class RouteStateIllustration extends StatelessWidget {
  const RouteStateIllustration({
    super.key,
    required this.state,
    this.width = 240,
  });

  final RouteIllustrationState state;
  final double width;

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: SizedBox(
        width: width,
        height: width * 175 / 260,
        child: CustomPaint(painter: RouteIllustrationPainter(state: state)),
      ),
    );
  }
}

class RouteIllustrationPainter extends CustomPainter {
  const RouteIllustrationPainter({required this.state});

  final RouteIllustrationState state;

  static const _blue = EportBrandColors.primary;
  static const _darkBlue = EportBrandColors.darkBlue;
  static const _lightBlue = EportBrandColors.lightBlue;

  static const _halo = Color(0xFFEFF5FF);
  static const _shadow = Color(0xFFDFE9FA);
  static const _paleBlue = Color(0xFFDBEAFE);
  static const _mapBorder = Color(0xFFA5C0FB);
  static const _roadBlue = Color(0xFFBFD4FA);
  static const _navy = Color(0xFF1E293B);
  static const _grey = Color(0xFFCBD5E1);
  static const _lightGrey = Color(0xFFE2E8F0);
  static const _amberLight = Color(0xFFFFF3D6);
  static const _amber = Color(0xFFD97706);
  static const _green = EportBrandColors.success;
  static const _greenLight = EportBrandColors.successLight;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;

    const designWidth = 260.0;
    const designHeight = 175.0;

    final scaleX = size.width / designWidth;
    final scaleY = size.height / designHeight;

    final scale = scaleX < scaleY ? scaleX : scaleY;

    final offsetX = (size.width - designWidth * scale) / 2;

    final offsetY = (size.height - designHeight * scale) / 2;

    canvas.save();

    canvas.translate(offsetX, offsetY);

    canvas.scale(scale);

    _drawBackground(canvas);

    switch (state) {
      case RouteIllustrationState.maintenance:
        _drawMaintenance(canvas);
        break;

      case RouteIllustrationState.incomplete:
        _drawIncomplete(canvas);
        break;

      case RouteIllustrationState.awaitingAssignment:
        _drawMap(canvas, assigned: false);
        break;

      case RouteIllustrationState.assigned:
        _drawMap(canvas, assigned: true);
        break;
    }

    canvas.restore();
  }

  Paint _fill(Color color) {
    return Paint()
      ..color = color
      ..style = PaintingStyle.fill
      ..isAntiAlias = true;
  }

  Paint _stroke(Color color, [double width = 2]) {
    return Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = width
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..isAntiAlias = true;
  }

  void _circle(Canvas canvas, double x, double y, double radius, Color color) {
    canvas.drawCircle(Offset(x, y), radius, _fill(color));
  }

  void _roundedRect(
    Canvas canvas, {
    required double x,
    required double y,
    required double width,
    required double height,
    required double radius,
    required Color color,
  }) {
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(x, y, width, height),
        Radius.circular(radius),
      ),
      _fill(color),
    );
  }

  void _drawBackground(Canvas canvas) {
    _circle(canvas, 130, 83, 69, _halo);

    canvas.drawOval(const Rect.fromLTWH(44, 137, 172, 18), _fill(_shadow));

    _drawSpark(canvas, const Offset(29, 46), 6);

    _drawSpark(canvas, const Offset(231, 112), 5);
  }

  void _drawSpark(Canvas canvas, Offset center, double size) {
    final paint = _stroke(_mapBorder, 2);

    canvas.drawLine(
      Offset(center.dx - size, center.dy),
      Offset(center.dx + size, center.dy),
      paint,
    );

    canvas.drawLine(
      Offset(center.dx, center.dy - size),
      Offset(center.dx, center.dy + size),
      paint,
    );
  }

  void _drawMaintenance(Canvas canvas) {
    _roundedRect(
      canvas,
      x: 44,
      y: 76,
      width: 151,
      height: 57,
      radius: 13,
      color: _blue,
    );

    final roof = Path()
      ..moveTo(51, 79)
      ..lineTo(51, 61)
      ..quadraticBezierTo(51, 49, 64, 49)
      ..lineTo(158, 49)
      ..quadraticBezierTo(174, 49, 180, 64)
      ..lineTo(192, 86)
      ..lineTo(51, 86)
      ..close();

    canvas.drawPath(roof, _fill(_lightBlue));

    _roundedRect(
      canvas,
      x: 62,
      y: 59,
      width: 35,
      height: 26,
      radius: 4,
      color: _paleBlue,
    );

    _roundedRect(
      canvas,
      x: 103,
      y: 59,
      width: 34,
      height: 26,
      radius: 4,
      color: _paleBlue,
    );

    final windshield = Path()
      ..moveTo(143, 59)
      ..lineTo(159, 59)
      ..quadraticBezierTo(165, 59, 168, 67)
      ..lineTo(178, 84)
      ..lineTo(143, 84)
      ..close();

    canvas.drawPath(windshield, _fill(_paleBlue));

    _roundedRect(
      canvas,
      x: 46,
      y: 107,
      width: 147,
      height: 8,
      radius: 3,
      color: _darkBlue,
    );

    _roundedRect(
      canvas,
      x: 179,
      y: 92,
      width: 16,
      height: 9,
      radius: 4,
      color: _amberLight,
    );

    _roundedRect(
      canvas,
      x: 45,
      y: 92,
      width: 8,
      height: 9,
      radius: 3,
      color: const Color(0xFFFCA5A5),
    );

    for (final x in [76.0, 162.0]) {
      _circle(canvas, x, 131, 16, _navy);

      _circle(canvas, x, 131, 7, _grey);
    }

    _drawMaintenanceBadge(canvas);
  }

  void _drawMaintenanceBadge(Canvas canvas) {
    _circle(canvas, 195, 48, 31, Colors.white);

    _circle(canvas, 195, 48, 27, _amberLight);

    canvas.save();

    canvas.translate(195, 48);

    canvas.rotate(-0.60);

    _roundedRect(
      canvas,
      x: -4,
      y: -3,
      width: 8,
      height: 23,
      radius: 4,
      color: EportBrandColors.warning,
    );

    final wrench = Path()
      ..moveTo(-10, -17)
      ..lineTo(-10, -9)
      ..lineTo(0, -4)
      ..lineTo(10, -9)
      ..lineTo(10, -17)
      ..lineTo(15, -12)
      ..lineTo(15, -3)
      ..lineTo(7, 5)
      ..lineTo(-7, 5)
      ..lineTo(-15, -3)
      ..lineTo(-15, -12)
      ..close();

    canvas.drawPath(wrench, _fill(EportBrandColors.warning));

    canvas.restore();
  }

  void _drawIncomplete(Canvas canvas) {
    canvas.save();

    canvas.translate(130, 89);
    canvas.rotate(0.08);
    canvas.translate(-130, -89);

    _roundedRect(
      canvas,
      x: 75,
      y: 29,
      width: 110,
      height: 120,
      radius: 13,
      color: _blue,
    );

    canvas.restore();

    final document = RRect.fromRectAndRadius(
      const Rect.fromLTWH(65, 22, 110, 123),
      const Radius.circular(12),
    );

    canvas.drawRRect(document, _fill(Colors.white));

    canvas.drawRRect(document, _stroke(_roadBlue, 2));

    _roundedRect(
      canvas,
      x: 96,
      y: 15,
      width: 48,
      height: 16,
      radius: 6,
      color: _darkBlue,
    );

    for (var index = 0; index < 3; index++) {
      final y = 53.0 + index * 29;

      final completed = index < 2;

      _roundedRect(
        canvas,
        x: 79,
        y: y,
        width: 14,
        height: 14,
        radius: 4,
        color: completed ? _greenLight : _amberLight,
      );

      _roundedRect(
        canvas,
        x: 103,
        y: y + 3,
        width: 49,
        height: 5,
        radius: 2.5,
        color: _grey,
      );

      _roundedRect(
        canvas,
        x: 103,
        y: y + 13,
        width: 32,
        height: 3,
        radius: 1.5,
        color: _lightGrey,
      );

      if (completed) {
        final check = Path()
          ..moveTo(82, y + 7)
          ..lineTo(86, y + 10)
          ..lineTo(91, y + 3);

        canvas.drawPath(check, _stroke(_green, 2.1));
      } else {
        canvas.drawLine(
          Offset(86, y + 3),
          Offset(86, y + 8),
          _stroke(EportBrandColors.warning, 2),
        );

        _circle(canvas, 86, y + 11, 1.2, EportBrandColors.warning);
      }
    }

    _drawWarningBadge(canvas);
  }

  void _drawWarningBadge(Canvas canvas) {
    _circle(canvas, 185, 115, 30, Colors.white);

    _circle(canvas, 185, 115, 26, _amberLight);

    final triangle = Path()
      ..moveTo(185, 97)
      ..lineTo(202, 127)
      ..lineTo(168, 127)
      ..close();

    canvas.drawPath(triangle, _fill(_amber));

    canvas.drawLine(
      const Offset(185, 107),
      const Offset(185, 116),
      _stroke(Colors.white, 3),
    );

    _circle(canvas, 185, 121.5, 1.7, Colors.white);
  }

  void _drawMap(Canvas canvas, {required bool assigned}) {
    final map = Path()
      ..moveTo(40, 77)
      ..lineTo(100, 62)
      ..lineTo(159, 79)
      ..lineTo(215, 64)
      ..lineTo(215, 130)
      ..lineTo(159, 145)
      ..lineTo(100, 128)
      ..lineTo(40, 143)
      ..close();

    canvas.drawPath(map, _fill(const Color(0xFFD8E6FF)));

    final leftFold = Path()
      ..moveTo(40, 77)
      ..lineTo(100, 62)
      ..lineTo(100, 128)
      ..lineTo(40, 143)
      ..close();

    final rightFold = Path()
      ..moveTo(159, 79)
      ..lineTo(215, 64)
      ..lineTo(215, 130)
      ..lineTo(159, 145)
      ..close();

    canvas.drawPath(leftFold, _fill(Colors.white));

    canvas.drawPath(rightFold, _fill(const Color(0xFFF8FAFF)));

    canvas.save();
    canvas.clipPath(map);

    final mainRoad = Path()
      ..moveTo(44, 116)
      ..lineTo(100, 99)
      ..lineTo(159, 115)
      ..lineTo(211, 97);

    canvas.drawPath(mainRoad, _stroke(_roadBlue, 10));

    canvas.drawLine(
      const Offset(70, 71),
      const Offset(83, 133),
      _stroke(_roadBlue, 7),
    );

    canvas.drawLine(
      const Offset(180, 74),
      const Offset(191, 136),
      _stroke(_roadBlue, 7),
    );

    final route = Path()
      ..moveTo(66, 118)
      ..quadraticBezierTo(96, 104, 113, 111)
      ..quadraticBezierTo(139, 119, 161, 112)
      ..quadraticBezierTo(179, 106, 188, 89);

    if (assigned) {
      canvas.drawPath(route, _stroke(_blue, 3.8));
    } else {
      _drawDashedPath(canvas, route);
    }

    _circle(canvas, 66, 118, 7, _blue);

    _circle(canvas, 66, 118, 3, Colors.white);

    canvas.restore();

    canvas.drawPath(map, _stroke(_mapBorder, 1.8));

    _drawLocationPin(canvas, assigned: assigned);

    if (assigned) {
      _drawAssignedBadge(canvas);
    }
  }

  void _drawDashedPath(Canvas canvas, Path path) {
    final paint = _stroke(_blue, 3);

    const dashLength = 5.0;
    const gapLength = 5.0;

    for (final metric in path.computeMetrics()) {
      for (
        double distance = 0;
        distance < metric.length;
        distance += dashLength + gapLength
      ) {
        final end = (distance + dashLength)
            .clamp(distance, metric.length)
            .toDouble();

        canvas.drawPath(metric.extractPath(distance, end), paint);
      }
    }
  }

  void _drawLocationPin(Canvas canvas, {required bool assigned}) {
    final pin = Path()
      ..moveTo(169, 22)
      ..cubicTo(151, 22, 141, 34, 141, 49)
      ..cubicTo(141, 70, 169, 94, 169, 94)
      ..cubicTo(169, 94, 197, 70, 197, 49)
      ..cubicTo(197, 34, 185, 22, 169, 22)
      ..close();

    final paint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [_darkBlue, _lightBlue],
      ).createShader(const Rect.fromLTWH(141, 22, 56, 72));

    canvas.drawPath(pin, paint);

    canvas.drawPath(pin, _stroke(Colors.white, 3));

    _circle(canvas, 169, 49, 12, Colors.white);

    if (!assigned) {
      canvas.drawLine(
        const Offset(164, 49),
        const Offset(174, 49),
        _stroke(_blue, 2.5),
      );
    } else {
      _circle(canvas, 169, 49, 5, _blue);
    }
  }

  void _drawAssignedBadge(Canvas canvas) {
    _circle(canvas, 208, 44, 25, Colors.white);

    _circle(canvas, 208, 44, 21, _green);

    final check = Path()
      ..moveTo(197, 44)
      ..lineTo(205, 52)
      ..lineTo(219, 36);

    canvas.drawPath(check, _stroke(Colors.white, 4));
  }

  @override
  bool shouldRepaint(covariant RouteIllustrationPainter oldDelegate) {
    return oldDelegate.state != state;
  }
}
