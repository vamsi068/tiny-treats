import 'package:material_ui/material_ui.dart';

import '../models/tiny_treats_models.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/decorative_painters.dart';
import '../widgets/menu_item_card.dart';

class MenuPage extends StatelessWidget {
  const MenuPage({super.key, required this.state, required this.data});

  final AppState state;
  final TinyTreatsData data;

  @override
  Widget build(BuildContext context) {
    final hero = data.heroes['menu'];
    final settings = data.settings;

    final selectedCat = data.categories.firstWhere(
      (c) => c.slug == state.selectedMenuCategorySlug,
      orElse: () => data.categories.first,
    );

    final filteredItems = data.menuItems
        .where((m) => m.categoryId == selectedCat.id)
        .toList();
    final savouryItems =
        data.menuItems.where((m) => m.isSavoury).toList();
    final primaryCombo = data.combos.isNotEmpty ? data.combos.first : null;

    return Column(
      children: [
        if (hero != null) _buildHero(context, hero, settings),
        _buildCategoryTabs(context, settings),
        _buildPrimaryGrid(context, settings, filteredItems),
        _buildSavourySection(context, settings, savouryItems),
        if (primaryCombo != null)
          _buildComboBanner(context, settings, primaryCombo),
        const SizedBox(height: 28),
      ],
    );
  }

