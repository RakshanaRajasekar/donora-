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

enum DateRangeFilter {
  any('Any time'),
  today('Today'),
  last7Days('Last 7 days'),
  last30Days('Last 30 days');

  const DateRangeFilter(this.label);

  final String label;

  bool matches(DateTime date, {DateTime? now}) {
    if (this == DateRangeFilter.any) return true;
    final current = now ?? DateTime.now();
    final diffDays = DateTime(current.year, current.month, current.day)
        .difference(DateTime(date.year, date.month, date.day))
        .inDays;
    return switch (this) {
      DateRangeFilter.any => true,
      DateRangeFilter.today => diffDays <= 0,
      DateRangeFilter.last7Days => diffDays <= 7,
      DateRangeFilter.last30Days => diffDays <= 30,
    };
  }
}

enum AvailabilityFilter {
  all('All statuses'),
  availableOnly('Available / Open'),
  inProgress('Claimed / Partial'),
  completed('Completed / Fulfilled');

  const AvailabilityFilter(this.label);

  final String label;

  bool matchesPost(DonationPostStatus status) {
    return switch (this) {
      AvailabilityFilter.all => true,
      AvailabilityFilter.availableOnly =>
        status == DonationPostStatus.available,
      AvailabilityFilter.inProgress => status == DonationPostStatus.claimed,
      AvailabilityFilter.completed => status == DonationPostStatus.completed,
    };
  }

  bool matchesRequest(DonationRequestStatus status) {
    return switch (this) {
      AvailabilityFilter.all => true,
      AvailabilityFilter.availableOnly =>
        status == DonationRequestStatus.open,
      AvailabilityFilter.inProgress =>
        status == DonationRequestStatus.partiallyFulfilled,
      AvailabilityFilter.completed =>
        status == DonationRequestStatus.fulfilled,
    };
  }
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
  CampaignCategory? _categoryFilter;
  String? _locationFilter;
  DateRangeFilter _dateFilter = DateRangeFilter.any;
  AvailabilityFilter _availabilityFilter = AvailabilityFilter.all;

  static const List<String> _suggestions = [
    'food',
    'clothes',
    'books',
    'medical',
    'urgent',
    'guide',
  ];

  int get _activeFilterCount {
    var count = 0;
    if (_categoryFilter != null) count++;
    if (_locationFilter != null && _locationFilter!.trim().isNotEmpty) count++;
    if (_dateFilter != DateRangeFilter.any) count++;
    if (_availabilityFilter != AvailabilityFilter.all) count++;
    return count;
  }

  List<String> _availableLocations(DonoraStore store) {
    final set = <String>{};
    for (final p in store.donationPosts) {
      if (p.location.trim().isNotEmpty) set.add(p.location.trim());
    }
    for (final r in store.donationRequests) {
      if (r.location.trim().isNotEmpty) set.add(r.location.trim());
    }
    for (final d in store.donors) {
      if (d.city.trim().isNotEmpty) set.add(d.city.trim());
    }
    final list = set.toList()..sort();
    return list;
  }

  void _clearFilters() {
    setState(() {
      _categoryFilter = null;
      _locationFilter = null;
      _dateFilter = DateRangeFilter.any;
      _availabilityFilter = AvailabilityFilter.all;
    });
  }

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
    final locQuery = (_locationFilter ?? '').trim().toLowerCase();

    final guides = DonationGuidesCatalog.all.where((g) {
      if (_categoryFilter != null && g.category != _categoryFilter) {
        return false;
      }
      if (query.isEmpty) return true;
      return g.title.toLowerCase().contains(query) ||
          g.summary.toLowerCase().contains(query) ||
          g.category.label.toLowerCase().contains(query) ||
          g.keywords.any((k) => k.contains(query));
    }).toList();

    final requests = store.donationRequests.where((r) {
      if (_categoryFilter != null && r.category != _categoryFilter) {
        return false;
      }
      if (locQuery.isNotEmpty &&
          !r.location.toLowerCase().contains(locQuery)) {
        return false;
      }
      if (!_dateFilter.matches(r.createdAt)) return false;
      if (!_availabilityFilter.matchesRequest(r.status)) return false;
      if (query.isEmpty) return true;
      return r.title.toLowerCase().contains(query) ||
          r.description.toLowerCase().contains(query) ||
          r.location.toLowerCase().contains(query) ||
          r.urgency.label.toLowerCase().contains(query) ||
          r.requesterName.toLowerCase().contains(query) ||
          r.category.label.toLowerCase().contains(query);
    }).toList();

    final availablePosts = store.donationPosts.where((p) {
      if (_categoryFilter != null && p.category != _categoryFilter) {
        return false;
      }
      if (locQuery.isNotEmpty &&
          !p.location.toLowerCase().contains(locQuery)) {
        return false;
      }
      if (!_dateFilter.matches(p.postedAt)) return false;
      if (!_availabilityFilter.matchesPost(p.status)) return false;
      if (query.isEmpty) return true;
      return p.title.toLowerCase().contains(query) ||
          p.description.toLowerCase().contains(query) ||
          p.location.toLowerCase().contains(query) ||
          p.postedBy.toLowerCase().contains(query) ||
          p.category.label.toLowerCase().contains(query);
    }).toList();

    final categories = CampaignCategory.values.where((c) {
      if (_categoryFilter != null && c != _categoryFilter) return false;
      if (query.isEmpty) return true;
      return c.label.toLowerCase().contains(query);
    }).toList();

