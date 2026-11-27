import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:smart_crash_diagnostics_kit/smart_crash_diagnostics_kit.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues(<String, Object>{});
  });

  test('SecretRedactor scrubs API keys, Bearer tokens, JWTs, and emails', () {
    const raw =
        'Auth failed for user@example.com with Bearer secret_token_123, '
        'key=AIzaSyAbCdEfGhIjKlMnOpQrStUvWxYz1234 and sk-abcdef1234567890';
    final scrubbed = SecretRedactor.scrub(raw);
    expect(scrubbed, isNot(contains('user@example.com')));
    expect(scrubbed, isNot(contains('secret_token_123')));
    expect(scrubbed, isNot(contains('AIzaSyAbCdEfGhIjKlMnOpQrStUvWxYz1234')));
    expect(scrubbed, isNot(contains('sk-abcdef1234567890')));
    expect(scrubbed, contains('[REDACTED_EMAIL]'));
    expect(scrubbed, contains('Bearer [REDACTED]'));
    expect(scrubbed, contains('[REDACTED_GOOGLE_KEY]'));
    expect(scrubbed, contains('[REDACTED_API_KEY]'));
  });

  test(
    'CrashDiagnosticsController enforces ring-buffer cap and persists',
    () async {
      final prefs = await SharedPreferences.getInstance();
      final controller = CrashDiagnosticsController(
        prefs: prefs,
        appName: 'TestApp',
        appVersion: '1.2.3',
        maxErrors: 3,
        maxBreadcrumbs: 2,
      );

      await controller.addBreadcrumb('Opened Home');
      await controller.addBreadcrumb('Tapped Scan');
      await controller.addBreadcrumb('Picked Image');
      expect(controller.breadcrumbs.length, 2);
      expect(controller.breadcrumbs.last.message, 'Picked Image');

      for (var i = 1; i <= 4; i++) {
        await controller.recordError(
          StateError('Failure #$i for foo@bar.com'),
          StackTrace.current,
          source: 'ocr',
        );
      }

      expect(controller.errorCount, 3);
      expect(controller.errors.first.errorSummary, contains('Failure #4'));
      expect(
        controller.errors.first.errorSummary,
        contains('[REDACTED_EMAIL]'),
      );

      final reloaded = CrashDiagnosticsController(
        prefs: prefs,
        appName: 'TestApp',
        appVersion: '1.2.3',
      );
      expect(reloaded.errorCount, 3);
      expect(reloaded.exportReportText(), contains('TestApp (1.2.3)'));
    },
  );

  testWidgets(
    'DiagnosticsSettingsTile opens বাংলা inspector sheet and clears',
    (WidgetTester tester) async {
      final controller = await CrashDiagnosticsController.init(
        appName: 'Khoroch',
        installErrorHooks: false,
      );
      await controller.recordError('DB locked', null, fatal: true);

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: DiagnosticsSettingsTile(
              controller: controller,
              strings: const DiagnosticsStrings.bn(),
            ),
          ),
        ),
      );

      expect(find.text('ক্র্যাশ ও ডিবাগ লগ'), findsOneWidget);
      expect(find.textContaining('1টি সাম্প্রতিক এরর'), findsOneWidget);

      await tester.tap(find.byType(DiagnosticsSettingsTile));
      await tester.pumpAndSettle();

      expect(find.text('অ্যাপ ডায়াগনস্টিকস'), findsOneWidget);
      expect(find.text('DB locked'), findsOneWidget);

      await tester.tap(find.text('মুছুন'));
      await tester.pumpAndSettle();

      expect(controller.errorCount, 0);
      expect(find.text('সবকিছু ঠিকঠাক চলছে!'), findsOneWidget);
    },
  );
}
