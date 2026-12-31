import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/constants.dart';
import '../../core/validators.dart';
import '../../providers/donora_store.dart';
import '../../services/export_service.dart';
import '../../theme/app_theme.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key, required this.store});

  final DonoraStore store;

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  late final TextEditingController _orgNameController;
  late final TextEditingController _orgEmailController;
  late final TextEditingController _taxIdController;
  late final TextEditingController _monthlyGoalController;

  @override
  void initState() {
    super.initState();
    final s = widget.store.settings;
    _orgNameController = TextEditingController(text: s.organizationName);
    _orgEmailController = TextEditingController(text: s.organizationEmail);
    _taxIdController = TextEditingController(text: s.taxRegistrationId);
    _monthlyGoalController = TextEditingController(text: s.monthlyGoal.toStringAsFixed(0));
  }

  @override
  void dispose() {
    _orgNameController.dispose();
    _orgEmailController.dispose();
    _taxIdController.dispose();
    _monthlyGoalController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.store,
      builder: (context, _) {
        final store = widget.store;
        final settings = store.settings;
        final theme = Theme.of(context);
        final colors = theme.colorScheme;

        return Scaffold(
          appBar: AppBar(
            title: const Text('Settings'),
          ),
          body: ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 36),
            children: [
              Text(
                'Appearance',
                style: theme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w800,
                  color: colors.primary,
                ),
              ),
              const SizedBox(height: 10),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Theme Mode',
                        style: theme.textTheme.labelLarge?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 10),
                      SizedBox(
                        width: double.infinity,
                        child: SegmentedButton<ThemeMode>(
                          segments: const [
                            ButtonSegment<ThemeMode>(
                              value: ThemeMode.system,
                              label: Text('System'),
                              icon: Icon(Icons.brightness_auto_outlined),
                            ),
                            ButtonSegment<ThemeMode>(
                              value: ThemeMode.light,
                              label: Text('Light'),
                              icon: Icon(Icons.light_mode_outlined),
                            ),
                            ButtonSegment<ThemeMode>(
                              value: ThemeMode.dark,
                              label: Text('Dark'),
                              icon: Icon(Icons.dark_mode_outlined),
                            ),
                          ],
                          selected: {settings.themeMode},
                          onSelectionChanged: (selection) {
                            store.updateSettings(
                              settings.copyWith(themeMode: selection.first),
                            );
                          },
                        ),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'Currency',
                        style: theme.textTheme.labelLarge?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 8),
                      DropdownButtonFormField<String>(
                        initialValue: settings.currencyCode,
                        items: [
                          for (final c in CurrencyOption.supported)
                            DropdownMenuItem<String>(
                              value: c.code,
                              child: Text('${c.symbol}  ${c.label}'),
                            ),
                        ],
                        onChanged: (code) {
                          if (code != null) {
                            store.updateSettings(settings.copyWith(currencyCode: code));
                          }
                        },
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Text(
                'Organization & Receipts',
                style: theme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w800,
                  color: colors.primary,
                ),
              ),
              const SizedBox(height: 10),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      TextField(
                        controller: _orgNameController,
                        decoration: const InputDecoration(
                          labelText: 'Organization Name',
                          prefixIcon: Icon(Icons.apartment_outlined),
                        ),
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        controller: _orgEmailController,
                        keyboardType: TextInputType.emailAddress,
                        decoration: const InputDecoration(
                          labelText: 'Contact Email',
                          prefixIcon: Icon(Icons.email_outlined),
                        ),
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        controller: _taxIdController,
                        decoration: const InputDecoration(
                          labelText: 'Tax Exemption / Reg ID',
                          prefixIcon: Icon(Icons.verified_user_outlined),
                        ),
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        controller: _monthlyGoalController,
                        keyboardType: const TextInputType.numberWithOptions(decimal: true),
                        inputFormatters: [
                          FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d{0,2}')),
                        ],
                        decoration: InputDecoration(
                          labelText: 'Monthly Fundraising Goal (${settings.currencyCode})',
                          prefixIcon: const Icon(Icons.flag_outlined),
                        ),
                      ),
                      const SizedBox(height: 16),
                      SizedBox(
                        width: double.infinity,
                        child: FilledButton.icon(
                          onPressed: () => _saveOrganization(context),
                          icon: const Icon(Icons.save_outlined),
                          label: const Text('Save Organization Profile'),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Text(
                'Data & Backup',
                style: theme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w800,
                  color: colors.primary,
                ),
              ),
              const SizedBox(height: 10),
              Card(
                child: Column(
                  children: [
                    ListTile(
                      leading: const Icon(Icons.table_chart_outlined),
                      title: const Text('Copy CSV Ledger'),
                      subtitle: const Text('Export all donations in spreadsheet format'),
                      trailing: const Icon(Icons.copy_outlined, size: 18),
                      onTap: () => _copyCsv(context),
                    ),
                    const Divider(height: 1),
                    ListTile(
                      leading: const Icon(Icons.data_object_outlined),
                      title: const Text('Copy JSON Backup'),
                      subtitle: const Text('Full offline snapshot of donors, campaigns, gifts'),
                      trailing: const Icon(Icons.copy_outlined, size: 18),
                      onTap: () => _copyJson(context),
                    ),
                    const Divider(height: 1),
                    ListTile(
                      leading: const Icon(Icons.restore_outlined),
                      title: const Text('Restore Demo Data'),
                      subtitle: const Text('Reload sample donors, campaigns, and gifts'),
                      onTap: () => _confirmResetDemo(context),
                    ),
                    const Divider(height: 1),
                    ListTile(
                      leading: const Icon(Icons.delete_forever_outlined, color: AppTheme.danger),
                      title: const Text(
                        'Clear All Records',
                        style: TextStyle(color: AppTheme.danger),
                      ),
                      subtitle: const Text('Removes all local donations, donors, and campaigns'),
                      onTap: () => _confirmClearAll(context),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              Center(
                child: Text(
                  '${DonoraConstants.appName} v${DonoraConstants.appVersion} · Offline-first Android App',
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Future<void> _saveOrganization(BuildContext context) async {
    final name = _orgNameController.text.trim();
    final email = _orgEmailController.text.trim();
    final taxId = _taxIdController.text.trim();
    final goal = DonoraValidators.parseAmount(_monthlyGoalController.text) ?? 0;

    if (name.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Organization name cannot be empty')),
      );
      return;
    }
    final emailErr = DonoraValidators.email(email);
    if (emailErr != null) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(emailErr)));
      return;
    }
    if (goal <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Monthly goal must be greater than zero')),
      );
      return;
    }

    await widget.store.updateSettings(
      widget.store.settings.copyWith(
        organizationName: name,
        organizationEmail: email,
        taxRegistrationId: taxId,
        monthlyGoal: goal,
      ),
    );
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Organization profile saved')),
    );
  }

  Future<void> _copyCsv(BuildContext context) async {
    final csv = ExportService.buildDonationsCsv(
      donations: widget.store.donations,
      donorsById: widget.store.donorsById,
      campaignsById: widget.store.campaignsById,
      currencyCode: widget.store.settings.currencyCode,
    );
    await Clipboard.setData(ClipboardData(text: csv));
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Donations CSV copied to clipboard')),
    );
  }

  Future<void> _copyJson(BuildContext context) async {
    final backup = ExportService.buildJsonBackup(
      donors: widget.store.donors,
      campaigns: widget.store.campaigns,
      donations: widget.store.donations,
      settings: widget.store.settings,
    );
    await Clipboard.setData(ClipboardData(text: backup));
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('JSON backup copied to clipboard')),
    );
  }

  Future<void> _confirmResetDemo(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Restore Demo Data?'),
        content: const Text(
          'This replaces current local records with Donora sample donors, campaigns, and donations.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Restore'),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await widget.store.resetDemoData();
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Demo dataset restored')),
      );
    }
  }

  Future<void> _confirmClearAll(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Clear All Data?'),
        content: const Text(
          'This permanently deletes all local donors, campaigns, and donation records on this device.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: FilledButton.styleFrom(backgroundColor: AppTheme.danger),
            child: const Text('Clear All'),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await widget.store.clearAllData();
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('All local records cleared')),
      );
    }
  }
}
