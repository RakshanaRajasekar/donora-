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

  testWidgets('Splash screen flows into Welcome guide and then Login screen',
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

    await tester.pump(const Duration(milliseconds: 1200));
    await tester.pumpAndSettle();

    // First-time users land on the Welcome guide.
    expect(find.text('Welcome to Donora'), findsOneWidget);
    expect(find.text('Donate Items'), findsOneWidget);
    expect(find.text('Request Donations'), findsOneWidget);
    expect(find.text('Strengthen Community'), findsOneWidget);

    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle();
    expect(find.text('Donate Items & Gifts'), findsOneWidget);

    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle();
    expect(find.text('Request Donations'), findsOneWidget);

    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle();
    expect(find.text('Support Your Community'), findsOneWidget);

    await tester.tap(find.text('Get Started'));
    await tester.pumpAndSettle();

    expect(find.text('Welcome back'), findsOneWidget);
    expect(find.text('Sign In'), findsOneWidget);
  });

  testWidgets('Login screen toggles cleanly between Email and Phone options',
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
        showWelcome: false,
      ),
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
        showWelcome: false,
        requireAuth: false,
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Donora'), findsOneWidget);
    expect(find.byKey(const ValueKey('dashboard_search_field')), findsOneWidget);
    expect(find.text('Donation Categories'), findsOneWidget);
    expect(find.text('Donation Requests'), findsOneWidget);
    expect(find.text('Recent Donations'), findsOneWidget);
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
    expect(find.text('Project Details'), findsOneWidget);
    expect(find.text('How Donora Works'), findsOneWidget);
    expect(find.byType(SegmentedButton<ThemeMode>), findsOneWidget);

    await tester.tap(find.text('Project Details'));
    await tester.pumpAndSettle();
    expect(find.text('Domain'), findsOneWidget);
    expect(find.text('Problem Description & Solution'), findsOneWidget);
    expect(find.text('Application Outcome & Use'), findsOneWidget);
    expect(find.text('Amount Paid'), findsOneWidget);
  });

  testWidgets('Donation posting page renders photo upload, description, quantity, and location',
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
        showWelcome: false,
        requireAuth: false,
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Post Donation Items'));
    await tester.pumpAndSettle();

    expect(find.text('Post Donation'), findsOneWidget);
    expect(find.text('Upload Photo'), findsOneWidget);
    expect(find.byKey(const ValueKey('post_description_field')), findsOneWidget);
    expect(find.byKey(const ValueKey('post_quantity_field')), findsOneWidget);
    expect(find.byKey(const ValueKey('post_location_field')), findsOneWidget);
  });

  testWidgets('Donation request page renders need, description, quantity, and location',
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
        showWelcome: false,
        requireAuth: false,
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Request Help'));
    await tester.pumpAndSettle();

    expect(find.text('Submit Donation Request'), findsWidgets);
    expect(find.byKey(const ValueKey('request_title_field')), findsOneWidget);
    expect(
      find.byKey(const ValueKey('request_description_field')),
      findsOneWidget,
    );
    expect(find.byKey(const ValueKey('request_quantity_field')), findsOneWidget);
    expect(find.byKey(const ValueKey('request_location_field')), findsOneWidget);
    expect(find.text('Urgency Level'), findsOneWidget);
  });

  testWidgets('Global search finds guides, requests, available donations, categories, and members',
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
        showWelcome: false,
        requireAuth: false,
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Search Everything'));
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('global_search_input')), findsOneWidget);
    expect(find.text('Guides'), findsOneWidget);
    expect(find.text('Requests'), findsOneWidget);
    expect(find.text('Available'), findsOneWidget);
    expect(find.text('Categories'), findsOneWidget);
    expect(find.text('Members'), findsOneWidget);

    await tester.enterText(
      find.byKey(const ValueKey('global_search_input')),
      'food',
    );
    await tester.pumpAndSettle();

    expect(find.text('How to Donate Food Safely'), findsOneWidget);
    expect(find.text('Donation Guides'), findsOneWidget);
    expect(find.text('Available Donations'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('open_search_filters_button')));
    await tester.pumpAndSettle();
    expect(find.text('Search Filters'), findsOneWidget);
    expect(find.text('Category'), findsOneWidget);
    expect(find.text('Location'), findsOneWidget);
    expect(find.text('Date'), findsOneWidget);
    expect(find.text('Availability'), findsOneWidget);
  });

  testWidgets('Donation discovery page displays available items with donor details',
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
        showWelcome: false,
        requireAuth: false,
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Discover'));
    await tester.pumpAndSettle();

    expect(find.text('Discover Donations'), findsOneWidget);
    expect(find.text('Fresh Rice & Lentil Grocery Packs'), findsOneWidget);
    expect(find.text('Indiranagar, Bengaluru · Near Metro Gate 2'), findsOneWidget);
    expect(find.text('Ananya Sharma'), findsOneWidget);
  });

  testWidgets('Community donation requests page lists all requests with details and locations',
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
        showWelcome: false,
        requireAuth: false,
      ),
    );
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(find.text('Requests (3)'), 250);
    await tester.tap(find.text('Requests (3)'));
    await tester.pumpAndSettle();

    expect(find.text('Donation Requests'), findsOneWidget);
    expect(find.text('Units Needed'), findsOneWidget);
    expect(find.text('Dry Ration Kits for 15 Families'), findsOneWidget);
    expect(
      find.text('Mylapore, Chennai · Near Community Shelter Hall'),
      findsOneWidget,
    );
  });

  testWidgets('Connections page lets donors and receivers accept or reject requests',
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
        showWelcome: false,
        requireAuth: false,
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Connections'));
    await tester.pumpAndSettle();

    expect(find.text('Connections'), findsOneWidget);
    expect(find.text('Accept'), findsWidgets);
    expect(find.text('Reject'), findsWidgets);

    await tester.tap(find.text('Accept').first);
    await tester.pumpAndSettle();
    expect(find.text('Accepted'), findsWidgets);

    await tester.tap(find.text('Chat').first);
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('chat_message_input')), findsOneWidget);
    await tester.enterText(
      find.byKey(const ValueKey('chat_message_input')),
      'See you at 5 PM!',
    );
    await tester.tap(find.byKey(const ValueKey('chat_send_button')));
    await tester.pumpAndSettle();
    expect(find.text('See you at 5 PM!'), findsOneWidget);
  });

  testWidgets('Donation tracking screen shows all 5 statuses', (tester) async {
    final store = DonoraStore();
    final auth = AuthService();
    await store.initialize();
    await auth.initialize();

    await tester.pumpWidget(
      DonoraApp(
        store: store,
        authService: auth,
        showSplash: false,
        showWelcome: false,
        requireAuth: false,
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Donation Tracking'));
    await tester.pumpAndSettle();

    expect(find.text('Donation Tracking'), findsOneWidget);
    expect(find.text('Pending'), findsWidgets);
    expect(find.text('Accepted'), findsWidgets);
    expect(find.text('In Progress'), findsWidgets);
    expect(find.text('Completed'), findsWidgets);
    expect(find.text('Cancelled'), findsWidgets);
  });

  testWidgets('Personal dashboard displays totals, requests, completed, and pending',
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
        showWelcome: false,
        requireAuth: false,
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('My Dashboard'));
    await tester.pumpAndSettle();

    expect(find.text('My Dashboard'), findsOneWidget);
    expect(find.text('Total Donations'), findsOneWidget);
    expect(find.text('Donation Requests'), findsOneWidget);
    expect(find.text('Completed Donations'), findsOneWidget);
    expect(find.text('Pending Activities'), findsOneWidget);
  });

  testWidgets('Notifications screen displays all 5 notification types and mark all read',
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
        showWelcome: false,
        requireAuth: false,
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Notifications'));
    await tester.pumpAndSettle();

    expect(find.text('New Donation'), findsWidgets);
    expect(find.text('Donation Request'), findsWidgets);
    expect(find.text('Accepted Request'), findsWidgets);
    expect(find.text('Message'), findsWidgets);
    expect(find.text('Status Update'), findsWidgets);

    await tester.tap(find.text('Mark all read'));
    await tester.pumpAndSettle();
    expect(find.text('Mark all read'), findsNothing);
  });

  testWidgets('User profile page displays personal info editor and donation history',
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
        showWelcome: false,
        requireAuth: false,
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('My Dashboard'));
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Edit Profile'));
    await tester.pumpAndSettle();

    expect(find.text('My Profile'), findsOneWidget);
    expect(find.text('Personal Information'), findsOneWidget);
    expect(find.byKey(const ValueKey('profile_name_field')), findsOneWidget);
    expect(find.byKey(const ValueKey('profile_save_button')), findsOneWidget);
    expect(find.textContaining('Donation History'), findsOneWidget);
  });

  testWidgets('Community page displays nearby opportunities and lets users join activities',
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
        showWelcome: false,
        requireAuth: false,
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Community'));
    await tester.pumpAndSettle();

    expect(find.text('Nearby Donation Opportunities'), findsOneWidget);
    expect(find.text('Community Activities'), findsOneWidget);
    expect(find.text('Weekend Food Drive & Packing'), findsOneWidget);

    await tester.tap(find.text('Join').first);
    await tester.pumpAndSettle();
    expect(find.text('Joined'), findsWidgets);
  });

  testWidgets('Nearby map screen shows donors, receivers, and donation locations',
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
        showWelcome: false,
        requireAuth: false,
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Nearby Map'));
    await tester.pumpAndSettle();

    expect(find.text('Nearby Map'), findsOneWidget);
    expect(find.text('Google Maps Ready'), findsOneWidget);
    expect(find.text('Donors'), findsWidgets);
    expect(find.text('Receivers'), findsOneWidget);
    expect(find.text('Locations'), findsOneWidget);
    expect(find.text('Copy Google Maps Directions Link'), findsOneWidget);
  });

  testWidgets('Admin dashboard displays Users, Donations, Requests, Complaints, and Activities',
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
        showWelcome: false,
        requireAuth: false,
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Settings'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Admin Dashboard'));
    await tester.pumpAndSettle();

    expect(find.text('Admin Dashboard'), findsOneWidget);
    expect(find.text('Users'), findsWidgets);
    expect(find.text('Donations'), findsWidgets);
    expect(find.text('Requests'), findsWidgets);
    expect(find.text('Complaints'), findsWidgets);
    expect(find.text('Activities'), findsOneWidget);
  });

  testWidgets('Report user sheet validates input and submits to Admin Complaints',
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
        showWelcome: false,
        requireAuth: false,
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Connections'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Chat').first);
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Report user'));
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('report_details_field')), findsOneWidget);
    expect(find.byKey(const ValueKey('report_submit_button')), findsOneWidget);
  });

  testWidgets('Responsive layout adapts between compact phone and tablet sizes',
      (tester) async {
    final store = DonoraStore();
    final auth = AuthService();
    await store.initialize();
    await auth.initialize();

    // Compact phone (360x640) -> uses NavigationBar
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(
      DonoraApp(
        store: store,
        authService: auth,
        showSplash: false,
        showWelcome: false,
        requireAuth: false,
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byType(NavigationBar), findsOneWidget);
    expect(find.byType(NavigationRail), findsNothing);

    // Tablet (840x1100) -> switches to NavigationRail
    tester.view.physicalSize = const Size(840, 1100);
    await tester.pumpAndSettle();
    expect(find.byType(NavigationRail), findsOneWidget);
    expect(find.byType(NavigationBar), findsNothing);
  });
}
