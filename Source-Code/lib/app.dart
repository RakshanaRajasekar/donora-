import 'package:material_ui/material_ui.dart';

import 'core/constants.dart';
import 'providers/donora_store.dart';
import 'screens/campaigns/campaigns_screen.dart';
import 'screens/dashboard/dashboard_screen.dart';
import 'screens/donations/donations_screen.dart';
import 'screens/donors/donors_screen.dart';
import 'screens/insights/insights_screen.dart';
import 'theme/app_theme.dart';

class DonoraApp extends StatefulWidget {
  const DonoraApp({super.key, this.store});

  final DonoraStore? store;

  @override
  State<DonoraApp> createState() => _DonoraAppState();
}

class _DonoraAppState extends State<DonoraApp> {
  late final DonoraStore _store;
  late final bool _ownsStore;
  int _selectedIndex = 0;

  @override
  void initState() {
    super.initState();
    _ownsStore = widget.store == null;
    _store = widget.store ?? DonoraStore();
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
        final pages = <Widget>[
          DashboardScreen(
            store: _store,
            onNavigateTab: (index) => setState(() => _selectedIndex = index),
          ),
          DonationsScreen(store: _store),
          CampaignsScreen(store: _store),
          DonorsScreen(store: _store),
          InsightsScreen(store: _store),
        ];

        return MaterialApp(
          title: DonoraConstants.appName,
          debugShowCheckedModeBanner: false,
          theme: AppTheme.light,
          darkTheme: AppTheme.dark,
          themeMode: _store.settings.themeMode,
          home: !_store.initialized
              ? const _SplashScreen()
              : Scaffold(
                  body: IndexedStack(
                    index: _selectedIndex,
                    children: pages,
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
                ),
        );
      },
    );
  }
}

class _SplashScreen extends StatelessWidget {
  const _SplashScreen();

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 68,
              height: 68,
              decoration: BoxDecoration(
                color: colors.primary,
                borderRadius: BorderRadius.circular(20),
              ),
              child: const Icon(
                Icons.volunteer_activism,
                color: Colors.white,
                size: 36,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              DonoraConstants.appName,
              style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.5,
                  ),
            ),
            const SizedBox(height: 6),
            Text(
              DonoraConstants.appTagline,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
            ),
            const SizedBox(height: 24),
            const CircularProgressIndicator(),
          ],
        ),
      ),
    );
  }
}
