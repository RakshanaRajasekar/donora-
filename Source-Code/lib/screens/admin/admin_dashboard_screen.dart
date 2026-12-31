import 'package:material_ui/material_ui.dart';

import '../../core/constants.dart';
import '../../core/formatters.dart';
import '../../models/complaint.dart';
import '../../providers/donora_store.dart';
import '../../services/auth_service.dart';
import '../../theme/app_theme.dart';
import '../../widgets/empty_state_view.dart';
import '../../widgets/stat_card.dart';
import '../../widgets/status_badge.dart';

class AdminDashboardScreen extends StatelessWidget {
  const AdminDashboardScreen({
    super.key,
    required this.store,
    this.authService,
  });

  final DonoraStore store;
  final AuthService? authService;

  @override
  Widget build(BuildContext context) {
    final listenables = <Listenable>[
      store,
      if (authService != null) authService!,
    ];

    return ListenableBuilder(
      listenable: Listenable.merge(listenables),
      builder: (context, _) {
        final usersCount =
            (authService?.users.length ?? 0) + store.donors.length;
        final donationsCount =
            store.donations.length + store.donationPosts.length;
        final requestsCount = store.donationRequests.length;
        final complaintsCount = store.complaints.length;

        return DefaultTabController(
          length: 5,
          child: Scaffold(
            appBar: AppBar(
              title: const Text('Admin Dashboard'),
              bottom: const TabBar(
                isScrollable: true,
                tabAlignment: TabAlignment.start,
                tabs: [
                  Tab(text: 'Users'),
                  Tab(text: 'Donations'),
                  Tab(text: 'Requests'),
                  Tab(text: 'Complaints'),
                  Tab(text: 'Activities'),
                ],
              ),
            ),
            body: Column(
              children: [
                // Top Admin KPI Strip
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 10, 16, 6),
                  child: Row(
                    children: [
                      Expanded(
                        child: StatCard(
                          label: 'Users',
                          value: '$usersCount',
                          icon: Icons.people_outline,
                          accentColor: AppTheme.accentSlate,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: StatCard(
                          label: 'Donations',
                          value: '$donationsCount',
                          icon: Icons.volunteer_activism_outlined,
                          accentColor: AppTheme.seed,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: StatCard(
                          label: 'Requests',
                          value: '$requestsCount',
                          icon: Icons.campaign_outlined,
                          accentColor: AppTheme.accentAmber,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: StatCard(
                          label: 'Complaints',
                          value: '$complaintsCount',
                          icon: Icons.report_problem_outlined,
                          accentColor: AppTheme.danger,
                        ),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: TabBarView(
                    children: [
                      _UsersTab(store: store, authService: authService),
                      _DonationsTab(store: store),
                      _RequestsTab(store: store),
                      _ComplaintsTab(store: store),
                      _ActivitiesTab(store: store),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _UsersTab extends StatelessWidget {
  const _UsersTab({required this.store, this.authService});

  final DonoraStore store;
  final AuthService? authService;

  @override
  Widget build(BuildContext context) {
    final registered = authService?.users ?? const [];
    final donors = store.donors;
    final currency = store.settings.currencyCode;

    if (registered.isEmpty && donors.isEmpty) {
      return const EmptyStateView(
        icon: Icons.people_outline,
        title: 'No users found',
        message: 'Registered accounts and community donors will appear here.',
      );
    }

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
      children: [
        if (registered.isNotEmpty) ...[
          Text(
            'Registered Accounts (${registered.length})',
            style: Theme.of(context).textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
          ),
          const SizedBox(height: 8),
          for (final user in registered) ...[
            Card(
              child: ListTile(
                leading: CircleAvatar(
                  backgroundColor: Color(user.avatarHex).withValues(alpha: 0.16),
                  child: Text(
                    DonoraFormatters.initials(user.fullName),
                    style: TextStyle(
                      color: Color(user.avatarHex),
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                title: Text(
                  user.fullName,
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
                subtitle: Text('${user.email} · ${user.phone}'),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    StatusBadge(
                      label: user.isVerified ? 'Verified' : 'Unverified',
                      color:
                          user.isVerified ? AppTheme.success : AppTheme.warning,
                    ),
                    PopupMenuButton<String>(
                      onSelected: (value) {
                        if (value == 'toggle') {
                          authService?.toggleUserVerified(user.id);
                        } else if (value == 'delete') {
                          authService?.deleteUser(user.id);
                        }
                      },
                      itemBuilder: (context) => [
                        PopupMenuItem(
                          value: 'toggle',
                          child: Text(
                            user.isVerified
                                ? 'Mark Unverified'
                                : 'Mark Verified',
                          ),
                        ),
                        const PopupMenuItem(
                          value: 'delete',
                          child: Text(
                            'Remove Account',
                            style: TextStyle(color: AppTheme.danger),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 8),
          ],
          const SizedBox(height: 12),
        ],
        Text(
          'Community Donors (${donors.length})',
          style: Theme.of(context).textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w800,
              ),
        ),
        const SizedBox(height: 8),
        for (final donor in donors) ...[
          Card(
            child: ListTile(
              leading: CircleAvatar(
                child: Text(DonoraFormatters.initials(donor.name)),
              ),
              title: Text(
                donor.name,
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
              subtitle: Text(
                '${donor.city.isEmpty ? donor.email : donor.city} · ${DonoraFormatters.currency(store.donorTotal(donor.id), currencyCode: currency)}',
              ),
              trailing: IconButton(
                tooltip: 'Remove donor',
                icon: const Icon(Icons.delete_outline, color: AppTheme.danger),
                onPressed: () => store.deleteDonor(donor.id),
              ),
            ),
          ),
          const SizedBox(height: 8),
        ],
      ],
    );
  }
}

class _DonationsTab extends StatelessWidget {
  const _DonationsTab({required this.store});

  final DonoraStore store;

  @override
  Widget build(BuildContext context) {
    final donations = store.donations;
    final posts = store.donationPosts;
    final donorsMap = store.donorsById;
    final campaignsMap = store.campaignsById;
    final currency = store.settings.currencyCode;

    if (donations.isEmpty && posts.isEmpty) {
      return const EmptyStateView(
        icon: Icons.volunteer_activism_outlined,
        title: 'No donations yet',
        message: 'Recorded donations and item posts will appear here.',
      );
    }

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
      children: [
        Text(
          'Item Donation Posts (${posts.length})',
          style: Theme.of(context).textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w800,
              ),
        ),
        const SizedBox(height: 8),
        for (final post in posts) ...[
          Card(
            child: ListTile(
              leading: Icon(post.category.icon, color: post.category.color),
              title: Text(
                post.title,
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
              subtitle: Text('${post.quantitySummary} · ${post.location}'),
              trailing: PopupMenuButton<String>(
                onSelected: (value) {
                  if (value == 'delete') {
                    store.deleteDonationPost(post.id);
                  } else {
                    store.updateDonationPostStatus(
                      post.id,
                      DonationPostStatus.fromName(value),
                    );
                  }
                },
                itemBuilder: (context) => [
                  for (final s in DonationPostStatus.values)
                    PopupMenuItem(value: s.name, child: Text('Mark ${s.label}')),
                  const PopupMenuItem(
                    value: 'delete',
                    child: Text(
                      'Delete Post',
                      style: TextStyle(color: AppTheme.danger),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 8),
        ],
        const SizedBox(height: 12),
        Text(
          'Ledger Donations (${donations.length})',
          style: Theme.of(context).textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w800,
              ),
        ),
        const SizedBox(height: 8),
        for (final d in donations) ...[
          Card(
            child: ListTile(
              title: Text(
                '${donorsMap[d.donorId]?.name ?? 'Donor'} · ${DonoraFormatters.currency(d.amount, currencyCode: currency)}',
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
              subtitle: Text(
                '${campaignsMap[d.campaignId]?.title ?? 'General'} · ${d.receiptNumber}',
              ),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  StatusBadge.forDonation(d.status),
                  PopupMenuButton<String>(
                    onSelected: (value) {
                      if (value == 'delete') {
                        store.deleteDonation(d.id);
                      } else {
                        store.updateDonationStatus(
                          d.id,
                          DonationStatus.fromName(value),
                        );
                      }
                    },
                    itemBuilder: (context) => [
                      for (final s in DonationStatus.values)
                        PopupMenuItem(
                          value: s.name,
                          child: Text('Mark ${s.label}'),
                        ),
                      const PopupMenuItem(
                        value: 'delete',
                        child: Text(
                          'Delete Record',
                          style: TextStyle(color: AppTheme.danger),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 8),
        ],
      ],
    );
  }
}

class _RequestsTab extends StatelessWidget {
  const _RequestsTab({required this.store});

  final DonoraStore store;

  @override
  Widget build(BuildContext context) {
    final requests = store.donationRequests;
    if (requests.isEmpty) {
      return const EmptyStateView(
        icon: Icons.campaign_outlined,
        title: 'No requests yet',
        message: 'Community donation requests will appear here.',
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
      itemCount: requests.length,
      separatorBuilder: (_, _) => const SizedBox(height: 8),
      itemBuilder: (context, index) {
        final req = requests[index];
        return Card(
          child: ListTile(
            leading: Icon(req.category.icon, color: req.urgency.color),
            title: Text(
              req.title,
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
            subtitle: Text(
              '${req.fulfilledQuantity}/${req.quantity} ${req.unit} · ${req.location}',
            ),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                StatusBadge(label: req.urgency.label, color: req.urgency.color),
                IconButton(
                  tooltip: 'Delete request',
                  icon: const Icon(Icons.delete_outline, color: AppTheme.danger),
                  onPressed: () => store.deleteDonationRequest(req.id),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _ComplaintsTab extends StatelessWidget {
  const _ComplaintsTab({required this.store});

  final DonoraStore store;

  @override
  Widget build(BuildContext context) {
    final complaints = store.complaints;

    return Scaffold(
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'admin_add_complaint_fab',
        onPressed: () => _openAddComplaintDialog(context),
        icon: const Icon(Icons.add_comment_outlined),
        label: const Text('Log Complaint'),
      ),
      body: complaints.isEmpty
          ? const EmptyStateView(
              icon: Icons.report_problem_outlined,
              title: 'No complaints',
              message: 'All community reports and disputes are clear.',
            )
          : ListView.separated(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
              itemCount: complaints.length,
              separatorBuilder: (_, _) => const SizedBox(height: 10),
              itemBuilder: (context, index) {
                final c = complaints[index];
                return _ComplaintCard(
                  complaint: c,
                  onStatusChange: (status) =>
                      store.updateComplaintStatus(c.id, status),
                  onDelete: () => store.deleteComplaint(c.id),
                );
              },
            ),
    );
  }

  Future<void> _openAddComplaintDialog(BuildContext context) async {
    final subjectController = TextEditingController();
    final descController = TextEditingController();
    final reporterController = TextEditingController();
    final targetController = TextEditingController();

    await showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Log Complaint'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: subjectController,
                decoration: const InputDecoration(labelText: 'Subject'),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: targetController,
                decoration: const InputDecoration(
                  labelText: 'Related Item / User (optional)',
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: reporterController,
                decoration: const InputDecoration(labelText: 'Reporter Name'),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: descController,
                maxLines: 3,
                decoration: const InputDecoration(labelText: 'Details'),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () async {
              if (subjectController.text.trim().isEmpty) return;
              await store.addComplaint(
                subject: subjectController.text,
                description: descController.text,
                reporterName: reporterController.text,
                targetLabel: targetController.text,
              );
              if (dialogContext.mounted) Navigator.of(dialogContext).pop();
            },
            child: const Text('Submit'),
          ),
        ],
      ),
    );

    subjectController.dispose();
    descController.dispose();
    reporterController.dispose();
    targetController.dispose();
  }
}

class _ComplaintCard extends StatelessWidget {
  const _ComplaintCard({
    required this.complaint,
    required this.onStatusChange,
    required this.onDelete,
  });

  final Complaint complaint;
  final ValueChanged<ComplaintStatus> onStatusChange;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                StatusBadge(
                  label: complaint.status.label,
                  color: complaint.status.color,
                  icon: complaint.status.icon,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    complaint.targetLabel,
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: colors.onSurfaceVariant,
                      fontWeight: FontWeight.w700,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                IconButton(
                  tooltip: 'Delete complaint',
                  icon: const Icon(Icons.delete_outline, size: 18),
                  onPressed: onDelete,
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              complaint.subject,
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              complaint.description,
              style: theme.textTheme.bodySmall?.copyWith(
                color: colors.onSurfaceVariant,
                height: 1.4,
              ),
            ),
            if (complaint.resolutionNote.isNotEmpty) ...[
              const SizedBox(height: 6),
              Text(
                'Note: ${complaint.resolutionNote}',
                style: theme.textTheme.labelSmall?.copyWith(
                  color: AppTheme.success,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
            const SizedBox(height: 8),
            Text(
              'Reported by ${complaint.reporterName} · ${DonoraFormatters.relativeDate(complaint.createdAt)}',
              style: theme.textTheme.labelSmall?.copyWith(
                color: colors.onSurfaceVariant,
              ),
            ),
            const Divider(height: 18),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                for (final status in ComplaintStatus.values)
                  ChoiceChip(
                    visualDensity: VisualDensity.compact,
                    selected: complaint.status == status,
                    label: Text(
                      status.label,
                      style: const TextStyle(fontSize: 11.5),
                    ),
                    onSelected: (_) => onStatusChange(status),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _ActivitiesTab extends StatelessWidget {
  const _ActivitiesTab({required this.store});

  final DonoraStore store;

  @override
  Widget build(BuildContext context) {
    final entries = <({DateTime time, IconData icon, Color color, String title, String subtitle})>[
      for (final d in store.donations.take(5))
        (
          time: d.date,
          icon: Icons.receipt_long_outlined,
          color: AppTheme.seed,
          title: 'Donation ${d.receiptNumber}',
          subtitle: '${d.status.label} · ${d.paymentMethod.label}',
        ),
      for (final r in store.donationRequests.take(5))
        (
          time: r.createdAt,
          icon: Icons.campaign_outlined,
          color: r.urgency.color,
          title: 'Request: ${r.title}',
          subtitle: '${r.status.label} · ${r.location}',
        ),
      for (final c in store.connections.take(5))
        (
          time: c.createdAt,
          icon: Icons.handshake_outlined,
          color: c.status.color,
          title: 'Connection: ${c.itemTitle}',
          subtitle: '${c.donorName} ↔ ${c.receiverName} (${c.status.label})',
        ),
      for (final t in store.trackings.take(5))
        (
          time: t.updatedAt,
          icon: t.status.icon,
          color: t.status.color,
          title: 'Tracking ${t.trackingCode}: ${t.status.label}',
          subtitle: '${t.itemTitle} · ${t.location}',
        ),
    ]..sort((a, b) => b.time.compareTo(a.time));

    if (entries.isEmpty) {
      return const EmptyStateView(
        icon: Icons.history_outlined,
        title: 'No application activities yet',
        message: 'Activity logs will appear here as users interact with Donora.',
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
      itemCount: entries.length,
      separatorBuilder: (_, _) => const SizedBox(height: 8),
      itemBuilder: (context, index) {
        final item = entries[index];
        return Card(
          child: ListTile(
            leading: CircleAvatar(
              backgroundColor: item.color.withValues(alpha: 0.14),
              child: Icon(item.icon, color: item.color, size: 20),
            ),
            title: Text(
              item.title,
              style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14),
            ),
            subtitle: Text(
              item.subtitle,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            trailing: Text(
              DonoraFormatters.relativeDate(item.time),
              style: Theme.of(context).textTheme.labelSmall,
            ),
          ),
        );
      },
    );
  }
}
