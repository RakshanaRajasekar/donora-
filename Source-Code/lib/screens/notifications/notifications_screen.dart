import 'package:material_ui/material_ui.dart';

import '../../core/constants.dart';
import '../../core/formatters.dart';
import '../../models/app_notification.dart';
import '../../providers/donora_store.dart';
import '../../widgets/empty_state_view.dart';
import '../../widgets/status_badge.dart';

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({
    super.key,
    required this.store,
  });

  final DonoraStore store;

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  NotificationType? _selectedType;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.store,
      builder: (context, _) {
        final store = widget.store;
        final filtered = store.notifications.where((n) {
          if (_selectedType != null && n.type != _selectedType) return false;
          return true;
        }).toList();

        return Scaffold(
          appBar: AppBar(
            title: Text(
              store.unreadNotificationCount > 0
                  ? 'Notifications (${store.unreadNotificationCount})'
                  : 'Notifications',
            ),
            actions: [
              if (store.unreadNotificationCount > 0)
                TextButton(
                  onPressed: () => store.markAllNotificationsRead(),
                  child: const Text('Mark all read'),
                ),
            ],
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
                        selected: _selectedType == null,
                        label: const Text('All'),
                        onSelected: (_) =>
                            setState(() => _selectedType = null),
                      ),
                    ),
                    for (final type in NotificationType.values)
                      Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: ChoiceChip(
                          selected: _selectedType == type,
                          label: Text(type.label),
                          onSelected: (_) =>
                              setState(() => _selectedType = type),
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              Expanded(
                child: filtered.isEmpty
                    ? const EmptyStateView(
                        icon: Icons.notifications_none_rounded,
                        title: 'No notifications yet',
                        message:
                            'You will see real-time updates for donations, requests, messages, and status changes here.',
                      )
                    : ListView.separated(
                        padding: const EdgeInsets.fromLTRB(16, 4, 16, 28),
                        itemCount: filtered.length,
                        separatorBuilder: (_, _) => const SizedBox(height: 10),
                        itemBuilder: (context, index) {
                          final item = filtered[index];
                          return _NotificationCard(
                            item: item,
                            onTap: () => store.markNotificationRead(item.id),
                            onDelete: () => store.deleteNotification(item.id),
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

class _NotificationCard extends StatelessWidget {
  const _NotificationCard({
    required this.item,
    required this.onTap,
    required this.onDelete,
  });

  final AppNotification item;
  final VoidCallback onTap;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Card(
      color: item.isRead
          ? null
          : item.type.color.withValues(alpha: 0.07),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CircleAvatar(
                radius: 20,
                backgroundColor: item.type.color.withValues(alpha: 0.15),
                child: Icon(
                  item.type.icon,
                  color: item.type.color,
                  size: 20,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        StatusBadge(
                          label: item.type.label,
                          color: item.type.color,
                        ),
                        const Spacer(),
                        if (!item.isRead)
                          Container(
                            width: 8,
                            height: 8,
                            decoration: BoxDecoration(
                              color: item.type.color,
                              shape: BoxShape.circle,
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      item.title,
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight:
                            item.isRead ? FontWeight.w600 : FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      item.body,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: colors.onSurfaceVariant,
                        height: 1.38,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      DonoraFormatters.relativeDate(item.createdAt),
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                tooltip: 'Dismiss notification',
                icon: const Icon(Icons.close_rounded, size: 18),
                onPressed: onDelete,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
