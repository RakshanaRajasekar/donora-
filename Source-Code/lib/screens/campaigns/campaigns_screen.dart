import 'package:material_ui/material_ui.dart';

import '../../core/constants.dart';
import '../../providers/donora_store.dart';
import '../../routes/app_routes.dart';
import '../../widgets/campaign_card.dart';
import '../../widgets/empty_state_view.dart';
import '../requests/donation_requests_feed_screen.dart';
import 'campaign_detail_screen.dart';
import 'campaign_form_screen.dart';

class CampaignsScreen extends StatefulWidget {
  const CampaignsScreen({super.key, required this.store});

  final DonoraStore store;

  @override
  State<CampaignsScreen> createState() => _CampaignsScreenState();
}

class _CampaignsScreenState extends State<CampaignsScreen> {
  final TextEditingController _searchController = TextEditingController();
  CampaignCategory? _selectedCategory;
  CampaignStatus? _selectedStatus;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final store = widget.store;
    final currency = store.settings.currencyCode;
    final query = _searchController.text.trim().toLowerCase();

    final filtered = store.campaigns.where((c) {
      if (_selectedCategory != null && c.category != _selectedCategory) {
        return false;
      }
      if (_selectedStatus != null && c.status != _selectedStatus) {
        return false;
      }
      if (query.isEmpty) return true;
      return c.title.toLowerCase().contains(query) ||
          c.description.toLowerCase().contains(query) ||
          c.category.label.toLowerCase().contains(query);
    }).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Campaigns'),
        actions: [
          IconButton(
            tooltip: 'Donation Requests',
            onPressed: () => AppRoutes.push(
              context,
              DonationRequestsFeedScreen(store: store),
            ),
            icon: const Icon(Icons.volunteer_activism_outlined),
          ),
          PopupMenuButton<CampaignStatus?>(
            tooltip: 'Filter by status',
            icon: Icon(
              _selectedStatus == null ? Icons.filter_list : Icons.filter_list_off,
              color: _selectedStatus == null
                  ? null
                  : Theme.of(context).colorScheme.primary,
            ),
            onSelected: (status) => setState(() => _selectedStatus = status),
            itemBuilder: (context) => [
              const PopupMenuItem<CampaignStatus?>(
                value: null,
                child: Text('All statuses'),
              ),
              for (final status in CampaignStatus.values)
                PopupMenuItem<CampaignStatus?>(
                  value: status,
                  child: Text(status.label),
                ),
            ],
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'add_campaign_fab',
        onPressed: () => AppRoutes.pushModal(
          context,
          CampaignFormScreen(store: store),
        ),
        icon: const Icon(Icons.add),
        label: const Text('New Campaign'),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 10),
            child: TextField(
              controller: _searchController,
              onChanged: (_) => setState(() {}),
              decoration: InputDecoration(
                hintText: 'Search campaigns or causes...',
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
                    onSelected: (_) => setState(() => _selectedCategory = null),
                  ),
                ),
                for (final category in CampaignCategory.values)
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      selected: _selectedCategory == category,
                      label: Text(category.label),
                      onSelected: (_) => setState(() => _selectedCategory = category),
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
                    title: 'No campaigns found',
                    message: store.campaigns.isEmpty
                        ? 'Launch your first fundraising campaign to start tracking progress.'
                        : 'Try adjusting your category or status filters.',
                    actionLabel: store.campaigns.isEmpty ? 'Create Campaign' : null,
                    onAction: store.campaigns.isEmpty
                        ? () => AppRoutes.pushModal(
                              context,
                              CampaignFormScreen(store: store),
                            )
                        : null,
                  )
                : ListView.separated(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 96),
                    itemCount: filtered.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 12),
                    itemBuilder: (context, index) {
                      final campaign = filtered[index];
                      return CampaignCard(
                        campaign: campaign,
                        raisedAmount: store.campaignRaised(campaign.id),
                        donorCount: store.campaignDonorCount(campaign.id),
                        currencyCode: currency,
                        onTap: () => AppRoutes.push(
                          context,
                          CampaignDetailScreen(
                            store: store,
                            campaignId: campaign.id,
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
}
