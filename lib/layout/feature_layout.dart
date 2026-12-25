import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../core/brand_colors.dart';
import '../core/theme.dart';
import '../widgets/app_brand_header.dart';

class FeatureLayout extends StatelessWidget {
  const FeatureLayout({
    super.key,
    required this.title,
    this.icon,
    this.headerChild,
    required this.body,
    this.headerHeightFactor = 0.22,
    this.showHeaderLogo = false,
    this.headerActions,
    this.useBrandHeader = false,
    this.bodyPadding = const EdgeInsets.all(16),
  });

  final String title;
  final IconData? icon;
  final Widget? headerChild;
  final Widget body;
  final double headerHeightFactor;
  final bool showHeaderLogo;
  final Widget? headerActions;
  final bool useBrandHeader;
  final EdgeInsetsGeometry bodyPadding;

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.light,
        statusBarBrightness: Brightness.dark,
      ),
      child: ColoredBox(
        color: useBrandHeader
            ? EportBrandColors.background
            : AppColors.background,
        child: Column(
          children: [
            if (useBrandHeader)
              AppBrandHeader(
                title: title,
                actions: headerActions,
                showLogo: showHeaderLogo,
                child: headerChild,
              )
            else
              _buildOriginalHeader(context),
            Expanded(
              child: SingleChildScrollView(
                keyboardDismissBehavior:
                    ScrollViewKeyboardDismissBehavior.onDrag,
                padding: bodyPadding,
                child: SizedBox(width: double.infinity, child: body),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildOriginalHeader(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      width: double.infinity,
      decoration: const BoxDecoration(
        gradient: AppColors.primaryGradient,
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(24)),
      ),
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  if (showHeaderLogo)
                    Padding(
                      padding: const EdgeInsets.only(right: 10),
                      child: Image.asset(
                        'assets/icon.png',
                        width: 38,
                        height: 38,
                        fit: BoxFit.contain,
                      ),
                    )
                  else if (icon != null) ...[
                    Icon(icon, color: Colors.white, size: 26),
                    const SizedBox(width: 10),
                  ],
                  Expanded(
                    child: Text(
                      title,
                      style: theme.textTheme.titleLarge?.copyWith(
                        color: Colors.white,
                      ),
                    ),
                  ),
                  if (headerActions != null) headerActions!,
                ],
              ),
              if (headerChild != null) ...[
                const SizedBox(height: 16),
                headerChild!,
              ],
            ],
          ),
        ),
      ),
    );
  }
}
