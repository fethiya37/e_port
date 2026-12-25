import 'package:e_port/core/app_locale.dart';
import 'package:e_port/features/auth/presentation/widgets/login_header.dart';
import 'package:e_port/widgets/app_brand_header.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  for (final entry in <String, Widget>{
    'App header': const AppBrandLanguageMenu(),
    'Login header': const LoginHeader(),
  }.entries) {
    testWidgets('${entry.key} follows the selected language', (tester) async {
      final original = AppLocale.locale;
      addTearDown(() => AppLocale.notifier.value = original);
      AppLocale.notifier.value = const Locale('am');

      // Keep the parent MaterialApp unchanged: the menu itself must listen.
      await tester.pumpWidget(
        MaterialApp(home: Scaffold(body: entry.value)),
      );

      final menu = find.byType(PopupMenuButton<String>);
      Future<void> checkSelection(String language) async {
        expect(
          tester.widget<PopupMenuButton<String>>(menu).initialValue,
          language,
        );
        await tester.tap(menu);
        await tester.pumpAndSettle();
        final items = tester
            .widgetList<CheckedPopupMenuItem<String>>(
              find.byType(CheckedPopupMenuItem<String>),
            )
            .toList();
        expect(items, hasLength(2));
        expect(items.where((item) => item.checked).single.value, language);
      }

      await checkSelection('am');
      await tester.tap(
        find.widgetWithText(CheckedPopupMenuItem<String>, 'English'),
      );
      await tester.pumpAndSettle();
      expect(AppLocale.languageCode, 'en');

      await checkSelection('en');
      await tester.tap(
        find.widgetWithText(CheckedPopupMenuItem<String>, 'አማርኛ'),
      );
      await tester.pumpAndSettle();
      expect(AppLocale.languageCode, 'am');

      await checkSelection('am');
      await tester.tap(
        find.widgetWithText(CheckedPopupMenuItem<String>, 'አማርኛ'),
      );
      await tester.pumpAndSettle();
      await tester.pumpWidget(const SizedBox.shrink());
    });
  }
}
