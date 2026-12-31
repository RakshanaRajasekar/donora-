import 'dart:convert';
import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';

import '../../core/formatters.dart';
import '../../core/validators.dart';
import '../../providers/donora_store.dart';
import '../../services/auth_service.dart';
import '../../theme/app_theme.dart';
import '../../widgets/donation_tile.dart';
import '../../widgets/status_badge.dart';

class UserProfileScreen extends StatefulWidget {
  const UserProfileScreen({
    super.key,
    required this.store,
    this.authService,
  });

  final DonoraStore store;
  final AuthService? authService;

  @override
  State<UserProfileScreen> createState() => _UserProfileScreenState();
}

class _UserProfileScreenState extends State<UserProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _emailController;
  late final TextEditingController _phoneController;
  int _avatarHex = 0xFF0E7C66;
  String? _photoBase64;
  bool _saving = false;

  static const List<int> _avatarColors = [
    0xFF0E7C66,
    0xFF2C6E9B,
    0xFF6B5B95,
    0xFFD9772B,
    0xFFC04B56,
    0xFF3E8E41,
  ];

  @override
  void initState() {
    super.initState();
    final user = widget.authService?.currentUser;
    _nameController = TextEditingController(text: user?.fullName ?? '');
    _emailController = TextEditingController(text: user?.email ?? '');
    _phoneController = TextEditingController(text: user?.phone ?? '');
    _avatarHex = user?.avatarHex ?? 0xFF0E7C66;
    _photoBase64 = user?.photoBase64;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final store = widget.store;
    final currency = store.settings.currencyCode;
    final donations = store.donations;
    final donorsMap = store.donorsById;
    final campaignsMap = store.campaignsById;
    final displayName = _nameController.text.trim().isEmpty
        ? 'Community Member'
        : _nameController.text.trim();

    Uint8List? avatarBytes;
    if (_photoBase64 != null && _photoBase64!.isNotEmpty) {
      try {
        avatarBytes = base64Decode(_photoBase64!);
      } catch (_) {
        avatarBytes = null;
      }
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('My Profile'),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
          children: [
            // Profile Picture & Header
            Card(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  children: [
                    Stack(
                      alignment: Alignment.bottomRight,
                      children: [
                        CircleAvatar(
                          radius: 46,
                          backgroundColor: Color(_avatarHex),
                          backgroundImage: avatarBytes != null
                              ? MemoryImage(avatarBytes)
                              : null,
                          child: avatarBytes == null
                              ? Text(
                                  DonoraFormatters.initials(displayName),
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 28,
                                    fontWeight: FontWeight.w800,
                                  ),
                                )
                              : null,
                        ),
                        IconButton.filled(
                          tooltip: 'Change profile picture',
                          onPressed: _openAvatarSheet,
                          icon: const Icon(Icons.camera_alt_outlined, size: 18),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Text(
                      displayName,
                      style: theme.textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 4),
                    if (widget.authService?.currentUser?.isVerified ?? false)
                      const StatusBadge(
                        label: 'Verified Account',
                        color: AppTheme.success,
                        icon: Icons.verified_outlined,
                      ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 18),

            // Personal Information Form
            Text(
              'Personal Information',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 8),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    TextFormField(
                      key: const ValueKey('profile_name_field'),
                      controller: _nameController,
                      textCapitalization: TextCapitalization.words,
                      onChanged: (_) => setState(() {}),
                      decoration: const InputDecoration(
                        labelText: 'Full Name',
                        prefixIcon: Icon(Icons.person_outline),
                      ),
                      validator: (v) =>
                          DonoraValidators.requiredField(v, label: 'Name'),
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      key: const ValueKey('profile_email_field'),
                      controller: _emailController,
                      keyboardType: TextInputType.emailAddress,
                      decoration: const InputDecoration(
                        labelText: 'Email Address',
                        prefixIcon: Icon(Icons.email_outlined),
                      ),
                      validator: (v) =>
                          DonoraValidators.email(v, required: true),
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      key: const ValueKey('profile_phone_field'),
                      controller: _phoneController,
                      keyboardType: TextInputType.phone,
                      decoration: const InputDecoration(
                        labelText: 'Phone Number',
                        prefixIcon: Icon(Icons.phone_outlined),
                      ),
                      validator: (v) =>
                          DonoraValidators.phone(v, required: true),
                    ),
                    const SizedBox(height: 16),
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton.icon(
                        key: const ValueKey('profile_save_button'),
                        onPressed: _saving ? null : _saveProfile,
                        icon: const Icon(Icons.save_outlined),
                        label: const Text('Save Profile Changes'),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),

            // Donation History
            Text(
              'Donation History (${donations.length})',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 8),
            if (donations.isEmpty)
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Text(
                    'No donations recorded yet.',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: colors.onSurfaceVariant,
                    ),
                  ),
                ),
              )
            else
              for (final donation in donations) ...[
                DonationTile(
                  donation: donation,
                  donor: donorsMap[donation.donorId],
                  campaign: campaignsMap[donation.campaignId],
                  currencyCode: currency,
                  onTap: () {},
                ),
                const SizedBox(height: 10),
              ],
          ],
        ),
      ),
    );
  }

  Future<void> _openAvatarSheet() async {
    final base64Controller = TextEditingController();
    await showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (sheetContext) => Padding(
        padding: EdgeInsets.fromLTRB(
          20,
          4,
          20,
          20 + MediaQuery.of(sheetContext).viewInsets.bottom,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Update Profile Picture',
              style: Theme.of(sheetContext).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
            ),
            const SizedBox(height: 12),
            Text(
              'Choose Avatar Color',
              style: Theme.of(sheetContext).textTheme.labelLarge?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 12,
              children: [
                for (final hex in _avatarColors)
                  InkWell(
                    onTap: () {
                      setState(() {
                        _avatarHex = hex;
                        _photoBase64 = null;
                      });
                      Navigator.of(sheetContext).pop();
                    },
                    child: CircleAvatar(
                      radius: 20,
                      backgroundColor: Color(hex),
                      child: _avatarHex == hex && _photoBase64 == null
                          ? const Icon(Icons.check, color: Colors.white)
                          : null,
                    ),
                  ),
              ],
            ),
            const Divider(height: 26),
            TextField(
              controller: base64Controller,
              maxLines: 2,
              decoration: const InputDecoration(
                labelText: 'Paste Base64 Image Data (optional)',
              ),
            ),
            const SizedBox(height: 12),
            FilledButton(
              onPressed: () {
                final raw = base64Controller.text.trim();
                if (raw.isNotEmpty) {
                  final cleaned =
                      raw.contains(',') ? raw.split(',').last.trim() : raw;
                  try {
                    base64Decode(cleaned);
                    setState(() => _photoBase64 = cleaned);
                  } catch (_) {
                    return;
                  }
                }
                Navigator.of(sheetContext).pop();
              },
              child: const Text('Apply Picture'),
            ),
          ],
        ),
      ),
    );
    base64Controller.dispose();
  }

  Future<void> _saveProfile() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final auth = widget.authService;
    if (auth == null || auth.currentUser == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Profile details saved locally.')),
      );
      return;
    }

    setState(() => _saving = true);
    final res = await auth.updateProfile(
      fullName: _nameController.text,
      email: _emailController.text,
      phone: _phoneController.text,
      avatarHex: _avatarHex,
      photoBase64: _photoBase64,
    );
    if (!mounted) return;
    setState(() => _saving = false);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(res.message ?? 'Profile updated'),
      ),
    );
  }
}
