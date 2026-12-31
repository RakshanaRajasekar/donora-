import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/constants.dart';
import '../../core/formatters.dart';
import '../../core/validators.dart';
import '../../providers/donora_store.dart';
import '../../routes/app_routes.dart';
import '../../services/auth_service.dart';
import '../../services/export_service.dart';
import '../../theme/app_theme.dart';
import '../../widgets/password_strength_meter.dart';
import '../../widgets/status_badge.dart';
import '../admin/admin_dashboard_screen.dart';
import '../project/project_details_screen.dart';
import '../welcome/welcome_screen.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({
    super.key,
    required this.store,
    this.authService,
  });

  final DonoraStore store;
  final AuthService? authService;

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
              if (widget.authService?.currentUser != null) ...[
                Text(
                  'Account & Security',
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                    color: colors.primary,
                  ),
                ),
                const SizedBox(height: 10),
                _AccountSecurityCard(authService: widget.authService!),
                const SizedBox(height: 20),
              ],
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
                      leading: const Icon(Icons.cloud_done_outlined),
                      title: const Text('Firebase Cloud Sync'),
                      subtitle: Text(
                        widget.store.firebase.isAvailable
                            ? 'Connected: Auth · Firestore · Storage · FCM'
                            : 'Offline-first mode (add google-services.json to enable cloud sync)',
                      ),
                    ),
                    const Divider(height: 1),
                    ListTile(
                      leading: const Icon(Icons.admin_panel_settings_outlined),
                      title: const Text('Admin Dashboard'),
                      subtitle: const Text(
                        'Manage users, donations, requests, complaints & activities',
                      ),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () => AppRoutes.push(
                        context,
                        AdminDashboardScreen(
                          store: store,
                          authService: widget.authService,
                        ),
                      ),
                    ),
                    const Divider(height: 1),
                    ListTile(
                      leading: const Icon(Icons.info_outline_rounded),
                      title: const Text('Project Details'),
                      subtitle: const Text(
                        'Domain, problem, solution, outcomes & amount paid',
                      ),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () => AppRoutes.push(
                        context,
                        ProjectDetailsScreen(store: store),
                      ),
                    ),
                    const Divider(height: 1),
                    ListTile(
                      leading: const Icon(Icons.menu_book_outlined),
                      title: const Text('How Donora Works'),
                      subtitle: const Text(
                        'Replay the welcome guide for donating, requesting & community',
                      ),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () => AppRoutes.pushModal(
                        context,
                        WelcomeScreen(
                          isReplay: true,
                          onGetStarted: () => Navigator.of(context).pop(),
                        ),
                      ),
                    ),
                    const Divider(height: 1),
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

class _AccountSecurityCard extends StatelessWidget {
  const _AccountSecurityCard({required this.authService});

  final AuthService authService;

  @override
  Widget build(BuildContext context) {
    final user = authService.currentUser!;
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Card(
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 26,
                  backgroundColor: colors.primaryContainer,
                  child: Text(
                    DonoraFormatters.initials(user.fullName),
                    style: TextStyle(
                      color: colors.primary,
                      fontWeight: FontWeight.w800,
                      fontSize: 16,
                    ),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Flexible(
                            child: Text(
                              user.fullName,
                              style: theme.textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.w800,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          if (user.isVerified) ...[
                            const SizedBox(width: 6),
                            const StatusBadge(
                              label: 'Verified',
                              color: AppTheme.success,
                              icon: Icons.verified_outlined,
                            ),
                          ],
                        ],
                      ),
                      const SizedBox(height: 2),
                      Text(
                        user.email,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: colors.onSurfaceVariant,
                        ),
                      ),
                      Text(
                        user.phone,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: colors.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const Divider(height: 1),
          ListTile(
            leading: const Icon(Icons.lock_reset_outlined),
            title: const Text('Change Password'),
            subtitle: const Text('Update your salted HMAC-SHA256 password'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => _showChangePasswordDialog(context),
          ),
          const Divider(height: 1),
          ListTile(
            leading: const Icon(Icons.logout_rounded, color: AppTheme.danger),
            title: const Text(
              'Sign Out',
              style: TextStyle(
                color: AppTheme.danger,
                fontWeight: FontWeight.w700,
              ),
            ),
            subtitle: const Text('Lock workspace and return to Sign In'),
            onTap: () async {
              await authService.signOut();
              if (context.mounted) {
                Navigator.of(context).popUntil((route) => route.isFirst);
              }
            },
          ),
        ],
      ),
    );
  }

  Future<void> _showChangePasswordDialog(BuildContext context) async {
    await showDialog<void>(
      context: context,
      builder: (context) => _ChangePasswordDialog(authService: authService),
    );
  }
}

class _ChangePasswordDialog extends StatefulWidget {
  const _ChangePasswordDialog({required this.authService});

  final AuthService authService;

  @override
  State<_ChangePasswordDialog> createState() => _ChangePasswordDialogState();
}

class _ChangePasswordDialogState extends State<_ChangePasswordDialog> {
  final _currentController = TextEditingController();
  final _newController = TextEditingController();
  final _confirmController = TextEditingController();
  bool _obscure = true;
  String? _error;

  @override
  void dispose() {
    _currentController.dispose();
    _newController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Change Password'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextField(
              controller: _currentController,
              obscureText: _obscure,
              decoration: InputDecoration(
                labelText: 'Current Password',
                prefixIcon: const Icon(Icons.lock_outline),
                suffixIcon: IconButton(
                  icon: Icon(
                    _obscure
                        ? Icons.visibility_outlined
                        : Icons.visibility_off_outlined,
                  ),
                  onPressed: () => setState(() => _obscure = !_obscure),
                ),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _newController,
              obscureText: _obscure,
              onChanged: (_) => setState(() {}),
              decoration: const InputDecoration(
                labelText: 'New Password',
                prefixIcon: Icon(Icons.lock_reset_outlined),
              ),
            ),
            const SizedBox(height: 10),
            PasswordStrengthMeter(password: _newController.text),
            const SizedBox(height: 12),
            TextField(
              controller: _confirmController,
              obscureText: _obscure,
              decoration: const InputDecoration(
                labelText: 'Confirm New Password',
                prefixIcon: Icon(Icons.lock_person_outlined),
              ),
            ),
            if (_error != null) ...[
              const SizedBox(height: 10),
              Text(
                _error!,
                style: const TextStyle(
                  color: AppTheme.danger,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: _submit,
          child: const Text('Update'),
        ),
      ],
    );
  }

  Future<void> _submit() async {
    if (_newController.text != _confirmController.text) {
      setState(() => _error = 'New passwords do not match.');
      return;
    }
    final res = await widget.authService.changePassword(
      currentPassword: _currentController.text,
      newPassword: _newController.text,
    );
    if (!mounted) return;
    if (res.success) {
      Navigator.of(context).pop();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Password changed successfully')),
      );
    } else {
      setState(() => _error = res.message);
    }
  }
}
