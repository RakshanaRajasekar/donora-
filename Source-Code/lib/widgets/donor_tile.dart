import 'package:material_ui/material_ui.dart';

import '../core/constants.dart';
import '../core/formatters.dart';
import '../models/donor.dart';
import 'status_badge.dart';

class DonorTile extends StatelessWidget {
  const DonorTile({
    super.key,
    required this.donor,
    required this.totalContributed,
    required this.giftCount,
    required this.currencyCode,
    required this.onTap,
    this.rank,
  });

  final Donor donor;
  final double totalContributed;
  final int giftCount;
  final String currencyCode;
  final VoidCallback onTap;
  final int? rank;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final tier = DonorTier.fromTotal(totalContributed);

    return Card(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          child: Row(
            children: [
              if (rank != null)
                SizedBox(
                  width: 24,
                  child: Text(
                    '#$rank',
                    style: theme.textTheme.labelLarge?.copyWith(
                      fontWeight: FontWeight.w800,
                      color: rank == 1 ? tier.color : colors.onSurfaceVariant,
                    ),
                  ),
                ),
              CircleAvatar(
                radius: 22,
                backgroundColor: tier.color.withValues(alpha: 0.16),
                child: Text(
                  DonoraFormatters.initials(donor.name),
                  style: TextStyle(
                    color: tier.color,
                    fontWeight: FontWeight.w800,
                    fontSize: 14,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      donor.name,
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      donor.organization.isNotEmpty
                          ? donor.organization
                          : (donor.city.isNotEmpty ? donor.city : donor.email),
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: colors.onSurfaceVariant,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 5),
                    StatusBadge(
                      label: tier.label,
                      color: tier.color,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    DonoraFormatters.currency(
                      totalContributed,
                      currencyCode: currencyCode,
                    ),
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '$giftCount ${giftCount == 1 ? 'gift' : 'gifts'}',
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: colors.onSurfaceVariant,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
