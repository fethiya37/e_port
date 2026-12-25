import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../core/brand_colors.dart';
import '../features/auth/data/auth_service.dart';
import '../features/payments/presentation/payment_screen.dart';
import '../features/profile/presentation/profile_screen.dart';
import '../features/route_assignments/presentation/route_assignments_screen.dart';
import '../l10n/app_localizations.dart';

class MainLayout extends StatefulWidget {
  const MainLayout({super.key, required this.onLogout});

  final VoidCallback onLogout;

  @override
  State<MainLayout> createState() => _MainLayoutState();
}

class _MainLayoutState extends State<MainLayout> {
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isDriver = currentUser?.userType == 'Driver';

    final items = <_TabItem>[
      _TabItem(
        label: l10n.routeAssignments,
        icon: Icons.route_outlined,
        selectedIcon: Icons.route_rounded,
        page: const RouteAssignmentsScreen(),
      ),
      if (isDriver)
        _TabItem(
          label: l10n.payments,
          icon: Icons.account_balance_wallet_outlined,
          selectedIcon: Icons.account_balance_wallet_rounded,
          page: const PaymentScreen(),
        ),
      _TabItem(
        label: l10n.profile,
        icon: Icons.person_outline_rounded,
        selectedIcon: Icons.person_rounded,
        page: ProfileScreen(onLogout: widget.onLogout),
      ),
    ];

    final selectedIndex = _index.clamp(0, items.length - 1).toInt();

    return Scaffold(
      backgroundColor: EportBrandColors.background,
      body: items[selectedIndex].page,
      bottomNavigationBar: AnnotatedRegion<SystemUiOverlayStyle>(
        value: const SystemUiOverlayStyle(
          systemNavigationBarColor: Colors.white,
          systemNavigationBarIconBrightness: Brightness.dark,
          systemNavigationBarDividerColor: Colors.transparent,
        ),
        child: _buildNavigationBar(context, items, selectedIndex),
      ),
    );
  }

  Widget _buildNavigationBar(
    BuildContext context,
    List<_TabItem> items,
    int selectedIndex,
  ) {
    final textTheme = Theme.of(context).textTheme;

    return DecoratedBox(
      decoration: const BoxDecoration(
        color: EportBrandColors.surface,
        border: Border(
          top: BorderSide(color: EportBrandColors.border, width: 1),
        ),
      ),
      child: NavigationBarTheme(
        data: NavigationBarThemeData(
          backgroundColor: EportBrandColors.surface,
          surfaceTintColor: Colors.transparent,
          indicatorColor: EportBrandColors.primaryLight,
          indicatorShape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
          elevation: 0,
          height: 64,
          iconTheme: WidgetStateProperty.resolveWith((states) {
            final selected = states.contains(WidgetState.selected);

            return IconThemeData(
              size: 24,
              color: selected
                  ? EportBrandColors.primary
                  : EportBrandColors.textSecondary,
            );
          }),
          labelTextStyle: WidgetStateProperty.resolveWith((states) {
            final selected = states.contains(WidgetState.selected);

            return textTheme.labelSmall?.copyWith(
              color: selected
                  ? EportBrandColors.primary
                  : EportBrandColors.textSecondary,
              fontSize: 11,
              fontWeight: selected ? FontWeight.w800 : FontWeight.w500,
            );
          }),
        ),
        child: NavigationBar(
          selectedIndex: selectedIndex,
          labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
          onDestinationSelected: (index) {
            setState(() {
              _index = index;
            });
          },
          destinations: [
            for (final item in items)
              NavigationDestination(
                icon: Icon(item.icon),
                selectedIcon: Icon(item.selectedIcon),
                label: item.label,
              ),
          ],
        ),
      ),
    );
  }
}

class _TabItem {
  const _TabItem({
    required this.label,
    required this.icon,
    required this.selectedIcon,
    required this.page,
  });

  final String label;
  final IconData icon;
  final IconData selectedIcon;
  final Widget page;
}
