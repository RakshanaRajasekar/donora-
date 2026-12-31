import 'package:material_ui/material_ui.dart';

import '../../core/constants.dart';
import '../../core/formatters.dart';
import '../../models/campaign.dart';
import '../../providers/donora_store.dart';
import '../../routes/app_routes.dart';
import '../../services/auth_service.dart';
import '../../theme/app_theme.dart';
import '../../widgets/donate_connect_logo.dart';
import '../../widgets/donation_tile.dart';
import '../../widgets/monthly_trend_chart.dart';
import '../../widgets/progress_bar.dart';
import '../../widgets/stat_card.dart';
import '../../widgets/status_badge.dart';
import '../campaigns/campaign_detail_screen.dart';
import '../community/community_screen.dart';
import '../connections/connections_screen.dart';
import '../discovery/donation_discovery_screen.dart';
import '../donations/donation_detail_screen.dart';
import '../donations/donation_form_screen.dart';
import '../map/nearby_map_screen.dart';
import '../notifications/notifications_screen.dart';
import '../posts/donation_post_screen.dart';
import '../posts/donation_posts_feed_screen.dart';
import '../project/project_details_screen.dart';
import '../requests/donation_request_screen.dart';
import '../requests/donation_requests_feed_screen.dart';
import '../search/global_search_screen.dart';
import '../settings/settings_screen.dart';
import '../tracking/donation_tracking_screen.dart';
import 'personal_dashboard_screen.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({
    super.key,
    required this.store,
    required this.onNavigateTab,
    this.authService,
  });

  final DonoraStore store;
  final AuthService? authService;
  final ValueChanged<int> onNavigateTab;

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  final TextEditingController _searchController = TextEditingController();
  CampaignCategory? _selectedCategory;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final store = widget.store;
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final settings = store.settings;
    final currency = settings.currencyCode;
    final monthRaised = store.raisedThisMonth();
    final monthGoal = settings.monthlyGoal > 0 ? settings.monthlyGoal : 1;
    final monthRatio = monthRaised / monthGoal;
    final donorsMap = store.donorsById;
    final campaignsMap = store.campaignsById;
    final userName = widget.authService?.currentUser?.fullName;
    final query = _searchController.text.trim().toLowerCase();

    // Count active donation requests per category for the category strip.
    final requestCountByCategory = <CampaignCategory, int>{};
    for (final c in store.campaigns) {
      if (c.status == CampaignStatus.active) {
        requestCountByCategory[c.category] =
            (requestCountByCategory[c.category] ?? 0) + 1;
      }
    }

    // Filtered donation requests (urgent active requests first).
    final filteredRequests = store.campaigns.where((c) {
      if (c.status != CampaignStatus.active) return false;
      if (_selectedCategory != null && c.category != _selectedCategory) {
        return false;
      }
      if (query.isEmpty) return true;
      return c.title.toLowerCase().contains(query) ||
          c.description.toLowerCase().contains(query) ||
          c.category.label.toLowerCase().contains(query);
    }).toList()
      ..sort((a, b) {
        if (a.isUrgent != b.isUrgent) return a.isUrgent ? -1 : 1;
        return a.endDate.compareTo(b.endDate);
      });

    // Filtered recent donations.
    final filteredDonations = store.donations.where((d) {
      final campaign = campaignsMap[d.campaignId];
      if (_selectedCategory != null &&
          campaign?.category != _selectedCategory) {
        return false;
      }
      if (query.isEmpty) return true;
      final donorName = (donorsMap[d.donorId]?.name ?? '').toLowerCase();
      final campaignTitle = (campaign?.title ?? '').toLowerCase();
      final categoryLabel = (campaign?.category.label ?? '').toLowerCase();
      return donorName.contains(query) ||
          campaignTitle.contains(query) ||
          categoryLabel.contains(query) ||
          d.receiptNumber.toLowerCase().contains(query);
    }).toList();

    final hasFilter = query.isNotEmpty || _selectedCategory != null;
    final visibleRequests =
        hasFilter ? filteredRequests : filteredRequests.take(4).toList();
    final visibleDonations =
        hasFilter ? filteredDonations : filteredDonations.take(4).toList();

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(18, 14, 18, 28),
        children: [
          // Branded Header
          Row(
            children: [
              const DonateConnectLogo(
                size: 44,
                showGlow: false,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      DonoraConstants.appName,
                      style: theme.textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.5,
                      ),
                    ),
                    Text(
                      userName != null && userName.isNotEmpty
                          ? 'Hello, ${userName.split(' ').first}'
                          : settings.organizationName,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: colors.onSurfaceVariant,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                tooltip: 'Nearby Map',
                onPressed: () => AppRoutes.push(
                  context,
                  const NearbyMapScreen(),
                ),
                icon: const Icon(Icons.map_outlined),
              ),
              IconButton(
                tooltip: 'Community',
                onPressed: () => AppRoutes.push(
                  context,
                  CommunityScreen(
                    store: store,
                    userName: userName,
                  ),
                ),
                icon: const Icon(Icons.groups_outlined),
              ),
              IconButton(
                tooltip: 'Notifications',
                onPressed: () => AppRoutes.push(
                  context,
                  NotificationsScreen(store: store),
                ),
                icon: Badge(
                  isLabelVisible: store.unreadNotificationCount > 0,
                  label: Text('${store.unreadNotificationCount}'),
                  child: const Icon(Icons.notifications_outlined),
                ),
              ),
              IconButton(
                tooltip: 'My Dashboard',
                onPressed: () => AppRoutes.push(
                  context,
                  PersonalDashboardScreen(
                    store: store,
                    authService: widget.authService,
                    userName: userName,
                  ),
                ),
                icon: const Icon(Icons.person_outline_rounded),
              ),
              IconButton(
                tooltip: 'Donation Tracking',
                onPressed: () => AppRoutes.push(
                  context,
                  DonationTrackingScreen(store: store),
                ),
                icon: const Icon(Icons.local_shipping_outlined),
              ),
              IconButton(
                tooltip: 'Connections',
                onPressed: () => AppRoutes.push(
                  context,
                  ConnectionsScreen(
                    store: store,
                    currentUserName: userName,
                  ),
                ),
                icon: const Icon(Icons.handshake_outlined),
              ),
              IconButton(
                tooltip: 'Search Everything',
                onPressed: () => AppRoutes.push(
                  context,
                  GlobalSearchScreen(
                    store: store,
                    initialQuery: _searchController.text.trim(),
                    userName: userName,
                  ),
                ),
                icon: const Icon(Icons.search_rounded),
              ),
              IconButton(
                tooltip: 'Project Details',
                onPressed: () => AppRoutes.push(
                  context,
                  ProjectDetailsScreen(store: store),
                ),
                icon: const Icon(Icons.info_outline_rounded),
              ),
              IconButton(
                tooltip: 'Settings',
                onPressed: () => AppRoutes.push(
                  context,
                  SettingsScreen(
                    store: store,
                    authService: widget.authService,
                  ),
                ),
                icon: const Icon(Icons.settings_outlined),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Live Search Bar
          TextField(
            key: const ValueKey('dashboard_search_field'),
            controller: _searchController,
            onChanged: (_) => setState(() {}),
            decoration: InputDecoration(
              hintText: 'Search guides, requests, donations, categories, members...',
              prefixIcon: const Icon(Icons.search_rounded),
              suffixIcon: _searchController.text.isEmpty
                  ? IconButton(
                      tooltip: 'Open full search',
                      icon: const Icon(Icons.tune_rounded),
                      onPressed: () => AppRoutes.push(
                        context,
                        GlobalSearchScreen(
                          store: store,
                          userName: userName,
                        ),
                      ),
                    )
                  : IconButton(
                      tooltip: 'Clear search',
                      icon: const Icon(Icons.close_rounded),
                      onPressed: () {
                        _searchController.clear();
                        setState(() {});
                      },
                    ),
            ),
          ),
          const SizedBox(height: 16),

          // Hero Impact Summary Card
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  colors.primary,
                  Color.lerp(colors.primary, AppTheme.accentSlate, 0.55)!,
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(24),
              boxShadow: [
                BoxShadow(
                  color: colors.primary.withValues(alpha: 0.25),
                  blurRadius: 18,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'TOTAL VERIFIED RAISED',
                      style: TextStyle(
                        color: Colors.white70,
                        fontSize: 11.5,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.8,
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.16),
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        '${store.completedDonationCount} gifts',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 11.5,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  DonoraFormatters.currency(
                    store.totalRaised,
                    currencyCode: currency,
                  ),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 32,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.8,
                  ),
                ),
                const SizedBox(height: 14),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'This month: ${DonoraFormatters.currency(monthRaised, currencyCode: currency)}',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Text(
                      '${DonoraFormatters.percent(monthRatio)} of ${DonoraFormatters.compactCurrency(settings.monthlyGoal, currencyCode: currency)}',
                      style: const TextStyle(
                        color: Colors.white70,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                DonoraProgressBar(
                  value: monthRatio,
                  height: 7,
                  color: Colors.white,
                  backgroundColor: Colors.white.withValues(alpha: 0.24),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: FilledButton.icon(
                        onPressed: () => AppRoutes.pushModal(
                          context,
                          DonationFormScreen(store: store),
                        ),
                        style: FilledButton.styleFrom(
                          backgroundColor: Colors.white,
                          foregroundColor: colors.primary,
                          padding: const EdgeInsets.symmetric(vertical: 12),
                        ),
                        icon: const Icon(Icons.volunteer_activism_outlined, size: 18),
                        label: const Text(
                          'Donate Now',
                          style: TextStyle(fontWeight: FontWeight.w700),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () => AppRoutes.pushModal(
                          context,
                          DonationRequestScreen(
                            store: store,
                            requesterName: userName,
                          ),
                        ),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: Colors.white,
                          side: BorderSide(
                            color: Colors.white.withValues(alpha: 0.5),
                          ),
                          padding: const EdgeInsets.symmetric(vertical: 12),
                        ),
                        icon: const Icon(Icons.campaign_outlined, size: 18),
                        label: const Text(
                          'Request Help',
                          style: TextStyle(fontWeight: FontWeight.w700),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Quick Post Item Banner
          Card(
            child: InkWell(
              borderRadius: BorderRadius.circular(20),
              onTap: () => AppRoutes.pushModal(
                context,
                DonationPostScreen(
                  store: store,
                  postedByName: userName,
                ),
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: colors.primary.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Icon(
                        Icons.add_a_photo_outlined,
                        color: colors.primary,
                        size: 22,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Post Donation Items',
                            style: theme.textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          Text(
                            'Upload photos, quantity & pickup location',
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: colors.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                    TextButton(
                      onPressed: () => AppRoutes.push(
                        context,
                        DonationDiscoveryScreen(
                          store: store,
                          postedByName: userName,
                        ),
                      ),
                      child: const Text('Discover'),
                    ),
                    TextButton(
                      onPressed: () => AppRoutes.push(
                        context,
                        DonationPostsFeedScreen(
                          store: store,
                          postedByName: userName,
                        ),
                      ),
                      child: Text('Feed (${store.donationPosts.length})'),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 18),

          // Donation Categories Strip
          _SectionHeader(
            title: 'Donation Categories',
            actionLabel: _selectedCategory == null ? 'All causes' : 'Clear filter',
            onAction: () {
              if (_selectedCategory != null) {
                setState(() => _selectedCategory = null);
              } else {
                widget.onNavigateTab(2);
              }
            },
          ),
          const SizedBox(height: 10),
          SizedBox(
            height: 112,
            child: ListView(
              scrollDirection: Axis.horizontal,
              children: [
                _CategoryTile(
                  label: 'All',
                  icon: Icons.apps_rounded,
                  color: colors.primary,
                  count: store.activeCampaignCount,
                  selected: _selectedCategory == null,
                  onTap: () => setState(() => _selectedCategory = null),
                ),
                for (final category in CampaignCategory.values)
                  _CategoryTile(
                    label: category.label,
                    icon: category.icon,
                    color: category.color,
                    count: requestCountByCategory[category] ?? 0,
                    selected: _selectedCategory == category,
                    onTap: () => setState(() {
                      _selectedCategory =
                          _selectedCategory == category ? null : category;
                    }),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 22),

          // Donation Requests Section
          _SectionHeader(
            title: 'Donation Requests',
            actionLabel: 'Requests (${store.donationRequests.length})',
            onAction: () => AppRoutes.push(
              context,
              DonationRequestsFeedScreen(
                store: store,
                requesterName: userName,
              ),
            ),
          ),
          const SizedBox(height: 8),
          if (visibleRequests.isEmpty)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  children: [
                    Icon(
                      Icons.campaign_outlined,
                      size: 32,
                      color: colors.onSurfaceVariant,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      hasFilter
                          ? 'No donation requests match your filter.'
                          : 'No active donation requests yet.',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: colors.onSurfaceVariant,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            )
          else
            for (final request in visibleRequests) ...[
              _DonationRequestCard(
                campaign: request,
                raisedAmount: store.campaignRaised(request.id),
                donorCount: store.campaignDonorCount(request.id),
                currencyCode: currency,
                onTap: () => AppRoutes.push(
                  context,
                  CampaignDetailScreen(store: store, campaignId: request.id),
                ),
                onDonate: () => AppRoutes.pushModal(
                  context,
                  DonationFormScreen(
                    store: store,
                    preselectedCampaignId: request.id,
                  ),
                ),
              ),
              const SizedBox(height: 10),
            ],
          const SizedBox(height: 18),

          // Recent Donations Section
          _SectionHeader(
            title: 'Recent Donations',
            actionLabel: 'View ledger',
            onAction: () => widget.onNavigateTab(1),
          ),
          const SizedBox(height: 8),
          if (visibleDonations.isEmpty)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  children: [
                    Icon(
                      Icons.receipt_long_outlined,
                      size: 32,
                      color: colors.onSurfaceVariant,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      hasFilter
                          ? 'No recent donations match your filter.'
                          : 'No donations logged yet. Tap Donate Now to add the first gift.',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: colors.onSurfaceVariant,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            )
          else
            for (final donation in visibleDonations) ...[
              DonationTile(
                donation: donation,
                donor: donorsMap[donation.donorId],
                campaign: campaignsMap[donation.campaignId],
                currencyCode: currency,
                onTap: () => AppRoutes.push(
                  context,
                  DonationDetailScreen(store: store, donationId: donation.id),
                ),
              ),
              const SizedBox(height: 10),
            ],
          const SizedBox(height: 18),

          // Community Snapshot KPIs
          Text(
            'Community Snapshot',
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: StatCard(
                  label: 'Active Donors',
                  value: '${store.donors.length}',
                  icon: Icons.people_outline,
                  subtitle:
                      '${DonoraFormatters.percent(store.repeatDonorRate)} repeat',
                  accentColor: AppTheme.accentSlate,
                  onTap: () => widget.onNavigateTab(3),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: StatCard(
                  label: 'Pending Pledges',
                  value: DonoraFormatters.compactCurrency(
                    store.totalPending,
                    currencyCode: currency,
                  ),
                  icon: Icons.schedule_outlined,
                  subtitle: '${store.pendingDonationCount} awaiting',
                  accentColor: AppTheme.warning,
                  onTap: () => widget.onNavigateTab(1),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // 6-Month Giving Trend Chart
          Card(
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        '6-Month Giving Trend',
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      TextButton(
                        onPressed: () => widget.onNavigateTab(4),
                        child: const Text('Details'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  MonthlyTrendChart(
                    entries: store.monthlyTotals(months: 6),
                    currencyCode: currency,
                    height: 164,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _CategoryTile extends StatelessWidget {
  const _CategoryTile({
    required this.label,
    required this.icon,
    required this.color,
    required this.count,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final Color color;
  final int count;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Padding(
      padding: const EdgeInsets.only(right: 10),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          width: 108,
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
          decoration: BoxDecoration(
            color: selected
                ? color.withValues(alpha: 0.16)
                : theme.cardTheme.color ?? colors.surface,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: selected
                  ? color
                  : colors.outlineVariant.withValues(alpha: 0.55),
              width: selected ? 1.8 : 1,
            ),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: selected
                      ? color
                      : color.withValues(alpha: 0.14),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  icon,
                  size: 18,
                  color: selected ? Colors.white : color,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                label,
                style: theme.textTheme.labelSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: selected ? color : colors.onSurface,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
              ),
              Text(
                '$count active',
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w600,
                  color: colors.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DonationRequestCard extends StatelessWidget {
  const _DonationRequestCard({
    required this.campaign,
    required this.raisedAmount,
    required this.donorCount,
    required this.currencyCode,
    required this.onTap,
    required this.onDonate,
  });

  final Campaign campaign;
  final double raisedAmount;
  final int donorCount;
  final String currencyCode;
  final VoidCallback onTap;
  final VoidCallback onDonate;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final catColor = campaign.category.color;
    final ratio =
        campaign.goalAmount > 0 ? raisedAmount / campaign.goalAmount : 0.0;

    return Card(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Padding(
          padding: const EdgeInsets.all(15),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(9),
                    decoration: BoxDecoration(
                      color: catColor.withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(
                      campaign.category.icon,
                      size: 19,
                      color: catColor,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          campaign.category.label,
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: catColor,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        Text(
                          campaign.title,
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                  if (campaign.isUrgent)
                    const StatusBadge(
                      label: 'Urgent',
                      color: AppTheme.danger,
                    ),
                ],
              ),
              if (campaign.description.isNotEmpty) ...[
                const SizedBox(height: 8),
                Text(
                  campaign.description,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: colors.onSurfaceVariant,
                    height: 1.35,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  RichText(
                    text: TextSpan(
                      style: theme.textTheme.bodySmall,
                      children: [
                        TextSpan(
                          text: DonoraFormatters.currency(
                            raisedAmount,
                            currencyCode: currencyCode,
                          ),
                          style: const TextStyle(fontWeight: FontWeight.w800),
                        ),
                        TextSpan(
                          text:
                              ' / ${DonoraFormatters.currency(campaign.goalAmount, currencyCode: currencyCode)}',
                          style: TextStyle(color: colors.onSurfaceVariant),
                        ),
                      ],
                    ),
                  ),
                  Text(
                    DonoraFormatters.percent(ratio),
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: catColor,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              DonoraProgressBar(
                value: ratio,
                color: catColor,
                height: 7,
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Icon(
                    Icons.people_outline,
                    size: 14,
                    color: colors.onSurfaceVariant,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    '$donorCount donors · ${DonoraFormatters.daysRemaining(campaign.endDate)}',
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: colors.onSurfaceVariant,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const Spacer(),
                  FilledButton.tonal(
                    onPressed: onDonate,
                    style: FilledButton.styleFrom(
                      backgroundColor: catColor.withValues(alpha: 0.14),
                      foregroundColor: catColor,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 6,
                      ),
                      minimumSize: const Size(0, 32),
                    ),
                    child: const Text(
                      'Donate',
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({
    required this.title,
    required this.actionLabel,
    required this.onAction,
  });

  final String title;
  final String actionLabel;
  final VoidCallback onAction;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          title,
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w800,
              ),
        ),
        TextButton(
          onPressed: onAction,
          child: Text(actionLabel),
        ),
      ],
    );
  }
}
