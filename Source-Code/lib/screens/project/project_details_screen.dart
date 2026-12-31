import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/constants.dart';
import '../../core/formatters.dart';
import '../../core/validators.dart';
import '../../providers/donora_store.dart';
import '../../theme/app_theme.dart';
import '../../widgets/donate_connect_logo.dart';
import '../../widgets/stat_card.dart';
import '../../widgets/status_badge.dart';

class ProjectDetailsScreen extends StatelessWidget {
  const ProjectDetailsScreen({
    super.key,
    required this.store,
  });

  final DonoraStore store;

  static const String _domainTitle =
      'Philanthropy & Social Impact (Donation Management)';
  static const List<String> _domainTags = [
    'Non-Profit Tech',
    'Donation Tracking',
    'Community Aid',
    'Android · Flutter',
    'Offline-First',
  ];

  static const List<String> _problemPoints = [
    'Community groups and small NGOs often track donations across scattered spreadsheets, paper receipts, and chat messages.',
    'Donors lack clear visibility into how urgent requests progress toward their goals or whether pledges are verified.',
    'Manual receipt creation, missing donor histories, and unorganized category tracking slow down fundraising and erode trust.',
  ];

  static const List<String> _solutionPoints = [
    'Centralizes donors, campaigns, urgent donation requests, and gift ledgers in a single accessible Material 3 Android app.',
    'Generates structured digital receipts instantly, enforces salted HMAC-SHA256 authentication, and supports email or phone sign-in.',
    'Works completely offline using local JSON persistence with live search, category filtering, visual analytics, and CSV/JSON exports.',
  ];

  static const List<({IconData icon, String title, String description})>
      _outcomeItems = [
    (
      icon: Icons.speed_rounded,
      title: 'Faster Donation Coordination',
      description:
          'Log items or funds in seconds, filter by status or payment method, and respond to urgent appeals faster.',
    ),
    (
      icon: Icons.verified_outlined,
      title: 'Transparent Accountability',
      description:
          'Every completed gift produces a formatted receipt with a unique ID and live campaign progress updates.',
    ),
    (
      icon: Icons.people_alt_outlined,
      title: 'Stronger Community Engagement',
      description:
          'Donor tiers (Champion, Patron, Supporter, New) and contribution histories help nurture lasting support.',
    ),
    (
      icon: Icons.offline_pin_outlined,
      title: 'Practical Offline Access',
      description:
          'Runs reliably without constant internet connectivity while supporting instant CSV and JSON data backups.',
    ),
  ];

  static const List<String> _targetUsers = [
    'Local NGOs & Charities',
    'Community Relief Volunteers',
    'Schools & Student Clubs',
    'Individual Donors & Sponsors',
    'Civic & Faith-Based Groups',
  ];

