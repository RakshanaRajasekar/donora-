import 'package:material_ui/material_ui.dart';

import '../../core/formatters.dart';
import '../../providers/donora_store.dart';
import '../../routes/app_routes.dart';
import '../../theme/app_theme.dart';
import '../../widgets/donation_tile.dart';
import '../../widgets/report_user_sheet.dart';
import '../../widgets/status_badge.dart';
import '../donations/donation_detail_screen.dart';
import '../donations/donation_form_screen.dart';
import 'donor_form_screen.dart';

class DonorDetailScreen extends StatelessWidget {
  const DonorDetailScreen({
    super.key,
    required this.store,
    required this.donorId,
  });

  final DonoraStore store;
  final String donorId;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: store,
      builder: (context, _) {
        final donor = store.findDonor(donorId);
        if (donor == null) {
          return Scaffold(
            appBar: AppBar(title: const Text('Donor Profile')),
            body: const Center(child: Text('This donor profile was removed.')),
          );
        }

        final theme = Theme.of(context);
        final colors = theme.colorScheme;
        final currency = store.settings.currencyCode;
        final total = store.donorTotal(donor.id);
        final tier = store.donorTier(donor.id);
        final gifts = store.donationsForDonor(donor.id);
        final lastDate = store.donorLastDonationDate(donor.id);
        final campaignsMap = store.campaignsById;

        return Scaffold(
          appBar: AppBar(
            title: const Text('Donor Profile'),
            actions: [
              IconButton(
                tooltip: 'Report user',
                onPressed: () => ReportUserSheet.show(
                  context,
                  store: store,
                  targetName: donor.name,
                ),
                icon: const Icon(Icons.flag_outlined),
              ),
              IconButton(
                tooltip: 'Edit donor',
                onPressed: () => AppRoutes.pushModal(
                  context,
                  DonorFormScreen(store: store, existing: donor),
                ),
                icon: const Icon(Icons.edit_outlined),
              ),
              IconButton(
                tooltip: 'Delete donor',
                onPressed: () => _confirmDelete(context, donor.name),
                icon: const Icon(Icons.delete_outline),
              ),
            ],
          ),
          floatingActionButton: FloatingActionButton.extended(
            onPressed: () => AppRoutes.pushModal(
              context,
              DonationFormScreen(
                store: store,
                preselectedDonorId: donor.id,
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
                    children: [
                      CircleAvatar(
                        radius: 34,
                        backgroundColor: tier.color.withValues(alpha: 0.16),
                        child: Text(
                          DonoraFormatters.initials(donor.name),
                          style: TextStyle(
                            color: tier.color,
                            fontSize: 22,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        donor.name,
                        style: theme.textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      if (donor.organization.isNotEmpty) ...[
                        const SizedBox(height: 2),
                        Text(
                          donor.organization,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: colors.onSurfaceVariant,
                          ),
                        ),
                      ],
                      const SizedBox(height: 10),
                      StatusBadge(label: '${tier.label} Supporter', color: tier.color),
                      const Divider(height: 26),
                      Row(
                        children: [
                          Expanded(
                            child: _Metric(
                              label: 'Total Given',
                              value: DonoraFormatters.currency(
                                total,
                                currencyCode: currency,
                              ),
                            ),
                          ),
                          Expanded(
                            child: _Metric(
                              label: 'Gifts',
                              value: '${store.donorGiftCount(donor.id)}',
                            ),
                          ),
                          Expanded(
                            child: _Metric(
                              label: 'Last Gift',
                              value: lastDate != null
                                  ? DonoraFormatters.relativeDate(lastDate)
                                  : 'None',
                            ),
                          ),
                        ],
                      ),
                      const Divider(height: 26),
                      if (donor.email.isNotEmpty)
                        _ContactRow(icon: Icons.email_outlined, text: donor.email),
                      if (donor.phone.isNotEmpty)
                        _ContactRow(icon: Icons.phone_outlined, text: donor.phone),
                      if (donor.city.isNotEmpty)
                        _ContactRow(icon: Icons.location_on_outlined, text: donor.city),
                      _ContactRow(
                        icon: Icons.event_available_outlined,
                        text: 'Joined ${DonoraFormatters.shortDate(donor.joinedAt)}',
                      ),
                      if (donor.notes.isNotEmpty) ...[
                        const SizedBox(height: 10),
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: colors.surfaceContainerHighest.withValues(alpha: 0.45),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            donor.notes,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: colors.onSurfaceVariant,
                              height: 1.4,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Text(
                'Contribution History (${gifts.length})',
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
                      'No donations recorded for this donor yet.',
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
                    donor: donor,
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
      },
    );
  }

  Future<void> _confirmDelete(BuildContext context, String name) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Donor?'),
        content: Text(
          'Deleting "$name" will also remove their donation history from Donora.',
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
      await store.deleteDonor(donorId);
      if (context.mounted) Navigator.of(context).pop();
    }
  }
}

class _Metric extends StatelessWidget {
  const _Metric({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      children: [
        Text(
          value,
          style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        const SizedBox(height: 2),
        Text(
          label,
          style: theme.textTheme.labelSmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}

class _ContactRow extends StatelessWidget {
  const _ContactRow({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        children: [
          Icon(icon, size: 18, color: Theme.of(context).colorScheme.onSurfaceVariant),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              text,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ),
        ],
      ),
    );
  }
}
