import 'package:material_ui/material_ui.dart';

import '../../core/constants.dart';
import '../../core/formatters.dart';
import '../../providers/donora_store.dart';
import '../../routes/app_routes.dart';
import '../../widgets/donation_tile.dart';
import '../../widgets/empty_state_view.dart';
import '../posts/donation_posts_feed_screen.dart';
import 'donation_detail_screen.dart';
import 'donation_form_screen.dart';

class DonationsScreen extends StatefulWidget {
  const DonationsScreen({super.key, required this.store});

  final DonoraStore store;

  @override
  State<DonationsScreen> createState() => _DonationsScreenState();
}

enum _DonationFilter { all, completed, pending, recurring, refunded }

class _DonationsScreenState extends State<DonationsScreen> {
  final TextEditingController _searchController = TextEditingController();
  _DonationFilter _filter = _DonationFilter.all;
  PaymentMethod? _methodFilter;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final store = widget.store;
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final currency = store.settings.currencyCode;
    final donorsMap = store.donorsById;
    final campaignsMap = store.campaignsById;
    final query = _searchController.text.trim().toLowerCase();

    final filtered = store.donations.where((d) {
      final matchesFilter = switch (_filter) {
        _DonationFilter.all => true,
        _DonationFilter.completed => d.status == DonationStatus.completed,
        _DonationFilter.pending => d.status == DonationStatus.pending,
        _DonationFilter.recurring => d.isRecurring,
        _DonationFilter.refunded => d.status == DonationStatus.refunded,
      };
      if (!matchesFilter) return false;
      if (_methodFilter != null && d.paymentMethod != _methodFilter) return false;
      if (query.isEmpty) return true;
      final donorName = (donorsMap[d.donorId]?.name ?? '').toLowerCase();
      final campaignTitle = (campaignsMap[d.campaignId]?.title ?? '').toLowerCase();
      return donorName.contains(query) ||
          campaignTitle.contains(query) ||
          d.receiptNumber.toLowerCase().contains(query) ||
          d.referenceCode.toLowerCase().contains(query);
    }).toList();

    final filteredSum = filtered
        .where((d) => d.status != DonationStatus.refunded)
        .fold<double>(0, (sum, d) => sum + d.amount);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Donations'),
        actions: [
          IconButton(
            tooltip: 'Donation Posts',
            onPressed: () => AppRoutes.push(
              context,
              DonationPostsFeedScreen(store: store),
            ),
            icon: const Icon(Icons.add_a_photo_outlined),
          ),
          PopupMenuButton<PaymentMethod?>(
            tooltip: 'Filter by payment method',
            icon: Icon(
              _methodFilter == null ? Icons.filter_list : Icons.filter_list_off,
              color: _methodFilter == null ? null : colors.primary,
            ),
            onSelected: (method) => setState(() => _methodFilter = method),
            itemBuilder: (context) => [
              const PopupMenuItem<PaymentMethod?>(
                value: null,
                child: Text('All payment methods'),
              ),
              for (final method in PaymentMethod.values)
                PopupMenuItem<PaymentMethod?>(
                  value: method,
                  child: Row(
                    children: [
                      Icon(method.icon, size: 18),
                      const SizedBox(width: 8),
                      Text(method.label),
                    ],
                  ),
                ),
            ],
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'add_donation_fab',
        onPressed: () => AppRoutes.pushModal(
          context,
          DonationFormScreen(store: store),
        ),
        icon: const Icon(Icons.add),
        label: const Text('New Donation'),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 10),
            child: TextField(
              controller: _searchController,
              onChanged: (_) => setState(() {}),
              decoration: InputDecoration(
                hintText: 'Search donor, campaign, receipt, or ref...',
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
                for (final filter in _DonationFilter.values)
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      selected: _filter == filter,
                      label: Text(_filterLabel(filter)),
                      onSelected: (_) => setState(() => _filter = filter),
                    ),
                  ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '${filtered.length} ${filtered.length == 1 ? 'record' : 'records'}'
                  '${_methodFilter != null ? ' · ${_methodFilter!.label}' : ''}',
                  style: theme.textTheme.labelLarge?.copyWith(
                    color: colors.onSurfaceVariant,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  DonoraFormatters.currency(filteredSum, currencyCode: currency),
                  style: theme.textTheme.titleSmall?.copyWith(
                    color: colors.primary,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: filtered.isEmpty
                ? EmptyStateView(
                    icon: Icons.receipt_long_outlined,
                    title: 'No matching donations',
                    message: store.donations.isEmpty
                        ? 'Record your first donation to start tracking gifts and issuing receipts.'
                        : 'Try clearing your search or switching status filters.',
                    actionLabel: store.donations.isEmpty ? 'Record Donation' : null,
                    onAction: store.donations.isEmpty
                        ? () => AppRoutes.pushModal(
                              context,
                              DonationFormScreen(store: store),
                            )
                        : null,
                  )
                : ListView.separated(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 96),
                    itemCount: filtered.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 10),
                    itemBuilder: (context, index) {
                      final donation = filtered[index];
                      return DonationTile(
                        donation: donation,
                        donor: donorsMap[donation.donorId],
                        campaign: campaignsMap[donation.campaignId],
                        currencyCode: currency,
                        onTap: () => AppRoutes.push(
                          context,
                          DonationDetailScreen(
                            store: store,
                            donationId: donation.id,
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  String _filterLabel(_DonationFilter filter) {
    return switch (filter) {
      _DonationFilter.all => 'All',
      _DonationFilter.completed => 'Completed',
      _DonationFilter.pending => 'Pending',
      _DonationFilter.recurring => 'Recurring',
      _DonationFilter.refunded => 'Refunded',
    };
  }
}
