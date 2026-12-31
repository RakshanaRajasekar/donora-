import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/constants.dart';
import '../../core/formatters.dart';
import '../../core/validators.dart';
import '../../models/campaign.dart';
import '../../providers/donora_store.dart';

class CampaignFormScreen extends StatefulWidget {
  const CampaignFormScreen({
    super.key,
    required this.store,
    this.existing,
  });

  final DonoraStore store;
  final Campaign? existing;

  @override
  State<CampaignFormScreen> createState() => _CampaignFormScreenState();
}

class _CampaignFormScreenState extends State<CampaignFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _titleController;
  late final TextEditingController _descriptionController;
  late final TextEditingController _goalController;

  late CampaignCategory _category;
  late CampaignStatus _status;
  late DateTime _startDate;
  late DateTime _endDate;
  late bool _isUrgent;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final existing = widget.existing;
    _titleController = TextEditingController(text: existing?.title ?? '');
    _descriptionController = TextEditingController(text: existing?.description ?? '');
    _goalController = TextEditingController(
      text: existing != null ? existing.goalAmount.toStringAsFixed(0) : '',
    );
    _category = existing?.category ?? CampaignCategory.foodWater;
    _status = existing?.status ?? CampaignStatus.active;
    _startDate = existing?.startDate ?? DateTime.now();
    _endDate = existing?.endDate ?? DateTime.now().add(const Duration(days: 60));
    _isUrgent = existing?.isUrgent ?? false;
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _goalController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.existing != null;
    final currency = CurrencyOption.byCode(widget.store.settings.currencyCode);

    return Scaffold(
      appBar: AppBar(
        title: Text(isEditing ? 'Edit Campaign' : 'New Campaign'),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
          children: [
            TextFormField(
              controller: _titleController,
              textCapitalization: TextCapitalization.words,
              decoration: const InputDecoration(
                labelText: 'Campaign Title',
                prefixIcon: Icon(Icons.campaign_outlined),
              ),
              validator: (v) => DonoraValidators.requiredField(v, label: 'Title'),
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _descriptionController,
              maxLines: 3,
              decoration: const InputDecoration(
                labelText: 'Description & Impact Goal',
                alignLabelWithHint: true,
              ),
            ),
            const SizedBox(height: 14),
            DropdownButtonFormField<CampaignCategory>(
              initialValue: _category,
              decoration: const InputDecoration(
                labelText: 'Category',
                prefixIcon: Icon(Icons.category_outlined),
              ),
              items: [
                for (final category in CampaignCategory.values)
                  DropdownMenuItem<CampaignCategory>(
                    value: category,
                    child: Text(category.label),
                  ),
              ],
              onChanged: (value) {
                if (value != null) setState(() => _category = value);
              },
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _goalController,
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    inputFormatters: [
                      FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d{0,2}')),
                    ],
                    decoration: InputDecoration(
                      labelText: 'Goal (${currency.code})',
                      prefixText: '${currency.symbol} ',
                    ),
                    validator: (v) => DonoraValidators.positiveAmount(v, label: 'Goal'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: DropdownButtonFormField<CampaignStatus>(
                    initialValue: _status,
                    decoration: const InputDecoration(labelText: 'Status'),
                    items: [
                      for (final status in CampaignStatus.values)
                        DropdownMenuItem<CampaignStatus>(
                          value: status,
                          child: Text(status.label),
                        ),
                    ],
                    onChanged: (value) {
                      if (value != null) setState(() => _status = value);
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: InkWell(
                    borderRadius: BorderRadius.circular(14),
                    onTap: () => _pickDate(isStart: true),
                    child: InputDecorator(
                      decoration: const InputDecoration(
                        labelText: 'Start Date',
                        prefixIcon: Icon(Icons.calendar_today_outlined, size: 18),
                      ),
                      child: Text(DonoraFormatters.shortDate(_startDate)),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: InkWell(
                    borderRadius: BorderRadius.circular(14),
                    onTap: () => _pickDate(isStart: false),
                    child: InputDecorator(
                      decoration: const InputDecoration(
                        labelText: 'End Date',
                        prefixIcon: Icon(Icons.event_outlined, size: 18),
                      ),
                      child: Text(DonoraFormatters.shortDate(_endDate)),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Mark as Urgent Appeal'),
              subtitle: const Text('Highlights this campaign with an urgent badge'),
              value: _isUrgent,
              onChanged: (value) => setState(() => _isUrgent = value),
            ),
            const SizedBox(height: 20),
            FilledButton.icon(
              onPressed: _saving ? null : _save,
              style: FilledButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 15),
              ),
              icon: const Icon(Icons.check_circle_outline),
              label: Text(
                isEditing ? 'Save Changes' : 'Create Campaign',
                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _pickDate({required bool isStart}) async {
    final initial = isStart ? _startDate : _endDate;
    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(2018),
      lastDate: DateTime(2035),
    );
    if (picked == null || !mounted) return;
    setState(() {
      if (isStart) {
        _startDate = picked;
        if (_endDate.isBefore(_startDate)) {
          _endDate = _startDate.add(const Duration(days: 30));
        }
      } else {
        _endDate = picked;
      }
    });
  }

  Future<void> _save() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final goal = DonoraValidators.parseAmount(_goalController.text);
    if (goal == null || goal <= 0) return;

    setState(() => _saving = true);
    final existing = widget.existing;
    String? resultId;
    if (existing != null) {
      await widget.store.updateCampaign(
        existing.copyWith(
          title: _titleController.text.trim(),
          description: _descriptionController.text.trim(),
          category: _category,
          goalAmount: goal,
          startDate: _startDate,
          endDate: _endDate,
          status: _status,
          isUrgent: _isUrgent,
        ),
      );
      resultId = existing.id;
    } else {
      final created = await widget.store.addCampaign(
        title: _titleController.text,
        description: _descriptionController.text,
        category: _category,
        goalAmount: goal,
        startDate: _startDate,
        endDate: _endDate,
        status: _status,
        isUrgent: _isUrgent,
      );
      resultId = created.id;
    }

    if (!mounted) return;
    Navigator.of(context).pop(resultId);
  }
}
