import 'package:material_ui/material_ui.dart';

import '../../core/constants.dart';
import '../../core/formatters.dart';
import '../../providers/donora_store.dart';
import '../../routes/app_routes.dart';
import '../../services/auth_service.dart';
import '../../theme/app_theme.dart';
import '../../widgets/stat_card.dart';
import '../../widgets/status_badge.dart';
import '../connections/connections_screen.dart';
import '../posts/donation_posts_feed_screen.dart';
import '../profile/user_profile_screen.dart';
import '../requests/donation_requests_feed_screen.dart';
import '../tracking/donation_tracking_screen.dart';

class PersonalDashboardScreen extends StatelessWidget {
  const PersonalDashboardScreen({
    super.key,
    required this.store,
    this.authService,
    this.userName,
  });

  final DonoraStore store;
  final AuthService? authService;
  final String? userName;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: store,
      builder: (context, _) {
        final theme = Theme.of(context);
        final colors = theme.colorScheme;
        final currency = store.settings.currencyCode;
        final displayName =
            userName != null && userName!.trim().isNotEmpty
                ? userName!.trim()
                : 'Community Member';

        final totalDonationsCount =
            store.completedDonationCount + store.donationPosts.length;
        final openRequestsCount = store.donationRequests
            .where((r) => r.status != DonationRequestStatus.fulfilled)
            .length;
        final completedTrackedCount = store.trackings
            .where((t) => t.status == TrackingStatus.completed)
            .length;
        final completedTotalCount =
            store.completedDonationCount + completedTrackedCount;

        final pendingConnections = store.connections
            .where((c) => c.status == ConnectionStatus.pending)
            .toList();
        final activeTrackings = store.trackings
            .where(
              (t) =>
                  t.status == TrackingStatus.pending ||
                  t.status == TrackingStatus.accepted ||
                  t.status == TrackingStatus.inProgress,
            )
            .toList();
        final pendingActivitiesCount = store.pendingDonationCount +
            pendingConnections.length +
            activeTrackings.length;

        final completedTrackings = store.trackings
            .where((t) => t.status == TrackingStatus.completed)
            .toList();

        return Scaffold(
          appBar: AppBar(
            title: const Text('My Dashboard'),
            actions: [
              IconButton(
                tooltip: 'Edit Profile',
                onPressed: () => AppRoutes.push(
                  context,
                  UserProfileScreen(
                    store: store,
                    authService: authService,
                  ),
                ),
                icon: const Icon(Icons.edit_outlined),
              ),
            ],
          ),
          body: ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
            children: [
              // Profile Banner
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      CircleAvatar(
                        radius: 26,
                        backgroundColor: colors.primaryContainer,
                        child: Text(
                          DonoraFormatters.initials(displayName),
                          style: TextStyle(
                            color: colors.primary,
                            fontWeight: FontWeight.w800,
                            fontSize: 17,
                          ),
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              displayName,
                              style: theme.textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            Text(
                              'Verified total: ${DonoraFormatters.currency(store.totalRaised, currencyCode: currency)}',
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: colors.onSurfaceVariant,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // 2x2 Summary KPI Grid
              Row(
                children: [
                  Expanded(
                    child: StatCard(
                      label: 'Total Donations',
                      value: '$totalDonationsCount',
                      icon: Icons.volunteer_activism_outlined,
                      subtitle: '${store.donationPosts.length} item posts',
                      accentColor: colors.primary,
                      onTap: () => AppRoutes.push(
                        context,
                        DonationPostsFeedScreen(
                          store: store,
                          postedByName: userName,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: StatCard(
                      label: 'Donation Requests',
                      value: '$openRequestsCount',
                      icon: Icons.campaign_outlined,
                      subtitle: '${store.donationRequests.length} total',
                      accentColor: AppTheme.accentAmber,
                      onTap: () => AppRoutes.push(
                        context,
                        DonationRequestsFeedScreen(
                          store: store,
                          requesterName: userName,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: StatCard(
                      label: 'Completed Donations',
                      value: '$completedTotalCount',
                      icon: Icons.check_circle_outline,
                      subtitle: '$completedTrackedCount deliveries',
                      accentColor: AppTheme.success,
                      onTap: () => AppRoutes.push(
                        context,
                        DonationTrackingScreen(store: store),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: StatCard(
                      label: 'Pending Activities',
                      value: '$pendingActivitiesCount',
                      icon: Icons.pending_actions_outlined,
                      subtitle: '${pendingConnections.length} connections',
                      accentColor: AppTheme.warning,
                      onTap: () => AppRoutes.push(
                        context,
                        ConnectionsScreen(
                          store: store,
                          currentUserName: userName,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),

              // Pending Activities Section
              Text(
                'Pending Activities ($pendingActivitiesCount)',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 8),
              if (pendingConnections.isEmpty && activeTrackings.isEmpty)
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(18),
                    child: Text(
                      'All caught up! No pending activities right now.',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                  ),
                )
              else ...[
                for (final conn in pendingConnections) ...[
                  Card(
                    child: ListTile(
                      onTap: () => AppRoutes.push(
                        context,
                        ConnectionsScreen(
                          store: store,
                          currentUserName: userName,
                        ),
                      ),
                      leading: CircleAvatar(
                        backgroundColor:
                            ConnectionStatus.pending.color.withValues(alpha: 0.14),
                        child: Icon(
                          Icons.handshake_outlined,
                          color: ConnectionStatus.pending.color,
                          size: 20,
                        ),
                      ),
                      title: Text(
                        conn.itemTitle,
                        style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 14,
                        ),
                      ),
                      subtitle: Text(
                        '${conn.donorName} ↔ ${conn.receiverName}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      trailing: StatusBadge(
                        label: conn.status.label,
                        color: conn.status.color,
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                ],
                for (final trk in activeTrackings) ...[
                  Card(
                    child: ListTile(
                      onTap: () => AppRoutes.push(
                        context,
                        DonationTrackingScreen(store: store),
                      ),
                      leading: CircleAvatar(
                        backgroundColor:
                            trk.status.color.withValues(alpha: 0.14),
                        child: Icon(
                          trk.status.icon,
                          color: trk.status.color,
                          size: 20,
                        ),
                      ),
                      title: Text(
                        trk.itemTitle,
                        style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 14,
                        ),
                      ),
                      subtitle: Text(
                        '${trk.trackingCode} · ${trk.location}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      trailing: StatusBadge(
                        label: trk.status.label,
                        color: trk.status.color,
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                ],
              ],
              const SizedBox(height: 16),

              // Completed Donations Section
              Text(
                'Completed Deliveries (${completedTrackings.length})',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 8),
              if (completedTrackings.isEmpty)
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(18),
                    child: Text(
                      'No completed deliveries recorded yet.',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                  ),
                )
              else
                for (final trk in completedTrackings) ...[
                  Card(
                    child: ListTile(
                      onTap: () => AppRoutes.push(
                        context,
                        DonationTrackingScreen(store: store),
                      ),
                      leading: CircleAvatar(
                        backgroundColor:
                            AppTheme.success.withValues(alpha: 0.14),
                        child: const Icon(
                          Icons.check_circle_outline,
                          color: AppTheme.success,
                          size: 20,
                        ),
                      ),
                      title: Text(
                        trk.itemTitle,
                        style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 14,
                        ),
                      ),
                      subtitle: Text(
                        '${trk.quantitySummary} · ${trk.location}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      trailing: const StatusBadge(
                        label: 'Completed',
                        color: AppTheme.success,
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                ],
            ],
          ),
        );
      },
    );
  }
}
