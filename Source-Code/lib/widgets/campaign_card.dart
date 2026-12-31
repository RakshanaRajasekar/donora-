import 'package:material_ui/material_ui.dart';

import '../core/constants.dart';
import '../core/formatters.dart';
import '../models/campaign.dart';
import '../theme/app_theme.dart';
import 'progress_bar.dart';
import 'status_badge.dart';

class CampaignCard extends StatelessWidget {
  const CampaignCard({
    super.key,
    required this.campaign,
    required this.raisedAmount,
    required this.donorCount,
    required this.currencyCode,
    required this.onTap,
    this.compact = false,
  });

  final Campaign campaign;
  final double raisedAmount;
  final int donorCount;
  final String currencyCode;
  final VoidCallback onTap;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final ratio = campaign.goalAmount > 0 ? raisedAmount / campaign.goalAmount : 0.0;
    final catColor = campaign.category.color;

    return Card(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Padding(
          padding: EdgeInsets.all(compact ? 14 : 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(9),
                    decoration: BoxDecoration(
                      color: catColor.withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(campaign.category.icon, size: 19, color: catColor),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          campaign.category.label,
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: catColor,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        Text(
                          campaign.title,
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                  if (campaign.isUrgent && campaign.status == CampaignStatus.active)
                    const Padding(
                      padding: EdgeInsets.only(right: 6),
                      child: StatusBadge(
                        label: 'Urgent',
                        color: AppTheme.danger,
                      ),
                    ),
                  StatusBadge.forCampaign(campaign.status),
                ],
              ),
              if (!compact && campaign.description.isNotEmpty) ...[
                const SizedBox(height: 10),
                Text(
                  campaign.description,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: colors.onSurfaceVariant,
                    height: 1.35,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
              const SizedBox(height: 14),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  RichText(
                    text: TextSpan(
                      style: theme.textTheme.bodyMedium,
                      children: [
                        TextSpan(
                          text: DonoraFormatters.currency(
                            raisedAmount,
                            currencyCode: currencyCode,
                          ),
                          style: const TextStyle(fontWeight: FontWeight.w800),
                        ),
                        TextSpan(
                          text:
                              ' of ${DonoraFormatters.currency(campaign.goalAmount, currencyCode: currencyCode)}',
                          style: TextStyle(color: colors.onSurfaceVariant),
                        ),
                      ],
                    ),
                  ),
                  Text(
                    DonoraFormatters.percent(ratio),
                    style: theme.textTheme.labelLarge?.copyWith(
                      color: catColor,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              DonoraProgressBar(
                value: ratio,
                color: catColor,
                height: 8,
              ),
              const SizedBox(height: 10),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Icon(Icons.people_outline, size: 14, color: colors.onSurfaceVariant),
                      const SizedBox(width: 4),
                      Text(
                        '$donorCount ${donorCount == 1 ? 'donor' : 'donors'}',
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: colors.onSurfaceVariant,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                  Row(
                    children: [
                      Icon(Icons.event_outlined, size: 14, color: colors.onSurfaceVariant),
                      const SizedBox(width: 4),
                      Text(
                        campaign.status == CampaignStatus.completed
                            ? 'Goal reached'
                            : DonoraFormatters.daysRemaining(campaign.endDate),
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: colors.onSurfaceVariant,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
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
