import 'package:material_ui/material_ui.dart';

import '../../core/constants.dart';
import '../../theme/app_theme.dart';
import '../../widgets/donate_connect_logo.dart';

class WelcomeScreen extends StatefulWidget {
  const WelcomeScreen({
    super.key,
    required this.onGetStarted,
    this.isReplay = false,
  });

  /// Called when the user finishes or skips the welcome guide.
  final VoidCallback onGetStarted;

  /// When true, displays a close button and treats completion as returning to the previous screen.
  final bool isReplay;

  @override
  State<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends State<WelcomeScreen> {
  final PageController _pageController = PageController();
  int _currentPage = 0;

  static const int _pageCount = 4;

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _goToNext() {
    if (_currentPage < _pageCount - 1) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 360),
        curve: Curves.easeOutCubic,
      );
    } else {
      widget.onGetStarted();
    }
  }

  void _goToPrevious() {
    if (_currentPage > 0) {
      _pageController.previousPage(
        duration: const Duration(milliseconds: 320),
        curve: Curves.easeOutCubic,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final isLastPage = _currentPage == _pageCount - 1;
    final accent = _accentForPage(_currentPage, colors.primary);

    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              accent.withValues(alpha: 0.12),
              theme.scaffoldBackgroundColor,
              theme.scaffoldBackgroundColor,
            ],
            stops: const [0.0, 0.36, 1.0],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 10, 12, 4),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        const DonateConnectLogo(size: 32, showGlow: false),
                        const SizedBox(width: 8),
                        Text(
                          DonoraConstants.appName,
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w800,
                            letterSpacing: -0.3,
                          ),
                        ),
                      ],
                    ),
                    TextButton(
                      onPressed: widget.onGetStarted,
                      child: Text(widget.isReplay ? 'Close' : 'Skip'),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: PageView(
                  controller: _pageController,
                  onPageChanged: (index) => setState(() => _currentPage = index),
                  children: [
                    _OverviewPage(
                      onJumpTo: (index) => _pageController.animateToPage(
                        index,
                        duration: const Duration(milliseconds: 360),
                        curve: Curves.easeOutCubic,
                      ),
                    ),
                    const _GuideSlidePage(
                      accentColor: AppTheme.seed,
                      badgeText: 'STEP 1 · GIVE',
                      icon: Icons.volunteer_activism_rounded,
                      title: 'Donate Items & Gifts',
                      subtitle:
                          'Share essentials like food kits, clothes, books, medical supplies, or direct funds with verified causes.',
                      steps: [
                        _GuideStep(
                          icon: Icons.search_rounded,
                          title: 'Browse verified campaigns',
                          description:
                              'Explore Food, Clothes, Books, Educational Materials, Household Items, Medical Supplies, and Others.',
                        ),
                        _GuideStep(
                          icon: Icons.inventory_2_outlined,
                          title: 'Log items or funds clearly',
                          description:
                              'Record value, payment method, dedication notes, one-time or recurring support, or anonymous giving.',
                        ),
                        _GuideStep(
                          icon: Icons.verified_outlined,
                          title: 'Receive instant digital receipts',
                          description:
                              'Every confirmed gift generates a formatted receipt with unique ID ready to save or share.',
                        ),
                      ],
                    ),
                    const _GuideSlidePage(
                      accentColor: AppTheme.accentAmber,
                      badgeText: 'STEP 2 · RECEIVE',
                      icon: Icons.campaign_rounded,
                      title: 'Request Donations',
                      subtitle:
                          'Need help for a family, school, or neighborhood drive? Launch a transparent appeal in seconds.',
                      steps: [
                        _GuideStep(
                          icon: Icons.add_box_outlined,
                          title: 'Create a campaign appeal',
                          description:
                              'Describe the items or support needed, select a category, and share the expected community impact.',
                        ),
                        _GuideStep(
                          icon: Icons.flag_outlined,
                          title: 'Set goals & mark urgent needs',
                          description:
                              'Define a clear target amount, start and end dates, and flag time-sensitive drives as Urgent.',
                        ),
                        _GuideStep(
                          icon: Icons.track_changes_outlined,
                          title: 'Track pledges in real time',
                          description:
                              'Follow live funding bars, donor counts, and mark campaigns Active, Paused, or Completed.',
                        ),
                      ],
                    ),
                    const _GuideSlidePage(
                      accentColor: AppTheme.accentSlate,
                      badgeText: 'STEP 3 · CONNECT',
                      icon: Icons.groups_rounded,
                      title: 'Support Your Community',
                      subtitle:
                          'Turn everyday kindness into lasting neighborhood impact by bringing donors and local causes together.',
                      steps: [
                        _GuideStep(
                          icon: Icons.handshake_outlined,
                          title: 'Build lasting supporter ties',
                          description:
                              'Keep organized donor profiles, preferred causes, contact details, and full giving histories.',
                        ),
                        _GuideStep(
                          icon: Icons.workspace_premium_outlined,
                          title: 'Celebrate giving tiers',
                          description:
                              'Automatically recognize Champions, Patrons, Supporters, and welcoming first-time New donors.',
                        ),
                        _GuideStep(
                          icon: Icons.insights_outlined,
                          title: 'Share transparent impact',
                          description:
                              'Explore monthly trends, cause distribution charts, and export CSV/JSON summaries anytime.',
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 22),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        for (var i = 0; i < _pageCount; i++)
                          AnimatedContainer(
                            duration: const Duration(milliseconds: 240),
                            margin: const EdgeInsets.symmetric(horizontal: 4),
                            width: _currentPage == i ? 26 : 8,
                            height: 8,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(999),
                              color: _currentPage == i
                                  ? accent
                                  : colors.outlineVariant.withValues(alpha: 0.7),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 18),
                    Row(
                      children: [
                        if (_currentPage > 0) ...[
                          OutlinedButton.icon(
                            onPressed: _goToPrevious,
                            style: OutlinedButton.styleFrom(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 14,
                              ),
                            ),
                            icon: const Icon(Icons.arrow_back_rounded, size: 18),
                            label: const Text('Back'),
                          ),
                          const SizedBox(width: 12),
                        ],
                        Expanded(
                          child: FilledButton.icon(
                            onPressed: _goToNext,
                            style: FilledButton.styleFrom(
                              backgroundColor: accent,
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(vertical: 15),
                            ),
                            icon: Icon(
                              isLastPage
                                  ? Icons.check_circle_outline
                                  : Icons.arrow_forward_rounded,
                              size: 20,
                            ),
                            label: Text(
                              isLastPage
                                  ? (widget.isReplay ? 'Done' : 'Get Started')
                                  : 'Next',
                              style: const TextStyle(
                                fontSize: 15.5,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Color _accentForPage(int page, Color primary) {
    return switch (page) {
      1 => AppTheme.seed,
      2 => AppTheme.accentAmber,
      3 => AppTheme.accentSlate,
      _ => primary,
    };
  }
}

class _OverviewPage extends StatelessWidget {
  const _OverviewPage({required this.onJumpTo});

  final ValueChanged<int> onJumpTo;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(22, 16, 22, 16),
      child: Column(
        children: [
          const SizedBox(height: 8),
          const DonateConnectLogo(size: 108, showGlow: true),
          const SizedBox(height: 22),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
            decoration: BoxDecoration(
              color: colors.primary.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(999),
            ),
            child: Text(
              'DONATE CONNECT GUIDE',
              style: TextStyle(
                color: colors.primary,
                fontSize: 11.5,
                fontWeight: FontWeight.w800,
                letterSpacing: 1.3,
              ),
            ),
          ),
          const SizedBox(height: 14),
          Text(
            'Welcome to ${DonoraConstants.appName}',
            textAlign: TextAlign.center,
            style: theme.textTheme.headlineMedium?.copyWith(
              fontWeight: FontWeight.w800,
              letterSpacing: -0.6,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            'One trusted space to donate items, request help when it matters, and strengthen your local community together.',
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: colors.onSurfaceVariant,
              height: 1.45,
            ),
          ),
          const SizedBox(height: 24),
          _OverviewPillarCard(
            icon: Icons.volunteer_activism_outlined,
            color: AppTheme.seed,
            title: 'Donate Items',
            subtitle: 'Share essentials or funds with verified receipts.',
            onTap: () => onJumpTo(1),
          ),
          const SizedBox(height: 12),
          _OverviewPillarCard(
            icon: Icons.campaign_outlined,
            color: AppTheme.accentAmber,
            title: 'Request Donations',
            subtitle: 'Launch transparent appeals and track goals live.',
            onTap: () => onJumpTo(2),
          ),
          const SizedBox(height: 12),
          _OverviewPillarCard(
            icon: Icons.groups_outlined,
            color: AppTheme.accentSlate,
            title: 'Strengthen Community',
            subtitle: 'Connect supporters, recognize tiers, and share impact.',
            onTap: () => onJumpTo(3),
          ),
        ],
      ),
    );
  }
}

class _OverviewPillarCard extends StatelessWidget {
  const _OverviewPillarCard({
    required this.icon,
    required this.color,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final Color color;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(icon, color: color, size: 24),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(
                Icons.arrow_forward_ios_rounded,
                size: 16,
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _GuideStep {
  const _GuideStep({
    required this.icon,
    required this.title,
    required this.description,
  });

  final IconData icon;
  final String title;
  final String description;
}

class _GuideSlidePage extends StatelessWidget {
  const _GuideSlidePage({
    required this.accentColor,
    required this.badgeText,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.steps,
  });

  final Color accentColor;
  final String badgeText;
  final IconData icon;
  final String title;
  final String subtitle;
  final List<_GuideStep> steps;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(22, 16, 22, 16),
      child: Column(
        children: [
          Container(
            width: 96,
            height: 96,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  accentColor,
                  Color.lerp(accentColor, Colors.black, 0.22)!,
                ],
              ),
              borderRadius: BorderRadius.circular(28),
              boxShadow: [
                BoxShadow(
                  color: accentColor.withValues(alpha: 0.28),
                  blurRadius: 20,
                  offset: const Offset(0, 10),
                ),
              ],
            ),
            child: Icon(icon, color: Colors.white, size: 46),
          ),
          const SizedBox(height: 20),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
            decoration: BoxDecoration(
              color: accentColor.withValues(alpha: 0.13),
              borderRadius: BorderRadius.circular(999),
            ),
            child: Text(
              badgeText,
              style: TextStyle(
                color: accentColor,
                fontSize: 11.5,
                fontWeight: FontWeight.w800,
                letterSpacing: 1.2,
              ),
            ),
          ),
          const SizedBox(height: 12),
          Text(
            title,
            textAlign: TextAlign.center,
            style: theme.textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.w800,
              letterSpacing: -0.4,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            subtitle,
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: colors.onSurfaceVariant,
              height: 1.45,
            ),
          ),
          const SizedBox(height: 22),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  for (var i = 0; i < steps.length; i++) ...[
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            color: accentColor.withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Icon(steps[i].icon, color: accentColor, size: 20),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                steps[i].title,
                                style: theme.textTheme.titleSmall?.copyWith(
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              const SizedBox(height: 3),
                              Text(
                                steps[i].description,
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: colors.onSurfaceVariant,
                                  height: 1.38,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    if (i != steps.length - 1) const Divider(height: 24),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
