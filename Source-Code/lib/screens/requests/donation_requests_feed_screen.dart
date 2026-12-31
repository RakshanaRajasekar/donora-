import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/constants.dart';
import '../../core/formatters.dart';
import '../../models/donation_request.dart';
import '../../providers/donora_store.dart';
import '../../routes/app_routes.dart';
import '../../theme/app_theme.dart';
import '../../widgets/empty_state_view.dart';
import '../../widgets/progress_bar.dart';
import '../../widgets/status_badge.dart';
import 'donation_request_screen.dart';

class DonationRequestsFeedScreen extends StatefulWidget {
  const DonationRequestsFeedScreen({
    super.key,
    required this.store,
    this.requesterName,
  });

  final DonoraStore store;
  final String? requesterName;

  @override
  State<DonationRequestsFeedScreen> createState() =>
      _DonationRequestsFeedScreenState();
}

class _DonationRequestsFeedScreenState
    extends State<DonationRequestsFeedScreen> {
  final TextEditingController _searchController = TextEditingController();
  CampaignCategory? _selectedCategory;
  RequestUrgency? _selectedUrgency;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.store,
      builder: (context, _) {
        final store = widget.store;
        final query = _searchController.text.trim().toLowerCase();
        final filtered = store.donationRequests.where((req) {
          if (_selectedCategory != null && req.category != _selectedCategory) {
            return false;
          }
          if (_selectedUrgency != null && req.urgency != _selectedUrgency) {
            return false;
          }
          if (query.isEmpty) return true;
          return req.title.toLowerCase().contains(query) ||
              req.description.toLowerCase().contains(query) ||
              req.location.toLowerCase().contains(query) ||
              req.requesterName.toLowerCase().contains(query) ||
              req.category.label.toLowerCase().contains(query);
        }).toList();

        return Scaffold(
          appBar: AppBar(
            title: const Text('Donation Requests'),
            actions: [
              PopupMenuButton<RequestUrgency?>(
                tooltip: 'Filter by urgency',
                icon: Icon(
                  _selectedUrgency == null
                      ? Icons.priority_high_outlined
                      : Icons.filter_list_off,
                  color: _selectedUrgency == null
                      ? null
                      : _selectedUrgency!.color,
                ),
                onSelected: (u) => setState(() => _selectedUrgency = u),
                itemBuilder: (context) => [
                  const PopupMenuItem<RequestUrgency?>(
                    value: null,
                    child: Text('All urgency levels'),
                  ),
                  for (final u in RequestUrgency.values)
                    PopupMenuItem<RequestUrgency?>(
                      value: u,
                      child: Text(u.label),
                    ),
                ],
              ),
            ],
          ),
          floatingActionButton: FloatingActionButton.extended(
            onPressed: () => AppRoutes.pushModal(
              context,
              DonationRequestScreen(
                store: store,
                requesterName: widget.requesterName,
              ),
            ),
            icon: const Icon(Icons.add),
            label: const Text('New Request'),
          ),
          body: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 10),
                child: TextField(
                  controller: _searchController,
                  onChanged: (_) => setState(() {}),
                  decoration: InputDecoration(
                    hintText: 'Search needs, locations, or requesters...',
                    prefixIcon: const Icon(Icons.search),
                    suffixIcon: _searchController.text.isEmpty
                        ? null
                        : IconButton(
                            icon: const Icon(Icons.close),
                            onPressed: () {
                              _searchController.clear();
                              setState(() {});
                            },
                          ),
                  ),
                ),
              ),
              SizedBox(
                height: 40,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: ChoiceChip(
                        selected: _selectedCategory == null,
                        label: const Text('All'),
                        onSelected: (_) =>
                            setState(() => _selectedCategory = null),
                      ),
                    ),
                    for (final category in CampaignCategory.values)
                      Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: ChoiceChip(
                          selected: _selectedCategory == category,
                          label: Text(category.label),
                          onSelected: (_) =>
                              setState(() => _selectedCategory = category),
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 10),
              Expanded(
                child: filtered.isEmpty
                    ? EmptyStateView(
                        icon: Icons.campaign_outlined,
                        title: 'No donation requests found',
                        message: store.donationRequests.isEmpty
                            ? 'Submit a request with your needed items, quantities, and delivery location.'
                            : 'Try clearing your search or filters.',
                        actionLabel: 'Submit Request',
                        onAction: () => AppRoutes.pushModal(
                          context,
                          DonationRequestScreen(
                            store: store,
                            requesterName: widget.requesterName,
                          ),
                        ),
                      )
                    : ListView.separated(
                        padding: const EdgeInsets.fromLTRB(16, 4, 16, 96),
                        itemCount: filtered.length,
                        separatorBuilder: (_, _) => const SizedBox(height: 12),
                        itemBuilder: (context, index) {
                          final request = filtered[index];
                          return _RequestCard(
                            request: request,
                            onFulfill: () =>
                                _showFulfillDialog(context, request),
                            onEdit: () => AppRoutes.pushModal(
                              context,
                              DonationRequestScreen(
                                store: store,
                                existing: request,
                                requesterName: widget.requesterName,
                              ),
                            ),
                            onDelete: () => _confirmDelete(context, request),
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

  Future<void> _showFulfillDialog(
    BuildContext context,
    DonationRequest request,
  ) async {
    final controller = TextEditingController(
      text: request.remainingQuantity > 0
          ? request.remainingQuantity.toString()
          : '1',
    );
    await showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Record Fulfillment'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Remaining need: ${request.remainingQuantity} ${request.unit}',
              style: Theme.of(context).textTheme.bodySmall,
            ),
            const SizedBox(height: 12),
            TextField(
              controller: controller,
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              decoration: InputDecoration(
                labelText: 'Quantity contributed (${request.unit})',
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () async {
              final qty = int.tryParse(controller.text.trim()) ?? 0;
              if (qty > 0) {
                await widget.store.recordRequestFulfillment(request.id, qty);
              }
              if (dialogContext.mounted) {
                Navigator.of(dialogContext).pop();
              }
            },
            child: const Text('Confirm'),
          ),
        ],
      ),
    );
    controller.dispose();
  }

  Future<void> _confirmDelete(
    BuildContext context,
    DonationRequest request,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Request?'),
        content: Text('Remove "${request.title}" from the requests feed?'),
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
      await widget.store.deleteDonationRequest(request.id);
    }
  }
}

