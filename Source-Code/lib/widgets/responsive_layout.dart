import 'package:material_ui/material_ui.dart';

/// Responsive helpers for compact phones (<600dp), medium foldables (600-839dp),
/// and large Android tablets (>=840dp).
abstract final class ResponsiveBreakpoints {
  static const double compact = 600;
  static const double expanded = 840;

  static bool isCompact(BuildContext context) =>
      MediaQuery.sizeOf(context).width < compact;

  static bool isTablet(BuildContext context) =>
      MediaQuery.sizeOf(context).width >= compact;

  static int gridColumns(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    if (width >= expanded) return 4;
    if (width >= compact) return 3;
    return 2;
  }

  static double maxContentWidth(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    if (width >= expanded) return 860;
    if (width >= compact) return 680;
    return width;
  }
}

/// Centers content with a comfortable max-width on tablets/foldables while
/// remaining full-width on standard Android phones.
class ResponsiveCenter extends StatelessWidget {
  const ResponsiveCenter({
    super.key,
    required this.child,
    this.maxWidth = 760,
  });

  final Widget child;
  final double maxWidth;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth),
        child: child,
      ),
    );
  }
}
