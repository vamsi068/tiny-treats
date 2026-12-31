import 'dart:math' as math;
import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';
import 'decorative_painters.dart';

/// Live OpenStreetMap tile-grid fallback for Android, iOS, Desktop, and tests,
/// centered mathematically on the exact `(latitude, longitude)` from Supabase.
class LiveLocationMap extends StatelessWidget {
  const LiveLocationMap({
    super.key,
    required this.latitude,
    required this.longitude,
    required this.brandName,
    required this.tagline,
    required this.mascotImageUrl,
    this.zoom = 16,
  });

  final double latitude;
  final double longitude;
  final String brandName;
  final String tagline;
  final String mascotImageUrl;
  final int zoom;

  (double, double) _latLngToTile(double lat, double lng, int z) {
    final n = math.pow(2.0, z).toDouble();
    final x = (lng + 180.0) / 360.0 * n;
    final latRad = lat * math.pi / 180.0;
    final y = (1.0 -
            math.log(math.tan(latRad) + 1.0 / math.cos(latRad)) / math.pi) /
        2.0 *
        n;
    return (x, y);
  }

  @override
  Widget build(BuildContext context) {
    final (tileX, tileY) = _latLngToTile(latitude, longitude, zoom);
    final cx = tileX.floor();
    final cy = tileY.floor();
    final fracX = tileX - cx;
    final fracY = tileY - cy;

    return LayoutBuilder(
      builder: (context, constraints) {
        const tileSize = 256.0;
        final offsetX =
            constraints.maxWidth / 2 - (1 + fracX) * tileSize;
        final offsetY =
            constraints.maxHeight / 2 - (1 + fracY) * tileSize;

        return ClipRect(
          child: Stack(
            children: [
              Positioned.fill(
                child: Container(color: const Color(0xFFEDE8E1)),
              ),
              Positioned(
                left: offsetX,
                top: offsetY,
                width: tileSize * 3,
                height: tileSize * 3,
                child: Column(
                  children: [
                    for (int dy = -1; dy <= 1; dy++)
                      Row(
                        children: [
                          for (int dx = -1; dx <= 1; dx++)
                            Image.network(
                              'https://tile.openstreetmap.org/$zoom/${cx + dx}/${cy + dy}.png',
                              width: tileSize,
                              height: tileSize,
                              fit: BoxFit.cover,
                              errorBuilder: (_, _, _) => Container(
                                width: tileSize,
                                height: tileSize,
                                color: const Color(0xFFEFEAE2),
                              ),
                            ),
                        ],
                      ),
                  ],
                ),
              ),
              Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 62,
                      height: 62,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: AppColors.crimsonBright.withValues(alpha: 0.2),
                      ),
                      alignment: Alignment.center,
                      child: Container(
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: AppColors.crimsonBright,
                          border: Border.all(color: Colors.white, width: 3),
                          boxShadow: AppColors.floatingShadow,
                        ),
                        child: ClipOval(
                          child: SmartImage(
                            url: mascotImageUrl,
                            width: 38,
                            height: 38,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.96),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: AppColors.blushBorder),
                        boxShadow: AppColors.floatingShadow,
                      ),
                      child: Column(
                        children: [
                          Text(
                            brandName,
                            style: AppTypography.display(
                              size: 13,
                              color: AppColors.cocoaDark,
                            ),
                          ),
                          Text(
                            '$tagline ♡',
                            style: AppTypography.body(
                              size: 10,
                              color: AppColors.cocoaMuted,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