class _RequestCard extends StatelessWidget {
  const _RequestCard({
    required this.request,
    required this.onFulfill,
    required this.onEdit,
    required this.onDelete,
  });

  final DonationRequest request;
  final VoidCallback onFulfill;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final statusColor = switch (request.status) {
      DonationRequestStatus.open => AppTheme.accentSlate,
      DonationRequestStatus.partiallyFulfilled => AppTheme.warning,
      DonationRequestStatus.fulfilled => AppTheme.success,
    };

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(15),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                StatusBadge(
                  label: request.category.label,
                  color: request.category.color,
                  icon: request.category.icon,
                ),
                const SizedBox(width: 6),
                StatusBadge(
                  label: request.urgency.label,
                  color: request.urgency.color,
                ),
                const Spacer(),
                StatusBadge(label: request.status.label, color: statusColor),
                PopupMenuButton<String>(
                  tooltip: 'Request options',
                  onSelected: (value) {
                    if (value == 'edit') {
                      onEdit();
                    } else if (value == 'delete') {
                      onDelete();
                    }
                  },
                  itemBuilder: (context) => const [
                    PopupMenuItem(value: 'edit', child: Text('Edit request')),
                    PopupMenuItem(
                      value: 'delete',
                      child: Text(
                        'Delete',
                        style: TextStyle(color: AppTheme.danger),
                      ),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              request.title,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              request.description,
              style: theme.textTheme.bodySmall?.copyWith(
                color: colors.onSurfaceVariant,
                height: 1.4,
              ),
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '${request.fulfilledQuantity} of ${request.quantity} ${request.unit} fulfilled',
                  style: theme.textTheme.labelMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text(
                  DonoraFormatters.percent(request.progress),
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: statusColor,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            DonoraProgressBar(
              value: request.progress,
              color: statusColor,
              height: 7,
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 12,
              runSpacing: 6,
              children: [
                _InfoMeta(
                  icon: Icons.location_on_outlined,
                  label: request.landmark.isNotEmpty
                      ? '${request.location} · ${request.landmark}'
                      : request.location,
                ),
                _InfoMeta(
                  icon: Icons.event_outlined,
                  label: DonoraFormatters.daysRemaining(request.neededBy),
                ),
                _InfoMeta(
                  icon: Icons.person_outline,
                  label: request.requesterName,
                ),
              ],
            ),
            if (request.status != DonationRequestStatus.fulfilled) ...[
              const SizedBox(height: 12),
              Align(
                alignment: Alignment.centerRight,
                child: FilledButton.tonalIcon(
                  onPressed: onFulfill,
                  icon: const Icon(Icons.volunteer_activism_outlined, size: 17),
                  label: Text(
                    'Help (${request.remainingQuantity} left)',
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _InfoMeta extends StatelessWidget {
  const _InfoMeta({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 14, color: colors.primary),
        const SizedBox(width: 4),
        Flexible(
          child: Text(
            label,
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
          ),
        ),
      ],
    );
  }
}
