import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/constants.dart';
import '../../core/formatters.dart';
import '../../core/validators.dart';
import '../../models/donation_request.dart';
import '../../providers/donora_store.dart';

class DonationRequestScreen extends StatefulWidget {
  const DonationRequestScreen({
    super.key,
    required this.store,
    this.existing,
    this.initialCategory,
    this.requesterName,
  });

  final DonoraStore store;
  final DonationRequest? existing;
  final CampaignCategory? initialCategory;
  final String? requesterName;

  @override
  State<DonationRequestScreen> createState() => _DonationRequestScreenState();
}

class _DonationRequestScreenState extends State<DonationRequestScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _titleController;
  late final TextEditingController _descriptionController;
  late final TextEditingController _quantityController;
  late final TextEditingController _locationController;
  late final TextEditingController _landmarkController;
  late final TextEditingController _phoneController;
  late final TextEditingController _requesterController;

  late CampaignCategory _category;
  late RequestUrgency _urgency;
  late String _unit;
  late DateTime _neededBy;
  bool _saving = false;

  static const List<String> _units = [
    'items',
    'packets',
    'boxes',
    'sets',
    'kg',
    'liters',
  ];

  static const List<String> _locationPresets = [
    'Bengaluru',
    'Chennai',
    'Mumbai',
    'Pune',
    'New Delhi',
    'Hyderabad',
  ];

  @override
  void initState() {
    super.initState();
    final existing = widget.existing;
    _titleController = TextEditingController(text: existing?.title ?? '');
    _descriptionController =
        TextEditingController(text: existing?.description ?? '');
    _quantityController = TextEditingController(
      text: (existing?.quantity ?? 10).toString(),
    );
    _locationController = TextEditingController(text: existing?.location ?? '');
    _landmarkController = TextEditingController(text: existing?.landmark ?? '');
    _phoneController =
        TextEditingController(text: existing?.contactPhone ?? '');
    _requesterController = TextEditingController(
      text: existing?.requesterName ?? widget.requesterName ?? '',
    );

    _category =
        existing?.category ?? widget.initialCategory ?? CampaignCategory.food;
    _urgency = existing?.urgency ?? RequestUrgency.medium;
    _unit = existing?.unit ?? 'items';
    _neededBy = existing?.neededBy ?? DateTime.now().add(const Duration(days: 14));
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _quantityController.dispose();
    _locationController.dispose();
    _landmarkController.dispose();
    _phoneController.dispose();
    _requesterController.dispose();
    super.dispose();
  }

  void _stepQuantity(int delta) {
    final current = int.tryParse(_quantityController.text.trim()) ?? 1;
    final next = (current + delta).clamp(1, 9999);
    _quantityController.text = next.toString();
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.existing != null;
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          isEditing ? 'Edit Donation Request' : 'Submit Donation Request',
        ),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 36),
          children: [
            // Intro banner
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: colors.primary.withValues(alpha: 0.09),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: colors.primary.withValues(alpha: 0.2),
                ),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.volunteer_activism_outlined,
                    color: colors.primary,
                    size: 24,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'Share what you need, how many, and where to deliver so donors can help quickly.',
                      style: theme.textTheme.bodySmall?.copyWith(
                        height: 1.35,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),

            // Needed item / title
            TextFormField(
              key: const ValueKey('request_title_field'),
              controller: _titleController,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(
                labelText: 'What do you need?',
                hintText: 'e.g., Dry Ration Kits, School Notebooks, First-Aid Packs',
                prefixIcon: Icon(Icons.campaign_outlined),
              ),
              validator: (v) =>
                  DonoraValidators.requiredField(v, label: 'Request title'),
            ),
            const SizedBox(height: 14),

            // Category selector
            DropdownButtonFormField<CampaignCategory>(
              key: ValueKey('req_cat_${_category.name}'),
              initialValue: _category,
              decoration: const InputDecoration(
                labelText: 'Category',
                prefixIcon: Icon(Icons.category_outlined),
              ),
              items: [
                for (final category in CampaignCategory.values)
                  DropdownMenuItem<CampaignCategory>(
                    value: category,
                    child: Row(
                      children: [
                        Icon(category.icon, size: 18, color: category.color),
                        const SizedBox(width: 8),
                        Text(category.label),
                      ],
                    ),
                  ),
              ],
              onChanged: (value) {
                if (value != null) setState(() => _category = value);
              },
            ),
            const SizedBox(height: 14),

            // Description
            TextFormField(
              key: const ValueKey('request_description_field'),
              controller: _descriptionController,
              maxLines: 4,
              decoration: const InputDecoration(
                labelText: 'Description of Need',
                hintText:
                    'Explain who will benefit, specific sizes/items required, and how donations will be distributed...',
                alignLabelWithHint: true,
              ),
              validator: (v) {
                final err =
                    DonoraValidators.requiredField(v, label: 'Description');
                if (err != null) return err;
                if (v!.trim().length < 10) {
                  return 'Please provide at least 10 characters describing the need';
                }
                return null;
              },
            ),
            const SizedBox(height: 18),

            // Quantity & unit
            Text(
              'Quantity Needed',
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 10),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  flex: 3,
                  child: TextFormField(
                    key: const ValueKey('request_quantity_field'),
                    controller: _quantityController,
                    keyboardType: TextInputType.number,
                    textAlign: TextAlign.center,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    decoration: InputDecoration(
                      labelText: 'Quantity',
                      prefixIcon: IconButton(
                        tooltip: 'Decrease quantity',
                        onPressed: () => _stepQuantity(-1),
                        icon: const Icon(Icons.remove_circle_outline, size: 20),
                      ),
                      suffixIcon: IconButton(
                        tooltip: 'Increase quantity',
                        onPressed: () => _stepQuantity(1),
                        icon: const Icon(Icons.add_circle_outline, size: 20),
                      ),
                    ),
                    validator: (value) {
                      final parsed = int.tryParse(value?.trim() ?? '');
                      if (parsed == null || parsed <= 0) {
                        return 'Enter quantity ≥ 1';
                      }
                      return null;
                    },
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  flex: 2,
                  child: DropdownButtonFormField<String>(
                    initialValue: _unit,
                    decoration: const InputDecoration(labelText: 'Unit'),
                    items: [
                      for (final unit in _units)
                        DropdownMenuItem<String>(
                          value: unit,
                          child: Text(unit),
                        ),
                    ],
                    onChanged: (value) {
                      if (value != null) setState(() => _unit = value);
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: 18),

            // Urgency level
            Text(
              'Urgency Level',
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final level in RequestUrgency.values)
                  ChoiceChip(
                    selected: _urgency == level,
                    selectedColor: level.color.withValues(alpha: 0.18),
                    label: Text(
                      level.label,
                      style: TextStyle(
                        color: _urgency == level ? level.color : null,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    onSelected: (_) => setState(() => _urgency = level),
                  ),
              ],
            ),
            const SizedBox(height: 16),

            // Needed by date
            InkWell(
              borderRadius: BorderRadius.circular(14),
              onTap: _pickNeededByDate,
              child: InputDecorator(
                decoration: const InputDecoration(
                  labelText: 'Needed By Date',
                  prefixIcon: Icon(Icons.event_outlined, size: 20),
                ),
                child: Text(DonoraFormatters.shortDate(_neededBy)),
              ),
            ),
            const SizedBox(height: 20),

            // Location & contact
            Text(
              'Delivery / Drop-off Location',
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 10),
            TextFormField(
              key: const ValueKey('request_location_field'),
              controller: _locationController,
              textCapitalization: TextCapitalization.words,
              decoration: const InputDecoration(
                labelText: 'Area / Address / City',
                hintText: 'e.g., Mylapore, Chennai',
                prefixIcon: Icon(Icons.location_on_outlined),
              ),
              validator: (v) =>
                  DonoraValidators.requiredField(v, label: 'Location'),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 6,
              children: [
                for (final city in _locationPresets)
                  ActionChip(
                    avatar: const Icon(Icons.place_outlined, size: 15),
                    label: Text(city),
                    onPressed: () {
                      _locationController.text = city;
                      setState(() {});
                    },
                  ),
              ],
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _landmarkController,
              decoration: const InputDecoration(
                labelText: 'Landmark / Drop-off Instructions (optional)',
                prefixIcon: Icon(Icons.directions_outlined),
              ),
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _requesterController,
                    textCapitalization: TextCapitalization.words,
                    decoration: const InputDecoration(
                      labelText: 'Requested By (optional)',
                      prefixIcon: Icon(Icons.person_outline),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextFormField(
                    controller: _phoneController,
                    keyboardType: TextInputType.phone,
                    decoration: const InputDecoration(
                      labelText: 'Phone (optional)',
                      prefixIcon: Icon(Icons.phone_outlined),
                    ),
                    validator: (v) => DonoraValidators.phone(v, required: false),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            FilledButton.icon(
              key: const ValueKey('request_submit_button'),
              onPressed: _saving ? null : _submit,
              style: FilledButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 15),
              ),
              icon: const Icon(Icons.send_rounded),
              label: Text(
                isEditing ? 'Save Request Changes' : 'Submit Donation Request',
                style: const TextStyle(
                  fontSize: 15.5,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _pickNeededByDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _neededBy,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365 * 2)),
    );
    if (picked != null && mounted) {
      setState(() => _neededBy = picked);
    }
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final quantity = int.tryParse(_quantityController.text.trim()) ?? 1;

    setState(() => _saving = true);
    final existing = widget.existing;
    if (existing != null) {
      final adjustedFulfilled = existing.fulfilledQuantity.clamp(0, quantity);
      final status = adjustedFulfilled >= quantity
          ? DonationRequestStatus.fulfilled
          : (adjustedFulfilled > 0
              ? DonationRequestStatus.partiallyFulfilled
              : DonationRequestStatus.open);
      await widget.store.updateDonationRequest(
        existing.copyWith(
          title: _titleController.text.trim(),
          description: _descriptionController.text.trim(),
          category: _category,
          quantity: quantity,
          fulfilledQuantity: adjustedFulfilled,
          unit: _unit,
          urgency: _urgency,
          location: _locationController.text.trim(),
          landmark: _landmarkController.text.trim(),
          contactPhone: _phoneController.text.trim(),
          requesterName: _requesterController.text.trim().isEmpty
              ? 'Community Member'
              : _requesterController.text.trim(),
          neededBy: _neededBy,
          status: status,
        ),
      );
    } else {
      await widget.store.addDonationRequest(
        title: _titleController.text,
        description: _descriptionController.text,
        category: _category,
        quantity: quantity,
        unit: _unit,
        urgency: _urgency,
        location: _locationController.text,
        landmark: _landmarkController.text,
        contactPhone: _phoneController.text,
        requesterName: _requesterController.text,
        neededBy: _neededBy,
      );
    }

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          existing != null
              ? 'Donation request updated'
              : 'Donation request submitted!',
        ),
      ),
    );
    Navigator.of(context).pop(true);
  }
}
