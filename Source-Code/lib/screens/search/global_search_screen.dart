import 'package:material_ui/material_ui.dart';

import '../../core/constants.dart';
import '../../core/donation_guides.dart';
import '../../core/formatters.dart';
import '../../models/donation_post.dart';
import '../../models/donation_request.dart';
import '../../models/donor.dart';
import '../../providers/donora_store.dart';
import '../../routes/app_routes.dart';
import '../../theme/app_theme.dart';
import '../../widgets/empty_state_view.dart';
import '../../widgets/status_badge.dart';
import '../donors/donor_detail_screen.dart';
import '../posts/donation_posts_feed_screen.dart';
import '../requests/donation_requests_feed_screen.dart';

enum SearchScope {
  all('All'),
  guides('Guides'),
  requests('Requests'),
  available('Available'),
  categories('Categories'),
  members('Members');

  const SearchScope(this.label);

  final String label;
}

class GlobalSearchScreen extends StatefulWidget {
  const GlobalSearchScreen({
    super.key,
    required this.store,
    this.initialQuery = '',
    this.userName,
  });

  final DonoraStore store;
  final String initialQuery;
  final String? userName;

  @override
  State<GlobalSearchScreen> createState() => _GlobalSearchScreenState();
}

class _GlobalSearchScreenState extends State<GlobalSearchScreen> {
  late final TextEditingController _controller;
  SearchScope _scope = SearchScope.all;