  static const List<String> _techStack = [
    'Flutter',
    'Dart',
    'Material 3',
    'SharedPreferences',
    'HMAC-SHA256 (crypto)',
    'CustomPainter Charts',
  ];

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: store,
      builder: (context, _) {
        final theme = Theme.of(context);
        final colors = theme.colorScheme;
        final settings = store.settings;
        final currency = settings.currencyCode;
        final refundedTotal = store.donations
            .where((d) => d.status == DonationStatus.refunded)
            .fold<double>(0, (sum, d) => sum + d.amount);

        return Scaffold(
          appBar: AppBar(
            title: const Text('Project Details'),
            actions: [
              IconButton(
                tooltip: 'Copy summary',
                onPressed: () => _copySummary(context, refundedTotal),
                icon: const Icon(Icons.copy_outlined),
              ),
            ],
          ),
          body: ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
            children: [
              // Branded Project Hero Card
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      colors.primary,
                      Color.lerp(colors.primary, AppTheme.accentSlate, 0.55)!,
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(24),
                ),
                child: Row(
                  children: [
                    const DonateConnectLogo(size: 62, showGlow: false),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 9,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.18),
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: const Text(
                              'DONATE CONNECT · v${DonoraConstants.appVersion}',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 10.5,
                                fontWeight: FontWeight.w800,
                                letterSpacing: 1.0,
                              ),
                            ),
                          ),
                          const SizedBox(height: 8),
                          const Text(
                            DonoraConstants.appName,
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 26,
                              fontWeight: FontWeight.w800,
                              letterSpacing: -0.5,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            DonoraConstants.appTagline,
                            style: TextStyle(
                              color: Colors.white.withValues(alpha: 0.86),
                              fontSize: 13,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),

              // Domain Section
              const _SectionHeading(
                icon: Icons.category_outlined,
                title: 'Domain',
                color: AppTheme.accentSlate,
              ),
              const SizedBox(height: 8),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _domainTitle,
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'Digital donation management platform empowering organizations and communities to donate items, manage appeals, and track measurable impact.',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: colors.onSurfaceVariant,
                          height: 1.4,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          for (final tag in _domainTags)
                            Chip(
                              label: Text(tag),
                              visualDensity: VisualDensity.compact,
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 18),

              // Problem Description & Solution Section
              const _SectionHeading(
                icon: Icons.lightbulb_outline_rounded,
                title: 'Problem Description & Solution',
                color: AppTheme.accentAmber,
              ),
              const SizedBox(height: 8),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const StatusBadge(
                        label: 'Problem Description',
                        color: AppTheme.danger,
                        icon: Icons.error_outline,
                      ),
                      const SizedBox(height: 10),
                      for (final point in _problemPoints)
                        _BulletRow(text: point, color: AppTheme.danger),
                      const Divider(height: 26),
                      const StatusBadge(
                        label: 'Proposed Solution',
                        color: AppTheme.success,
                        icon: Icons.check_circle_outline,
                      ),
                      const SizedBox(height: 10),
                      for (final point in _solutionPoints)
                        _BulletRow(text: point, color: AppTheme.success),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 18),

              // Application Outcome & Use Section
              const _SectionHeading(
                icon: Icons.rocket_launch_outlined,
                title: 'Application Outcome & Use',
                color: AppTheme.seed,
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: StatCard(
                      label: 'Active Campaigns',
                      value: '${store.activeCampaignCount}',
                      icon: Icons.campaign_outlined,
                      subtitle: '${store.campaigns.length} total',
                      accentColor: AppTheme.seed,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: StatCard(
                      label: 'Registered Donors',
                      value: '${store.donors.length}',
                      icon: Icons.people_outline,
                      subtitle:
                          '${DonoraFormatters.percent(store.repeatDonorRate)} repeat',
                      accentColor: AppTheme.accentSlate,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      for (var i = 0; i < _outcomeItems.length; i++) ...[
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              padding: const EdgeInsets.all(9),
                              decoration: BoxDecoration(
                                color: AppTheme.seed.withValues(alpha: 0.12),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Icon(
                                _outcomeItems[i].icon,
                                size: 19,
                                color: AppTheme.seed,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    _outcomeItems[i].title,
                                    style: theme.textTheme.titleSmall?.copyWith(
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    _outcomeItems[i].description,
                                    style: theme.textTheme.bodySmall?.copyWith(
                                      color: colors.onSurfaceVariant,
                                      height: 1.38,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        if (i != _outcomeItems.length - 1)
                          const Divider(height: 22),
                      ],
                      const Divider(height: 26),
                      Text(
                        'Who Uses Donora',
                        style: theme.textTheme.labelLarge?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          for (final user in _targetUsers)
                            Chip(
                              avatar: Icon(
                                Icons.person_outline,
                                size: 16,
                                color: colors.primary,
                              ),
                              label: Text(user),
                              visualDensity: VisualDensity.compact,
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 18),

              // Amount Paid Section
              const _SectionHeading(
                icon: Icons.payments_outlined,
                title: 'Amount Paid',
                color: AppTheme.success,
              ),
              const SizedBox(height: 8),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Total Donations Paid',
                            style: theme.textTheme.labelLarge?.copyWith(
                              color: colors.onSurfaceVariant,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const StatusBadge(
                            label: 'Verified',
                            color: AppTheme.success,
                            icon: Icons.check_circle_outline,
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(
                        DonoraFormatters.currency(
                          store.totalRaised,
                          currencyCode: currency,
                        ),
                        style: theme.textTheme.headlineMedium?.copyWith(
                          fontWeight: FontWeight.w800,
                          color: AppTheme.success,
                          letterSpacing: -0.6,
                        ),
                      ),
                      const SizedBox(height: 12),
                      _AmountRow(
                        label: 'Completed gifts (${store.completedDonationCount})',
                        value: DonoraFormatters.currency(
                          store.totalRaised,
                          currencyCode: currency,
                        ),
                        valueColor: AppTheme.success,
                      ),
                      _AmountRow(
                        label: 'Pending pledges (${store.pendingDonationCount})',
                        value: DonoraFormatters.currency(
                          store.totalPending,
                          currencyCode: currency,
                        ),
                        valueColor: AppTheme.warning,
                      ),
                      _AmountRow(
                        label: 'Refunded amount',
                        value: DonoraFormatters.currency(
                          refundedTotal,
                          currencyCode: currency,
                        ),
                        valueColor: AppTheme.danger,
                      ),
                      _AmountRow(
                        label: 'Average gift paid',
                        value: DonoraFormatters.currency(
                          store.averageDonation,
                          currencyCode: currency,
                        ),
                      ),
                      const Divider(height: 24),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Project Fee / Amount Paid',
                            style: theme.textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          TextButton.icon(
                            onPressed: () => _editProjectAmountPaid(context),
                            icon: const Icon(Icons.edit_outlined, size: 17),
                            label: const Text('Update'),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            DonoraFormatters.currency(
                              settings.projectAmountPaid,
                              currencyCode: currency,
                            ),
                            style: theme.textTheme.titleLarge?.copyWith(
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          StatusBadge(
                            label: settings.projectPaymentStatus,
                            color: _statusColor(settings.projectPaymentStatus),
                          ),
                        ],
                      ),
                      if (settings.projectPaymentNote.isNotEmpty) ...[
                        const SizedBox(height: 6),
                        Text(
                          settings.projectPaymentNote,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: colors.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 18),

              // Technology Stack
              const _SectionHeading(
                icon: Icons.code_rounded,
                title: 'Technology Stack',
                color: AppTheme.accentSlate,
              ),
              const SizedBox(height: 8),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final tech in _techStack)
                        Chip(
                          label: Text(tech),
                          visualDensity: VisualDensity.compact,
                        ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Color _statusColor(String status) {
    return switch (status) {
      'Paid' => AppTheme.success,
      'Pending' => AppTheme.warning,
      _ => AppTheme.accentSlate,
    };
  }

  Future<void> _editProjectAmountPaid(BuildContext context) async {
    final settings = store.settings;
    final amountController = TextEditingController(
      text: settings.projectAmountPaid == 0
          ? ''
          : settings.projectAmountPaid.toStringAsFixed(2),
    );
    final noteController =
        TextEditingController(text: settings.projectPaymentNote);
    var selectedStatus = settings.projectPaymentStatus;
    String? error;

    await showDialog<void>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setDialogState) {
          final currency = CurrencyOption.byCode(settings.currencyCode);
          return AlertDialog(
            title: const Text('Update Amount Paid'),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  TextField(
                    controller: amountController,
                    keyboardType:
                        const TextInputType.numberWithOptions(decimal: true),
                    inputFormatters: [
                      FilteringTextInputFormatter.allow(
                        RegExp(r'^\d*\.?\d{0,2}'),
                      ),
                    ],
                    decoration: InputDecoration(
                      labelText: 'Amount Paid (${currency.code})',
                      prefixText: '${currency.symbol} ',
                      hintText: '0.00',
                    ),
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    initialValue: selectedStatus,
                    decoration:
                        const InputDecoration(labelText: 'Payment Status'),
                    items: const [
                      DropdownMenuItem(
                        value: 'Free / Academic',
                        child: Text('Free / Academic'),
                      ),
                      DropdownMenuItem(value: 'Paid', child: Text('Paid')),
                      DropdownMenuItem(
                        value: 'Pending',
                        child: Text('Pending'),
                      ),
                    ],
                    onChanged: (value) {
                      if (value != null) {
                        setDialogState(() => selectedStatus = value);
                      }
                    },
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: noteController,
                    decoration: const InputDecoration(
                      labelText: 'Reference / Note (optional)',
                    ),
                  ),
                  if (error != null) ...[
                    const SizedBox(height: 8),
                    Text(
                      error!,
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
                onPressed: () => Navigator.of(dialogContext).pop(),
                child: const Text('Cancel'),
              ),
              FilledButton(
                onPressed: () async {
                  final raw = amountController.text.trim();
                  final parsed =
                      raw.isEmpty ? 0.0 : DonoraValidators.parseAmount(raw);
                  if (parsed == null || parsed < 0) {
                    setDialogState(
                      () => error = 'Enter a valid non-negative amount.',
                    );
                    return;
                  }
                  await store.updateSettings(
                    settings.copyWith(
                      projectAmountPaid: parsed,
                      projectPaymentStatus: selectedStatus,
                      projectPaymentNote: noteController.text.trim(),
                    ),
                  );
                  if (dialogContext.mounted) {
                    Navigator.of(dialogContext).pop();
                  }
                },
                child: const Text('Save'),
              ),
            ],
          );
        },
      ),
    );

    amountController.dispose();
    noteController.dispose();
  }

  Future<void> _copySummary(BuildContext context, double refundedTotal) async {
    final settings = store.settings;
    final currency = settings.currencyCode;
    final summary = [
      '${DonoraConstants.appName} v${DonoraConstants.appVersion} — Project Details',
      'Domain: $_domainTitle',
      '',
      'Problem Description:',
      ..._problemPoints.map((p) => '- $p'),
      '',
      'Solution:',
      ..._solutionPoints.map((s) => '- $s'),
      '',
      'Application Outcome & Use:',
      ..._outcomeItems.map((o) => '- ${o.title}: ${o.description}'),
      '',
      'Amount Paid:',
      '- Total Donations Paid (Verified): ${DonoraFormatters.currency(store.totalRaised, currencyCode: currency)}',
      '- Pending Pledges: ${DonoraFormatters.currency(store.totalPending, currencyCode: currency)}',
      '- Refunded Amount: ${DonoraFormatters.currency(refundedTotal, currencyCode: currency)}',
      '- Project Fee / Amount Paid: ${DonoraFormatters.currency(settings.projectAmountPaid, currencyCode: currency)} (${settings.projectPaymentStatus})',
    ].join('\n');

    await Clipboard.setData(ClipboardData(text: summary));
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Project details copied to clipboard')),
    );
  }
}

class _SectionHeading extends StatelessWidget {
  const _SectionHeading({
    required this.icon,
    required this.title,
    required this.color,
  });

  final IconData icon;
  final String title;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 19, color: color),
        const SizedBox(width: 8),
        Text(
          title,
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w800,
              ),
        ),
      ],
    );
  }
}

class _BulletRow extends StatelessWidget {
  const _BulletRow({required this.text, required this.color});

  final String text;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 6,
            height: 6,
            margin: const EdgeInsets.only(top: 6, right: 10),
            decoration: BoxDecoration(
              color: color,
              shape: BoxShape.circle,
            ),
          ),
          Expanded(
            child: Text(
              text,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    height: 1.4,
                  ),
            ),
          ),
        ],
      ),
    );
  }
}

class _AmountRow extends StatelessWidget {
  const _AmountRow({
    required this.label,
    required this.value,
    this.valueColor,
  });

  final String label;
  final String value;
  final Color? valueColor;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          Text(
            value,
            style: theme.textTheme.labelLarge?.copyWith(
              fontWeight: FontWeight.w800,
              color: valueColor,
            ),
          ),
        ],
      ),
    );
  }
}
