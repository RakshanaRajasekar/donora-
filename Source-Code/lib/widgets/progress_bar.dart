import 'package:material_ui/material_ui.dart';

class DonoraProgressBar extends StatelessWidget {
  const DonoraProgressBar({
    super.key,
    required this.value,
    this.height = 8,
    this.color,
    this.backgroundColor,
  });

  final double value;
  final double height;
  final Color? color;
  final Color? backgroundColor;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final clamped = value.clamp(0.0, 1.0);
    return ClipRRect(
      borderRadius: BorderRadius.circular(height),
      child: LinearProgressIndicator(
        value: clamped,
        minHeight: height,
        backgroundColor: backgroundColor ?? colors.surfaceContainerHighest,
        valueColor: AlwaysStoppedAnimation<Color>(color ?? colors.primary),
      ),
    );
  }
}
