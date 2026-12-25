import 'package:e_port/core/config.dart';
import 'package:e_port/core/theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('Production configuration', () {
    test('Production API uses the correct HTTPS endpoint', () {
      expect(AppConfig.productionBaseUrl, 'https://eportapi.eportline.com/api');

      final uri = Uri.parse(AppConfig.productionBaseUrl);

      expect(uri.scheme, 'https');
      expect(uri.host, 'eportapi.eportline.com');
      expect(uri.path, '/api');
    });

    test('Default API uses production endpoint', () {
      expect(AppConfig.baseUrl, AppConfig.productionBaseUrl);
    });
  });

  group('Application typography', () {
    test('English theme uses Manrope', () {
      final theme = buildAppTheme(languageCode: 'en');

      expect(theme.textTheme.bodyMedium?.fontFamily, AppFonts.manrope);
    });

    test('Amharic theme uses Noto Sans Ethiopic', () {
      final theme = buildAppTheme(languageCode: 'am');

      expect(theme.textTheme.bodyMedium?.fontFamily, AppFonts.notoSansEthiopic);
    });

    test('English theme supports Ethiopic fallback', () {
      final theme = buildAppTheme(languageCode: 'en');

      expect(
        theme.textTheme.bodyMedium?.fontFamilyFallback,
        contains(AppFonts.notoSansEthiopic),
      );
    });

    test('Amharic theme supports Manrope fallback', () {
      final theme = buildAppTheme(languageCode: 'am');

      expect(
        theme.textTheme.bodyMedium?.fontFamilyFallback,
        contains(AppFonts.manrope),
      );
    });

    test('Manrope font is bundled', () async {
      final font = await rootBundle.load('assets/fonts/manrope/Manrope.ttf');

      expect(font.lengthInBytes, greaterThan(0));
    });

    test('Noto Sans Ethiopic font is bundled', () async {
      final font = await rootBundle.load(
        'assets/fonts/noto_sans_ethiopic/NotoSansEthiopic.ttf',
      );

      expect(font.lengthInBytes, greaterThan(0));
    });

    test('Font licenses are bundled', () async {
      final manropeLicense = await rootBundle.loadString(
        'assets/fonts/manrope/OFL.txt',
      );

      final ethiopicLicense = await rootBundle.loadString(
        'assets/fonts/noto_sans_ethiopic/OFL.txt',
      );

      expect(manropeLicense, contains('SIL OPEN FONT LICENSE'));
      expect(ethiopicLicense, contains('SIL OPEN FONT LICENSE'));
    });
  });

  group('Application theme', () {
    test('E-Port brand colors are preserved', () {
      final theme = buildAppTheme();

      expect(theme.colorScheme.primary, AppColors.primary);

      expect(theme.scaffoldBackgroundColor, AppColors.background);

      expect(theme.brightness, Brightness.light);
    });

    testWidgets('English theme renders successfully', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: buildAppTheme(languageCode: 'en'),
          home: const Scaffold(body: Center(child: Text('E-Port'))),
        ),
      );

      expect(find.text('E-Port'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('Amharic theme renders successfully', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: buildAppTheme(languageCode: 'am'),
          home: const Scaffold(body: Center(child: Text('ኢ-ፖርት'))),
        ),
      );

      expect(find.text('ኢ-ፖርት'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });
}
