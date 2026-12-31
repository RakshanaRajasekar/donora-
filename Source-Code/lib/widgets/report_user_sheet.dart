import 'package:material_ui/material_ui.dart';

import '../core/validators.dart';
import '../providers/donora_store.dart';
import '../theme/app_theme.dart';

class ReportUserSheet extends StatefulWidget {
  const ReportUserSheet({
    super.key,
    required this.store,
    required this.targetName,
    this.reporterName = 'Community Member',
  });

  final DonoraStore store;
  final String targetName;
  final String reporterName;

  static Future<void> show(
    BuildContext context, {
    required DonoraStore store,
    required String targetName,
    String reporterName = 'Community Member',
  }) {
    return showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (_) => ReportUserSheet(
        store: store,
        targetName: targetName,
        reporterName: reporterName,
      ),
    );
  }

  @override
  State<ReportUserSheet> createState() => _ReportUserSheetState();
}

class _ReportUserSheetState extends State<ReportUserSheet> {
  final _formKey = GlobalKey<FormState>();
  final _detailsController = TextEditingController();
  String _selectedReason = 'Spam or Fake Listing';
  String? _error;
  bool _submitting = false;

  static const List<String> _reasons = [
    'Spam or Fake Listing',
    'No-Show at Pickup',
    'Harassment or Abuse',
    'Misleading Quantity / Condition',
    'Other Safety Concern',
  ];

  @override
  void dispose() {
    _detailsController.dispose();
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
      child: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  const Icon(
                    Icons.flag_outlined,
                    color: AppTheme.danger,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Report ${widget.targetName}',
                      style: theme.textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                'Reports are reviewed by Donora admins to keep the community safe.',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: colors.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 14),
              Wrap(
                spacing: 8,
                runSpacing: 6,
                children: [
                  for (final reason in _reasons)
                    ChoiceChip(
                      selected: _selectedReason == reason,
                      label: Text(reason),
                      onSelected: (_) =>
                          setState(() => _selectedReason = reason),
                    ),
                ],
              ),
              const SizedBox(height: 14),
              TextFormField(
                key: const ValueKey('report_details_field'),
                controller: _detailsController,
                maxLines: 3,
                decoration: const InputDecoration(
                  labelText: 'Describe what happened',
                  hintText: 'Include dates, item details, or messages...',
                  alignLabelWithHint: true,
                ),
                validator: (v) => DonoraValidators.safeText(
                  v,
                  label: 'Report details',
                  minLength: 8,
                  maxLength: 400,
                ),
              ),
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
              const SizedBox(height: 16),
              FilledButton.icon(
                key: const ValueKey('report_submit_button'),
                onPressed: _submitting ? null : _submit,
                style: FilledButton.styleFrom(
                  backgroundColor: AppTheme.danger,
                ),
                icon: const Icon(Icons.send_rounded),
                label: const Text('Submit Report'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    setState(() {
      _submitting = true;
      _error = null;
    });

    final result = await widget.store.reportUser(
      targetName: widget.targetName,
      reason: _selectedReason,
      details: _detailsController.text,
      reporterName: widget.reporterName,
    );

    if (!mounted) return;
    setState(() => _submitting = false);

    if (!result.allowed) {
      setState(() => _error = result.reason);
      return;
    }

    Navigator.of(context).pop();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Report against ${widget.targetName} submitted.'),
      ),
    );
  }
}
