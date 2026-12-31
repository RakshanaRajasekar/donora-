import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/formatters.dart';
import '../../providers/donora_store.dart';
import '../../routes/app_routes.dart';
import '../../services/auth_service.dart';
import '../../services/export_service.dart';
import '../../theme/app_theme.dart';
import '../../widgets/category_donut_chart.dart';
import '../../widgets/donor_tile.dart';
import '../../widgets/monthly_trend_chart.dart';
import '../../widgets/progress_bar.dart';
import '../../widgets/stat_card.dart';
import '../donors/donor_detail_screen.dart';
import '../settings/settings_screen.dart';

class InsightsScreen extends StatelessWidget {
  const InsightsScreen({
    super.key,
    required this.store,
    this.authService,
  });

  final DonoraStore store;
  final AuthService? authService;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final currency = store.settings.currencyCode;
    final monthly = store.monthlyTotals(months: 6);
    final categories = store.categoryTotals();
    final methodMap = store.paymentMethodTotals();
    final totalRaised = store.totalRaised;
    final leaders = store.topDonors(limit: 5);

    final sortedMethods = methodMap.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    return Scaffold(
      appBar: AppBar(
        title: const Text('Insights'),
        actions: [
          IconButton(
            tooltip: 'Export CSV',
            onPressed: () => _copyCsv(context),
            icon: const Icon(Icons.download_outlined),
          ),
          IconButton(
            tooltip: 'Settings',
            onPressed: () => AppRoutes.push(
              context,
              SettingsScreen(store: store, authService: authService),
            ),
            icon: const Icon(Icons.settings_outlined),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: [
          Row(
            children: [
              Expanded(
                child: StatCard(
                  label: 'Verified Total',
                  value: DonoraFormatters.compactCurrency(
                    totalRaised,
                    currencyCode: currency,
                  ),
                  icon: Icons.account_balance_wallet_outlined,
                  accentColor: colors.primary,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: StatCard(
                  label: 'Repeat Rate',
                  value: DonoraFormatters.percent(store.repeatDonorRate),
                  icon: Icons.autorenew_outlined,
                  subtitle: '${store.recurringDonationCount} recurring gifts',
                  accentColor: AppTheme.accentAmber,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: StatCard(
                  label: 'Average Gift',
                  value: DonoraFormatters.compactCurrency(
                    store.averageDonation,
                    currencyCode: currency,
                  ),
                  icon: Icons.bar_chart_outlined,
                  accentColor: AppTheme.accentSlate,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: StatCard(
                  label: 'Completed Gifts',
                  value: '${store.completedDonationCount}',
                  icon: Icons.verified_outlined,
                  subtitle: '${store.pendingDonationCount} pending',
                  accentColor: AppTheme.success,
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Monthly Giving (Last 6 Months)',
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 12),
                  MonthlyTrendChart(
                    entries: monthly,
                    currencyCode: currency,
                    height: 185,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Distribution by Cause',
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 14),
                  CategoryDonutChart(
                    totals: categories,
                    currencyCode: currency,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Payment Methods',
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 12),
                  if (sortedMethods.isEmpty)
                    Text(
                      'No payment data yet.',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: colors.onSurfaceVariant,
                      ),
                    )
                  else
                    for (final entry in sortedMethods) ...[
                      Row(
                        children: [
                          Icon(entry.key.icon, size: 18, color: colors.primary),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              entry.key.label,
                              style: theme.textTheme.bodyMedium?.copyWith(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                          Text(
                            DonoraFormatters.currency(
                              entry.value,
                              currencyCode: currency,
                            ),
                            style: theme.textTheme.labelLarge?.copyWith(
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      DonoraProgressBar(
                        value: totalRaised > 0 ? entry.value / totalRaised : 0,
                        height: 6,
                      ),
                      const SizedBox(height: 12),
                    ],
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),
          Text(
            'Top Supporters',
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 10),
          if (leaders.isEmpty)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: Text(
                  'No donors recorded yet.',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                ),
              ),
            )
          else
            for (var i = 0; i < leaders.length; i++) ...[
              DonorTile(
                donor: leaders[i],
                rank: i + 1,
                totalContributed: store.donorTotal(leaders[i].id),
                giftCount: store.donorGiftCount(leaders[i].id),
                currencyCode: currency,
                onTap: () => AppRoutes.push(
                  context,
                  DonorDetailScreen(store: store, donorId: leaders[i].id),
                ),
              ),
              const SizedBox(height: 10),
            ],
        ],
      ),
    );
  }

  Future<void> _copyCsv(BuildContext context) async {
    final csv = ExportService.buildDonationsCsv(
      donations: store.donations,
      donorsById: store.donorsById,
      campaignsById: store.campaignsById,
      currencyCode: store.settings.currencyCode,
    );
    await Clipboard.setData(ClipboardData(text: csv));
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Donations CSV copied to clipboard')),
    );
  }
}
