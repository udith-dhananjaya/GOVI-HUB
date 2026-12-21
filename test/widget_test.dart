import 'package:flutter_test/flutter_test.dart';
import 'package:govihub/l10n/app_localizations_en.dart';
import 'package:govihub/l10n/app_localizations_ta.dart';
import 'package:govihub/main.dart';
import 'package:govihub/routes/app_routes.dart';
import 'package:govihub/screen/login_screen.dart';
import 'package:govihub/screen/register_screen.dart';
import 'package:govihub/screen/role_selection_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<void> openRoleSelection(
  WidgetTester tester,
  String next,
  String start,
) async {
  final splash = find.text(start);
  await tester.ensureVisible(splash);
  await tester.pumpAndSettle();
  await tester.tap(splash);
  await tester.pumpAndSettle();
  for (var step = 0; step < 2; step++) {
    await tester.ensureVisible(find.text(next));
    await tester.pumpAndSettle();
    await tester.tap(find.text(next));
    await tester.pumpAndSettle();
  }
  await tester.ensureVisible(find.text(start));
  await tester.pumpAndSettle();
  await tester.tap(find.text(start));
  await tester.pumpAndSettle();
}

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  for (final role in ['farmer', 'customer']) {
    testWidgets('Onboarding opens registration for the selected $role role', (
      tester,
    ) async {
      final labels = AppLocalizationsEn();
      await tester.pumpWidget(const GoviHubApp());
      await tester.pumpAndSettle();
      await openRoleSelection(tester, labels.next, labels.getStarted);

      expect(find.byType(RoleSelectionScreen), findsOneWidget);
      final roleChoice = find.text(
        role == 'farmer' ? labels.farmer : labels.customer,
      );
      await tester.ensureVisible(roleChoice);
      await tester.pumpAndSettle();
      await tester.tap(roleChoice);
      await tester.pumpAndSettle();

      final registration = tester.widget<RegisterScreen>(
        find.byType(RegisterScreen),
      );
      expect(registration.role, role);
    });
  }

  testWidgets('Onboarding and role selection use the saved Tamil locale', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({'selected_language': 'ta'});
    final labels = AppLocalizationsTa();
    await tester.pumpWidget(const GoviHubApp());
    await tester.pumpAndSettle();
    await openRoleSelection(tester, labels.next, labels.getStarted);

    expect(find.text(labels.farmer), findsOneWidget);
    expect(find.text(labels.customer), findsOneWidget);
  });

  testWidgets('Signed-out users cannot open a protected dashboard', (
    tester,
  ) async {
    await tester.pumpWidget(const GoviHubApp());
    await tester.pumpAndSettle();

    navigatorKey.currentState!.pushNamed(AppRoutes.farmerDashboard);
    await tester.pumpAndSettle();

    expect(find.byType(LoginScreen), findsOneWidget);
  });
}