  Widget _buildHero(
    BuildContext context,
    PageHero hero,
    SiteSettings settings,
  ) {
    final width = MediaQuery.sizeOf(context).width;
    final isWide = width >= 900;

    return Stack(
      children: [
        const Positioned.fill(
          child: CustomPaint(painter: CreamSprinklesPainter()),
        ),
        const Positioned.fill(
          child: CustomPaint(painter: HeroDripPainter()),
        ),
        Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1320),
            child: Padding(
              padding: EdgeInsets.fromLTRB(
                isWide ? 36 : 18,
                26,
                isWide ? 36 : 18,
                20,
              ),
              child: isWide
                  ? Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Expanded(
                          flex: 11,
                          child: _heroText(hero),
                        ),
                        const SizedBox(width: 24),
                        Expanded(
                          flex: 10,
                          child: _heroRightVisual(hero, settings),
                        ),
                      ],
                    )
                  : Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _heroText(hero),
                        const SizedBox(height: 18),
                        _heroRightVisual(hero, settings),
                      ],
                    ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _heroText(PageHero hero) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        HeroPillBadge(text: hero.pillBadge),
        const SizedBox(height: 14),
        Wrap(
          crossAxisAlignment: WrapCrossAlignment.end,
          spacing: 14,
          children: [
            Text(
              hero.titleLine1,
              style: AppTypography.display(
                size: 56,
                color: AppColors.cocoaDark,
                height: 1.0,
              ),
            ),
            ScriptAccentText(
              text: hero.titleAccent1,
              fontSize: 60,
            ),
          ],
        ),
        const SizedBox(height: 12),
        Text(
          hero.subtitle,
          style: AppTypography.body(
            size: 16,
            weight: FontWeight.w700,
            color: AppColors.cocoaMid,
          ),
        ),
      ],
    );
  }

  Widget _heroRightVisual(PageHero hero, SiteSettings settings) {
    return SizedBox(
      height: 215,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned(
            right: 0,
            top: 0,
            bottom: 0,
            width: 210,
            child: Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(28),
                border: Border.all(color: Colors.white, width: 5),
                boxShadow: AppColors.floatingShadow,
              ),
              child: SmartImage(
                url: hero.heroImageUrl,
                borderRadius: BorderRadius.circular(23),
              ),
            ),
          ),
          if (hero.stickerLines.isNotEmpty)
            Positioned(
              right: 175,
              top: 6,
              child: ScallopedStickerBadge(
                lines: hero.stickerLines,
                mascotUrl: settings.mascotImageUrl,
              ),
            ),
          if (hero.reviewQuote != null)
            Positioned(
              right: 185,
              bottom: 6,
              child: FloatingReviewCard(
                quote: hero.reviewQuote!,
                stars: hero.reviewStars,
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildCategoryTabs(BuildContext context, SiteSettings settings) {
    final width = MediaQuery.sizeOf(context).width;
    final isWide = width >= 980;

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 1320),
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: isWide ? 36 : 18,
            vertical: 10,
          ),
          child: Row(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      for (final cat in data.categories) ...[
                        _CategoryPill(
                          category: cat,
                          isSelected:
                              cat.slug == state.selectedMenuCategorySlug,
                          onTap: () => state.selectMenuCategory(cat.slug),
                        ),
                        const SizedBox(width: 10),
                      ],
                    ],
                  ),
                ),
              ),
              if (isWide) ...[
                const SizedBox(width: 16),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      settings.menuMetaNote,
                      style: AppTypography.body(
                        size: 11.5,
                        weight: FontWeight.w700,
                        color: AppColors.cocoaMuted,
                      ),
                    ),
                    Text(
                      '${data.menuItems.length} Fresh Items',
                      style: AppTypography.body(
                        size: 11.5,
                        weight: FontWeight.w800,
                        color: AppColors.crimsonPrimary,
                      ),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPrimaryGrid(
    BuildContext context,
    SiteSettings settings,
    List<MenuItemModel> items,
  ) {
    final width = MediaQuery.sizeOf(context).width;
    final isWide = width >= 1120;
    final isTablet = width >= 700 && !isWide;

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 1320),
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: isWide ? 36 : 18,
            vertical: 12,
          ),
          child: LayoutBuilder(
            builder: (context, constraints) {
              final cols = isWide ? 4 : (isTablet ? 2 : 1);
              const gap = 14.0;
              final itemW = (constraints.maxWidth - gap * (cols - 1)) / cols;

              return Wrap(
                spacing: gap,
                runSpacing: gap,
                children: [
                  for (final item in items)
                    SizedBox(
                      width: itemW,
                      child: MenuItemCard(
                        item: item,
                        currencySymbol: settings.currencySymbol,
                        isFavorite: state.isMenuFavorite(item.id),
                        onToggleFavorite: () =>
                            state.toggleMenuFavorite(item.id),
                        onAdd: () => _addItemWithToast(context, item),
                      ),
                    ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildSavourySection(
    BuildContext context,
    SiteSettings settings,
    List<MenuItemModel> savouryItems,
  ) {
    final width = MediaQuery.sizeOf(context).width;
    final isWide = width >= 1180;
    final isMed = width >= 780 && !isWide;

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 1320),
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: isWide ? 36 : 18,
            vertical: 16,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Icon(
                    Icons.lunch_dining_rounded,
                    color: AppColors.crimsonPrimary,
                    size: 30,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              settings.savouryTitle,
                              style: AppTypography.script(
                                size: 30,
                                color: AppColors.cocoaDark,
                              ),
                            ),
                            const SizedBox(width: 6),
                            const Icon(
                              Icons.favorite_border_rounded,
                              size: 20,
                              color: AppColors.crimsonPrimary,
                            ),
                          ],
                        ),
                        Text(
                          settings.savourySubtitle,
                          style: AppTypography.body(
                            size: 13,
                            color: AppColors.cocoaMuted,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 7,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(999),
                      border: Border.all(color: AppColors.blushBorder),
                    ),
                    child: Text(
                      settings.savouryPill,
                      style: AppTypography.body(
                        size: 12,
                        weight: FontWeight.w800,
                        color: AppColors.cocoaDark,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              LayoutBuilder(
                builder: (context, constraints) {
                  final cols = isWide ? 3 : (isMed ? 2 : 1);
                  const gap = 14.0;
                  final itemW =
                      (constraints.maxWidth - gap * (cols - 1)) / cols;
                  return Wrap(
                    spacing: gap,
                    runSpacing: gap,
                    children: [
                      for (final item in savouryItems)
                        SizedBox(
                          width: itemW,
                          child: MenuItemCard(
                            item: item,
                            currencySymbol: settings.currencySymbol,
                            isFavorite: state.isMenuFavorite(item.id),
                            onToggleFavorite: () =>
                                state.toggleMenuFavorite(item.id),
                            onAdd: () => _addItemWithToast(context, item),
                            compact: true,
                          ),
                        ),
                    ],
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildComboBanner(
    BuildContext context,
    SiteSettings settings,
    ComboModel combo,
  ) {
    final width = MediaQuery.sizeOf(context).width;
    final isWide = width >= 900;

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 1320),
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: isWide ? 36 : 18,
            vertical: 12,
          ),
          child: Container(
            clipBehavior: Clip.antiAlias,
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFFFFF1ED), Color(0xFFFDE2DD)],
                begin: Alignment.centerLeft,
                end: Alignment.centerRight,
              ),
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: AppColors.blushBorder, width: 1.5),
              boxShadow: AppColors.softCardShadow,
            ),
            child: Stack(
              children: [
                // Decorative red drip stripe on top
                Positioned(
                  top: 0,
                  left: 0,
                  right: 0,
                  height: 12,
                  child: Container(color: AppColors.crimsonBright),
                ),
                Padding(
                  padding: EdgeInsets.fromLTRB(
                    isWide ? 32 : 20,
                    26,
                    isWide ? 32 : 20,
                    22,
                  ),
                  child: isWide
                      ? Row(
                          children: [
                            ClipOval(
                              child: SmartImage(
                                url: settings.mascotImageUrl,
                                width: 64,
                                height: 64,
                              ),
                            ),
                            const SizedBox(width: 18),
                            Expanded(
                              flex: 12,
                              child: _comboTextBlock(context, settings, combo),
                            ),
                            const SizedBox(width: 18),
                            ClipRRect(
                              borderRadius: BorderRadius.circular(18),
                              child: SmartImage(
                                url: combo.imageUrl,
                                width: 180,
                                height: 120,
                              ),
                            ),
                            const SizedBox(width: 20),
                            _comboRatingBadge(combo),
                          ],
                        )
                      : Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _comboTextBlock(context, settings, combo),
                            const SizedBox(height: 14),
                            Row(
                              children: [
                                Expanded(
                                  child: SmartImage(
                                    url: combo.imageUrl,
                                    height: 110,
                                    borderRadius: BorderRadius.circular(16),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                _comboRatingBadge(combo),
                              ],
                            ),
                          ],
                        ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _comboTextBlock(
    BuildContext context,
    SiteSettings settings,
    ComboModel combo,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          combo.eyebrow,
          style: AppTypography.display(
            size: 20,
            color: AppColors.cocoaDark,
          ),
        ),
        Text(
          combo.title,
          style: AppTypography.script(
            size: 28,
            color: AppColors.crimsonPrimary,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          combo.description,
          style: AppTypography.body(
            size: 14.5,
            weight: FontWeight.w800,
            color: AppColors.cocoaDark,
          ),
        ),
        const SizedBox(height: 12),
        CrimsonPillButton(
          label: combo.ctaLabel,
          compact: true,
          onTap: () => _showCombosModal(context, settings),
        ),
      ],
    );
  }

  Widget _comboRatingBadge(ComboModel combo) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.blushBorder),
        boxShadow: AppColors.softCardShadow,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.star_rounded,
                  size: 16, color: AppColors.crimsonBright),
              const SizedBox(width: 4),
              Text(
                combo.ratingText,
                style: AppTypography.display(size: 16, color: AppColors.cocoaDark),
              ),
              const SizedBox(width: 4),
              const Icon(Icons.star_rounded,
                  size: 14, color: AppColors.crimsonBright),
              const Icon(Icons.star_rounded,
                  size: 14, color: AppColors.crimsonBright),
            ],
          ),
          const SizedBox(height: 2),
          Text(
            combo.ratingSubtext,
            style: AppTypography.body(
              size: 11.5,
              weight: FontWeight.w700,
              color: AppColors.cocoaMid,
            ),
          ),
        ],
      ),
    );
  }

  void _showCombosModal(BuildContext context, SiteSettings settings) {
    showDialog(
      context: context,
      builder: (_) => Dialog(
        backgroundColor: AppColors.creamSoft,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 540),
          child: Padding(
            padding: const EdgeInsets.all(22),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      'Tiny Treats Combos ♡',
                      style: AppTypography.script(size: 26),
                    ),
                    const Spacer(),
                    IconButton(
                      onPressed: () => Navigator.of(context).pop(),
                      icon: const Icon(Icons.close_rounded),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                for (final c in data.combos) ...[
                  Container(
                    margin: const EdgeInsets.only(bottom: 12),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: AppColors.blushBorder),
                    ),
                    child: Row(
                      children: [
                        SmartImage(
                          url: c.imageUrl,
                          width: 72,
                          height: 72,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                c.title,
                                style: AppTypography.display(size: 16),
                              ),
                              Text(
                                c.description,
                                style: AppTypography.body(size: 12.5),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 10),
                        CrimsonPillButton(
                          label: formatPrice(c.price, settings.currencySymbol),
                          showArrow: false,
                          compact: true,
                          onTap: () {
                            state.addComboToCart(c);
                            Navigator.of(context).pop();
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                backgroundColor: AppColors.cocoaDark,
                                content: Text('Added ${c.title} to your bag!'),
                              ),
                            );
                          },
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _addItemWithToast(BuildContext context, MenuItemModel item) {
    state.addMenuItemToCart(item);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        duration: const Duration(seconds: 2),
        backgroundColor: AppColors.cocoaDark,
        content: Text('Added ${item.name} to your bag!'),
      ),
    );
  }
}

class _CategoryPill extends StatelessWidget {
  const _CategoryPill({
    required this.category,
    required this.isSelected,
    required this.onTap,
  });

  final MenuCategory category;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(999),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          gradient: isSelected ? AppColors.crimsonGradient : null,
          color: isSelected ? null : Colors.white,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(
            color: isSelected
                ? AppColors.crimsonPrimary
                : AppColors.blushBorder,
          ),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: AppColors.crimsonPrimary.withValues(alpha: 0.25),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ]
              : null,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              mapIconKey(category.iconKey),
              size: 16,
              color: isSelected ? Colors.white : AppColors.crimsonPrimary,
            ),
            const SizedBox(width: 7),
            Text(
              category.name,
              style: AppTypography.body(
                size: 13,
                weight: FontWeight.w800,
                color: isSelected ? Colors.white : AppColors.cocoaDark,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