  static const List<String> _suggestions = [
    'food',
    'clothes',
    'books',
    'medical',
    'urgent',
    'guide',
  ];

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.initialQuery);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final store = widget.store;
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final query = _controller.text.trim().toLowerCase();

    final guides = DonationGuidesCatalog.all.where((g) {
      if (query.isEmpty) return true;
      return g.title.toLowerCase().contains(query) ||
          g.summary.toLowerCase().contains(query) ||
          g.category.label.toLowerCase().contains(query) ||
          g.keywords.any((k) => k.contains(query));
    }).toList();

    final requests = store.donationRequests.where((r) {
      if (query.isEmpty) return true;
      return r.title.toLowerCase().contains(query) ||
          r.description.toLowerCase().contains(query) ||
          r.location.toLowerCase().contains(query) ||
          r.urgency.label.toLowerCase().contains(query) ||
          r.requesterName.toLowerCase().contains(query) ||
          r.category.label.toLowerCase().contains(query);
    }).toList();

    final availablePosts = store.donationPosts.where((p) {
      if (p.status != DonationPostStatus.available) return false;
      if (query.isEmpty) return true;
      return p.title.toLowerCase().contains(query) ||
          p.description.toLowerCase().contains(query) ||
          p.location.toLowerCase().contains(query) ||
          p.postedBy.toLowerCase().contains(query) ||
          p.category.label.toLowerCase().contains(query);
    }).toList();

    final categories = CampaignCategory.values.where((c) {
      if (query.isEmpty) return true;
      return c.label.toLowerCase().contains(query);
    }).toList();

    final members = store.donors.where((d) {
      if (query.isEmpty) return true;
      return d.name.toLowerCase().contains(query) ||
          d.city.toLowerCase().contains(query) ||
          d.organization.toLowerCase().contains(query) ||
          d.email.toLowerCase().contains(query);
    }).toList();

    final showGuides =
        (_scope == SearchScope.all || _scope == SearchScope.guides) &&
            guides.isNotEmpty;
    final showRequests =
        (_scope == SearchScope.all || _scope == SearchScope.requests) &&
            requests.isNotEmpty;
    final showAvailable =
        (_scope == SearchScope.all || _scope == SearchScope.available) &&
            availablePosts.isNotEmpty;
    final showCategories =
        (_scope == SearchScope.all || _scope == SearchScope.categories) &&
            categories.isNotEmpty;
    final showMembers =
        (_scope == SearchScope.all || _scope == SearchScope.members) &&
            members.isNotEmpty;

    final hasResults = showGuides ||
        showRequests ||
        showAvailable ||
        showCategories ||
        showMembers;

    return Scaffold(
      appBar: AppBar(
        titleSpacing: 0,
        title: Padding(
          padding: const EdgeInsets.only(right: 12),
          child: TextField(
            key: const ValueKey('global_search_input'),
            controller: _controller,
            autofocus: widget.initialQuery.isEmpty,
            onChanged: (_) => setState(() {}),
            decoration: InputDecoration(
              hintText: 'Guides, requests, items, categories, members...',
              prefixIcon: const Icon(Icons.search_rounded),
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 14,
                vertical: 10,
              ),
              suffixIcon: _controller.text.isEmpty
                  ? null
                  : IconButton(
                      tooltip: 'Clear search',
                      icon: const Icon(Icons.close_rounded),
                      onPressed: () {
                        _controller.clear();
                        setState(() {});
                      },
                    ),
            ),
          ),
        ),
      ),
      body: Column(
        children: [
          SizedBox(
            height: 46,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.fromLTRB(16, 6, 16, 4),
              children: [
                for (final scope in SearchScope.values)
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      selected: _scope == scope,
                      label: Text(scope.label),
                      onSelected: (_) => setState(() => _scope = scope),
                    ),
                  ),
              ],
            ),
          ),
          if (query.isEmpty)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Wrap(
                  spacing: 8,
                  runSpacing: 6,
                  children: [
                    for (final tip in _suggestions)
                      ActionChip(
                        avatar: const Icon(Icons.trending_up_rounded, size: 15),
                        label: Text(tip),
                        onPressed: () {
                          _controller.text = tip;
                          setState(() {});
                        },
                      ),
                  ],
                ),
              ),
            ),
          Expanded(
            child: !hasResults
                ? EmptyStateView(
                    icon: Icons.search_off_rounded,
                    title: 'No matches found',
                    message:
                        'Try searching another keyword like food, books, urgent, or switch the filter above.',
                  )
                : ListView(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
                    children: [
                      if (showGuides) ...[
                        _GroupTitle(
                          icon: Icons.menu_book_outlined,
                          title: 'Donation Guides',
                          count: guides.length,
                        ),
                        for (final guide in guides) ...[
                          _GuideTile(
                            guide: guide,
                            onTap: () => _showGuideSheet(context, guide),
                          ),
                          const SizedBox(height: 8),
                        ],
                        const SizedBox(height: 10),
                      ],
                      if (showRequests) ...[
                        _GroupTitle(
                          icon: Icons.campaign_outlined,
                          title: 'Donation Requests',
                          count: requests.length,
                        ),
                        for (final req in requests) ...[
                          _RequestResultTile(
                            request: req,
                            onTap: () => AppRoutes.push(
                              context,
                              DonationRequestsFeedScreen(
                                store: store,
                                requesterName: widget.userName,
                              ),
                            ),
                          ),
                          const SizedBox(height: 8),
                        ],
                        const SizedBox(height: 10),
                      ],
                      if (showAvailable) ...[
                        _GroupTitle(
                          icon: Icons.inventory_2_outlined,
                          title: 'Available Donations',
                          count: availablePosts.length,
                        ),
                        for (final post in availablePosts) ...[
                          _PostResultTile(
                            post: post,
                            onTap: () => AppRoutes.push(
                              context,
                              DonationPostsFeedScreen(
                                store: store,
                                postedByName: widget.userName,
                              ),
                            ),
                          ),
                          const SizedBox(height: 8),
                        ],
                        const SizedBox(height: 10),
                      ],
                      if (showCategories) ...[
                        _GroupTitle(
                          icon: Icons.category_outlined,
                          title: 'Categories',
                          count: categories.length,
                        ),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            for (final cat in categories)
                              ActionChip(
                                avatar: Icon(
                                  cat.icon,
                                  size: 16,
                                  color: cat.color,
                                ),
                                label: Text(cat.label),
                                onPressed: () => AppRoutes.push(
                                  context,
                                  DonationPostsFeedScreen(
                                    store: store,
                                    postedByName: widget.userName,
                                  ),
                                ),
                              ),
                          ],
                        ),
                        const SizedBox(height: 18),
                      ],
                      if (showMembers) ...[
                        _GroupTitle(
                          icon: Icons.people_outline,
                          title: 'Community Members',
                          count: members.length,
                        ),
                        for (final member in members) ...[
                          _MemberResultTile(
                            member: member,
                            totalGiven: store.donorTotal(member.id),
                            currencyCode: store.settings.currencyCode,
                            onTap: () => AppRoutes.push(
                              context,
                              DonorDetailScreen(
                                store: store,
                                donorId: member.id,
                              ),
                            ),
                          ),
                          const SizedBox(height: 8),
                        ],
                      ],
                      if (query.isNotEmpty)
                        Padding(
                          padding: const EdgeInsets.only(top: 12),
                          child: Text(
                            'Showing results for "$query"',
                            textAlign: TextAlign.center,
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: colors.onSurfaceVariant,
                            ),
                          ),
                        ),
                    ],
                  ),
          ),
        ],
      ),
    );
  }

  void _showGuideSheet(BuildContext context, DonationGuide guide) {
    final theme = Theme.of(context);
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (context) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: guide.category.color.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Icon(guide.icon, color: guide.category.color),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        guide.title,
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      Text(
                        guide.category.label,
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: guide.category.color,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              guide.summary,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 14),
            for (var i = 0; i < guide.steps.length; i++)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    CircleAvatar(
                      radius: 11,
                      backgroundColor:
                          guide.category.color.withValues(alpha: 0.15),
                      child: Text(
                        '${i + 1}',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w800,
                          color: guide.category.color,
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        guide.steps[i],
                        style: theme.textTheme.bodySmall?.copyWith(height: 1.4),
                      ),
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

class _GroupTitle extends StatelessWidget {
  const _GroupTitle({
    required this.icon,
    required this.title,
    required this.count,
  });

  final IconData icon;
  final String title;
  final int count;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 8, top: 4),
      child: Row(
        children: [
          Icon(icon, size: 17, color: theme.colorScheme.primary),
          const SizedBox(width: 6),
          Text(
            title,
            style: theme.textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(width: 6),
          Text(
            '($count)',
            style: theme.textTheme.labelSmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

class _GuideTile extends StatelessWidget {
  const _GuideTile({required this.guide, required this.onTap});

  final DonationGuide guide;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        onTap: onTap,
        leading: CircleAvatar(
          backgroundColor: guide.category.color.withValues(alpha: 0.14),
          child: Icon(guide.icon, color: guide.category.color, size: 20),
        ),
        title: Text(
          guide.title,
          style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14),
        ),
        subtitle: Text(
          guide.summary,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        trailing: const Icon(Icons.chevron_right),
      ),
    );
  }
}

class _RequestResultTile extends StatelessWidget {
  const _RequestResultTile({required this.request, required this.onTap});

  final DonationRequest request;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        onTap: onTap,
        leading: CircleAvatar(
          backgroundColor: request.urgency.color.withValues(alpha: 0.14),
          child: Icon(
            request.category.icon,
            color: request.urgency.color,
            size: 20,
          ),
        ),
        title: Text(
          request.title,
          style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14),
        ),
        subtitle: Text(
          '${request.remainingQuantity} ${request.unit} left · ${request.location}',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        trailing: StatusBadge(
          label: request.urgency.label,
          color: request.urgency.color,
        ),
      ),
    );
  }
}

