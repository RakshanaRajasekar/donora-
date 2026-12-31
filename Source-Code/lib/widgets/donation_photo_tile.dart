import 'dart:convert';
import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';

import '../core/constants.dart';
import '../models/donation_post.dart';

class DonationPhotoTile extends StatelessWidget {
  const DonationPhotoTile({
    super.key,
    required this.photo,
    required this.category,
    this.width = 112,
    this.height = 112,
    this.borderRadius = 16,
    this.isCover = false,
    this.onRemove,
  });

  final DonationPhoto photo;
  final CampaignCategory category;
  final double width;
  final double height;
  final double borderRadius;
  final bool isCover;
  final VoidCallback? onRemove;

  @override
  Widget build(BuildContext context) {
    final accent = Color(photo.accentHex);
    Uint8List? decodedBytes;
    if (photo.base64Data != null && photo.base64Data!.isNotEmpty) {
      try {
        decodedBytes = base64Decode(photo.base64Data!);
      } catch (_) {
        decodedBytes = null;
      }
    }

    return SizedBox(
      width: width,
      height: height,
      child: Stack(
        fit: StackFit.expand,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(borderRadius),
            child: decodedBytes != null
                ? Image.memory(
                    decodedBytes,
                    fit: BoxFit.cover,
                    errorBuilder: (_, _, _) => _StyledPlaceholder(
                      label: photo.label,
                      icon: category.icon,
                      accent: accent,
                    ),
                  )
                : _StyledPlaceholder(
                    label: photo.label,
                    icon: category.icon,
                    accent: accent,
                  ),
          ),
          if (isCover)
            Positioned(
              left: 6,
              bottom: 6,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                decoration: BoxDecoration(
                  color: Colors.black.withValues(alpha: 0.65),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: const Text(
                  'Cover',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
          if (onRemove != null)
            Positioned(
              right: 4,
              top: 4,
              child: Material(
                color: Colors.black.withValues(alpha: 0.62),
                shape: const CircleBorder(),
                child: InkWell(
                  customBorder: const CircleBorder(),
                  onTap: onRemove,
                  child: const Padding(
                    padding: EdgeInsets.all(4),
                    child: Icon(Icons.close, size: 14, color: Colors.white),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _StyledPlaceholder extends StatelessWidget {
  const _StyledPlaceholder({
    required this.label,
    required this.icon,
    required this.accent,
  });

  final String label;
  final IconData icon;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            accent.withValues(alpha: 0.88),
            Color.lerp(accent, const Color(0xFF0E1D1B), 0.42)!,
          ],
        ),
      ),
      child: Stack(
        children: [
          Positioned(
            right: -12,
            top: -12,
            child: Container(
              width: 54,
              height: 54,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.14),
                shape: BoxShape.circle,
              ),
            ),
          ),
          Center(
            child: Padding(
              padding: const EdgeInsets.all(8),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(icon, color: Colors.white, size: 28),
                  const SizedBox(height: 5),
                  Text(
                    label,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 10.5,
                      fontWeight: FontWeight.w700,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.center,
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
