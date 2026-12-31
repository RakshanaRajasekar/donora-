import 'package:material_ui/material_ui.dart';

import '../core/validators.dart';
import '../theme/app_theme.dart';

class PasswordStrengthMeter extends StatelessWidget {
  const PasswordStrengthMeter({super.key, required this.password});

  final String password;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final score = DonoraValidators.passwordStrengthScore(password);

    final (label, color) = switch (score) {
      <= 1 => ('Weak', AppTheme.danger),
      2 || 3 => ('Fair', AppTheme.warning),
      4 => ('Good', AppTheme.accentSlate),
      _ => ('Strong', AppTheme.success),
    };

    final hasLength = password.length >= 8;
    final hasUpper = RegExp(r'[A-Z]').hasMatch(password);
    final hasLower = RegExp(r'[a-z]').hasMatch(password);
    final hasDigit = RegExp(r'\d').hasMatch(password);
    final hasSymbol =
        RegExp(r'[!@#$%^&*(),.?":{}|<>_\-+=\[\]\\\/~`]').hasMatch(password);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            for (var i = 1; i <= 5; i++)
              Expanded(
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 220),
                  height: 5,
                  margin: EdgeInsets.only(right: i == 5 ? 0 : 4),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(999),
                    color: i <= score
                        ? color
                        : colors.surfaceContainerHighest,
                  ),
                ),
              ),
            const SizedBox(width: 10),
            SizedBox(
              width: 48,
              child: Text(
                password.isEmpty ? '' : label,
                textAlign: TextAlign.right,
                style: theme.textTheme.labelSmall?.copyWith(
                  color: color,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 6,
          children: [
            _RuleChip(label: '8+ chars', met: hasLength),
            _RuleChip(label: 'Uppercase', met: hasUpper),
            _RuleChip(label: 'Lowercase', met: hasLower),
            _RuleChip(label: 'Number', met: hasDigit),
            _RuleChip(label: 'Symbol', met: hasSymbol),
          ],
        ),
      ],
    );
  }
}

class _RuleChip extends StatelessWidget {
  const _RuleChip({required this.label, required this.met});

  final String label;
  final bool met;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final tint = met ? AppTheme.success : colors.onSurfaceVariant;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: met
            ? AppTheme.success.withValues(alpha: 0.12)
            : colors.surfaceContainerHighest.withValues(alpha: 0.55),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            met ? Icons.check_circle : Icons.circle_outlined,
            size: 12,
            color: tint,
          ),
          const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: tint,
            ),
          ),
        ],
      ),
    );
  }
}
