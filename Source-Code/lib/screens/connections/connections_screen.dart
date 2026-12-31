import 'package:material_ui/material_ui.dart';

import '../../core/constants.dart';
import '../../core/formatters.dart';
import '../../models/donation_connection.dart';
import '../../providers/donora_store.dart';
import '../../routes/app_routes.dart';
import '../../theme/app_theme.dart';
import '../../widgets/empty_state_view.dart';
import '../../widgets/status_badge.dart';
import '../chat/chat_screen.dart';

class ConnectionsScreen extends StatefulWidget {
  const ConnectionsScreen({
    super.key,
    required this.store,
    this.currentUserName,
  });

  final DonoraStore store;
  final String? currentUserName;

  @override
  State<ConnectionsScreen> createState() => _ConnectionsScreenState();
}

class _ConnectionsScreenState extends State<ConnectionsScreen> {
  ConnectionStatus? _statusFilter;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.store,
      builder: (context, _) {
        final store = widget.store;
        final filtered = store.connections.where((c) {
          if (_statusFilter != null && c.status != _statusFilter) {
            return false;
          }
          return true;
        }).toList();

        return Scaffold(
          appBar: AppBar(
            title: const Text('Connections'),
          ),
          floatingActionButton: FloatingActionButton.extended(
            onPressed: () => _openNewConnectionSheet(context),
            icon: const Icon(Icons.connect_without_contact_rounded),
            label: const Text('Connect'),
          ),
          body: Column(
            children: [
              SizedBox(
                height: 44,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 4),
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: ChoiceChip(
                        selected: _statusFilter == null,
                        label: Text('All (${store.connections.length})'),
                        onSelected: (_) => setState(() => _statusFilter = null),
                      ),
                    ),
                    for (final status in ConnectionStatus.values)
                      Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: ChoiceChip(
                          selected: _statusFilter == status,
                          label: Text(status.label),
                          onSelected: (_) =>
                              setState(() => _statusFilter = status),
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              Expanded(
                child: filtered.isEmpty
                    ? EmptyStateView(
                        icon: Icons.handshake_outlined,
                        title: 'No connections here yet',
                        message:
                            'Send a connection request to coordinate pickups, donations, or community support.',
                        actionLabel: 'New Connection',
                        onAction: () => _openNewConnectionSheet(context),
                      )
                    : ListView.separated(
                        padding: const EdgeInsets.fromLTRB(16, 4, 16, 96),
                        itemCount: filtered.length,
                        separatorBuilder: (_, _) => const SizedBox(height: 12),
                        itemBuilder: (context, index) {
                          final conn = filtered[index];
                          return _ConnectionCard(
                            connection: conn,
                            onChat: () => AppRoutes.push(
                              context,
                              ChatScreen(
                                store: store,
                                connection: conn,
                                currentUserName: widget.currentUserName,
                              ),
                            ),
                            onAccept: () async {
                              await store.updateConnectionStatus(
                                conn.id,
                                ConnectionStatus.accepted,
                              );
                              if (!context.mounted) return;
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(
                                    'Accepted request for "${conn.itemTitle}"',
                                  ),
                                ),
                              );
                            },
                            onReject: () async {
                              await store.updateConnectionStatus(
                                conn.id,
                                ConnectionStatus.rejected,
                              );
                              if (!context.mounted) return;
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(
                                    'Rejected request for "${conn.itemTitle}"',
                                  ),
                                ),
                              );
                            },
                            onDelete: () => store.deleteConnection(conn.id),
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

  Future<void> _openNewConnectionSheet(BuildContext context) async {
    final titleController = TextEditingController();
    final donorController = TextEditingController(
      text: widget.currentUserName ?? '',
    );
    final receiverController = TextEditingController();
    final locationController = TextEditingController();
    final messageController = TextEditingController();
    var selectedCategory = CampaignCategory.food;

    await showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (sheetContext) => StatefulBuilder(
        builder: (context, setSheetState) {
          return Padding(
            padding: EdgeInsets.fromLTRB(
              20,
              4,
              20,
              20 + MediaQuery.of(context).viewInsets.bottom,
            ),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    'Connect Donor & Receiver',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: titleController,
                    decoration: const InputDecoration(
                      labelText: 'Item / Request Title',
                      prefixIcon: Icon(Icons.inventory_2_outlined),
                    ),
                  ),
                  const SizedBox(height: 10),
                  DropdownButtonFormField<CampaignCategory>(
                    initialValue: selectedCategory,
                    decoration: const InputDecoration(
                      labelText: 'Category',
                      prefixIcon: Icon(Icons.category_outlined),
                    ),
                    items: [
                      for (final cat in CampaignCategory.values)
                        DropdownMenuItem(value: cat, child: Text(cat.label)),
                    ],
                    onChanged: (v) {
                      if (v != null) {
                        setSheetState(() => selectedCategory = v);
                      }
                    },
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: donorController,
                          decoration: const InputDecoration(
                            labelText: 'Donor Name',
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: TextField(
                          controller: receiverController,
                          decoration: const InputDecoration(
                            labelText: 'Receiver Name',
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: locationController,
                    decoration: const InputDecoration(
                      labelText: 'Pickup / Drop-off Location',
                      prefixIcon: Icon(Icons.location_on_outlined),
                    ),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: messageController,
                    maxLines: 3,
                    decoration: const InputDecoration(
                      labelText: 'Message',
                      hintText: 'Share pickup timing or coordination details...',
                      alignLabelWithHint: true,
                    ),
                  ),
                  const SizedBox(height: 16),
                  FilledButton.icon(
                    onPressed: () async {
                      if (titleController.text.trim().isEmpty) return;
                      await widget.store.addConnection(
                        itemTitle: titleController.text,
                        donorName: donorController.text,
                        receiverName: receiverController.text,
                        message: messageController.text,
                        location: locationController.text,
                        category: selectedCategory,
                      );
                      if (sheetContext.mounted) {
                        Navigator.of(sheetContext).pop();
                      }
                    },
                    icon: const Icon(Icons.send_rounded),
                    label: const Text('Send Connection Request'),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );

    titleController.dispose();
    donorController.dispose();
    receiverController.dispose();
    locationController.dispose();
    messageController.dispose();
  }
}

class _ConnectionCard extends StatelessWidget {
  const _ConnectionCard({
    required this.connection,
    required this.onChat,
    required this.onAccept,
    required this.onReject,
    required this.onDelete,
  });

  final DonationConnection connection;
  final VoidCallback onChat;
  final VoidCallback onAccept;
  final VoidCallback onReject;
  final VoidCallback onDelete;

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
                StatusBadge(
                  label: connection.category.label,
                  color: connection.category.color,
                  icon: connection.category.icon,
                ),
                const SizedBox(width: 8),
                StatusBadge(
                  label: connection.status.label,
                  color: connection.status.color,
                ),
                const Spacer(),
                IconButton(
                  tooltip: 'Remove connection',
                  icon: const Icon(Icons.delete_outline, size: 19),
                  onPressed: onDelete,
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              connection.itemTitle,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 6),
            Row(
              children: [
                Icon(Icons.person_outline, size: 15, color: colors.primary),
                const SizedBox(width: 4),
                Expanded(
                  child: Text(
                    '${connection.donorName}  ↔  ${connection.receiverName}',
                    style: theme.textTheme.labelLarge?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
            if (connection.message.isNotEmpty) ...[
              const SizedBox(height: 8),
              Text(
                connection.message,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: colors.onSurfaceVariant,
                  height: 1.4,
                ),
              ),
            ],
            const SizedBox(height: 10),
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
                    connection.location.isEmpty
                        ? 'Location to be confirmed'
                        : connection.location,
                    style: theme.textTheme.labelSmall?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                Text(
                  DonoraFormatters.relativeDate(connection.createdAt),
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Align(
              alignment: Alignment.centerRight,
              child: TextButton.icon(
                onPressed: onChat,
                icon: const Icon(Icons.chat_bubble_outline_rounded, size: 17),
                label: const Text('Chat'),
              ),
            ),
            if (connection.status == ConnectionStatus.pending) ...[
              const SizedBox(height: 4),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: onReject,
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppTheme.danger,
                        side: const BorderSide(color: AppTheme.danger),
                      ),
                      icon: const Icon(Icons.close_rounded, size: 18),
                      label: const Text('Reject'),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: FilledButton.icon(
                      onPressed: onAccept,
                      style: FilledButton.styleFrom(
                        backgroundColor: AppTheme.success,
                      ),
                      icon: const Icon(Icons.check_rounded, size: 18),
                      label: const Text('Accept'),
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}
