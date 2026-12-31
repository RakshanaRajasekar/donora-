import 'package:material_ui/material_ui.dart';

import '../../core/constants.dart';
import '../../providers/donora_store.dart';
import '../../routes/app_routes.dart';
import '../../widgets/donor_tile.dart';
import '../../widgets/empty_state_view.dart';
import 'donor_detail_screen.dart';
import 'donor_form_screen.dart';

class DonorsScreen extends StatefulWidget {
  const DonorsScreen({super.key, required this.store});

  final DonoraStore store;

  @override
  State<DonorsScreen> createState() => _DonorsScreenState();
}

class _DonorsScreenState extends State<DonorsScreen> {
  final TextEditingController _searchController = TextEditingController();
  DonorTier? _selectedTier;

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

    final filtered = store.donors.where((d) {
      if (_selectedTier != null && store.donorTier(d.id) != _selectedTier) {
        return false;
      }
      if (query.isEmpty) return true;
      return d.name.toLowerCase().contains(query) ||
          d.email.toLowerCase().contains(query) ||
          d.city.toLowerCase().contains(query) ||
          d.organization.toLowerCase().contains(query);
    }).toList()
      ..sort((a, b) => store.donorTotal(b.id).compareTo(store.donorTotal(a.id)));

    return Scaffold(
      appBar: AppBar(
        title: const Text('Donors'),
      ),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'add_donor_fab',
        onPressed: () => AppRoutes.pushModal(
          context,
          DonorFormScreen(store: store),
        ),
        icon: const Icon(Icons.person_add_alt_1),
        label: const Text('Add Donor'),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 10),
            child: TextField(
              controller: _searchController,
              onChanged: (_) => setState(() {}),
              decoration: InputDecoration(
                hintText: 'Search name, email, city, or org...',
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
                    selected: _selectedTier == null,
                    label: const Text('All'),
                    onSelected: (_) => setState(() => _selectedTier = null),
                  ),
                ),
                for (final tier in DonorTier.values)
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      selected: _selectedTier == tier,
                      label: Text(tier.label),
                      onSelected: (_) => setState(() => _selectedTier = tier),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          Expanded(
            child: filtered.isEmpty
                ? EmptyStateView(
                    icon: Icons.people_outline,
                    title: 'No donors found',
                    message: store.donors.isEmpty
                        ? 'Add your first supporter to manage contacts and gift histories.'
                        : 'Try clearing your search or tier filter.',
                    actionLabel: store.donors.isEmpty ? 'Add Donor' : null,
                    onAction: store.donors.isEmpty
                        ? () => AppRoutes.pushModal(
                              context,
                              DonorFormScreen(store: store),
                            )
                        : null,
                  )
                : ListView.separated(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 96),
                    itemCount: filtered.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 10),
                    itemBuilder: (context, index) {
                      final donor = filtered[index];
                      return DonorTile(
                        donor: donor,
                        totalContributed: store.donorTotal(donor.id),
                        giftCount: store.donorGiftCount(donor.id),
                        currencyCode: currency,
                        onTap: () => AppRoutes.push(
                          context,
                          DonorDetailScreen(store: store, donorId: donor.id),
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
