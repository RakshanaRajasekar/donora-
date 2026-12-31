import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/constants.dart';
import '../../core/validators.dart';
import '../../models/donation_post.dart';
import '../../providers/donora_store.dart';
import '../../theme/app_theme.dart';
import '../../utils/id_generator.dart';
import '../../widgets/donation_photo_tile.dart';

class DonationPostScreen extends StatefulWidget {
  const DonationPostScreen({
    super.key,
    required this.store,
    this.existing,
    this.initialCategory,
    this.postedByName,
  });

  final DonoraStore store;
  final DonationPost? existing;
  final CampaignCategory? initialCategory;
  final String? postedByName;

  @override
  State<DonationPostScreen> createState() => _DonationPostScreenState();
}

class _DonationPostScreenState extends State<DonationPostScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _titleController;
  late final TextEditingController _descriptionController;
  late final TextEditingController _quantityController;
  late final TextEditingController _locationController;
  late final TextEditingController _landmarkController;
  late final TextEditingController _phoneController;

  late CampaignCategory _category;
  late ItemCondition _condition;
  late String _unit;
  late List<DonationPhoto> _photos;
  bool _saving = false;

  static const int _maxPhotos = 5;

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
      text: (existing?.quantity ?? 1).toString(),
    );
    _locationController = TextEditingController(text: existing?.location ?? '');
    _landmarkController = TextEditingController(text: existing?.landmark ?? '');
    _phoneController =
        TextEditingController(text: existing?.contactPhone ?? '');

    _category =
        existing?.category ?? widget.initialCategory ?? CampaignCategory.food;
    _condition = existing?.condition ?? ItemCondition.gentlyUsed;
    _unit = existing?.unit ?? 'items';
    _photos = List<DonationPhoto>.from(existing?.photos ?? const []);
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _quantityController.dispose();
    _locationController.dispose();
    _landmarkController.dispose();
    _phoneController.dispose();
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
        title: Text(isEditing ? 'Edit Donation Post' : 'Post Donation'),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 36),
          children: [
            // Photo Upload Section
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Donation Photos (${_photos.length}/$_maxPhotos)',
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
                if (_photos.length < _maxPhotos)
                  TextButton.icon(
                    key: const ValueKey('post_add_photo_button'),
                    onPressed: _openPhotoPickerSheet,
                    icon: const Icon(Icons.add_a_photo_outlined, size: 18),
                    label: const Text('Add Photo'),
                  ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              'Upload clear photos so recipients can inspect condition and quantity.',
              style: theme.textTheme.bodySmall?.copyWith(
                color: colors.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 12),
            SizedBox(
              height: 118,
              child: ListView(
                scrollDirection: Axis.horizontal,
                children: [
                  if (_photos.length < _maxPhotos)
                    Padding(
                      padding: const EdgeInsets.only(right: 10),
                      child: InkWell(
                        onTap: _openPhotoPickerSheet,
                        borderRadius: BorderRadius.circular(16),
                        child: Container(
                          width: 112,
                          height: 112,
                          decoration: BoxDecoration(
                            color: colors.primary.withValues(alpha: 0.08),
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: colors.primary.withValues(alpha: 0.45),
                              width: 1.5,
                            ),
                          ),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.cloud_upload_outlined,
                                size: 30,
                                color: colors.primary,
                              ),
                              const SizedBox(height: 6),
                              Text(
                                'Upload Photo',
                                style: TextStyle(
                                  color: colors.primary,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  for (var i = 0; i < _photos.length; i++)
                    Padding(
                      padding: const EdgeInsets.only(right: 10),
                      child: DonationPhotoTile(
                        photo: _photos[i],
                        category: _category,
                        isCover: i == 0,
                        onRemove: () => setState(() => _photos.removeAt(i)),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Title & Category
            TextFormField(
              key: const ValueKey('post_title_field'),
              controller: _titleController,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(
                labelText: 'Item / Donation Title',
                hintText: 'e.g., Fresh Rice Packs, Winter Coats, Math Books',
                prefixIcon: Icon(Icons.inventory_2_outlined),
              ),
              validator: (v) =>
                  DonoraValidators.requiredField(v, label: 'Donation title'),
            ),
            const SizedBox(height: 14),
            DropdownButtonFormField<CampaignCategory>(
              key: ValueKey('post_cat_${_category.name}'),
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
              key: const ValueKey('post_description_field'),
              controller: _descriptionController,
              maxLines: 4,
              decoration: const InputDecoration(
                labelText: 'Description',
                hintText:
                    'Describe the items, sizes, expiry dates, or anything recipients should know...',
                alignLabelWithHint: true,
              ),
              validator: (v) {
                final requiredErr =
                    DonoraValidators.requiredField(v, label: 'Description');
                if (requiredErr != null) return requiredErr;
                if (v!.trim().length < 10) {
                  return 'Add at least 10 characters describing the items';
                }
                return null;
              },
            ),
            const SizedBox(height: 18),

            // Quantity & Unit
            Text(
              'Quantity & Condition',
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
                    key: const ValueKey('post_quantity_field'),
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
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final condition in ItemCondition.values)
                  ChoiceChip(
                    selected: _condition == condition,
                    label: Text(condition.label),
                    onSelected: (_) => setState(() => _condition = condition),
                  ),
              ],
            ),
            const SizedBox(height: 20),

            // Location Section
            Text(
              'Pickup / Drop-off Location',
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 10),
            TextFormField(
              key: const ValueKey('post_location_field'),
              controller: _locationController,
              textCapitalization: TextCapitalization.words,
              decoration: const InputDecoration(
                labelText: 'Area / Address / City',
                hintText: 'e.g., Indiranagar, Bengaluru',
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
                labelText: 'Landmark / Pickup Instructions (optional)',
                prefixIcon: Icon(Icons.directions_outlined),
              ),
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _phoneController,
              keyboardType: TextInputType.phone,
              decoration: const InputDecoration(
                labelText: 'Contact Phone (optional)',
                prefixIcon: Icon(Icons.phone_outlined),
              ),
              validator: (v) => DonoraValidators.phone(v, required: false),
            ),
            const SizedBox(height: 24),
            FilledButton.icon(
              key: const ValueKey('post_submit_button'),
              onPressed: _saving ? null : _submit,
              style: FilledButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 15),
              ),
              icon: const Icon(Icons.publish_rounded),
              label: Text(
                isEditing ? 'Save Changes' : 'Publish Donation Post',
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

  Future<void> _openPhotoPickerSheet() async {
    final added = await showModalBottomSheet<DonationPhoto>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (sheetContext) => _AddPhotoSheet(category: _category),
    );
    if (added != null && mounted && _photos.length < _maxPhotos) {
      setState(() => _photos.add(added));
    }
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final quantity = int.tryParse(_quantityController.text.trim()) ?? 1;

    setState(() => _saving = true);
    final existing = widget.existing;
    if (existing != null) {
      await widget.store.updateDonationPost(
        existing.copyWith(
          title: _titleController.text.trim(),
          description: _descriptionController.text.trim(),
          category: _category,
          quantity: quantity,
          unit: _unit,
          condition: _condition,
          location: _locationController.text.trim(),
          landmark: _landmarkController.text.trim(),
          contactPhone: _phoneController.text.trim(),
          photos: List.unmodifiable(_photos),
        ),
      );
    } else {
      await widget.store.addDonationPost(
        title: _titleController.text,
        description: _descriptionController.text,
        category: _category,
        quantity: quantity,
        unit: _unit,
        condition: _condition,
        location: _locationController.text,
        landmark: _landmarkController.text,
        contactPhone: _phoneController.text,
        postedBy: widget.postedByName ?? 'Community Member',
        photos: List.unmodifiable(_photos),
      );
    }

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          existing != null
              ? 'Donation post updated'
              : 'Donation posted to community feed!',
        ),
      ),
    );
    Navigator.of(context).pop(true);
  }
}

class _AddPhotoSheet extends StatefulWidget {
  const _AddPhotoSheet({required this.category});

  final CampaignCategory category;

  @override
  State<_AddPhotoSheet> createState() => _AddPhotoSheetState();
}

class _AddPhotoSheetState extends State<_AddPhotoSheet> {
  final _labelController = TextEditingController();
  final _base64Controller = TextEditingController();
  bool _showBase64Input = false;
  String? _error;

  static const List<({String label, int color})> _presets = [
    (label: 'Front View', color: 0xFF0E7C66),
    (label: 'Packed Box', color: 0xFFD9772B),
    (label: 'Close-Up', color: 0xFF2C6E9B),
    (label: 'Quantity Shot', color: 0xFF6B5B95),
  ];

  @override
  void dispose() {
    _labelController.dispose();
    _base64Controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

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
            Text(
              'Upload Donation Photo',
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              'Attach a quick labeled item snapshot or import image data (Base64 PNG/JPG).',
              style: theme.textTheme.bodySmall?.copyWith(
                color: colors.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 14),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final preset in _presets)
                  ActionChip(
                    avatar: Icon(
                      widget.category.icon,
                      size: 16,
                      color: Color(preset.color),
                    ),
                    label: Text(preset.label),
                    onPressed: () {
                      Navigator.of(context).pop(
                        DonationPhoto(
                          id: IdGenerator.nextId('photo'),
                          label: preset.label,
                          accentHex: preset.color,
                        ),
                      );
                    },
                  ),
              ],
            ),
            const Divider(height: 26),
            TextField(
              controller: _labelController,
              decoration: const InputDecoration(
                labelText: 'Custom Photo Label',
                hintText: 'e.g., Sealed Grocery Bags',
                prefixIcon: Icon(Icons.photo_outlined),
              ),
            ),
            const SizedBox(height: 10),
            TextButton.icon(
              onPressed: () =>
                  setState(() => _showBase64Input = !_showBase64Input),
              icon: Icon(
                _showBase64Input ? Icons.expand_less : Icons.code_rounded,
                size: 18,
              ),
              label: Text(
                _showBase64Input
                    ? 'Hide Base64 Image Input'
                    : 'Paste Base64 Image Data (Optional)',
              ),
            ),
            if (_showBase64Input) ...[
              const SizedBox(height: 6),
              TextField(
                controller: _base64Controller,
                maxLines: 3,
                decoration: const InputDecoration(
                  hintText: 'Paste raw Base64 image bytes (optional)',
                  alignLabelWithHint: true,
                ),
              ),
            ],
            if (_error != null) ...[
              const SizedBox(height: 8),
              Text(
                _error!,
                style: const TextStyle(
                  color: AppTheme.danger,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
            const SizedBox(height: 14),
            FilledButton.icon(
              onPressed: _attachCustomPhoto,
              icon: const Icon(Icons.add_photo_alternate_outlined),
              label: const Text('Attach Photo'),
            ),
          ],
        ),
      ),
    );
  }

  void _attachCustomPhoto() {
    final label = _labelController.text.trim();
    final rawBase64 = _base64Controller.text.trim();
    String? validatedBase64;

    if (rawBase64.isNotEmpty) {
      final cleaned = rawBase64.contains(',')
          ? rawBase64.split(',').last.trim()
          : rawBase64;
      try {
        base64Decode(cleaned);
        validatedBase64 = cleaned;
      } catch (_) {
        setState(() => _error = 'Invalid Base64 image data.');
        return;
      }
    }

    Navigator.of(context).pop(
      DonationPhoto(
        id: IdGenerator.nextId('photo'),
        label: label.isEmpty ? widget.category.label : label,
        accentHex: widget.category.color.toARGB32(),
        base64Data: validatedBase64,
      ),
    );
  }
}
