import 'package:material_ui/material_ui.dart';

import '../../core/constants.dart';
import '../../core/formatters.dart';
import '../../models/donation_tracking.dart';
import '../../providers/donora_store.dart';
import '../../widgets/empty_state_view.dart';
import '../../widgets/progress_bar.dart';
import '../../widgets/status_badge.dart';

class DonationTrackingScreen extends StatefulWidget {
  const DonationTrackingScreen({
    super.key,
    required this.store,
  });

  final DonoraStore store;

  @override
  State<DonationTrackingScreen> createState() => _DonationTrackingScreenState();
}

class _DonationTrackingScreenState extends State<DonationTrackingScreen> {
  TrackingStatus? _selectedStatus;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.store,
      builder: (context, _) {
        final store = widget.store;
        final filtered = store.trackings.where((t) {
          if (_selectedStatus != null && t.status != _selectedStatus) {
            return false;
          }
          return true;
        }).toList();

        return Scaffold(
          appBar: AppBar(
            title: const Text('Donation Tracking'),
          ),
          body: Column(
            children: [
              SizedBox(
                height: 46,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.fromLTRB(16, 6, 16, 4),
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: ChoiceChip(
                        selected: _selectedStatus == null,
                        label: Text('All (${store.trackings.length})'),
                        onSelected: (_) =>
                            setState(() => _selectedStatus = null),
                      ),
                    ),
                    for (final status in TrackingStatus.values)
                      Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: ChoiceChip(
                          selected: _selectedStatus == status,
                          label: Text(status.label),
                          onSelected: (_) =>
                              setState(() => _selectedStatus = status),
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              Expanded(
                child: filtered.isEmpty
                    ? const EmptyStateView(
                        icon: Icons.local_shipping_outlined,
                        title: 'No tracked donations',
                        message: 'Try switching to another status filter.',
                      )
                    : ListView.separated(
                        padding: const EdgeInsets.fromLTRB(16, 4, 16, 28),
                        itemCount: filtered.length,
                        separatorBuilder: (_, _) => const SizedBox(height: 12),
                        itemBuilder: (context, index) {
                          final item = filtered[index];
                          return _TrackingCard(
                            item: item,
                            onChangeStatus: (newStatus) =>
                                store.updateTrackingStatus(item.id, newStatus),
                          );
                        },
                      ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _TrackingCard extends StatelessWidget {
  const _TrackingCard({
    required this.item,
    required this.onChangeStatus,
  });

  final DonationTracking item;
  final ValueChanged<TrackingStatus> onChangeStatus;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(15),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text(
                  item.trackingCode,
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: colors.onSurfaceVariant,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.4,
                  ),
                ),
                const Spacer(),
                StatusBadge(
                  label: item.status.label,
                  color: item.status.color,
                  icon: item.status.icon,
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              item.itemTitle,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              '${item.donorName}  →  ${item.receiverName} · ${item.quantitySummary}',
              style: theme.textTheme.bodySmall?.copyWith(
                color: colors.onSurfaceVariant,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 10),
            DonoraProgressBar(
              value: item.status.progress,
              color: item.status.color,
              height: 7,
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Icon(
                  Icons.location_on_outlined,
                  size: 14,
                  color: colors.primary,
                ),
                const SizedBox(width: 4),
                Expanded(
                  child: Text(
                    item.location,
                    style: theme.textTheme.labelSmall?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                Text(
                  DonoraFormatters.relativeDate(item.updatedAt),
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
            if (item.notes.isNotEmpty) ...[
              const SizedBox(height: 8),
              Text(
                item.notes,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: colors.onSurfaceVariant,
                  fontStyle: FontStyle.italic,
                ),
              ),
            ],
            const Divider(height: 20),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                for (final status in TrackingStatus.values)
                  ChoiceChip(
                    visualDensity: VisualDensity.compact,
                    selected: item.status == status,
                    selectedColor: status.color.withValues(alpha: 0.18),
                    label: Text(
                      status.label,
                      style: TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w700,
                        color: item.status == status ? status.color : null,
                      ),
                    ),
                    onSelected: (_) => onChangeStatus(status),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