    final members = store.donors.where((d) {
      if (locQuery.isNotEmpty && !d.city.toLowerCase().contains(locQuery)) {
        return false;
      }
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
          padding: const EdgeInsets.only(right: 4),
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
        actions: [
          Stack(
            alignment: Alignment.center,
            children: [
              IconButton(
                key: const ValueKey('open_search_filters_button'),
                tooltip: 'Filters',
                onPressed: () => _openFiltersSheet(store),
                icon: Icon(
                  Icons.tune_rounded,
                  color: _activeFilterCount > 0 ? colors.primary : null,
                ),
              ),
              if (_activeFilterCount > 0)
                Positioned(
                  right: 8,
                  top: 8,
                  child: Container(
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      color: colors.primary,
                      shape: BoxShape.circle,
                    ),
                    child: Text(
                      '$_activeFilterCount',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 9.5,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ),
            ],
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
          if (_activeFilterCount > 0)
            SizedBox(
              height: 42,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.fromLTRB(16, 2, 16, 4),
                children: [
                  if (_categoryFilter != null)
                    Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: InputChip(
                        label: Text(_categoryFilter!.label),
                        onDeleted: () => setState(() => _categoryFilter = null),
                      ),
                    ),
                  if (_locationFilter != null && _locationFilter!.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: InputChip(
                        avatar: const Icon(Icons.location_on_outlined, size: 15),
                        label: Text(_locationFilter!),
                        onDeleted: () => setState(() => _locationFilter = null),
                      ),
                    ),
                  if (_dateFilter != DateRangeFilter.any)
                    Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: InputChip(
                        avatar: const Icon(Icons.calendar_today_outlined, size: 14),
                        label: Text(_dateFilter.label),
                        onDeleted: () =>
                            setState(() => _dateFilter = DateRangeFilter.any),
                      ),
                    ),
                  if (_availabilityFilter != AvailabilityFilter.all)
                    Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: InputChip(
                        avatar: const Icon(Icons.check_circle_outline, size: 15),
                        label: Text(_availabilityFilter.label),
                        onDeleted: () => setState(
                          () => _availabilityFilter = AvailabilityFilter.all,
                        ),
                      ),
                    ),
                  TextButton(
                    onPressed: _clearFilters,
                    child: const Text('Clear all'),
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

  Future<void> _openFiltersSheet(DonoraStore store) async {
    final locations = _availableLocations(store);
    final locationController =
        TextEditingController(text: _locationFilter ?? '');
    var tempCategory = _categoryFilter;
    var tempDate = _dateFilter;
    var tempAvailability = _availabilityFilter;

    await showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (sheetContext) => StatefulBuilder(
        builder: (context, setSheetState) {
          final theme = Theme.of(context);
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
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Search Filters',
                        style: theme.textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      TextButton(
                        onPressed: () {
                          setSheetState(() {
                            tempCategory = null;
                            tempDate = DateRangeFilter.any;
                            tempAvailability = AvailabilityFilter.all;
                            locationController.clear();
                          });
                        },
                        child: const Text('Reset'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Text(
                    'Category',
                    style: theme.textTheme.labelLarge?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 6,
                    children: [
                      ChoiceChip(
                        selected: tempCategory == null,
                        label: const Text('All'),
                        onSelected: (_) =>
                            setSheetState(() => tempCategory = null),
                      ),
                      for (final cat in CampaignCategory.values)
                        ChoiceChip(
                          selected: tempCategory == cat,
                          label: Text(cat.label),
                          onSelected: (_) => setSheetState(
                            () => tempCategory =
                                tempCategory == cat ? null : cat,
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Location',
                    style: theme.textTheme.labelLarge?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 8),
                  TextField(
                    controller: locationController,
                    decoration: const InputDecoration(
                      hintText: 'City, area, or neighborhood...',
                      prefixIcon: Icon(Icons.location_on_outlined),
                    ),
                  ),
                  if (locations.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 6,
                      children: [
                        for (final loc in locations)
                          ActionChip(
                            label: Text(loc),
                            onPressed: () => setSheetState(
                              () => locationController.text = loc,
                            ),
                          ),
                      ],
                    ),
                  ],
                  const SizedBox(height: 16),
                  Text(
                    'Date',
                    style: theme.textTheme.labelLarge?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 6,
                    children: [
                      for (final range in DateRangeFilter.values)
                        ChoiceChip(
                          selected: tempDate == range,
                          label: Text(range.label),
                          onSelected: (_) =>
                              setSheetState(() => tempDate = range),
                        ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Availability',
                    style: theme.textTheme.labelLarge?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 6,
                    children: [
                      for (final avail in AvailabilityFilter.values)
                        ChoiceChip(
                          selected: tempAvailability == avail,
                          label: Text(avail.label),
                          onSelected: (_) =>
                              setSheetState(() => tempAvailability = avail),
                        ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  FilledButton.icon(
                    onPressed: () {
                      setState(() {
                        _categoryFilter = tempCategory;
                        _locationFilter =
                            locationController.text.trim().isEmpty
                                ? null
                                : locationController.text.trim();
                        _dateFilter = tempDate;
                        _availabilityFilter = tempAvailability;
                      });
                      Navigator.of(sheetContext).pop();
                    },
                    icon: const Icon(Icons.check_rounded),
                    label: const Text('Apply Filters'),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
    locationController.dispose();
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
