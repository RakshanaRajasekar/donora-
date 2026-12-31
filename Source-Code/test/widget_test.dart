import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:donora/app.dart';
import 'package:donora/providers/donora_store.dart';
import 'package:donora/services/auth_service.dart';
import 'package:donora/widgets/donate_connect_logo.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('Splash screen displays Donate Connect branding and transitions to Login',
      (tester) async {
    final store = DonoraStore();
    final auth = AuthService();
    await store.initialize();
    await auth.initialize();

    await tester.pumpWidget(DonoraApp(store: store, authService: auth));
    await tester.pump(const Duration(milliseconds: 1200));

    expect(find.byType(DonateConnectLogo), findsOneWidget);
    expect(find.text('DONATE CONNECT'), findsOneWidget);
    expect(find.text('Donora'), findsOneWidget);
    expect(find.text('Track every gift. Amplify every cause.'), findsOneWidget);
    expect(find.text('Verified Receipts'), findsOneWidget);

    await tester.pump(const Duration(milliseconds: 1200));
    await tester.pumpAndSettle();

    expect(find.text('Welcome back'), findsOneWidget);
    expect(find.text('Sign In'), findsOneWidget);
    expect(find.text('Create account'), findsOneWidget);
  });

  testWidgets('Login screen toggles cleanly between Email and Phone options',
      (tester) async {
    final store = DonoraStore();
    final auth = AuthService();
    await store.initialize();
    await auth.initialize();

    await tester.pumpWidget(
      DonoraApp(store: store, authService: auth, showSplash: false),
    );
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('login_email_field')), findsOneWidget);
    await tester.tap(find.text('Phone'));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('login_phone_field')), findsOneWidget);
  });

  testWidgets('Donora app renders navigation and switches tabs when authenticated',
      (tester) async {
    final store = DonoraStore();
    final auth = AuthService();
    await store.initialize();
    await auth.initialize();

    await tester.pumpWidget(
      DonoraApp(
        store: store,
        authService: auth,
        showSplash: false,
        requireAuth: false,
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Donora'), findsOneWidget);
    expect(find.text('TOTAL VERIFIED RAISED'), findsOneWidget);
    expect(find.text('Home'), findsOneWidget);
    expect(find.text('Donations'), findsOneWidget);
    expect(find.text('Campaigns'), findsOneWidget);
    expect(find.text('Donors'), findsOneWidget);
    expect(find.text('Insights'), findsOneWidget);

    await tester.tap(find.text('Donations'));
    await tester.pumpAndSettle();
    expect(find.text('New Donation'), findsOneWidget);

    await tester.tap(find.text('Campaigns'));
    await tester.pumpAndSettle();
    expect(find.text('New Campaign'), findsOneWidget);

    await tester.tap(find.text('Donors'));
    await tester.pumpAndSettle();
    expect(find.text('Add Donor'), findsOneWidget);

    await tester.tap(find.text('Insights'));
    await tester.pumpAndSettle();
    expect(find.text('Distribution by Cause'), findsOneWidget);

    await tester.tap(find.byTooltip('Settings'));
    await tester.pumpAndSettle();
    expect(find.text('Theme Mode'), findsOneWidget);
    expect(find.byType(SegmentedButton<ThemeMode>), findsOneWidget);
  });
}
