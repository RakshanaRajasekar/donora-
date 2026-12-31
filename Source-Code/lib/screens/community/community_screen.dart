import 'dart:convert';

import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/constants.dart';
import '../../models/community_activity.dart';
import '../../providers/donora_store.dart';
import '../../routes/app_routes.dart';
import '../../theme/app_theme.dart';
import '../../widgets/status_badge.dart';
import '../discovery/donation_discovery_screen.dart';
import '../requests/donation_requests_feed_screen.dart';

class CommunityScreen extends StatefulWidget {
  const CommunityScreen({
    super.key,
    required this.store,
    this.userName,
  });

  final DonoraStore store;
  final String? userName;

  @override
  State<CommunityScreen> createState() => _CommunityScreenState();
}

class _CommunityScreenState extends State<CommunityScreen> {
  static const List<String> _cities = [
    'All',
    'Bengaluru',
    'Chennai',
    'Mumbai',
    'Pune',
  ];

  String _selectedCity = 'All';
  List<CommunityActivity> _activities = CommunityActivity.defaults();

  @override
  void initState() {
    super.initState();
    _loadJoinedState();
  }

  Future<void> _loadJoinedState() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(DonoraConstants.storageKeyCommunityActivities);
    if (raw == null || raw.isEmpty) return;
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! List) return;
      final joinedIds = decoded.whereType<String>().toSet();
      if (!mounted) return;
      setState(() {
        _activities = [
          for (final act in CommunityActivity.defaults())
            joinedIds.contains(act.id)
                ? act.copyWith(isJoined: true, participants: act.participants + 1)
                : act,
        ];
      });
    } catch (_) {
      // Keep default activities if stored state is unreadable.
    }
  }

  Future<void> _toggleJoin(String activityId) async {
    setState(() {
      _activities = [
        for (final act in _activities)
          if (act.id == activityId)
            act.copyWith(
              isJoined: !act.isJoined,
              participants:
                  act.isJoined ? act.participants - 1 : act.participants + 1,
            )
          else
            act,
      ];
    });

    final prefs = await SharedPreferences.getInstance();
    final joinedIds = _activities
        .where((a) => a.isJoined)
        .map((a) => a.id)
        .toList();
    await prefs.setString(
      DonoraConstants.storageKeyCommunityActivities,
      jsonEncode(joinedIds),
    );
  }

  bool _matchesCity(String location) {
    if (_selectedCity == 'All') return true;
    return location.toLowerCase().contains(_selectedCity.toLowerCase());
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final store = widget.store;

    final nearbyPosts = store.donationPosts
        .where((p) =>
            p.status == DonationPostStatus.available &&
            _matchesCity(p.location))
        .toList();
    final nearbyRequests = store.donationRequests
        .where((r) =>
            r.status != DonationRequestStatus.fulfilled &&
            _matchesCity(r.location))
        .toList();
    final filteredActivities =
        _activities.where((a) => _matchesCity(a.location)).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Community'),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 6, 16, 32),
        children: [
          // Location filter chips
          SizedBox(
            height: 40,
            child: ListView(
              scrollDirection: Axis.horizontal,
              children: [
                for (final city in _cities)
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      selected: _selectedCity == city,
                      avatar: city == 'All'
                          ? null
                          : const Icon(Icons.location_on_outlined, size: 15),
                      label: Text(city),
                      onSelected: (_) => setState(() => _selectedCity = city),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 18),

          // Nearby Donation Opportunities Section
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Nearby Donation Opportunities',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
              TextButton(
                onPressed: () => AppRoutes.push(
                  context,
                  DonationDiscoveryScreen(
                    store: store,
                    postedByName: widget.userName,
                  ),
                ),
                child: const Text('See all'),
              ),
            ],
          ),
          const SizedBox(height: 6),
          if (nearbyPosts.isEmpty && nearbyRequests.isEmpty)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: Text(
                  'No nearby opportunities found for $_selectedCity.',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                ),
              ),
            )
          else ...[
            for (final post in nearbyPosts.take(2)) ...[
              Card(
                child: ListTile(
                  onTap: () => AppRoutes.push(
                    context,
                    DonationDiscoveryScreen(
                      store: store,
                      postedByName: widget.userName,
                    ),
                  ),
                  leading: CircleAvatar(
                    backgroundColor:
                        post.category.color.withValues(alpha: 0.14),
                    child: Icon(
                      post.category.icon,
                      color: post.category.color,
                      size: 20,
                    ),
                  ),
                  title: Text(
                    post.title,
                    style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 14,
                    ),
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
              ),
              const SizedBox(height: 8),
            ],
            for (final req in nearbyRequests.take(2)) ...[
              Card(
                child: ListTile(
                  onTap: () => AppRoutes.push(
                    context,
                    DonationRequestsFeedScreen(
                      store: store,
                      requesterName: widget.userName,
                    ),
                  ),
                  leading: CircleAvatar(
                    backgroundColor: req.urgency.color.withValues(alpha: 0.14),
                    child: Icon(
                      req.category.icon,
                      color: req.urgency.color,
                      size: 20,
                    ),
                  ),
                  title: Text(
                    req.title,
                    style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 14,
                    ),
                  ),
                  subtitle: Text(
                    '${req.remainingQuantity} ${req.unit} needed · ${req.location}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  trailing: StatusBadge(
                    label: req.urgency.label,
                    color: req.urgency.color,
                  ),
                ),
              ),
              const SizedBox(height: 8),
            ],
          ],
          const SizedBox(height: 18),

          // Community Activities Section
          Text(
            'Community Activities',
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 10),
          if (filteredActivities.isEmpty)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: Text(
                  'No community activities scheduled in $_selectedCity yet.',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                ),
              ),
            )
          else
            for (final activity in filteredActivities) ...[
              _ActivityCard(
                activity: activity,
                onToggleJoin: () => _toggleJoin(activity.id),
              ),
              const SizedBox(height: 12),
            ],
        ],
      ),
    );
  }
}

class _ActivityCard extends StatelessWidget {
  const _ActivityCard({
    required this.activity,
    required this.onToggleJoin,
  });

  final CommunityActivity activity;
  final VoidCallback onToggleJoin;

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
                  label: activity.category.label,
                  color: activity.category.color,
                  icon: activity.category.icon,
                ),
                const Spacer(),
                StatusBadge(
                  label: '${activity.distanceKm.toStringAsFixed(1)} km away',
                  color: colors.primary,
                  icon: Icons.near_me_outlined,
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              activity.title,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              activity.description,
              style: theme.textTheme.bodySmall?.copyWith(
                color: colors.onSurfaceVariant,
                height: 1.4,
              ),
            ),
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
                    '${activity.location} · ${activity.dateLabel}',
                    style: theme.textTheme.labelSmall?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
            const Divider(height: 20),
            Row(
              children: [
                Icon(
                  Icons.groups_outlined,
                  size: 16,
                  color: colors.onSurfaceVariant,
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    '${activity.participants} joined · ${activity.organizer}',
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: colors.onSurfaceVariant,
                      fontWeight: FontWeight.w600,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                if (activity.isJoined)
                  OutlinedButton.icon(
                    onPressed: onToggleJoin,
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppTheme.success,
                      side: const BorderSide(color: AppTheme.success),
                    ),
                    icon: const Icon(Icons.check_rounded, size: 17),
                    label: const Text('Joined'),
                  )
                else
                  FilledButton.icon(
                    onPressed: onToggleJoin,
                    icon: const Icon(Icons.volunteer_activism_outlined, size: 17),
                    label: const Text('Join'),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
