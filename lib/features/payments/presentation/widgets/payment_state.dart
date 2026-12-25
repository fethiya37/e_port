import 'package:flutter/material.dart';

import '../../../../core/app_locale.dart';
import '../../../../core/brand_colors.dart';
import '../../../../widgets/app_feedback.dart';
import '../../../../widgets/app_status_badge.dart';
import '../../../route_assignments/presentation/widgets/route_assignment_status.dart';
import '../../data/payments_api.dart';
import '../../models/payment_transaction.dart';
import '../payment_strings.dart';

enum PaymentIllustrationState {
  search,
  cleared,
  pending,
  success,
  failed,
  cancelled,
}

class PaymentStatePanel extends StatelessWidget {
  const PaymentStatePanel({
    super.key,
    required this.state,
    required this.title,
    required this.description,
  });

  final PaymentIllustrationState state;
  final String title;
  final String description;

  @override
  Widget build(BuildContext context) {
    final color = switch (state) {
      PaymentIllustrationState.success ||
      PaymentIllustrationState.cleared => EportBrandColors.success,
      PaymentIllustrationState.pending => EportBrandColors.warning,
      PaymentIllustrationState.failed => EportBrandColors.danger,
      _ => EportBrandColors.textPrimary,
    };

    return RouteStatusPanel(
      illustration: PaymentStateIllustration(state: state),
      title: title,
      description: description,
      titleColor: color,
      compact: true,
      topPadding: 8,
    );
  }
}

class PaymentResultPanel extends StatelessWidget {
  const PaymentResultPanel({
    super.key,
    required this.transaction,
    this.showPlate = true,
  });

  final PaymentTransaction transaction;
  final bool showPlate;

  @override
  Widget build(BuildContext context) {
    final state = switch (transaction.state) {
      PaymentStatus.success => PaymentIllustrationState.success,
      PaymentStatus.cancelled => PaymentIllustrationState.cancelled,
      PaymentStatus.failed => PaymentIllustrationState.failed,
      PaymentStatus.pending => PaymentIllustrationState.pending,
    };
    final description = PaymentStrings.resultDescription(transaction);
    final plate = transaction.plateNumber;
    return PaymentStatePanel(
      state: state,
      title: PaymentStrings.status(transaction.status),
      description: showPlate && plate != null
          ? '$plate\n$description'
          : description,
    );
  }
}

class PaymentStateIllustration extends StatelessWidget {
  const PaymentStateIllustration({super.key, required this.state});

  final PaymentIllustrationState state;

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: SizedBox(
        width: 210,
        height: 132,
        child: CustomPaint(painter: _PaymentIllustrationPainter(state)),
      ),
    );
  }
}

class _PaymentIllustrationPainter extends CustomPainter {
  const _PaymentIllustrationPainter(this.state);

  final PaymentIllustrationState state;

  Paint _fill(Color color) {
    return Paint()
      ..color = color
      ..isAntiAlias = true;
  }

  Paint _stroke(Color color, [double width = 3]) {
    return Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = width
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..isAntiAlias = true;
  }

  void _line(
    Canvas canvas,
    double x1,
    double y1,
    double x2,
    double y2,
    Color color, [
    double width = 3,
  ]) {
    canvas.drawLine(Offset(x1, y1), Offset(x2, y2), _stroke(color, width));
  }

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;

    canvas.save();
    canvas.scale(size.width / 210, size.height / 132);

    const blue = EportBrandColors.primary;
    const paleBlue = Color(0xFFDBEAFE);
    const muted = Color(0xFFA5BFF1);

    canvas.drawOval(
      const Rect.fromLTWH(30, 117, 152, 10),
      _fill(const Color(0xFFDFE9FA)),
    );

    canvas.drawCircle(
      const Offset(105, 62),
      59,
      _fill(const Color(0xFFEFF5FF)),
    );

    final receipt = Path()
      ..moveTo(61, 12)
      ..lineTo(139, 12)
      ..quadraticBezierTo(147, 12, 147, 20)
      ..lineTo(147, 112)
      ..lineTo(135, 105)
      ..lineTo(123, 112)
      ..lineTo(111, 105)
      ..lineTo(99, 112)
      ..lineTo(87, 105)
      ..lineTo(75, 112)
      ..lineTo(63, 105)
      ..lineTo(53, 112)
      ..lineTo(53, 20)
      ..quadraticBezierTo(53, 12, 61, 12)
      ..close();

    canvas.drawPath(receipt.shift(const Offset(3, 4)), _fill(paleBlue));

