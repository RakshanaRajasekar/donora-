import 'package:material_ui/material_ui.dart';

import '../../core/constants.dart';
import '../../core/formatters.dart';
import '../../providers/donora_store.dart';
import '../../routes/app_routes.dart';
import '../../theme/app_theme.dart';
import '../../widgets/donation_tile.dart';
import '../../widgets/progress_bar.dart';
import '../../widgets/status_badge.dart';
import '../donations/donation_detail_screen.dart';
import '../donations/donation_form_screen.dart';
import 'campaign_form_screen.dart';

class CampaignDetailScreen extends StatelessWidget {
  const CampaignDetailScreen({
    super.key,
    required this.store,
    required this.campaignId,
  });

  final DonoraStore store;
  final String campaignId;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: store,
      builder: (context, _) {
        final campaign = store.findCampaign(campaignId);
        if (campaign == null) {
          return Scaffold(
            appBar: AppBar(title: const Text('Campaign')),
            body: const Center(child: Text('This campaign was removed.')),
          );
        }

        final theme = Theme.of(context);
        final colors = theme.colorScheme;
        final currency = store.settings.currencyCode;
        final raised = store.campaignRaised(campaign.id);
        final ratio = campaign.goalAmount > 0 ? raised / campaign.goalAmount : 0.0;
        final remaining = (campaign.goalAmount - raised).clamp(0.0, double.infinity);
        final donorCount = store.campaignDonorCount(campaign.id);
        final gifts = store.donationsForCampaign(campaign.id);
        final donorsMap = store.donorsById;
        final catColor = campaign.category.color;

        return Scaffold(
          appBar: AppBar(
            title: const Text('Campaign Details'),
            actions: [
              IconButton(
                tooltip: 'Edit campaign',
                onPressed: () => AppRoutes.pushModal(
                  context,
                  CampaignFormScreen(store: store, existing: campaign),
                ),
                icon: const Icon(Icons.edit_outlined),
              ),
              IconButton(
                tooltip: 'Delete campaign',
                onPressed: () => _confirmDelete(context, campaign.title),
                icon: const Icon(Icons.delete_outline),
              ),
            ],
          ),
          floatingActionButton: FloatingActionButton.extended(
            onPressed: () => AppRoutes.pushModal(
              context,
              DonationFormScreen(
                store: store,
                preselectedCampaignId: campaign.id,
              ),
            ),
            icon: const Icon(Icons.add),
            label: const Text('Log Gift'),
          ),
          body: ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
            children: [
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: catColor.withValues(alpha: 0.14),
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: Icon(
                              campaign.category.icon,
                              color: catColor,
                              size: 24,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  campaign.category.label,
                                  style: theme.textTheme.labelMedium?.copyWith(
                                    color: catColor,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  campaign.title,
                                  style: theme.textTheme.titleLarge?.copyWith(
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Wrap(
                        spacing: 8,
                        runSpacing: 6,
                        children: [
                          StatusBadge.forCampaign(campaign.status),
                          if (campaign.isUrgent && campaign.status == CampaignStatus.active)
                            const StatusBadge(label: 'Urgent', color: AppTheme.danger),
                          StatusBadge(
                            label: DonoraFormatters.daysRemaining(campaign.endDate),
                            color: colors.primary,
                            icon: Icons.event_outlined,
                          ),
                        ],
                      ),
                      if (campaign.description.isNotEmpty) ...[
                        const SizedBox(height: 14),
                        Text(
                          campaign.description,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: colors.onSurfaceVariant,
                            height: 1.45,
                          ),
                        ),
                      ],
                      const SizedBox(height: 18),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Raised',
                                style: theme.textTheme.labelSmall?.copyWith(
                                  color: colors.onSurfaceVariant,
                                ),
                              ),
                              Text(
                                DonoraFormatters.currency(raised, currencyCode: currency),
                                style: theme.textTheme.headlineSmall?.copyWith(
                                  fontWeight: FontWeight.w800,
                                  color: catColor,
                                ),
                              ),
                            ],
                          ),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Text(
                                'Goal',
                                style: theme.textTheme.labelSmall?.copyWith(
                                  color: colors.onSurfaceVariant,
                                ),
                              ),
                              Text(
                                DonoraFormatters.currency(
                                  campaign.goalAmount,
                                  currencyCode: currency,
                                ),
                                style: theme.textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      DonoraProgressBar(
                        value: ratio,
                        height: 10,
                        color: catColor,
                      ),
                      const SizedBox(height: 12),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            '${DonoraFormatters.percent(ratio)} funded',
                            style: theme.textTheme.labelMedium?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          Text(
                            '${DonoraFormatters.currency(remaining, currencyCode: currency)} to go',
                            style: theme.textTheme.labelMedium?.copyWith(
                              color: colors.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                      const Divider(height: 26),
                      Row(
                        children: [
                          Expanded(
                            child: _MiniMetric(label: 'Donors', value: '$donorCount'),
                          ),
                          Expanded(
                            child: _MiniMetric(label: 'Gifts', value: '${gifts.length}'),
                          ),
                          Expanded(
                            child: _MiniMetric(
                              label: 'End Date',
                              value: DonoraFormatters.shortDate(campaign.endDate),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 14),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final status in CampaignStatus.values)
                    if (status != campaign.status)
                      OutlinedButton(
                        onPressed: () => store.updateCampaign(
                          campaign.copyWith(status: status),
                        ),
                        child: Text('Set ${status.label}'),
                      ),
                ],
              ),
              const SizedBox(height: 20),
              Text(
                'Campaign Donations (${gifts.length})',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 10),
              if (gifts.isEmpty)
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Text(
                      'No donations recorded for this campaign yet.',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                  ),
                )
              else
                for (final donation in gifts) ...[
                  DonationTile(
                    donation: donation,
                    donor: donorsMap[donation.donorId],
                    campaign: campaign,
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
      },
    );
  }

  Future<void> _confirmDelete(BuildContext context, String title) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Campaign?'),
        content: Text(
          'Deleting "$title" will also remove donations linked to this campaign.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: FilledButton.styleFrom(backgroundColor: AppTheme.danger),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await store.deleteCampaign(campaignId);
      if (context.mounted) Navigator.of(context).pop();
    }
  }
}

class _MiniMetric extends StatelessWidget {
  const _MiniMetric({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: theme.textTheme.labelSmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          value,
          style: theme.textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w800),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ],
    );
  }
}
