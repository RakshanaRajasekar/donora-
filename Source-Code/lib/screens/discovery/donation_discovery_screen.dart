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
import '../posts/donation_post_screen.dart';

class DonationDiscoveryScreen extends StatefulWidget {
  const DonationDiscoveryScreen({
    super.key,
    required this.store,
    this.postedByName,
  });

  final DonoraStore store;
  final String? postedByName;

  @override
  State<DonationDiscoveryScreen> createState() =>
      _DonationDiscoveryScreenState();
}

class _DonationDiscoveryScreenState extends State<DonationDiscoveryScreen> {
  final TextEditingController _searchController = TextEditingController();
  CampaignCategory? _selectedCategory;
  bool _onlyAvailable = true;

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

        final items = store.donationPosts.where((post) {
          if (_onlyAvailable && post.status != DonationPostStatus.available) {
            return false;
          }
          if (_selectedCategory != null && post.category != _selectedCategory) {
            return false;
          }
          if (query.isEmpty) return true;
          return post.title.toLowerCase().contains(query) ||
              post.description.toLowerCase().contains(query) ||
              post.location.toLowerCase().contains(query) ||
              post.postedBy.toLowerCase().contains(query) ||
              post.category.label.toLowerCase().contains(query);
        }).toList();

        return Scaffold(
          appBar: AppBar(
            title: const Text('Discover Donations'),
            actions: [
              FilterChip(
                selected: _onlyAvailable,
                label: const Text('Available'),
                onSelected: (value) => setState(() => _onlyAvailable = value),
                visualDensity: VisualDensity.compact,
              ),
              const SizedBox(width: 12),
            ],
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
            label: const Text('Donate Item'),
          ),
          body: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 10),
                child: TextField(
                  key: const ValueKey('discovery_search_field'),
                  controller: _searchController,
                  onChanged: (_) => setState(() {}),
                  decoration: InputDecoration(
                    hintText: 'Search items, locations, or donor name...',
                    prefixIcon: const Icon(Icons.search_rounded),
                    suffixIcon: _searchController.text.isEmpty
                        ? null
                        : IconButton(
                            tooltip: 'Clear search',
                            icon: const Icon(Icons.close_rounded),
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
                child: items.isEmpty
                    ? EmptyStateView(
                        icon: Icons.explore_outlined,
                        title: 'No available donations found',
                        message: _onlyAvailable
                            ? 'No matching items are currently available. Try switching off the Available filter or clearing your search.'
                            : 'No donation posts match your search yet.',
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
                        itemCount: items.length,
                        separatorBuilder: (_, _) => const SizedBox(height: 14),
                        itemBuilder: (context, index) {
                          final post = items[index];
                          return _DiscoveryCard(
                            post: post,
                            onTap: () => _showDetailSheet(context, post),
                            onClaim: post.status == DonationPostStatus.available
                                ? () async {
                                    await store.updateDonationPostStatus(
                                      post.id,
                                      DonationPostStatus.claimed,
                                    );
                                    if (!context.mounted) return;
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                        content: Text(
                                          'Marked "${post.title}" as claimed',
                                        ),
                                      ),
                                    );
                                  }
                                : null,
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

  void _showDetailSheet(BuildContext context, DonationPost post) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final statusColor = switch (post.status) {
      DonationPostStatus.available => AppTheme.success,
      DonationPostStatus.claimed => AppTheme.warning,
      DonationPostStatus.completed => AppTheme.accentSlate,
    };

    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (sheetContext) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 28),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (post.photos.isNotEmpty) ...[
                SizedBox(
                  height: 170,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: post.photos.length,
                    separatorBuilder: (_, _) => const SizedBox(width: 10),
                    itemBuilder: (context, i) => DonationPhotoTile(
                      photo: post.photos[i],
                      category: post.category,
                      width: 240,
                      height: 170,
                      isCover: i == 0,
                    ),
                  ),
                ),
                const SizedBox(height: 14),
              ],
              Wrap(
                spacing: 8,
                runSpacing: 6,
                children: [
                  StatusBadge(
                    label: post.category.label,
                    color: post.category.color,
                    icon: post.category.icon,
                  ),
                  StatusBadge(label: post.status.label, color: statusColor),
                  StatusBadge(
                    label: post.condition.label,
                    color: colors.primary,
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Text(
                post.title,
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                post.description,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: colors.onSurfaceVariant,
                  height: 1.45,
                ),
              ),
              const SizedBox(height: 14),
              _DetailInfoRow(
                icon: Icons.inventory_2_outlined,
                label: 'Quantity',
                value: post.quantitySummary,
              ),
              _DetailInfoRow(
                icon: Icons.location_on_outlined,
                label: 'Location',
                value: post.landmark.isNotEmpty
                    ? '${post.location} (${post.landmark})'
                    : post.location,
              ),
              const Divider(height: 22),
              Text(
                'Donor Details',
                style: theme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  CircleAvatar(
                    radius: 22,
                    backgroundColor: colors.primaryContainer,
                    child: Text(
                      DonoraFormatters.initials(post.postedBy),
                      style: TextStyle(
                        color: colors.primary,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          post.postedBy,
                          style: theme.textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        Text(
                          post.contactPhone.isNotEmpty
                              ? post.contactPhone
                              : 'Posted ${DonoraFormatters.relativeDate(post.postedAt)}',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: colors.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              if (post.status == DonationPostStatus.available) ...[
                const SizedBox(height: 18),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: () async {
                      await widget.store.updateDonationPostStatus(
                        post.id,
                        DonationPostStatus.claimed,
                      );
                      if (sheetContext.mounted) {
                        Navigator.of(sheetContext).pop();
                      }
                    },
                    icon: const Icon(Icons.volunteer_activism_outlined),
                    label: const Text('Request / Claim Item'),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _DiscoveryCard extends StatelessWidget {
  const _DiscoveryCard({
    required this.post,
    required this.onTap,
    this.onClaim,
  });

  final DonationPost post;
  final VoidCallback onTap;
  final VoidCallback? onClaim;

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
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Cover Image Header
            Stack(
              children: [
                if (post.photos.isNotEmpty)
                  DonationPhotoTile(
                    photo: post.photos.first,
                    category: post.category,
                    width: double.infinity,
                    height: 156,
                    borderRadius: 0,
                  )
                else
                  Container(
                    width: double.infinity,
                    height: 132,
                    color: post.category.color.withValues(alpha: 0.14),
                    child: Center(
                      child: Icon(
                        post.category.icon,
                        size: 46,
                        color: post.category.color,
                      ),
                    ),
                  ),
                Positioned(
                  left: 12,
                  top: 12,
                  child: StatusBadge(
                    label: post.status.label,
                    color: statusColor,
                  ),
                ),
                if (post.photos.length > 1)
                  Positioned(
                    right: 12,
                    bottom: 10,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: 0.65),
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.photo_library_outlined,
                            size: 13,
                            color: Colors.white,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            '${post.photos.length}',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),

            Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      StatusBadge(
                        label: post.category.label,
                        color: post.category.color,
                        icon: post.category.icon,
                      ),
                      const SizedBox(width: 6),
                      StatusBadge(
                        label: post.quantitySummary,
                        color: colors.primary,
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    post.title,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    post.description,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: colors.onSurfaceVariant,
                      height: 1.4,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Icon(
                        Icons.location_on_outlined,
                        size: 15,
                        color: colors.primary,
                      ),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          post.landmark.isNotEmpty
                              ? '${post.location} · ${post.landmark}'
                              : post.location,
                          style: theme.textTheme.labelSmall?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                  const Divider(height: 20),
                  // Donor Details Footer
                  Row(
                    children: [
                      CircleAvatar(
                        radius: 17,
                        backgroundColor: colors.primaryContainer,
                        child: Text(
                          DonoraFormatters.initials(post.postedBy),
                          style: TextStyle(
                            color: colors.primary,
                            fontSize: 11.5,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              post.postedBy,
                              style: theme.textTheme.labelLarge?.copyWith(
                                fontWeight: FontWeight.w700,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            Text(
                              post.contactPhone.isNotEmpty
                                  ? '${post.contactPhone} · ${DonoraFormatters.relativeDate(post.postedAt)}'
                                  : DonoraFormatters.relativeDate(post.postedAt),
                              style: theme.textTheme.labelSmall?.copyWith(
                                color: colors.onSurfaceVariant,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      ),
                      if (onClaim != null)
                        FilledButton.tonal(
                          onPressed: onClaim,
                          style: FilledButton.styleFrom(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 6,
                            ),
                            minimumSize: const Size(0, 32),
                          ),
                          child: const Text(
                            'Claim',
                            style: TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DetailInfoRow extends StatelessWidget {
  const _DetailInfoRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 17, color: colors.primary),
          const SizedBox(width: 8),
          Text(
            '$label: ',
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
          ),
          Expanded(
            child: Text(
              value,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
            ),
          ),
        ],
      ),
    );
  }
}
