import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../core/app_locale.dart';

abstract final class LoginColors {
  static const Color darkBlue = Color(0xFF1E40AF);
  static const Color primary = Color(0xFF2563EB);
  static const Color lightBlue = Color(0xFF3B82F6);

  static const Color inputBorder = Color(0xFFDCE4EE);
  static const Color hint = Color(0xFF64748B);
  static const Color button = Color(0xFF075FCF);

  static const LinearGradient headerGradient = LinearGradient(
    begin: Alignment(-1, -0.65),
    end: Alignment(1, 0.65),
    colors: [darkBlue, primary, lightBlue],
    stops: [0.0, 0.50, 1.0],
  );
}

class LoginHeader extends StatelessWidget {
  const LoginHeader({
    super.key,
    this.title,
    this.subtitle,
    this.alignContentToTop = false,
    this.heightFactor = 0.45,
    this.minHeight = 280,
    this.maxHeight = 430,
  });

  final String? title;
  final String? subtitle;
  final bool alignContentToTop;

  final double heightFactor;
  final double minHeight;
  final double maxHeight;

  @override
  Widget build(BuildContext context) {
    final mediaQuery = MediaQuery.of(context);
    final textTheme = Theme.of(context).textTheme;

    final screenHeight = mediaQuery.size.height;
    final topPadding = mediaQuery.padding.top;

    final headerHeight = (screenHeight * heightFactor)
        .clamp(minHeight, maxHeight)
        .toDouble();

    final isAmharic = AppLocale.isAmharic;
    final isCompact = alignContentToTop;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.light,
        statusBarBrightness: Brightness.dark,
      ),
      child: ClipRRect(
        borderRadius: const BorderRadius.only(bottomRight: Radius.circular(48)),
        child: DecoratedBox(
          decoration: const BoxDecoration(gradient: LoginColors.headerGradient),
          child: Stack(
            children: [
              const Positioned.fill(
                child: IgnorePointer(
                  child: CustomPaint(painter: LoginHeaderPatternPainter()),
                ),
              ),
              SafeArea(
                bottom: false,
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    minHeight: (headerHeight - topPadding)
                        .clamp(0.0, double.infinity)
                        .toDouble(),
                  ),
                  child: Padding(
                    padding: EdgeInsets.fromLTRB(
                      24,
                      14,
                      24,
                      isCompact ? 24 : 52,
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      mainAxisAlignment: alignContentToTop
                          ? MainAxisAlignment.start
                          : MainAxisAlignment.spaceBetween,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Align(
                          alignment: Alignment.centerRight,
                          child: _LoginLanguageSelector(),
                        ),
                        Padding(
                          padding: EdgeInsets.only(top: isCompact ? 12 : 20),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  _HeaderLogo(size: isCompact ? 56 : 66),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Text(
                                      'E-PORT',
                                      style: textTheme.headlineMedium?.copyWith(
                                        color: Colors.white,
                                        fontSize: isCompact ? 34 : 40,
                                        fontWeight: FontWeight.w900,
                                        letterSpacing: -1,
                                        height: 1.2,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              SizedBox(height: isCompact ? 16 : 24),
                              Text(
                                title ??
                                    (isAmharic
                                        ? 'ኢ-ፖርት ለዲጂታል ሕይወት'
                                        : 'Eport for Digital Life'),
                                style: textTheme.headlineMedium?.copyWith(
                                  color: Colors.white,
                                  fontSize: isCompact ? 28 : 34,
                                  fontWeight: FontWeight.w900,
                                  letterSpacing: isAmharic ? 0 : -0.8,
                                  height: 1.25,
                                ),
                              ),
                              SizedBox(height: isCompact ? 7 : 10),
                              Text(
                                subtitle ??
                                    AppLocale.translate(
                                      en: 'Sign in to your E-Port account.',
                                      am: 'ወደ ኢ-ፖርት መለያዎ ይግቡ።',
                                    ),
                                style: textTheme.bodyMedium?.copyWith(
                                  color: const Color(0xFFEEF6FF),
                                  fontSize: isCompact ? 15 : 16,
                                  fontWeight: FontWeight.w700,
                                  height: 1.5,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _HeaderLogo extends StatelessWidget {
  const _HeaderLogo({required this.size});

  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      padding: const EdgeInsets.all(6),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: LoginColors.darkBlue.withValues(alpha: 0.14),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(10),
        child: Image.asset('assets/icon.png', fit: BoxFit.contain),
      ),
    );
  }
}

class _LoginLanguageSelector extends StatelessWidget {
  const _LoginLanguageSelector();

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<Locale>(
      valueListenable: AppLocale.notifier,
      builder: (context, locale, _) {
        final currentLanguage = locale.languageCode;

        return PopupMenuButton<String>(
          initialValue: currentLanguage,
          tooltip: AppLocale.translate(en: 'Change language', am: 'ቋንቋ ቀይር'),
          position: PopupMenuPosition.under,
          surfaceTintColor: Colors.transparent,
          color: Colors.white,
          elevation: 4,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          onSelected: (languageCode) {
            AppLocale.setLanguage(languageCode);
          },
          itemBuilder: (context) => [
            CheckedPopupMenuItem<String>(
              value: 'en',
              checked: currentLanguage == 'en',
              child: const Text('English'),
            ),
            CheckedPopupMenuItem<String>(
              value: 'am',
              checked: currentLanguage == 'am',
              child: const Text('አማርኛ'),
            ),
          ],
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: Colors.white.withValues(alpha: 0.38)),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.language_rounded, color: Colors.white, size: 16),
                const SizedBox(width: 7),
                Text(
                  currentLanguage == 'am' ? 'አማርኛ' : 'English',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(width: 4),
                const Icon(
                  Icons.keyboard_arrow_down_rounded,
                  color: Colors.white,
                  size: 16,
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class LoginHeaderPatternPainter extends CustomPainter {
  const LoginHeaderPatternPainter();

  static const double _spacing = 10;
  static const double _radius = 1;
  static const double _maxOpacity = 0.27;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;

    final left = size.width * 0.22;
    final right = size.width;

    final top = size.height * 0.25;
    final bottom = size.height;

    final textureWidth = right - left;
    final textureHeight = bottom - top;

    if (textureWidth <= 0 || textureHeight <= 0) {
      return;
    }

    final paint = Paint()
      ..style = PaintingStyle.fill
      ..isAntiAlias = true;

    for (double x = left + _spacing / 2; x < right; x += _spacing) {
      for (double y = top + _spacing / 2; y < bottom; y += _spacing) {
        final normalizedX = (x - left) / textureWidth;
        final normalizedY = (y - top) / textureHeight;

        final intensity = (normalizedX + normalizedY) / 2;

        final opacity =
            ((intensity - 0.45) / 0.55).clamp(0.0, 1.0).toDouble() *
            _maxOpacity;

        if (opacity <= 0.01) continue;

        paint.color = Colors.white.withValues(alpha: opacity);

        canvas.drawCircle(Offset(x, y), _radius, paint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant LoginHeaderPatternPainter oldDelegate) {
    return false;
  }
}
