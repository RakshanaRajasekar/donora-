import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/constants.dart';
import '../../core/formatters.dart';
import '../../providers/donora_store.dart';
import '../../routes/app_routes.dart';
import '../../services/export_service.dart';
import '../../theme/app_theme.dart';
import '../../widgets/status_badge.dart';
import 'donation_form_screen.dart';

class DonationDetailScreen extends StatelessWidget {
  const DonationDetailScreen({
    super.key,
    required this.store,
    required this.donationId,
  });

  final DonoraStore store;
  final String donationId;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: store,
      builder: (context, _) {
        final donation = store.findDonation(donationId);
        if (donation == null) {
          return Scaffold(
            appBar: AppBar(title: const Text('Donation Receipt')),
            body: const Center(child: Text('This donation record was removed.')),
          );
        }

        final donor = store.findDonor(donation.donorId);
        final campaign = store.findCampaign(donation.campaignId);
        final settings = store.settings;
        final theme = Theme.of(context);
        final colors = theme.colorScheme;
        final receiptText = ExportService.buildReceiptText(
          donation: donation,
          donor: donor,
          campaign: campaign,
          settings: settings,
        );

        return Scaffold(
          appBar: AppBar(
            title: const Text('Receipt Details'),
            actions: [
              IconButton(
                tooltip: 'Edit donation',
                onPressed: () => AppRoutes.pushModal(
                  context,
                  DonationFormScreen(store: store, existing: donation),
                ),
                icon: const Icon(Icons.edit_outlined),
              ),
              IconButton(
                tooltip: 'Delete donation',
                onPressed: () => _confirmDelete(context),
                icon: const Icon(Icons.delete_outline),
              ),
            ],
          ),
          body: ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
            children: [
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: colors.primaryContainer.withValues(alpha: 0.6),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          Icons.receipt_long,
                          size: 30,
                          color: colors.primary,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        DonoraFormatters.currency(
                          donation.amount,
                          currencyCode: settings.currencyCode,
                        ),
                        style: theme.textTheme.headlineMedium?.copyWith(
                          fontWeight: FontWeight.w800,
                          letterSpacing: -0.6,
                        ),
                      ),
                      const SizedBox(height: 8),
                      StatusBadge.forDonation(donation.status),
                      const SizedBox(height: 8),
                      Text(
                        donation.receiptNumber,
                        style: theme.textTheme.labelLarge?.copyWith(
                          color: colors.onSurfaceVariant,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.6,
                        ),
                      ),
                      const Divider(height: 28),
                      _DetailRow(
                        label: 'Donor',
                        value: donation.isAnonymous
                            ? 'Anonymous Donor'
                            : (donor?.name ?? 'Unknown Donor'),
                      ),
                      _DetailRow(
                        label: 'Campaign',
                        value: campaign?.title ?? 'General Fund',
                      ),
                      _DetailRow(
                        label: 'Category',
                        value: campaign?.category.label ?? 'Community',
                      ),
                      _DetailRow(
                        label: 'Date',
                        value: DonoraFormatters.shortDate(donation.date),
                      ),
                      _DetailRow(
                        label: 'Method',
                        value: donation.paymentMethod.label,
                      ),
                      _DetailRow(
                        label: 'Frequency',
                        value: donation.frequency.label,
                      ),
                      if (donation.referenceCode.isNotEmpty)
                        _DetailRow(
                          label: 'Reference',
                          value: donation.referenceCode,
                        ),
                      _DetailRow(
                        label: 'Tax ID',
                        value: settings.taxRegistrationId,
                      ),
                      if (donation.notes.isNotEmpty) ...[
                        const Divider(height: 24),
                        Align(
                          alignment: Alignment.centerLeft,
                          child: Text(
                            'Notes',
                            style: theme.textTheme.labelMedium?.copyWith(
                              color: colors.onSurfaceVariant,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        const SizedBox(height: 4),
                        Align(
                          alignment: Alignment.centerLeft,
                          child: Text(
                            donation.notes,
                            style: theme.textTheme.bodyMedium,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: FilledButton.icon(
                      onPressed: () async {
                        await Clipboard.setData(ClipboardData(text: receiptText));
                        if (!context.mounted) return;
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Receipt copied to clipboard')),
                        );
                      },
                      icon: const Icon(Icons.copy_outlined),
                      label: const Text('Copy Receipt'),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () => _showReceiptPreview(context, receiptText),
                      icon: const Icon(Icons.preview_outlined),
                      label: const Text('Preview Text'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Text(
                'Update Status',
                style: theme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  if (donation.status != DonationStatus.completed)
                    FilledButton.tonalIcon(
                      onPressed: () => store.updateDonationStatus(
                        donation.id,
                        DonationStatus.completed,
                      ),
                      style: FilledButton.styleFrom(
                        foregroundColor: AppTheme.success,
                      ),
                      icon: const Icon(Icons.check_circle_outline),
                      label: const Text('Mark Completed'),
                    ),
                  if (donation.status != DonationStatus.pending)
                    FilledButton.tonalIcon(
                      onPressed: () => store.updateDonationStatus(
                        donation.id,
                        DonationStatus.pending,
                      ),
                      style: FilledButton.styleFrom(
                        foregroundColor: AppTheme.warning,
                      ),
                      icon: const Icon(Icons.schedule_outlined),
                      label: const Text('Mark Pending'),
                    ),
                  if (donation.status != DonationStatus.refunded)
                    FilledButton.tonalIcon(
                      onPressed: () => store.updateDonationStatus(
                        donation.id,
                        DonationStatus.refunded,
                      ),
                      style: FilledButton.styleFrom(
                        foregroundColor: AppTheme.danger,
                      ),
                      icon: const Icon(Icons.undo_outlined),
                      label: const Text('Mark Refunded'),
                    ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  Future<void> _confirmDelete(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Donation?'),
        content: const Text(
          'This removes the donation record and updates campaign totals permanently.',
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
      await store.deleteDonation(donationId);
      if (context.mounted) Navigator.of(context).pop();
    }
  }

  void _showReceiptPreview(BuildContext context, String receiptText) {
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Formatted Receipt'),
        content: SingleChildScrollView(
          child: SelectableText(
            receiptText,
            style: const TextStyle(fontFamily: 'monospace', fontSize: 12),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(width: 16),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: theme.textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
