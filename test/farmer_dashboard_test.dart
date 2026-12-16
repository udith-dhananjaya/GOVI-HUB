import 'package:flutter_test/flutter_test.dart';
import 'package:govihub/l10n/app_localizations.dart';
import 'package:govihub/routes/app_routes.dart';
import 'package:govihub/screen/farmer_dashboard.dart';
import 'package:govihub/services/market_price_service.dart';
import 'package:govihub/widgets/app_background.dart';
import 'package:govihub/widgets/farmer_welcome_banner.dart';
import 'package:material_ui/material_ui.dart';

Widget _dashboard({Locale locale = const Locale('en'), double textScale = 1}) =>
    MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      locale: locale,
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context)
            .copyWith(textScaler: TextScaler.linear(textScale)),
        child: child!,
      ),
      home: FarmerDashboard(
        farmerName: 'Nimal',
        requests: Stream.value(const []),
        marketPricesLoader: ({required refresh}) async =>
            const MarketPrices([], cached: false),
      ),
      routes: {
        AppRoutes.marketPrices: (_) =>
            const Scaffold(body: Text('Market route')),
        AppRoutes.addProduct: (_) => const Scaffold(body: Text('Add route')),
      },
    );

void main() {
  testWidgets(
    'dashboard keeps Quick Actions before prices and preserves routes',
    (tester) async {
      await tester.binding.setSurfaceSize(const Size(390, 920));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      await tester.pumpWidget(_dashboard());
      await tester.pumpAndSettle();
      expect(find.byType(AppBackground), findsOneWidget);
      expect(find.byType(FarmerWelcomeBanner), findsOneWidget);
      expect(find.text('Welcome, Nimal'), findsOneWidget);
      expect(
        tester.getTopLeft(find.text('Quick Actions')).dy,
        lessThan(tester.getTopLeft(find.text('Daily Market Prices')).dy),
      );
      expect(find.text('Prices Currently Unavailable'), findsOneWidget);
      await tester.tap(find.text('View All Prices'));
      await tester.pumpAndSettle();
      expect(find.text('Market route'), findsOneWidget);
      final navigator = tester.state<NavigatorState>(find.byType(Navigator));
      navigator.pop();
      await tester.pumpAndSettle();
      final quickAction = find.byIcon(Icons.add_box_rounded);
      expect(tester.getSize(quickAction).width, 28);
      await tester.tap(quickAction);
      await tester.pumpAndSettle();
      expect(find.text('Add route'), findsOneWidget);
    },
  );

  for (final language in ['en', 'si', 'ta']) {
    testWidgets('dashboard fits narrow screens and large text in $language', (
      tester,
    ) async {
      await tester.binding.setSurfaceSize(const Size(320, 720));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      await tester.pumpWidget(
        _dashboard(locale: Locale(language), textScale: 2),
      );
      await tester.pumpAndSettle();
      final context = tester.element(find.byType(FarmerDashboard));
      final l10n = AppLocalizations.of(context)!;
      expect(find.text(l10n.farmerDashboard), findsOneWidget);
      await tester.ensureVisible(find.text(l10n.recentRequests));
      await tester.pumpAndSettle();
      expect(find.text(l10n.noRequests), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }
}
