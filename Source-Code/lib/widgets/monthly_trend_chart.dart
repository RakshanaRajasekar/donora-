import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../core/formatters.dart';
import '../providers/donora_store.dart';

class MonthlyTrendChart extends StatelessWidget {
  const MonthlyTrendChart({
    super.key,
    required this.entries,
    required this.currencyCode,
    this.height = 190,
  });

  final List<MonthlyTotal> entries;
  final String currencyCode;
  final double height;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final maxVal = entries.fold<double>(0, (m, e) => math.max(m, e.total));

    if (entries.isEmpty || maxVal <= 0) {
      return SizedBox(
        height: height,
        child: Center(
          child: Text(
            'Record completed donations to see monthly trends',
            style: theme.textTheme.bodySmall?.copyWith(color: colors.onSurfaceVariant),
          ),
        ),
      );
    }

    return SizedBox(
      height: height,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          for (var i = 0; i < entries.length; i++)
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    Text(
                      DonoraFormatters.compactCurrency(
                        entries[i].total,
                        currencyCode: currencyCode,
                      ),
                      style: theme.textTheme.labelSmall?.copyWith(
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                        color: i == entries.length - 1
                            ? colors.primary
                            : colors.onSurfaceVariant,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.clip,
                    ),
                    const SizedBox(height: 6),
                    Expanded(
                      child: Align(
                        alignment: Alignment.bottomCenter,
                        child: LayoutBuilder(
                          builder: (context, constraints) {
                            final factor = (entries[i].total / maxVal).clamp(0.05, 1.0);
                            final barHeight = entries[i].total == 0
                                ? 6.0
                                : math.max(10.0, constraints.maxHeight * factor);
                            return AnimatedContainer(
                              duration: const Duration(milliseconds: 350),
                              curve: Curves.easeOutCubic,
                              width: 26,
                              height: barHeight,
                              decoration: BoxDecoration(
                                borderRadius: const BorderRadius.vertical(
                                  top: Radius.circular(9),
                                  bottom: Radius.circular(4),
                                ),
                                gradient: LinearGradient(
                                  begin: Alignment.topCenter,
                                  end: Alignment.bottomCenter,
                                  colors: i == entries.length - 1
                                      ? [colors.primary, colors.primary.withValues(alpha: 0.72)]
                                      : [
                                          colors.primary.withValues(alpha: 0.42),
                                          colors.primary.withValues(alpha: 0.22),
                                        ],
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      DonoraFormatters.monthShort(entries[i].month),
                      style: theme.textTheme.labelSmall?.copyWith(
                        fontWeight: i == entries.length - 1
                            ? FontWeight.w800
                            : FontWeight.w600,
                        color: i == entries.length - 1
                            ? colors.onSurface
                            : colors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}
