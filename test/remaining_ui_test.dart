import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:govihub/l10n/app_localizations.dart';
import 'package:govihub/l10n/app_localizations_en.dart';
import 'package:govihub/routes/app_routes.dart';
import 'package:govihub/screen/request_widgets.dart';
import 'package:govihub/services/product_service.dart';
import 'package:govihub/services/purchase_request_service.dart';
import 'package:govihub/screen/about_screen.dart';
import 'package:govihub/screen/help_support.dart';
import 'package:govihub/screen/language_settings_screen.dart';
import 'package:govihub/screen/profile_widgets.dart';
import 'package:govihub/screen/rate_farmer.dart';
import 'package:govihub/screen/request_notifications.dart';
import 'package:govihub/screen/settings_screen.dart';
import 'package:govihub/screen/trust_widgets.dart';
import 'package:govihub/services/language_service.dart';
import 'package:govihub/services/trust_service.dart';
import 'package:govihub/services/user_profile_service.dart';
import 'package:govihub/widgets/govihub_ui.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

final en = AppLocalizationsEn();
PurchaseRequest request(RequestStatus status) => PurchaseRequest(
  id: status.name,
  productId: 'crop',
  productName: 'Tomato',
  farmerUid: 'farmer',
  customerUid: 'customer',
  unit: ProductUnit.kg,
  quantityMilli: 2000,
  priceCents: 42500,
  message: '',
  status: status,
);

class Requests extends PurchaseRequestService {
  final calls = <RequestStatus>[];
  final processing = Completer<void>();
  @override
  Stream<PurchaseRequest?> watch(String id) =>
      Stream.value(request(RequestStatus.completed));
  @override
  String get uid => 'customer';
  @override
  Stream<List<PurchaseRequest>> watchMine({required bool farmer}) =>
      Stream.value([
        request(RequestStatus.pending),
        request(RequestStatus.accepted),
      ]);
  @override
  Future<void> transition(String id, RequestStatus target) {
    calls.add(target);
    return processing.future;
  }
}

class Notifications extends PurchaseRequestService {
  final writes = <String>[];
  @override
  Stream<List<RequestNotification>> watchNotifications() => Stream.value([
    RequestNotification(
      id: 'first',
      requestId: 'one',
      productName: 'Tomato',
      status: RequestStatus.pending,
      read: false,
      createdAt: DateTime.now(),
    ),
    const RequestNotification(
      id: 'second',
      requestId: 'two',
      productName: 'Carrot',
      status: RequestStatus.accepted,
      read: true,
    ),
  ]);

  @override
  Future<void> markRead(String id) async {
    writes.add(id);
    throw StateError('offline');
  }
}

class EmptyNotifications extends Notifications {
  @override
  Stream<List<RequestNotification>> watchNotifications() => Stream.value([]);
}

class Profiles implements UserProfileService {
  final values = <String>[];
  final lookedUp = <String>[];

  @override
  Stream<FarmerPublicProfile?> watchFarmer(String uid) {
    lookedUp.add(uid);
    return Stream.value(
      const FarmerPublicProfile(
        name: 'Public grower',
        district: 'Matale',
        description: '',
      ),
    );
  }

