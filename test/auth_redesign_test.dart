import 'package:flutter_test/flutter_test.dart';
import 'package:govihub/l10n/app_localizations.dart';
import 'package:govihub/l10n/app_localizations_en.dart';
import 'package:govihub/screen/login_screen.dart';
import 'package:govihub/screen/phone_verification_screen.dart';
import 'package:govihub/screen/register_screen.dart';
import 'package:govihub/services/auth_service.dart';
import 'package:govihub/widgets/app_background.dart';
import 'package:govihub/widgets/govihub_ui.dart';
import 'package:material_ui/material_ui.dart';

Widget localized(Widget screen, {String language = 'en', double scale = 1}) =>
    MaterialApp(
      locale: Locale(language),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context)
            .copyWith(textScaler: TextScaler.linear(scale)),
        child: child!,
      ),
      home: screen,
    );

Future<void> press(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

void main() {
  final en = AppLocalizationsEn();

  testWidgets('login preserves required email and phone validation', (
    tester,
  ) async {
    await tester.pumpWidget(
      localized(
        LoginScreen(
          auth: AuthService(),
          onAuthenticated: (_) {},
          onRegister: () {},
        ),
      ),
    );
    await press(tester, find.widgetWithText(FilledButton, en.login));
    expect(find.text(en.validEmail), findsOneWidget);
    expect(find.text(en.fillAllFields), findsOneWidget);
    await press(tester, find.text(en.phoneSignIn));
    expect(find.byKey(const ValueKey('email-login')), findsNothing);
    await press(tester, find.widgetWithText(FilledButton, en.verifyPhone));
    expect(find.text(en.validMobile), findsOneWidget);
  });

  for (final language in ['en', 'si', 'ta']) {
    testWidgets('registration scrolls at 200 percent in $language', (
      tester,
    ) async {
      await tester.binding.setSurfaceSize(const Size(320, 680));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      await tester.pumpWidget(
        localized(
          RegisterScreen(
            role: 'customer',
            auth: AuthService(),
            onAuthenticated: (_) {},
          ),
          language: language,
          scale: 2,
        ),
      );
      await tester.pumpAndSettle();
      final l10n = AppLocalizations.of(
        tester.element(find.byType(RegisterScreen)),
      )!;
      expect(find.byType(AppBackground), findsOneWidget);
      expect(find.byType(TextFormField), findsNWidgets(6));
      await press(tester, find.widgetWithText(FilledButton, l10n.register));
      expect(find.text(l10n.passwordLength), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('OTP screen masks the number and waits for consent and code', (
    tester,
  ) async {
    await tester.pumpWidget(
      localized(
        PhoneVerificationScreen(
          auth: AuthService(),
          phone: '+94710000123',
          color: goviGreen,
        ),
      ),
    );
    expect(find.text('+94710000123'), findsNothing);
    final field = tester.widget<TextField>(find.byType(TextField));
    expect(field.enabled, isFalse);
    expect(field.autofillHints, contains(AutofillHints.oneTimeCode));
    expect(field.keyboardType, TextInputType.number);
    expect(
      tester
          .widget<FilledButton>(find.widgetWithText(FilledButton, en.sendSms))
          .onPressed,
      isNull,
    );
  });
}
