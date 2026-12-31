import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../models/map_location.dart';
import '../../widgets/status_badge.dart';

class NearbyMapScreen extends StatefulWidget {
  const NearbyMapScreen({super.key});

  @override
  State<NearbyMapScreen> createState() => _NearbyMapScreenState();
}

class _NearbyMapScreenState extends State<NearbyMapScreen> {
  final List<MapPin> _allPins = MapPin.samplePins();
  MapPinType? _selectedType;
  MapPin? _selectedPin;

  @override
  void initState() {
    super.initState();
    _selectedPin = _allPins.first;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final pins = _allPins.where((p) {
      if (_selectedType != null && p.type != _selectedType) return false;
      return true;
    }).toList();

    final activePin =
        _selectedPin != null && pins.any((p) => p.id == _selectedPin!.id)
            ? _selectedPin!
            : (pins.isNotEmpty ? pins.first : null);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Nearby Map'),
      ),
      body: Column(
        children: [
          // Pin type filters
          SizedBox(
            height: 46,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.fromLTRB(16, 6, 16, 4),
              children: [
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    selected: _selectedType == null,
                    label: Text('All (${_allPins.length})'),
                    onSelected: (_) => setState(() => _selectedType = null),
                  ),
                ),
                for (final type in MapPinType.values)
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      selected: _selectedType == type,
                      avatar: Icon(type.icon, size: 16, color: type.color),
                      label: Text(type.label),
                      onSelected: (_) => setState(() => _selectedType = type),
                    ),
                  ),
              ],
            ),
          ),

          // Interactive Map Canvas
          Expanded(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(22),
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    return Stack(
                      children: [
                        CustomPaint(
                          size: Size(constraints.maxWidth, constraints.maxHeight),
                          painter: _MapGridPainter(
                            isDark: theme.brightness == Brightness.dark,
                          ),
                        ),
                        // Current user marker
                        Positioned(
                          left: constraints.maxWidth * 0.5 - 10,
                          top: constraints.maxHeight * 0.5 - 10,
                          child: Container(
                            width: 20,
                            height: 20,
                            decoration: BoxDecoration(
                              color: Colors.blueAccent,
                              shape: BoxShape.circle,
                              border: Border.all(color: Colors.white, width: 3),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.blueAccent.withValues(alpha: 0.35),
                                  blurRadius: 12,
                                  spreadRadius: 4,
                                ),
                              ],
                            ),
                          ),
                        ),
                        // Interactive pins
                        for (final pin in pins)
                          Positioned(
                            left: constraints.maxWidth * pin.mapX - 22,
                            top: constraints.maxHeight * pin.mapY - 36,
                            child: GestureDetector(
                              onTap: () => setState(() => _selectedPin = pin),
                              child: AnimatedScale(
                                scale: activePin?.id == pin.id ? 1.2 : 1.0,
                                duration: const Duration(milliseconds: 180),
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.all(8),
                                      decoration: BoxDecoration(
                                        color: pin.type.color,
                                        shape: BoxShape.circle,
                                        border: Border.all(
                                          color: Colors.white,
                                          width: 2.2,
                                        ),
                                        boxShadow: [
                                          BoxShadow(
                                            color: Colors.black
                                                .withValues(alpha: 0.25),
                                            blurRadius: 6,
                                            offset: const Offset(0, 3),
                                          ),
                                        ],
                                      ),
                                      child: Icon(
                                        pin.type.icon,
                                        color: Colors.white,
                                        size: 16,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        // Google Maps badge
                        Positioned(
                          left: 12,
                          bottom: 12,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 5,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.92),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: const Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.map_outlined,
                                  size: 14,
                                  color: Color(0xFF0E7C66),
                                ),
                                SizedBox(width: 5),
                                Text(
                                  'Google Maps Ready',
                                  style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w800,
                                    color: Color(0xFF1A2B27),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ),
            ),
          ),

          // Selected location card
          if (activePin != null)
            SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
                child: Card(
                  child: Padding(
                    padding: const EdgeInsets.all(15),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Row(
                          children: [
                            StatusBadge(
                              label: activePin.type.label,
                              color: activePin.type.color,
                              icon: activePin.type.icon,
                            ),
                            const Spacer(),
                            Text(
                              '${activePin.distanceKm.toStringAsFixed(1)} km away',
                              style: theme.textTheme.labelMedium?.copyWith(
                                color: colors.primary,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text(
                          activePin.title,
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        Text(
                          activePin.subtitle,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: colors.onSurfaceVariant,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Row(
                          children: [
                            Icon(
                              Icons.location_on_outlined,
                              size: 14,
                              color: colors.primary,
                            ),
                            const SizedBox(width: 4),
                            Expanded(
                              child: Text(
                                '${activePin.address} (${activePin.latitude.toStringAsFixed(4)}, ${activePin.longitude.toStringAsFixed(4)})',
                                style: theme.textTheme.labelSmall?.copyWith(
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        SizedBox(
                          width: double.infinity,
                          child: FilledButton.icon(
                            onPressed: () async {
                              await Clipboard.setData(
                                ClipboardData(text: activePin.googleMapsUrl),
                              );
                              if (!context.mounted) return;
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(
                                    'Google Maps link copied for ${activePin.title}',
                                  ),
                                ),
                              );
                            },
                            icon: const Icon(Icons.directions_outlined),
                            label: const Text('Copy Google Maps Directions Link'),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _MapGridPainter extends CustomPainter {
  const _MapGridPainter({required this.isDark});

  final bool isDark;

  @override
  void paint(Canvas canvas, Size size) {
    final bg = Paint()
      ..color = isDark ? const Color(0xFF1A2623) : const Color(0xFFE7F0EC);
    canvas.drawRect(Offset.zero & size, bg);

    // Subtle roads grid
    final roadPaint = Paint()
      ..color = isDark
          ? const Color(0xFF283A35)
          : Colors.white.withValues(alpha: 0.9)
      ..strokeWidth = 6;

    for (var i = 1; i <= 4; i++) {
      final y = size.height * (i / 5);
      canvas.drawLine(Offset(0, y), Offset(size.width, y), roadPaint);
    }
    for (var i = 1; i <= 3; i++) {
      final x = size.width * (i / 4);
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), roadPaint);
    }

    // Accent highway diagonal
    final highway = Paint()
      ..color = isDark
          ? const Color(0xFF33544B)
          : const Color(0xFFFFE5B8).withValues(alpha: 0.8)
      ..strokeWidth = 8;
    canvas.drawLine(
      Offset(0, size.height * 0.78),
      Offset(size.width, size.height * 0.20),
      highway,
    );
  }

  @override
  bool shouldRepaint(covariant _MapGridPainter oldDelegate) =>
      oldDelegate.isDark != isDark;
}
