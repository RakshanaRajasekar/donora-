import 'package:material_ui/material_ui.dart';

import '../core/constants.dart';
import '../core/formatters.dart';
import '../models/campaign.dart';
import '../models/donation.dart';
import '../models/donor.dart';
import '../theme/app_theme.dart';
import 'status_badge.dart';

class DonationTile extends StatelessWidget {
  const DonationTile({
    super.key,
    required this.donation,
    required this.donor,
    required this.campaign,
    required this.currencyCode,
    required this.onTap,
  });

  final Donation donation;
  final Donor? donor;
  final Campaign? campaign;
  final String currencyCode;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final donorLabel = donation.isAnonymous
        ? 'Anonymous Donor'
        : (donor?.name ?? 'Unknown Donor');
    final catColor = campaign?.category.color ?? colors.primary;

    return Card(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          child: Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: catColor.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(
                  campaign?.category.icon ?? Icons.volunteer_activism_outlined,
                  color: catColor,
                  size: 21,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            donorLabel,
                            style: theme.textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        if (donation.isRecurring)
                          Container(
                            margin: const EdgeInsets.only(left: 6),
                            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                            decoration: BoxDecoration(
                              color: AppTheme.accentSlate.withValues(alpha: 0.14),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              donation.frequency.label,
                              style: const TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w700,
                                color: AppTheme.accentSlate,
                              ),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(
                      campaign?.title ?? 'General Fund',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: colors.onSurfaceVariant,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 5),
                    Row(
                      children: [
                        Icon(
                          donation.paymentMethod.icon,
                          size: 13,
                          color: colors.onSurfaceVariant,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          '${donation.paymentMethod.label} · ${DonoraFormatters.relativeDate(donation.date)}',
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: colors.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    DonoraFormatters.currency(
                      donation.amount,
                      currencyCode: currencyCode,
                    ),
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                      color: donation.status == DonationStatus.refunded
                          ? colors.onSurfaceVariant
                          : null,
                      decoration: donation.status == DonationStatus.refunded
                          ? TextDecoration.lineThrough
                          : null,
                    ),
                  ),
                  const SizedBox(height: 6),
                  StatusBadge.forDonation(donation.status),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
