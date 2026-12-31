import 'package:material_ui/material_ui.dart';

import '../../core/constants.dart';
import '../../core/formatters.dart';
import '../../providers/donora_store.dart';
import '../../routes/app_routes.dart';
import '../../theme/app_theme.dart';
import '../../widgets/campaign_card.dart';
import '../../widgets/donation_tile.dart';
import '../../widgets/monthly_trend_chart.dart';
import '../../widgets/progress_bar.dart';
import '../../widgets/stat_card.dart';
import '../campaigns/campaign_detail_screen.dart';
import '../donations/donation_detail_screen.dart';
import '../donations/donation_form_screen.dart';
import '../settings/settings_screen.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({
    super.key,
    required this.store,
    required this.onNavigateTab,
  });

  final DonoraStore store;
  final ValueChanged<int> onNavigateTab;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final settings = store.settings;
    final currency = settings.currencyCode;
    final monthRaised = store.raisedThisMonth();
    final monthGoal = settings.monthlyGoal > 0 ? settings.monthlyGoal : 1;
    final monthRatio = monthRaised / monthGoal;
    final activeCampaigns = store.campaigns
        .where((c) => c.status == CampaignStatus.active)
        .take(3)
        .toList();
    final recentDonations = store.donations.take(4).toList();
    final donorsMap = store.donorsById;
    final campaignsMap = store.campaignsById;

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(18, 14, 18, 28),
        children: [
          Row(
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [colors.primary, AppTheme.accentSlate],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Icon(Icons.volunteer_activism, color: Colors.white, size: 22),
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
                      settings.organizationName,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: colors.onSurfaceVariant,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                tooltip: 'Settings',
                onPressed: () => AppRoutes.push(
                  context,
                  SettingsScreen(store: store),
                ),
                icon: const Icon(Icons.settings_outlined),
              ),
            ],
          ),
          const SizedBox(height: 18),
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
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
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
                  DonoraFormatters.currency(store.totalRaised, currencyCode: currency),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 34,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.8,
                  ),
                ),
                const SizedBox(height: 16),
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
                const SizedBox(height: 18),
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
                        icon: const Icon(Icons.add_circle_outline, size: 19),
                        label: const Text(
                          'Record Donation',
                          style: TextStyle(fontWeight: FontWeight.w700),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    IconButton.filledTonal(
                      tooltip: 'View Insights',
                      onPressed: () => onNavigateTab(4),
                      style: IconButton.styleFrom(
                        backgroundColor: Colors.white.withValues(alpha: 0.18),
                        foregroundColor: Colors.white,
                        minimumSize: const Size(46, 46),
                      ),
                      icon: const Icon(Icons.insights_outlined),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: StatCard(
                  label: 'Active Donors',
                  value: '${store.donors.length}',
                  icon: Icons.people_outline,
                  subtitle: '${DonoraFormatters.percent(store.repeatDonorRate)} repeat',
                  accentColor: AppTheme.accentSlate,
                  onTap: () => onNavigateTab(3),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: StatCard(
                  label: 'Active Campaigns',
                  value: '${store.activeCampaignCount}',
                  icon: Icons.campaign_outlined,
                  subtitle: '${store.campaigns.length} total causes',
                  accentColor: colors.primary,
                  onTap: () => onNavigateTab(2),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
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
                  onTap: () => onNavigateTab(1),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: StatCard(
                  label: 'Average Gift',
                  value: DonoraFormatters.compactCurrency(
                    store.averageDonation,
                    currencyCode: currency,
                  ),
                  icon: Icons.trending_up_outlined,
                  subtitle: '${store.recurringDonationCount} recurring',
                  accentColor: AppTheme.accentAmber,
                  onTap: () => onNavigateTab(4),
                ),
              ),
            ],
          ),
          const SizedBox(height: 22),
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
                        onPressed: () => onNavigateTab(4),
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
          const SizedBox(height: 22),
          _SectionHeader(
            title: 'Featured Campaigns',
            actionLabel: 'See all',
            onAction: () => onNavigateTab(2),
          ),
          const SizedBox(height: 8),
          if (activeCampaigns.isEmpty)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Text(
                  'No active campaigns yet. Create one in the Campaigns tab.',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                ),
              ),
            )
          else
            for (final campaign in activeCampaigns) ...[
              CampaignCard(
                campaign: campaign,
                raisedAmount: store.campaignRaised(campaign.id),
                donorCount: store.campaignDonorCount(campaign.id),
                currencyCode: currency,
                compact: true,
                onTap: () => AppRoutes.push(
                  context,
                  CampaignDetailScreen(store: store, campaignId: campaign.id),
                ),
              ),
              const SizedBox(height: 10),
            ],
          const SizedBox(height: 14),
          _SectionHeader(
            title: 'Recent Donations',
            actionLabel: 'View ledger',
            onAction: () => onNavigateTab(1),
          ),
          const SizedBox(height: 8),
          if (recentDonations.isEmpty)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Text(
                  'No donations logged yet. Tap Record Donation to add the first gift.',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                ),
              ),
            )
          else
            for (final donation in recentDonations) ...[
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
        ],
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
