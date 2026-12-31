import 'package:material_ui/material_ui.dart';

import '../models/tiny_treats_models.dart';
import '../theme/app_theme.dart';
import 'decorative_painters.dart';

/// Horizontal split product card matching Home Bestsellers & Menu Sweet Treats.
class MenuItemCard extends StatelessWidget {
  const MenuItemCard({
    super.key,
    required this.item,
    required this.currencySymbol,
    required this.isFavorite,
    required this.onToggleFavorite,
    required this.onAdd,
    this.compact = false,
  });

  final MenuItemModel item;
  final String currencySymbol;
  final bool isFavorite;
  final VoidCallback onToggleFavorite;
  final VoidCallback onAdd;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final imgWidth = compact ? 92.0 : 124.0;
    final cardHeight = compact ? 124.0 : 148.0;

    return Container(
      height: cardHeight,
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.blushBorder.withValues(alpha: 0.85)),
        boxShadow: AppColors.softCardShadow,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Left food photo + ribbon badge
          Padding(
            padding: EdgeInsets.all(compact ? 6 : 8),
            child: SizedBox(
              width: imgWidth,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  SmartImage(
                    url: item.imageUrl,
                    borderRadius: BorderRadius.circular(13),
                    fit: BoxFit.cover,
                  ),
                  if (item.badgeText != null && item.badgeText!.isNotEmpty)
                    Positioned(
                      top: 2,
                      left: -3,
                      child: Transform.rotate(
                        angle: -0.07,
                        child: _RibbonBadge(
                          text: item.badgeText!,
                          style: item.badgeStyle,
                          compact: compact,
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),

          // Right content
          Expanded(
            child: Padding(
              padding: EdgeInsets.fromLTRB(
                compact ? 4 : 6,
                compact ? 8 : 10,
                compact ? 8 : 12,
                compact ? 8 : 10,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Text(
                          item.name,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: AppTypography.display(
                            size: compact ? 13 : 15,
                            weight: FontWeight.w600,
                            color: AppColors.cocoaDark,
                            height: 1.15,
                          ),
                        ),
                      ),
                      const SizedBox(width: 4),
                      InkWell(
                        onTap: onToggleFavorite,
                        borderRadius: BorderRadius.circular(999),
                        child: Padding(
                          padding: const EdgeInsets.all(2),
                          child: Icon(
                            isFavorite
                                ? Icons.favorite_rounded
                                : Icons.favorite_border_rounded,
                            size: compact ? 16 : 18,
                            color: isFavorite
                                ? AppColors.crimsonBright
                                : AppColors.cocoaMuted,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Expanded(
                    child: Text(
                      item.description,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.body(
                        size: compact ? 10.5 : 11.5,
                        weight: FontWeight.w500,
                        color: AppColors.cocoaMuted,
                        height: 1.25,
                      ),
                    ),
                  ),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            formatPrice(item.price, currencySymbol),
                            style: AppTypography.display(
                              size: compact ? 14 : 16,
                              weight: FontWeight.w700,
                              color: AppColors.crimsonPrimary,
                              height: 1.05,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                item.rating.toStringAsFixed(1),
                                style: AppTypography.body(
                                  size: 11,
                                  weight: FontWeight.w800,
                                  color: AppColors.cocoaDark,
                                ),
                              ),
                              const SizedBox(width: 2),
                              const Icon(
                                Icons.star_rounded,
                                size: 13,
                                color: AppColors.goldStar,
                              ),
                            ],
                          ),
                        ],
                      ),
                      const Spacer(),
                      Material(
                        color: Colors.transparent,
                        borderRadius: BorderRadius.circular(999),
                        child: InkWell(
                          onTap: onAdd,
                          borderRadius: BorderRadius.circular(999),
                          child: Ink(
                            padding: EdgeInsets.symmetric(
                              horizontal: compact ? 10 : 14,
                              vertical: compact ? 5 : 7,
                            ),
                            decoration: BoxDecoration(
                              gradient: AppColors.crimsonGradient,
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: Text(
                              'Add +',
                              style: AppTypography.body(
                                size: compact ? 11 : 12,
                                weight: FontWeight.w800,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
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

class _RibbonBadge extends StatelessWidget {
  const _RibbonBadge({
    required this.text,
    this.style,
    this.compact = false,
  });

  final String text;
  final String? style;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    Color bg;
    Color fg;
    switch (style) {
      case 'gold':
        bg = AppColors.badgeGoldBg;
        fg = AppColors.badgeGoldText;
        break;
      case 'pink':
        bg = AppColors.badgePinkBg;
        fg = AppColors.badgePinkText;
        break;
      default:
        bg = AppColors.crimsonBright;
        fg = Colors.white;
    }

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: compact ? 6 : 8,
        vertical: 3,
      ),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: const BorderRadius.only(
          topRight: Radius.circular(8),
          bottomRight: Radius.circular(8),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.14),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Text(
        text.toUpperCase(),
        style: AppTypography.body(
          size: compact ? 8.5 : 9.5,
          weight: FontWeight.w900,
          color: fg,
        ),
      ),
    );
  }
}
