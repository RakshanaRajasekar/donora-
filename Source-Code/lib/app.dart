import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'core/constants.dart';
import 'providers/donora_store.dart';
import 'screens/auth/login_screen.dart';
import 'screens/campaigns/campaigns_screen.dart';
import 'screens/dashboard/dashboard_screen.dart';
import 'screens/donations/donations_screen.dart';
import 'screens/donors/donors_screen.dart';
import 'screens/insights/insights_screen.dart';
import 'screens/splash/splash_screen.dart';
import 'screens/welcome/welcome_screen.dart';
import 'services/auth_service.dart';
import 'theme/app_theme.dart';
import 'widgets/responsive_layout.dart';

class DonoraApp extends StatefulWidget {
  const DonoraApp({
    super.key,
    this.store,
    this.authService,
    this.showSplash = true,
    this.showWelcome,
    this.requireAuth = true,
  });

  final DonoraStore? store;
  final AuthService? authService;
  final bool showSplash;
  final bool? showWelcome;
  final bool requireAuth;

  @override
  State<DonoraApp> createState() => _DonoraAppState();
}

class _DonoraAppState extends State<DonoraApp> {
  late final DonoraStore _store;
  late final AuthService _auth;
  late final bool _ownsStore;
  late final bool _ownsAuth;
  late bool _splashComplete;
  bool _welcomeLoaded = false;
  bool _welcomePending = false;
  int _selectedIndex = 0;

  @override
  void initState() {
    super.initState();
    _ownsStore = widget.store == null;
    _ownsAuth = widget.authService == null;
    _store = widget.store ?? DonoraStore();
    _auth = widget.authService ?? AuthService();
    _splashComplete = !widget.showSplash;

    if (!_store.initialized) {
      _store.initialize();
    }
    if (!_auth.initialized) {
      _auth.initialize();
    }
    if (widget.showWelcome != null) {
      _welcomePending = widget.showWelcome!;
      _welcomeLoaded = true;
    } else {
      _loadWelcomeFlag();
    }
  }

  Future<void> _loadWelcomeFlag() async {
    final prefs = await SharedPreferences.getInstance();
    final seen = prefs.getBool(DonoraConstants.storageKeyWelcomeSeen) ?? false;
    if (!mounted) return;
    setState(() {
      _welcomePending = !seen;
      _welcomeLoaded = true;
    });
  }

  Future<void> _completeWelcome() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(DonoraConstants.storageKeyWelcomeSeen, true);
    if (!mounted) return;
    setState(() => _welcomePending = false);
  }

  @override
  void dispose() {
    if (_ownsStore) {
      _store.dispose();
    }
    if (_ownsAuth) {
      _auth.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Listenable.merge([_store, _auth]),
      builder: (context, _) {
        final ready = _store.initialized && _auth.initialized && _welcomeLoaded;
        final isAllowed = !widget.requireAuth || _auth.isAuthenticated;

        Widget activeScreen;
        if (!ready || !_splashComplete) {
          activeScreen = SplashScreen(
            key: const ValueKey('donora_splash'),
            isReady: ready,
            onFinished: () {
              if (mounted) setState(() => _splashComplete = true);
            },
          );
        } else if (_welcomePending) {
          activeScreen = WelcomeScreen(
            key: const ValueKey('donora_welcome'),
            onGetStarted: _completeWelcome,
          );
        } else if (!isAllowed) {
          activeScreen = LoginScreen(
            key: const ValueKey('donora_login'),
            authService: _auth,
          );
        } else {
          activeScreen = KeyedSubtree(
            key: const ValueKey('donora_home'),
            child: _buildHomeScaffold(),
          );
        }

        return MaterialApp(
          title: DonoraConstants.appName,
          debugShowCheckedModeBanner: false,
          theme: AppTheme.light,
          darkTheme: AppTheme.dark,
          themeMode: _store.settings.themeMode,
          home: AnimatedSwitcher(
            duration: const Duration(milliseconds: 480),
            switchInCurve: Curves.easeOutCubic,
            switchOutCurve: Curves.easeIn,
            child: activeScreen,
          ),
        );
      },
    );
  }

  Widget _buildHomeScaffold() {
    final useRail = !ResponsiveBreakpoints.isCompact(context);
    final stack = IndexedStack(
      index: _selectedIndex,
      children: [
        DashboardScreen(
          store: _store,
          authService: _auth,
          onNavigateTab: (index) => setState(() => _selectedIndex = index),
        ),
        DonationsScreen(store: _store),
        CampaignsScreen(store: _store),
        DonorsScreen(store: _store),
        InsightsScreen(
          store: _store,
          authService: _auth,
        ),
      ],
    );

    return Scaffold(
      body: useRail
          ? Row(
              children: [
                NavigationRail(
                  selectedIndex: _selectedIndex,
                  onDestinationSelected: (index) =>
                      setState(() => _selectedIndex = index),
                  labelType: NavigationRailLabelType.all,
                  destinations: const [
                    NavigationRailDestination(
                      icon: Icon(Icons.home_outlined),
                      selectedIcon: Icon(Icons.home),
                      label: Text('Home'),
                    ),
                    NavigationRailDestination(
                      icon: Icon(Icons.receipt_long_outlined),
                      selectedIcon: Icon(Icons.receipt_long),
                      label: Text('Donations'),
                    ),
                    NavigationRailDestination(
                      icon: Icon(Icons.campaign_outlined),
                      selectedIcon: Icon(Icons.campaign),
                      label: Text('Campaigns'),
                    ),
                    NavigationRailDestination(
                      icon: Icon(Icons.people_outline),
                      selectedIcon: Icon(Icons.people),
                      label: Text('Donors'),
                    ),
                    NavigationRailDestination(
                      icon: Icon(Icons.insights_outlined),
                      selectedIcon: Icon(Icons.insights),
                      label: Text('Insights'),
                    ),
                  ],
                ),
                const VerticalDivider(width: 1),
                Expanded(child: ResponsiveCenter(child: stack)),
              ],
            )
          : stack,
      bottomNavigationBar: useRail
          ? null
          : NavigationBar(
              selectedIndex: _selectedIndex,
              onDestinationSelected: (index) =>
                  setState(() => _selectedIndex = index),
              destinations: const [
                NavigationDestination(
                  icon: Icon(Icons.home_outlined),
                  selectedIcon: Icon(Icons.home),
                  label: 'Home',
                ),
                NavigationDestination(
                  icon: Icon(Icons.receipt_long_outlined),
                  selectedIcon: Icon(Icons.receipt_long),
                  label: 'Donations',
                ),
                NavigationDestination(
                  icon: Icon(Icons.campaign_outlined),
                  selectedIcon: Icon(Icons.campaign),
                  label: 'Campaigns',
                ),
                NavigationDestination(
                  icon: Icon(Icons.people_outline),
                  selectedIcon: Icon(Icons.people),
                  label: 'Donors',
                ),
                NavigationDestination(
                  icon: Icon(Icons.insights_outlined),
                  selectedIcon: Icon(Icons.insights),
                  label: 'Insights',
                ),
              ],
            ),
    );
  }
}
