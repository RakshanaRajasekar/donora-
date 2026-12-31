import 'package:material_ui/material_ui.dart';

import '../core/constants.dart';
import '../theme/app_theme.dart';

class StatusBadge extends StatelessWidget {
  const StatusBadge({
    super.key,
    required this.label,
    required this.color,
    this.icon,
  });

  final String label;
  final Color color;
  final IconData? icon;

  factory StatusBadge.forDonation(DonationStatus status) {
    return switch (status) {
      DonationStatus.completed => const StatusBadge(
          label: 'Completed',
          color: AppTheme.success,
          icon: Icons.check_circle_outline,
        ),
      DonationStatus.pending => const StatusBadge(
          label: 'Pending',
          color: AppTheme.warning,
          icon: Icons.schedule_outlined,
        ),
      DonationStatus.refunded => const StatusBadge(
          label: 'Refunded',
          color: AppTheme.danger,
          icon: Icons.undo_outlined,
        ),
    };
  }

  factory StatusBadge.forCampaign(CampaignStatus status) {
    return switch (status) {
      CampaignStatus.active => const StatusBadge(
          label: 'Active',
          color: AppTheme.success,
        ),
      CampaignStatus.completed => const StatusBadge(
          label: 'Completed',
          color: AppTheme.accentSlate,
        ),
      CampaignStatus.paused => const StatusBadge(
          label: 'Paused',
          color: AppTheme.warning,
        ),
    };
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 13, color: color),
            const SizedBox(width: 4),
          ],
          Text(
            label,
            style: TextStyle(
              color: color,
              fontSize: 11.5,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.1,
            ),
          ),
        ],
      ),
    );
  }
}
