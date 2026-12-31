import 'package:material_ui/material_ui.dart';

import '../../core/constants.dart';
import '../../core/formatters.dart';
import '../../models/donation_post.dart';
import '../../providers/donora_store.dart';
import '../../routes/app_routes.dart';
import '../../theme/app_theme.dart';
import '../../widgets/donation_photo_tile.dart';
import '../../widgets/empty_state_view.dart';
import '../../widgets/status_badge.dart';
import 'donation_post_screen.dart';

class DonationPostsFeedScreen extends StatefulWidget {
  const DonationPostsFeedScreen({
    super.key,
    required this.store,
    this.postedByName,
  });

  final DonoraStore store;
  final String? postedByName;

  @override
  State<DonationPostsFeedScreen> createState() =>
      _DonationPostsFeedScreenState();
}

class _DonationPostsFeedScreenState extends State<DonationPostsFeedScreen> {
  final TextEditingController _searchController = TextEditingController();
  CampaignCategory? _selectedCategory;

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
        final filtered = store.donationPosts.where((post) {
          if (_selectedCategory != null && post.category != _selectedCategory) {
            return false;
          }
          if (query.isEmpty) return true;
          return post.title.toLowerCase().contains(query) ||
              post.description.toLowerCase().contains(query) ||
              post.location.toLowerCase().contains(query) ||
              post.category.label.toLowerCase().contains(query);
        }).toList();

        return Scaffold(
          appBar: AppBar(
            title: const Text('Donation Posts'),
          ),
          floatingActionButton: FloatingActionButton.extended(
            onPressed: () => AppRoutes.pushModal(
              context,
              DonationPostScreen(
                store: store,
                postedByName: widget.postedByName,
              ),
            ),
            icon: const Icon(Icons.add_a_photo_outlined),
            label: const Text('Post Item'),
          ),
          body: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 10),
                child: TextField(
                  controller: _searchController,
                  onChanged: (_) => setState(() {}),
                  decoration: InputDecoration(
                    hintText: 'Search items, locations, or categories...',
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
                        icon: Icons.inventory_2_outlined,
                        title: 'No donation posts yet',
                        message: store.donationPosts.isEmpty
                            ? 'Share photos, quantities, and pickup location for items you want to donate.'
                            : 'Try clearing your search or category filter.',
                        actionLabel: 'Post Donation',
                        onAction: () => AppRoutes.pushModal(
                          context,
                          DonationPostScreen(
                            store: store,
                            postedByName: widget.postedByName,
                          ),
                        ),
                      )
                    : ListView.separated(
                        padding: const EdgeInsets.fromLTRB(16, 4, 16, 96),
                        itemCount: filtered.length,
                        separatorBuilder: (_, _) => const SizedBox(height: 12),
                        itemBuilder: (context, index) {
                          final post = filtered[index];
                          return _DonationPostCard(
                            post: post,
                            onEdit: () => AppRoutes.pushModal(
                              context,
                              DonationPostScreen(
                                store: store,
                                existing: post,
                                postedByName: widget.postedByName,
                              ),
                            ),
                            onStatusChange: (status) =>
                                store.updateDonationPostStatus(post.id, status),
                            onDelete: () => _confirmDelete(context, post),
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

  Future<void> _confirmDelete(BuildContext context, DonationPost post) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Remove Post?'),
        content: Text('Delete "${post.title}" from the donation feed?'),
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
      await widget.store.deleteDonationPost(post.id);
    }
  }
}

class _DonationPostCard extends StatelessWidget {
  const _DonationPostCard({
    required this.post,
    required this.onEdit,
    required this.onStatusChange,
    required this.onDelete,
  });

  final DonationPost post;
  final VoidCallback onEdit;
  final ValueChanged<DonationPostStatus> onStatusChange;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final statusColor = switch (post.status) {
      DonationPostStatus.available => AppTheme.success,
      DonationPostStatus.claimed => AppTheme.warning,
      DonationPostStatus.completed => AppTheme.accentSlate,
    };

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (post.photos.isNotEmpty) ...[
              SizedBox(
                height: 112,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: post.photos.length,
                  separatorBuilder: (_, _) => const SizedBox(width: 8),
                  itemBuilder: (context, index) => DonationPhotoTile(
                    photo: post.photos[index],
                    category: post.category,
                    width: 148,
                    height: 112,
                    isCover: index == 0,
                  ),
                ),
              ),
              const SizedBox(height: 12),
            ],
            Row(
              children: [
                StatusBadge(
                  label: post.category.label,
                  color: post.category.color,
                  icon: post.category.icon,
                ),
                const SizedBox(width: 8),
                StatusBadge(label: post.status.label, color: statusColor),
                const Spacer(),
                PopupMenuButton<String>(
                  tooltip: 'Post options',
                  onSelected: (value) {
                    if (value == 'edit') {
                      onEdit();
                    } else if (value == 'delete') {
                      onDelete();
                    } else {
                      onStatusChange(DonationPostStatus.fromName(value));
                    }
                  },
                  itemBuilder: (context) => [
                    const PopupMenuItem(value: 'edit', child: Text('Edit post')),
                    for (final s in DonationPostStatus.values)
                      if (s != post.status)
                        PopupMenuItem(
                          value: s.name,
                          child: Text('Mark ${s.label}'),
                        ),
                    const PopupMenuItem(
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
              post.title,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              post.description,
              style: theme.textTheme.bodySmall?.copyWith(
                color: colors.onSurfaceVariant,
                height: 1.4,
              ),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 12,
              runSpacing: 6,
              children: [
                _MetaPill(
                  icon: Icons.inventory_2_outlined,
                  label: post.quantitySummary,
                ),
                _MetaPill(
                  icon: Icons.auto_awesome_outlined,
                  label: post.condition.label,
                ),
                _MetaPill(
                  icon: Icons.location_on_outlined,
                  label: post.landmark.isNotEmpty
                      ? '${post.location} · ${post.landmark}'
                      : post.location,
                ),
              ],
            ),
            const Divider(height: 22),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Posted by ${post.postedBy}',
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: colors.onSurfaceVariant,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  DonoraFormatters.relativeDate(post.postedAt),
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _MetaPill extends StatelessWidget {
  const _MetaPill({required this.icon, required this.label});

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
                  fontWeight: FontWeight.w700,
                ),
          ),
        ),
      ],
    );
  }
}