    canvas.drawPath(receipt, _fill(Colors.white));
    canvas.drawPath(receipt, _stroke(muted, 1.5));

    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(65, 24, 70, 17),
        const Radius.circular(4),
      ),
      _fill(paleBlue),
    );

    _line(canvas, 74, 32, 109, 32, blue, 3);
    _line(canvas, 67, 53, 112, 53, muted);
    _line(canvas, 67, 64, 125, 64, paleBlue);
    _line(canvas, 67, 75, 101, 75, muted);
    _line(canvas, 67, 86, 119, 86, paleBlue);

    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(24, 78, 63, 36),
        const Radius.circular(8),
      ),
      _fill(blue),
    );

    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(60, 88, 28, 15),
        const Radius.circular(5),
      ),
      _fill(EportBrandColors.darkBlue),
    );

    canvas.drawCircle(const Offset(70, 95.5), 2.2, _fill(Colors.white));

    final color = switch (state) {
      PaymentIllustrationState.cleared ||
      PaymentIllustrationState.success => EportBrandColors.success,
      PaymentIllustrationState.pending => EportBrandColors.warning,
      PaymentIllustrationState.failed => EportBrandColors.danger,
      PaymentIllustrationState.cancelled => EportBrandColors.textSecondary,
      PaymentIllustrationState.search => blue,
    };

    canvas.drawCircle(const Offset(156, 87), 25, _fill(Colors.white));

    canvas.drawCircle(
      const Offset(156, 87),
      21,
      _fill(color.withValues(alpha: 0.13)),
    );

    switch (state) {
      case PaymentIllustrationState.cleared:
      case PaymentIllustrationState.success:
        final check = Path()
          ..moveTo(146, 87)
          ..lineTo(153, 94)
          ..lineTo(167, 79);

        canvas.drawPath(check, _stroke(color, 4));
        break;

      case PaymentIllustrationState.pending:
        canvas.drawCircle(const Offset(156, 87), 12, _stroke(color, 2.5));

        _line(canvas, 156, 80, 156, 87, color);
        _line(canvas, 156, 87, 162, 91, color);
        break;

      case PaymentIllustrationState.search:
        canvas.drawCircle(const Offset(153, 84), 8, _stroke(color, 3));

        _line(canvas, 160, 91, 167, 98, color, 3);
        break;

      case PaymentIllustrationState.failed:
      case PaymentIllustrationState.cancelled:
        _line(canvas, 149, 80, 163, 94, color, 3.5);
        _line(canvas, 163, 80, 149, 94, color, 3.5);
        break;
    }

    canvas.drawCircle(const Offset(27, 31), 3, _fill(muted));

    canvas.drawCircle(const Offset(182, 44), 4, _fill(paleBlue));

    _line(canvas, 175, 15, 175, 25, muted, 1.5);
    _line(canvas, 170, 20, 180, 20, muted, 1.5);

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _PaymentIllustrationPainter oldDelegate) {
    return oldDelegate.state != state;
  }
}

class PaymentErrorPanel extends StatelessWidget {
  const PaymentErrorPanel({
    super.key,
    required this.failure,
    this.onRetry,
    this.showIllustration = true,
  });

  final PaymentRequestException failure;
  final VoidCallback? onRetry;
  final bool showIllustration;

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<String>(
      key: ValueKey(AppLocale.languageCode),
      future: failure.localizedMessage(),
      builder: (context, snapshot) {
        final message = snapshot.data;

        if (message == null) {
          return const AppLoading();
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (showIllustration && failure.isVehicleNotFound)
              RouteStatusPanel(
                illustration: const VehicleNotFoundIllustration(),
                title: PaymentStrings.t('Vehicle not found', 'ተሽከርካሪው አልተገኘም'),
                description: message,
                compact: true,
                topPadding: 16,
              )
            else if (showIllustration && failure.isAssignmentIssue)
              PaymentStatePanel(
                state: PaymentIllustrationState.search,
                title: PaymentStrings.t(
                  'Vehicle or driver unavailable',
                  'የተሽከርካሪ ወይም የአሽከርካሪ መረጃ አልተገኘም',
                ),
                description: message,
              )
            else if (showIllustration && failure.isTargetPending)
              PaymentStatePanel(
                state: PaymentIllustrationState.pending,
                title: PaymentStrings.pendingPayment,
                description: message,
              )
            else
              AppFeedback(message: message, status: AppStatus.danger),
            if (onRetry != null) ...[
              const SizedBox(height: 12),
              OutlinedButton.icon(
                onPressed: onRetry,
                icon: const Icon(Icons.refresh_rounded),
                label: Text(PaymentStrings.retry),
              ),
            ],
          ],
        );
      },
    );
  }
}
