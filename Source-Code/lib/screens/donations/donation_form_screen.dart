import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/constants.dart';
import '../../core/formatters.dart';
import '../../core/validators.dart';
import '../../models/donation.dart';
import '../../providers/donora_store.dart';
import '../../routes/app_routes.dart';
import '../campaigns/campaign_form_screen.dart';
import '../donors/donor_form_screen.dart';

class DonationFormScreen extends StatefulWidget {
  const DonationFormScreen({
    super.key,
    required this.store,
    this.existing,
    this.preselectedDonorId,
    this.preselectedCampaignId,
  });

  final DonoraStore store;
  final Donation? existing;
  final String? preselectedDonorId;
  final String? preselectedCampaignId;

  @override
  State<DonationFormScreen> createState() => _DonationFormScreenState();
}

class _DonationFormScreenState extends State<DonationFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _amountController;
  late final TextEditingController _referenceController;
  late final TextEditingController _notesController;

  String? _selectedDonorId;
  String? _selectedCampaignId;
  late DateTime _selectedDate;
  late PaymentMethod _paymentMethod;
  late DonationStatus _status;
  late DonationFrequency _frequency;
  late bool _isAnonymous;
  bool _saving = false;

  static const List<double> _quickAmounts = [25, 50, 100, 250, 500, 1000];

  @override
  void initState() {
    super.initState();
    final existing = widget.existing;
    _amountController = TextEditingController(
      text: existing != null
          ? (existing.amount == existing.amount.truncateToDouble()
              ? existing.amount.toStringAsFixed(0)
              : existing.amount.toStringAsFixed(2))
          : '',
    );
    _referenceController = TextEditingController(text: existing?.referenceCode ?? '');
    _notesController = TextEditingController(text: existing?.notes ?? '');

    _selectedDonorId = existing?.donorId ??
        widget.preselectedDonorId ??
        (widget.store.donors.isNotEmpty ? widget.store.donors.first.id : null);
    _selectedCampaignId = existing?.campaignId ??
        widget.preselectedCampaignId ??
        (widget.store.campaigns.isNotEmpty ? widget.store.campaigns.first.id : null);
    _selectedDate = existing?.date ?? DateTime.now();
    _paymentMethod = existing?.paymentMethod ?? PaymentMethod.upi;
    _status = existing?.status ?? DonationStatus.completed;
    _frequency = existing?.frequency ?? DonationFrequency.oneTime;
    _isAnonymous = existing?.isAnonymous ?? false;
  }

  @override
  void dispose() {
    _amountController.dispose();
    _referenceController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.existing != null;
    final store = widget.store;
    final currency = CurrencyOption.byCode(store.settings.currencyCode);
    final donors = store.donors;
    final campaigns = store.campaigns;

    return Scaffold(
      appBar: AppBar(
        title: Text(isEditing ? 'Edit Donation' : 'Record Donation'),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Donor',
                    style: Theme.of(context).textTheme.labelLarge?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                  ),
                ),
                TextButton.icon(
                  onPressed: _addQuickDonor,
                  icon: const Icon(Icons.person_add_alt_1, size: 18),
                  label: const Text('New donor'),
                ),
              ],
            ),
            if (donors.isEmpty)
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Text(
                    'Add a donor first using the button above.',
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                ),
              )
            else
              DropdownButtonFormField<String>(
                key: ValueKey('donor_$_selectedDonorId'),
                initialValue: donors.any((d) => d.id == _selectedDonorId)
                    ? _selectedDonorId
                    : donors.first.id,
                decoration: const InputDecoration(
                  prefixIcon: Icon(Icons.person_outline),
                ),
                items: [
                  for (final donor in donors)
                    DropdownMenuItem<String>(
                      value: donor.id,
                      child: Text(donor.name, overflow: TextOverflow.ellipsis),
                    ),
                ],
                onChanged: (value) => setState(() => _selectedDonorId = value),
                validator: (value) => value == null ? 'Select a donor' : null,
              ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Campaign',
                    style: Theme.of(context).textTheme.labelLarge?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                  ),
                ),
                TextButton.icon(
                  onPressed: _addQuickCampaign,
                  icon: const Icon(Icons.add_box_outlined, size: 18),
                  label: const Text('New campaign'),
                ),
              ],
            ),
            if (campaigns.isEmpty)
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Text(
                    'Add a campaign first using the button above.',
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                ),
              )
            else
              DropdownButtonFormField<String>(
                key: ValueKey('campaign_$_selectedCampaignId'),
                initialValue: campaigns.any((c) => c.id == _selectedCampaignId)
                    ? _selectedCampaignId
                    : campaigns.first.id,
                decoration: const InputDecoration(
                  prefixIcon: Icon(Icons.campaign_outlined),
                ),
                items: [
                  for (final campaign in campaigns)
                    DropdownMenuItem<String>(
                      value: campaign.id,
                      child: Text(campaign.title, overflow: TextOverflow.ellipsis),
                    ),
                ],
                onChanged: (value) => setState(() => _selectedCampaignId = value),
                validator: (value) => value == null ? 'Select a campaign' : null,
              ),
            const SizedBox(height: 18),
            Text(
              'Amount (${currency.code})',
              style: Theme.of(context).textTheme.labelLarge?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
            ),
            const SizedBox(height: 8),
            TextFormField(
              controller: _amountController,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              inputFormatters: [
                FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d{0,2}')),
              ],
              decoration: InputDecoration(
                prefixText: '${currency.symbol} ',
                hintText: '0.00',
              ),
              validator: (v) => DonoraValidators.positiveAmount(v, label: 'Amount'),
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final preset in _quickAmounts)
                  ActionChip(
                    label: Text(
                      DonoraFormatters.currency(
                        preset,
                        currencyCode: currency.code,
                        decimalDigits: 0,
                      ),
                    ),
                    onPressed: () {
                      _amountController.text = preset.toStringAsFixed(0);
                      setState(() {});
                    },
                  ),
              ],
            ),
            const SizedBox(height: 18),
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Date',
                        style: Theme.of(context).textTheme.labelLarge?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                      ),
                      const SizedBox(height: 8),
                      InkWell(
                        borderRadius: BorderRadius.circular(14),
                        onTap: _pickDate,
                        child: InputDecorator(
                          decoration: const InputDecoration(
                            prefixIcon: Icon(Icons.calendar_today_outlined, size: 18),
                          ),
                          child: Text(DonoraFormatters.shortDate(_selectedDate)),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Status',
                        style: Theme.of(context).textTheme.labelLarge?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                      ),
                      const SizedBox(height: 8),
                      DropdownButtonFormField<DonationStatus>(
                        initialValue: _status,
                        items: [
                          for (final status in DonationStatus.values)
                            DropdownMenuItem<DonationStatus>(
                              value: status,
                              child: Text(status.label),
                            ),
                        ],
                        onChanged: (value) {
                          if (value != null) setState(() => _status = value);
                        },
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Payment Method',
                        style: Theme.of(context).textTheme.labelLarge?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                      ),
                      const SizedBox(height: 8),
                      DropdownButtonFormField<PaymentMethod>(
                        initialValue: _paymentMethod,
                        items: [
                          for (final method in PaymentMethod.values)
                            DropdownMenuItem<PaymentMethod>(
                              value: method,
                              child: Text(method.label),
                            ),
                        ],
                        onChanged: (value) {
                          if (value != null) setState(() => _paymentMethod = value);
                        },
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Frequency',
                        style: Theme.of(context).textTheme.labelLarge?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                      ),
                      const SizedBox(height: 8),
                      DropdownButtonFormField<DonationFrequency>(
                        initialValue: _frequency,
                        items: [
                          for (final freq in DonationFrequency.values)
                            DropdownMenuItem<DonationFrequency>(
                              value: freq,
                              child: Text(freq.label),
                            ),
                        ],
                        onChanged: (value) {
                          if (value != null) setState(() => _frequency = value);
                        },
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _referenceController,
              decoration: const InputDecoration(
                labelText: 'Transaction / Check Reference (optional)',
                prefixIcon: Icon(Icons.tag_outlined),
              ),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _notesController,
              maxLines: 3,
              decoration: const InputDecoration(
                labelText: 'Notes / Dedication (optional)',
                alignLabelWithHint: true,
              ),
            ),
            const SizedBox(height: 10),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Mark as Anonymous'),
              subtitle: const Text('Hides donor name on public receipt display'),
              value: _isAnonymous,
              onChanged: (value) => setState(() => _isAnonymous = value),
            ),
            const SizedBox(height: 20),
            FilledButton.icon(
              onPressed: _saving ? null : _save,
              style: FilledButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 15),
              ),
              icon: const Icon(Icons.check_circle_outline),
              label: Text(
                isEditing ? 'Save Changes' : 'Record Donation',
                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2018),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (picked != null && mounted) {
      setState(() => _selectedDate = picked);
    }
  }

  Future<void> _addQuickDonor() async {
    final createdId = await AppRoutes.pushModal<String>(
      context,
      DonorFormScreen(store: widget.store),
    );
    if (createdId != null && mounted) {
      setState(() => _selectedDonorId = createdId);
    }
  }

  Future<void> _addQuickCampaign() async {
    final createdId = await AppRoutes.pushModal<String>(
      context,
      CampaignFormScreen(store: widget.store),
    );
    if (createdId != null && mounted) {
      setState(() => _selectedCampaignId = createdId);
    }
  }

  Future<void> _save() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    if (_selectedDonorId == null || _selectedCampaignId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select both a donor and a campaign')),
      );
      return;
    }

    final amount = DonoraValidators.parseAmount(_amountController.text);
    if (amount == null || amount <= 0) return;

    setState(() => _saving = true);
    final existing = widget.existing;
    if (existing != null) {
      await widget.store.updateDonation(
        existing.copyWith(
          donorId: _selectedDonorId,
          campaignId: _selectedCampaignId,
          amount: amount,
          date: _selectedDate,
          paymentMethod: _paymentMethod,
          status: _status,
          frequency: _frequency,
          isAnonymous: _isAnonymous,
          referenceCode: _referenceController.text.trim(),
          notes: _notesController.text.trim(),
        ),
      );
    } else {
      await widget.store.addDonation(
        donorId: _selectedDonorId!,
        campaignId: _selectedCampaignId!,
        amount: amount,
        date: _selectedDate,
        paymentMethod: _paymentMethod,
        status: _status,
        frequency: _frequency,
        isAnonymous: _isAnonymous,
        referenceCode: _referenceController.text,
        notes: _notesController.text,
      );
    }

    if (!mounted) return;
    Navigator.of(context).pop(true);
  }
}
