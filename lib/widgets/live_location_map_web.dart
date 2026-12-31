import 'dart:ui_web' as ui_web;
import 'package:material_ui/material_ui.dart';
import 'package:web/web.dart' as web;

import '../theme/app_theme.dart';
import 'decorative_painters.dart';

/// Live interactive Google Map embedded via iframe for Flutter Web,
/// pinned precisely on the coordinates from Supabase (`site_settings.latitude/longitude`).
class LiveLocationMap extends StatefulWidget {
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

  @override
  State<LiveLocationMap> createState() => _LiveLocationMapState();
}

class _LiveLocationMapState extends State<LiveLocationMap> {
  static final Set<String> _registeredViews = <String>{};

  String _viewTypeFor(double lat, double lng, int zoom) =>
      'tiny-treats-gmap-${lat.toStringAsFixed(6)}-${lng.toStringAsFixed(6)}-$zoom';

  void _ensureRegistered(String viewType) {
    if (_registeredViews.contains(viewType)) return;
    _registeredViews.add(viewType);

    final lat = widget.latitude.toStringAsFixed(6);
    final lng = widget.longitude.toStringAsFixed(6);
    final embedUrl =
        'https://maps.google.com/maps?q=$lat,$lng&hl=en&z=${widget.zoom}&output=embed';

    ui_web.platformViewRegistry.registerViewFactory(viewType, (int _) {
      final iframe = web.HTMLIFrameElement()
        ..src = embedUrl
        ..style.border = '0'
        ..style.width = '100%'
        ..style.height = '100%'
        ..allowFullscreen = true
        ..setAttribute('loading', 'lazy')
        ..setAttribute('referrerpolicy', 'no-referrer-when-downgrade');
      return iframe;
    });
  }

  @override
  Widget build(BuildContext context) {
    final viewType =
        _viewTypeFor(widget.latitude, widget.longitude, widget.zoom);
    _ensureRegistered(viewType);

    return Stack(
      children: [
        Positioned.fill(
          child: HtmlElementView(
            key: ValueKey(viewType),
            viewType: viewType,
          ),
        ),
        // Floating brand tag at bottom-left without blocking map interaction
        Positioned(
          left: 12,
          bottom: 12,
          child: IgnorePointer(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.96),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: AppColors.blushBorder),
                boxShadow: AppColors.floatingShadow,
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  ClipOval(
                    child: SmartImage(
                      url: widget.mascotImageUrl,
                      width: 30,
                      height: 30,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        widget.brandName,
                        style: AppTypography.display(
                          size: 13,
                          color: AppColors.cocoaDark,
                          height: 1.05,
                        ),
                      ),
                      Text(
                        '${widget.tagline} ♡',
                        style: AppTypography.body(
                          size: 10,
                          color: AppColors.cocoaMuted,
                          height: 1.15,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}