  @override
  Future<void> edit(
    UserProfile current, {
    required String fullName,
    required String phone,
    required String email,
    required String district,
    required String description,
  }) async {
    values.addAll([current.uid, fullName, phone, email, district, description]);
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class Trust extends TrustService {
  final calls = <int>[];
  @override
  String get currentUid => 'customer';
  @override
  Future<bool> review(
    PurchaseRequest request,
    int rating,
    String comment,
  ) async {
    calls.add(rating);
    return false;
  }
}

const farmerProfile = UserProfile(
  uid: 'farmer',
  role: UserRole.farmer,
  fullName: 'Test grower',
  phone: '0711234567',
  email: null,
  district: 'Matale',
);
const customerProfile = UserProfile(
  uid: 'customer',
  role: UserRole.customer,
  fullName: 'Test shopper',
  phone: null,
  email: 'user@example.test',
  district: null,
);

class Products implements ProductService {
  @override
  Stream<Product?> watchProduct(String id) => Stream.value(null);
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

Widget app(
  Widget home, {
  Map<String, WidgetBuilder> routes = const {},
  String language = 'en',
  double scale = 1,
}) => MaterialApp(
  home: home,
  routes: routes,
  locale: Locale(language),
  localizationsDelegates: AppLocalizations.localizationsDelegates,
  supportedLocales: AppLocalizations.supportedLocales,
  builder: (context, child) => MediaQuery(
    data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(scale)),
    child: child!,
  ),
);

void main() {
  testWidgets('customer request cards reuse a public farmer lookup', (
    tester,
  ) async {
    final profiles = Profiles();
    await tester.pumpWidget(
      app(
        RequestList(
          farmer: false,
          service: Requests(),
          products: Products(),
          publicProfiles: profiles,
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Public grower'), findsWidgets);
    await tester.tap(find.widgetWithText(ChoiceChip, en.accepted));
    await tester.pumpAndSettle();
    expect(find.text('Public grower'), findsOneWidget);
    expect(profiles.lookedUp, ['farmer']);
  });

  testWidgets('request list filters and opens the farmer detail route', (
    tester,
  ) async {
    await tester.pumpWidget(
      app(
        RequestList(farmer: true, service: Requests(), products: Products()),
        routes: {
          AppRoutes.farmerRequestDetails: (context) => Scaffold(
            body: Text(ModalRoute.of(context)!.settings.arguments! as String),
          ),
        },
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(ChoiceChip, en.accepted));
    await tester.pumpAndSettle();
    expect(find.text(en.markCompleted), findsOneWidget);
    expect(find.text(en.acceptRequest), findsNothing);
    await tester.tap(find.text(en.viewDetails));
    await tester.pumpAndSettle();
    expect(find.text('accepted'), findsOneWidget);
  });

  testWidgets('farmer actions confirm and block duplicate transitions', (
    tester,
  ) async {
    final service = Requests();
    await tester.pumpWidget(
      app(
        Scaffold(
          body: RequestActions(
            request: request(RequestStatus.pending),
            farmer: true,
            service: service,
          ),
        ),
      ),
    );
    expect(find.text(en.cancelRequest), findsNothing);
    await tester.tap(find.text(en.rejectRequest));
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text(en.confirmRequestAction), findsOneWidget);
    await tester.tap(
      find.descendant(
        of: find.byType(AlertDialog),
        matching: find.text(en.cancel),
      ),
    );
    await tester.pump(const Duration(milliseconds: 400));
    expect(service.calls, isEmpty);
    await tester.tap(find.text(en.acceptRequest));
    await tester.pump(const Duration(milliseconds: 400));
    await tester.tap(
      find.descendant(
        of: find.byType(AlertDialog),
        matching: find.widgetWithText(FilledButton, en.acceptRequest),
      ),
    );
    await tester.pump(const Duration(milliseconds: 400));
    expect(service.calls, [RequestStatus.accepted]);
    final accept = tester.widget<FilledButton>(
      find.widgetWithText(FilledButton, en.acceptRequest),
    );
    expect(accept.onPressed, isNull);
    service.processing.complete();
    await tester.pumpAndSettle();
  });

  testWidgets('customer can cancel pending but not accepted requests', (
    tester,
  ) async {
    final service = Requests();
    for (final status in [
      RequestStatus.pending,
      RequestStatus.accepted,
      RequestStatus.completed,
    ]) {
      await tester.pumpWidget(
        app(
          Scaffold(
            body: RequestActions(
              request: request(status),
              farmer: false,
              service: service,
            ),
          ),
        ),
      );
      expect(find.text(en.acceptRequest), findsNothing);
      expect(
        find.text(en.cancelRequest),
        status == RequestStatus.pending ? findsOneWidget : findsNothing,
      );
      expect(
        find.text(en.rateFarmer),
        status == RequestStatus.completed ? findsOneWidget : findsNothing,
      );
    }
  });

  testWidgets(
    'notifications filter unread and navigate despite mark-read failure',
    (tester) async {
      final service = Notifications();
      await tester.pumpWidget(
        app(
          RequestNotifications(farmer: false, service: service),
          routes: {
            AppRoutes.requestDetails: (context) => Scaffold(
              body: Text(ModalRoute.of(context)!.settings.arguments! as String),
            ),
          },
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text(en.todayGroup), findsOneWidget);
      expect(find.text(en.earlierGroup), findsOneWidget);
      await tester.tap(find.widgetWithText(ChoiceChip, en.unread));
      await tester.pumpAndSettle();
      expect(find.text('Carrot'), findsNothing);
      await tester.tap(find.text('Tomato'));
      await tester.pumpAndSettle();
      expect(find.text('one'), findsOneWidget);
      expect(service.writes, ['first']);
    },
  );

  testWidgets('reviews show a real average and expand a stored comment', (
    tester,
  ) async {
    await tester.pumpWidget(
      app(
        Scaffold(
          body: GoviHubScroll(
            children: [
              FarmerReviews(
                farmerUid: 'farmer',
                reviews: Stream.value([
                  const FarmerReview(rating: 5, comment: 'Fresh produce'),
                  const FarmerReview(rating: 3, comment: ''),
                ]),
              ),
            ],
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('4.0 / 5'), findsOneWidget);
    expect(find.text('Fresh produce'), findsNothing);
    await tester.tap(find.widgetWithText(ExpansionTile, en.starsLabelText(5)));
    await tester.pumpAndSettle();
    expect(find.text('Fresh produce'), findsOneWidget);
  });

  testWidgets('rating blocks pending requests and handles existing reviews', (
    tester,
  ) async {
    final service = Trust();
    await tester.pumpWidget(
      app(
        RateFarmerScreen(
          request: request(RequestStatus.pending),
          service: service,
        ),
      ),
    );
    expect(find.text(en.reviewUnavailable), findsOneWidget);
    await tester.pumpWidget(
      app(
        Scaffold(
          body: Builder(
            builder: (context) => TextButton(
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute<void>(
                  builder: (_) => RateFarmerScreen(
                    request: request(RequestStatus.completed),
                    service: service,
                    profiles: Stream.value(null),
                  ),
                ),
              ),
              child: const Text('Open rating'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Open rating'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip(en.ratingExcellent));
    await tester.pump();
    await tester.tap(find.text(en.submit));
    await tester.pumpAndSettle();
    expect(service.calls, [5]);
    expect(find.text(en.reviewExists), findsOneWidget);
  });

  for (final user in [farmerProfile, customerProfile]) {
    final farmer = user.role == UserRole.farmer;
    testWidgets(
      '${user.role.name} profile routes to prefilled edit with verified field read-only',
      (tester) async {
        await tester.pumpWidget(
          app(
            OwnProfile(
              farmer: farmer,
              onLogout: () async {},
              profiles: Stream.value(user),
              reviews: Stream.value([]),
            ),
            routes: {
              (farmer
                  ? AppRoutes.editFarmerProfile
                  : AppRoutes.editCustomerProfile): (context) => EditOwnProfile(
                profile:
                    ModalRoute.of(context)!.settings.arguments! as UserProfile,
              ),
            },
          ),
        );
        await tester.pumpAndSettle();
        expect(find.text(user.fullName), findsOneWidget);
        await tester.tap(find.text(en.editProfileTitle));
        await tester.pumpAndSettle();
        expect(find.text(user.fullName), findsOneWidget);
        final fields = tester
            .widgetList<EditableText>(find.byType(EditableText))
            .toList();
        expect(fields[farmer ? 2 : 1].readOnly, isTrue);
        await tester.enterText(
          find.byType(TextFormField).first,
          'Unsaved name',
        );
        await tester.pump();
        await tester.pageBack();
        await tester.pumpAndSettle();
        expect(find.text(en.discardProfileChanges), findsOneWidget);
        await tester.tap(find.text(en.leavePage));
        await tester.pumpAndSettle();
        expect(find.text(user.fullName), findsOneWidget);
      },
    );
  }

  testWidgets('settings opens FAQ and expands actual guidance', (tester) async {
    await tester.pumpWidget(
      app(
        SettingsScreen(onLogout: () async {}),
        routes: {AppRoutes.helpSupport: (_) => const HelpSupportScreen()},
      ),
    );
    await tester.tap(find.text(en.faq));
    await tester.pumpAndSettle();
    await tester.tap(find.text(en.accountSection));
    await tester.pumpAndSettle();
    expect(find.text(en.helpAccountGuide), findsOneWidget);
  });

  testWidgets('language selection saves the existing language preference', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(
      app(
        LanguageSettingsScreen(
          currentLocale: const Locale('en'),
          onLanguageChanged: (value) =>
              LanguageService.saveLanguage(value.languageCode),
        ),
      ),
    );
    await tester.tap(find.text('தமிழ்'));
    await tester.pumpAndSettle();
    expect(await LanguageService.getSavedLanguage(), const Locale('ta'));
  });

  for (final locale in AppLocalizations.supportedLocales) {
    testWidgets(
      'settings family fits a narrow viewport at large text in ${locale.languageCode}',
      (tester) async {
        await tester.binding.setSurfaceSize(const Size(320, 620));
        addTearDown(() => tester.binding.setSurfaceSize(null));
        for (final screen in [
          const HelpSupportScreen(),
          const AboutScreen(),
          LanguageSettingsScreen(
            currentLocale: locale,
            onLanguageChanged: (_) {},
          ),
        ]) {
          await tester.pumpWidget(
            app(screen, language: locale.languageCode, scale: 2),
          );
          await tester.pumpAndSettle();
          await tester.drag(
            find.byType(Scrollable).first,
            const Offset(0, -360),
          );
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull);
        }
      },
    );
  }

  testWidgets(
    'completed detail shows submitted and accepted stages with stored totals',
    (tester) async {
      await tester.pumpWidget(
        app(
          LiveRequestDetails(
            id: 'completed',
            farmer: true,
            service: Requests(),
            products: Products(),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text(en.requestSubmitted), findsOneWidget);
      expect(find.text(en.accepted), findsOneWidget);
      expect(find.text(en.completed), findsWidgets);
      expect(find.textContaining('850'), findsOneWidget);
      expect(find.text(en.markCompleted), findsNothing);
    },
  );

  testWidgets('empty reviews show no fabricated average', (tester) async {
    await tester.pumpWidget(
      app(
        Scaffold(
          body: FarmerReviews(farmerUid: 'farmer', reviews: Stream.value([])),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text(en.noReviews), findsOneWidget);
    expect(find.textContaining('/ 5'), findsNothing);
  });

  testWidgets('logout requires explicit confirmation', (tester) async {
    var calls = 0;
    await tester.pumpWidget(
      app(
        SettingsScreen(
          onLogout: () async {
            calls++;
          },
        ),
      ),
    );
    await tester.ensureVisible(find.text(en.logout));
    await tester.tap(find.text(en.logout));
    await tester.pumpAndSettle();
    expect(find.text(en.confirmLogout), findsOneWidget);
    await tester.tap(find.text(en.cancel));
    await tester.pumpAndSettle();
    expect(calls, 0);
    await tester.tap(find.text(en.logout));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, en.logout));
    await tester.pumpAndSettle();
    expect(calls, 1);
  });

  testWidgets('empty notification feed shows the localized notice', (
    tester,
  ) async {
    await tester.pumpWidget(
      app(RequestNotifications(farmer: true, service: EmptyNotifications())),
    );
    await tester.pumpAndSettle();
    expect(find.text(en.noNotifications), findsOneWidget);
  });

  testWidgets('report submission stays disabled for whitespace', (
    tester,
  ) async {
    await tester.pumpWidget(
      app(
        const Scaffold(
          body: ReportButton(targetType: 'product', targetId: 'crop'),
        ),
      ),
    );
    await tester.tap(find.text(en.reportProduct));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), '   ');
    await tester.pumpAndSettle();
    expect(
      tester
          .widget<FilledButton>(
            find.widgetWithText(FilledButton, en.submitReport),
          )
          .onPressed,
      isNull,
    );
  });

  testWidgets(
    'editing only the name sends all unchanged profile fields through',
    (tester) async {
      final profiles = Profiles();
      await tester.pumpWidget(
        app(
          Scaffold(
            body: Builder(
              builder: (context) => TextButton(
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute<void>(
                    builder: (_) => EditOwnProfile(
                      profile: farmerProfile,
                      description: 'Vegetable grower',
                      service: profiles,
                    ),
                  ),
                ),
                child: const Text('Edit fixture'),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('Edit fixture'));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byType(TextFormField).first,
        'Updated grower',
      );
      await tester.ensureVisible(find.text(en.save));
      await tester.tap(find.text(en.save));
      await tester.pumpAndSettle();
      expect(profiles.values, [
        'farmer',
        'Updated grower',
        '0711234567',
        '',
        'Matale',
        'Vegetable grower',
      ]);
      expect(find.text(en.savedProfile), findsOneWidget);
    },
  );
}
