import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../core/app_locale.dart';
import '../core/brand_colors.dart';

class AppBrandHeader extends StatelessWidget {
  const AppBrandHeader({
    super.key,
    required this.title,
    this.actions,
    this.child,
    this.showLogo = true,
  });

  final String title;
  final Widget? actions;
  final Widget? child;
  final bool showLogo;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.light,
        statusBarBrightness: Brightness.dark,
      ),
      child: ClipRRect(
        borderRadius: const BorderRadius.vertical(bottom: Radius.circular(20)),
        child: DecoratedBox(
          decoration: const BoxDecoration(gradient: EportBrandColors.gradient),
          child: Stack(
            children: [
              const Positioned.fill(
                child: IgnorePointer(
                  child: CustomPaint(painter: AppBrandPatternPainter()),
                ),
              ),
              SafeArea(
                bottom: false,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 22, 16, 30),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          if (showLogo) ...[
                            const AppBrandLogo(),
                            const SizedBox(width: 10),
                          ],
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'E-PORT',
                                  style: textTheme.labelSmall?.copyWith(
                                    color: const Color(0xFFDBEAFE),
                                    fontSize: 10,
                                    fontWeight: FontWeight.w800,
                                    letterSpacing: 1.3,
                                    height: 1.3,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  title,
                                  style: textTheme.titleLarge?.copyWith(
                                    color: Colors.white,
                                    fontSize: 20,
                                    fontWeight: FontWeight.w800,
                                    letterSpacing: -0.5,
                                    height: 1.3,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          if (actions != null) ...[
                            const SizedBox(width: 8),
                            actions!,
                          ],
                        ],
                      ),
                      if (child != null) ...[
                        const SizedBox(height: 24),
                        child!,
                      ],
                    ],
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

class AppBrandLogo extends StatelessWidget {
  const AppBrandLogo({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 40,
      height: 40,
      padding: const EdgeInsets.all(5),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(11),
      ),
      child: Image.asset('assets/icon.png', fit: BoxFit.contain),
    );
  }
}

class AppBrandLanguageMenu extends StatelessWidget {
  const AppBrandLanguageMenu({super.key});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<Locale>(
      valueListenable: AppLocale.notifier,
      builder: (context, locale, _) {
        final currentLanguage = locale.languageCode;

        return PopupMenuButton<String>(
          initialValue: currentLanguage,
          position: PopupMenuPosition.under,
          color: Colors.white,
          surfaceTintColor: Colors.transparent,
          elevation: 4,
          tooltip: AppLocale.translate(en: 'Change language', am: 'ቋንቋ ቀይር'),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          onSelected: (language) {
            AppLocale.setLanguage(language);
          },
          itemBuilder: (_) => [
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
            constraints: const BoxConstraints(minHeight: 38),
            padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 8),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.12),
              border: Border.all(color: Colors.white.withValues(alpha: 0.24)),
              borderRadius: BorderRadius.circular(9),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.language_rounded, size: 16, color: Colors.white),
                const SizedBox(width: 5),
                Text(
                  currentLanguage == 'am' ? 'አማርኛ' : 'English',
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: Colors.white,
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(width: 2),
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

class AppBrandPatternPainter extends CustomPainter {
  const AppBrandPatternPainter();

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;

    final startX = size.width * 0.32;
    final textureWidth = size.width - startX;

    if (textureWidth <= 0) return;

    final paint = Paint()
      ..style = PaintingStyle.fill
      ..isAntiAlias = true;

    const spacing = 11.0;

    for (double x = startX + spacing / 2; x < size.width; x += spacing) {
      for (double y = spacing / 2; y < size.height; y += spacing) {
        final horizontalProgress = (x - startX) / textureWidth;

        final opacity = horizontalProgress.clamp(0.0, 1.0).toDouble() * 0.19;

        if (opacity <= 0.01) continue;

        paint.color = Colors.white.withValues(alpha: opacity);

        canvas.drawCircle(Offset(x, y), 1, paint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant AppBrandPatternPainter oldDelegate) {
    return false;
  }
}