class _PostResultTile extends StatelessWidget {
  const _PostResultTile({required this.post, required this.onTap});

  final DonationPost post;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        onTap: onTap,
        leading: CircleAvatar(
          backgroundColor: post.category.color.withValues(alpha: 0.14),
          child: Icon(post.category.icon, color: post.category.color, size: 20),
        ),
        title: Text(
          post.title,
          style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14),
        ),
        subtitle: Text(
          '${post.quantitySummary} · ${post.location}',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        trailing: const StatusBadge(
          label: 'Available',
          color: AppTheme.success,
        ),
      ),
    );
  }
}

class _MemberResultTile extends StatelessWidget {
  const _MemberResultTile({
    required this.member,
    required this.totalGiven,
    required this.currencyCode,
    required this.onTap,
  });

  final Donor member;
  final double totalGiven;
  final String currencyCode;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final tier = DonorTier.fromTotal(totalGiven);
    return Card(
      child: ListTile(
        onTap: onTap,
        leading: CircleAvatar(
          backgroundColor: tier.color.withValues(alpha: 0.16),
          child: Text(
            DonoraFormatters.initials(member.name),
            style: TextStyle(
              color: tier.color,
              fontWeight: FontWeight.w800,
              fontSize: 13,
            ),
          ),
        ),
        title: Text(
          member.name,
          style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14),
        ),
        subtitle: Text(
          member.organization.isNotEmpty
              ? '${member.organization} · ${member.city}'
              : member.city,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        trailing: Text(
          DonoraFormatters.compactCurrency(
            totalGiven,
            currencyCode: currencyCode,
          ),
          style: const TextStyle(fontWeight: FontWeight.w800),
        ),
      ),
    );
  }
}
