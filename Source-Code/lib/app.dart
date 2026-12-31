import 'package:material_ui/material_ui.dart';

import 'core/constants.dart';
import 'providers/donora_store.dart';
import 'screens/campaigns/campaigns_screen.dart';
import 'screens/dashboard/dashboard_screen.dart';
import 'screens/donations/donations_screen.dart';
import 'screens/donors/donors_screen.dart';
import 'screens/insights/insights_screen.dart';
import 'screens/splash/splash_screen.dart';
import 'theme/app_theme.dart';

class DonoraApp extends StatefulWidget {
  const DonoraApp({
    super.key,
    this.store,
    this.showSplash = true,
  });

  final DonoraStore? store;
  final bool showSplash;

  @override
  State<DonoraApp> createState() => _DonoraAppState();
}

class _DonoraAppState extends State<DonoraApp> {
  late final DonoraStore _store;
  late final bool _ownsStore;
  late bool _splashComplete;
  int _selectedIndex = 0;

  @override
  void initState() {
    super.initState();
    _ownsStore = widget.store == null;
    _store = widget.store ?? DonoraStore();
    _splashComplete = !widget.showSplash;
    if (!_store.initialized) {
      _store.initialize();
    }
  }

  @override
  void dispose() {
    if (_ownsStore) {
      _store.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _store,
      builder: (context, _) {
        final showHome = _store.initialized && _splashComplete;

        final homeScaffold = Scaffold(
          body: IndexedStack(
            index: _selectedIndex,
            children: [
              DashboardScreen(
                store: _store,
                onNavigateTab: (index) => setState(() => _selectedIndex = index),
              ),
              DonationsScreen(store: _store),
              CampaignsScreen(store: _store),
              DonorsScreen(store: _store),
              InsightsScreen(store: _store),
            ],
          ),
          bottomNavigationBar: NavigationBar(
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

        return MaterialApp(
          title: DonoraConstants.appName,
          debugShowCheckedModeBanner: false,
          theme: AppTheme.light,
          darkTheme: AppTheme.dark,
          themeMode: _store.settings.themeMode,
          home: AnimatedSwitcher(
            duration: const Duration(milliseconds: 520),
            switchInCurve: Curves.easeOutCubic,
            switchOutCurve: Curves.easeIn,
            child: showHome
                ? KeyedSubtree(
                    key: const ValueKey('donora_home'),
                    child: homeScaffold,
                  )
                : SplashScreen(
                    key: const ValueKey('donora_splash'),
                    isReady: _store.initialized,
                    onFinished: () {
                      if (mounted) setState(() => _splashComplete = true);
                    },
                  ),
          ),
        );
      },
    );
  }
}
