import 'package:material_ui/material_ui.dart';

import '../models/tiny_treats_models.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/decorative_painters.dart';
import '../widgets/menu_item_card.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key, required this.state, required this.data});

  final AppState state;
  final TinyTreatsData data;

  @override
  Widget build(BuildContext context) {
    final hero = data.heroes['home'];
    final settings = data.settings;
    final bestsellers =
        data.menuItems.where((m) => m.isBestseller).take(4).toList();
    final stripCategories =
        data.categories.where((c) => c.showOnHomeStrip).toList();
    final playBadges =
        data.playShowcase.where((p) => p.itemType == 'badge').toList();
    final playPhotos =
        data.playShowcase.where((p) => p.itemType == 'photo').toList();

    return Column(
      children: [
        if (hero != null) _buildHero(context, hero, settings),
        _buildBestsellers(context, settings, bestsellers),
        _buildCategoryStrip(context, stripCategories),
        _buildPlayEatRepeat(context, settings, playBadges, playPhotos),
        const SizedBox(height: 24),
      ],
    );
  }

  Widget _buildHero(
    BuildContext context,
    PageHero hero,
    SiteSettings settings,
  ) {
    final width = MediaQuery.sizeOf(context).width;
    final isWide = width >= 940;

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFFFDF6EE), Color(0xFFFBF1E7)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        border: Border(
          bottom: BorderSide(
            color: AppColors.blushBorder.withValues(alpha: 0.55),
          ),
        ),
      ),
      child: Stack(
        children: [
          const Positioned.fill(
            child: CustomPaint(painter: CreamSprinklesPainter()),
          ),
          const Positioned.fill(
            child: CustomPaint(painter: HeroDripPainter()),
          ),
          Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1360),
              child: Padding(
                padding: EdgeInsets.fromLTRB(
                  isWide ? 42 : 18,
                  isWide ? 24 : 18,
                  isWide ? 42 : 18,
                  isWide ? 28 : 22,
                ),
                child: isWide
                    ? Row(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Expanded(
                            flex: 11,
                            child: _heroTextColumn(hero),
                          ),
                          const SizedBox(width: 24),
                          Expanded(
                            flex: 13,
                            child: _heroVisual(hero, settings),
                          ),
                        ],
                      )
                    : Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _heroTextColumn(hero),
                          const SizedBox(height: 26),
                          _heroVisual(hero, settings),
                        ],
                      ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _heroTextColumn(PageHero hero) {
    final line1Words = hero.titleLine1.split(' ');
    final lastWord = line1Words.length > 1 ? line1Words.last : '';
    final prefix = line1Words.length > 1
        ? line1Words.sublist(0, line1Words.length - 1).join(' ')
        : hero.titleLine1;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        HeroPillBadge(text: hero.pillBadge),
        const SizedBox(height: 14),
        Text(
          prefix,
          style: AppTypography.display(
            size: 48,
            weight: FontWeight.w700,
            color: AppColors.cocoaDark,
            height: 1.05,
          ),
        ),
        Wrap(
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 10,
          children: [
            if (lastWord.isNotEmpty)
              Text(
                lastWord,
                style: AppTypography.display(
                  size: 46,
                  weight: FontWeight.w700,
                  color: AppColors.cocoaDark,
                ),
              ),
            ScriptAccentText(
              text: hero.titleAccent1,
              fontSize: 46,
            ),
          ],
        ),
        if (hero.titleLine2 != null) ...[
          const SizedBox(height: 8),
          Text(
            hero.titleLine2!,
            style: AppTypography.display(
              size: 42,
              weight: FontWeight.w700,
              color: AppColors.cocoaDark,
              height: 1.08,
            ),
          ),
        ],
        if (hero.titleAccent2 != null)
          ScriptAccentText(
            text: hero.titleAccent2!,
            fontSize: 42,
          ),
        const SizedBox(height: 12),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 440),
          child: Text(
            hero.subtitle,
            style: AppTypography.body(
              size: 14.5,
              weight: FontWeight.w600,
              color: AppColors.cocoaMid,
            ),
          ),
        ),
        const SizedBox(height: 20),
        Wrap(
          spacing: 14,
          runSpacing: 12,
          children: [
            if (hero.primaryCtaLabel != null)
              CrimsonPillButton(
                label: hero.primaryCtaLabel!,
                solidArrowCircle: true,
                onTap: () => state.navigateBySlug(hero.primaryCtaTarget),
              ),
            if (hero.secondaryCtaLabel != null)
              OutlinedCreamButton(
                label: hero.secondaryCtaLabel!,
                icon: Icons.location_on_rounded,
                onTap: () => state.navigateBySlug(hero.secondaryCtaTarget),
              ),
          ],
        ),
        const SizedBox(height: 20),
        _buildTrustStrip(),
      ],
    );
  }

  Widget _buildTrustStrip() {
    return Wrap(
      spacing: 14,
      runSpacing: 10,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        for (int i = 0; i < data.trustBadges.length; i++) ...[
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 24,
                height: 24,
                decoration: BoxDecoration(
                  color: AppColors.blushLight,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  mapIconKey(data.trustBadges[i].iconKey),
                  size: 13.5,
                  color: data.trustBadges[i].iconKey == 'star'
                      ? AppColors.goldStar
                      : AppColors.crimsonPrimary,
                ),
              ),
              const SizedBox(width: 7),
              Text(
                data.trustBadges[i].label,
                style: AppTypography.body(
                  size: 12.5,
                  weight: FontWeight.w700,
                  color: AppColors.cocoaDark,
                ),
              ),
            ],
          ),
          if (i < data.trustBadges.length - 1)
            Container(
              width: 1,
              height: 16,
              color: AppColors.blushBorder,
            ),
        ],
      ],
    );
  }

  /// Seamless organic hero showcase matching the exact Home mockup composition:
  /// soft rounded marble-floor brownie bowl framed cleanly without harsh borders,
  /// surrounded by the callout tag, scalloped blush sticker, and 5-star review card.
  Widget _heroVisual(PageHero hero, SiteSettings settings) {
    return SizedBox(
      height: 410,
      child: Stack(
        clipBehavior: Clip.none,
        alignment: Alignment.center,
        children: [
          // Soft ambient glow behind the hero bowl
          Positioned(
            left: 58,
            right: 22,
            top: 16,
            bottom: 4,
            child: Container(
              decoration: BoxDecoration(
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(140),
                  topRight: Radius.circular(140),
                  bottomLeft: Radius.circular(40),
                  bottomRight: Radius.circular(40),
                ),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF4A1C15).withValues(alpha: 0.16),
                    blurRadius: 28,
                    offset: const Offset(0, 12),
                  ),
                ],
              ),
              child: ClipRRect(
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(130),
                  topRight: Radius.circular(130),
                  bottomLeft: Radius.circular(36),
                  bottomRight: Radius.circular(36),
                ),
                child: SmartImage(
                  url: hero.heroImageUrl,
                  fit: BoxFit.cover,
                ),
              ),
            ),
          ),

          // Top-left floating callout card
          if (hero.calloutTitle != null)
            Positioned(
              left: 0,
              top: 38,
              child: Transform.rotate(
                angle: -0.06,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 11,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.97),
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: AppColors.blushBorder),
                    boxShadow: AppColors.floatingShadow,
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.favorite_rounded,
                        color: AppColors.crimsonBright,
                        size: 21,
                      ),
                      const SizedBox(width: 9),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            hero.calloutTitle!,
                            style: AppTypography.display(
                              size: 14,
                              color: AppColors.cocoaDark,
                            ),
                          ),
                          if (hero.calloutSubtitle != null)
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  hero.calloutSubtitle!,
                                  style: AppTypography.display(
                                    size: 16,
                                    color: AppColors.crimsonPrimary,
                                  ),
                                ),
                                const SizedBox(width: 4),
                                const Icon(
                                  Icons.star_rounded,
                                  size: 15,
                                  color: AppColors.goldStar,
                                ),
                              ],
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),

          // Top-right scalloped blush sticker badge
          if (hero.stickerLines.isNotEmpty)
            Positioned(
              right: -4,
              top: 72,
              child: ScallopedStickerBadge(
                lines: hero.stickerLines,
                mascotUrl: settings.mascotImageUrl,
              ),
            ),

          // Bottom-left 5-star review card
          if (hero.reviewQuote != null)
            Positioned(
              left: 10,
              bottom: 14,
              child: FloatingReviewCard(
                quote: hero.reviewQuote!,
                stars: hero.reviewStars,
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildBestsellers(
    BuildContext context,
    SiteSettings settings,
    List<MenuItemModel> bestsellers,
  ) {
    final width = MediaQuery.sizeOf(context).width;
    final isWide = width >= 1120;
    final isTablet = width >= 720 && !isWide;

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 1360),
        child: Padding(
          padding: EdgeInsets.fromLTRB(
            isWide ? 42 : 18,
            18,
            isWide ? 42 : 18,
            10,
          ),
          child: Column(
            children: [
              // Section Header — 3-column layout so center title & right link NEVER overlap
              if (isWide)
                Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    const Expanded(child: SizedBox()),
                    _bestsellersCenterHeader(settings),
                    Expanded(
                      child: Align(
                        alignment: Alignment.bottomRight,
                        child: Padding(
                          padding: const EdgeInsets.only(left: 16, bottom: 4),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              ConstrainedBox(
                                constraints: const BoxConstraints(maxWidth: 260),
                                child: Text(
                                  settings.bestsellersSubtitle,
                                  textAlign: TextAlign.right,
                                  style: AppTypography.body(
                                    size: 12.5,
                                    color: AppColors.cocoaMuted,
                                    height: 1.35,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 5),
                              InkWell(
                                onTap: () => state.navigateTo(AppPage.menu),
                                child: Text(
                                  'View Full Menu >',
                                  style: AppTypography.body(
                                    size: 13,
                                    weight: FontWeight.w800,
                                    color: AppColors.crimsonPrimary,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                )
              else
                Column(
                  children: [
                    _bestsellersCenterHeader(settings),
                    const SizedBox(height: 8),
                    Text(
                      settings.bestsellersSubtitle,
                      textAlign: TextAlign.center,
                      style: AppTypography.body(
                        size: 12.5,
                        color: AppColors.cocoaMuted,
                      ),
                    ),
                    const SizedBox(height: 4),
                    InkWell(
                      onTap: () => state.navigateTo(AppPage.menu),
                      child: Text(
                        'View Full Menu >',
                        style: AppTypography.body(
                          size: 13,
                          weight: FontWeight.w800,
                          color: AppColors.crimsonPrimary,
                        ),
                      ),
                    ),
                  ],
                ),
              const SizedBox(height: 18),

              // 4-card grid
              LayoutBuilder(
                builder: (context, constraints) {
                  final cols = isWide ? 4 : (isTablet ? 2 : 1);
                  const gap = 14.0;
                  final itemWidth =
                      (constraints.maxWidth - gap * (cols - 1)) / cols;
                  return Wrap(
                    spacing: gap,
                    runSpacing: gap,
                    children: [
                      for (final item in bestsellers)
                        SizedBox(
                          width: itemWidth,
                          child: MenuItemCard(
                            item: item,
                            currencySymbol: settings.currencySymbol,
                            isFavorite: state.isMenuFavorite(item.id),
                            onToggleFavorite: () =>
                                state.toggleMenuFavorite(item.id),
                            onAdd: () {
                              state.addMenuItemToCart(item);
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  duration: const Duration(seconds: 2),
                                  backgroundColor: AppColors.cocoaDark,
                                  content: Text(
                                    'Added ${item.name} to your bag!',
                                  ),
                                ),
                              );
                            },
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

  Widget _bestsellersCenterHeader(SiteSettings settings) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 38,
              height: 1.4,
              color: AppColors.blushBorder,
            ),
            const SizedBox(width: 10),
            Text(
              settings.bestsellersEyebrow,
              style: AppTypography.body(
                size: 11.5,
                weight: FontWeight.w800,
                color: AppColors.crimsonPrimary,
              ),
            ),
            const SizedBox(width: 10),
            Container(
              width: 38,
              height: 1.4,
              color: AppColors.blushBorder,
            ),
          ],
        ),
        const SizedBox(height: 4),
        Row(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: SmartImage(
                url: settings.mascotImageUrl,
                width: 34,
                height: 34,
              ),
            ),
            const SizedBox(width: 10),
            Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      settings.bestsellersTitle,
                      style: AppTypography.display(
                        size: 36,
                        color: AppColors.cocoaDark,
                        height: 1.05,
                      ),
                    ),
                    const SizedBox(width: 6),
                    const Padding(
                      padding: EdgeInsets.only(bottom: 4),
                      child: Icon(
                        Icons.favorite_border_rounded,
                        color: AppColors.crimsonPrimary,
                        size: 20,
                      ),
                    ),
                  ],
                ),
                CustomPaint(
                  size: const Size(165, 8),
                  painter: _BestsellersUnderlinePainter(),
                ),
              ],
            ),
          ],
        ),
      ],
    );
  }

  /// Cohesive rounded frosted category strip matching the Home mockup bar.
  Widget _buildCategoryStrip(
    BuildContext context,
    List<MenuCategory> categories,
  ) {
    final width = MediaQuery.sizeOf(context).width;
    final isWide = width >= 980;

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 1360),
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: isWide ? 42 : 18,
            vertical: 14,
          ),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.92),
              borderRadius: BorderRadius.circular(22),
              border: Border.all(
                color: AppColors.blushBorder.withValues(alpha: 0.85),
              ),
              boxShadow: AppColors.softCardShadow,
            ),
            child: LayoutBuilder(
              builder: (context, constraints) {
                final cols = isWide ? 4 : (width >= 600 ? 2 : 1);
                const gap = 12.0;
                final itemW = (constraints.maxWidth - gap * (cols - 1)) / cols;
                return Wrap(
                  spacing: gap,
                  runSpacing: gap,
                  children: [
                    for (int i = 0; i < categories.length; i++)
                      SizedBox(
                        width: itemW,
                        child: InkWell(
                          onTap: () =>
                              state.openMenuWithCategory(categories[i].slug),
                          borderRadius: BorderRadius.circular(16),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              border: (isWide && i < categories.length - 1)
                                  ? Border(
                                      right: BorderSide(
                                        color: AppColors.blushBorder
                                            .withValues(alpha: 0.6),
                                      ),
                                    )
                                  : null,
                            ),
                            child: Row(
                              children: [
                                Container(
                                  width: 58,
                                  height: 58,
                                  padding: const EdgeInsets.all(2.5),
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: Colors.white,
                                    border: Border.all(
                                      color: AppColors.blushSticker,
                                      width: 2,
                                    ),
                                    boxShadow: AppColors.softCardShadow,
                                  ),
                                  child: ClipOval(
                                    child: SmartImage(
                                      url: categories[i].imageUrl,
                                      width: 52,
                                      height: 52,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        categories[i].shortName,
                                        style: AppTypography.display(
                                          size: 16.5,
                                          color: AppColors.cocoaDark,
                                        ),
                                      ),
                                      Text(
                                        categories[i].subtitle,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: AppTypography.body(
                                          size: 11.5,
                                          color: AppColors.cocoaMuted,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                Container(
                                  width: 22,
                                  height: 22,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                      color: AppColors.crimsonPrimary
                                          .withValues(alpha: 0.45),
                                    ),
                                  ),
                                  child: const Icon(
                                    Icons.chevron_right_rounded,
                                    size: 15,
                                    color: AppColors.crimsonPrimary,
                                  ),
                                ),
                              ],
                            ),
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
    );
  }

  Widget _buildPlayEatRepeat(
    BuildContext context,
    SiteSettings settings,
    List<PlayShowcaseItem> badges,
    List<PlayShowcaseItem> photos,
  ) {
    final width = MediaQuery.sizeOf(context).width;
    final isWide = width >= 1060;

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 1360),
        child: Padding(
          padding: EdgeInsets.fromLTRB(
            isWide ? 42 : 18,
            8,
            isWide ? 42 : 18,
            4,
          ),
          child: isWide
              ? SizedBox(
                  height: 178,
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      SizedBox(
                        width: 290,
                        child: _playIntroCard(settings, badges),
                      ),
                      const SizedBox(width: 12),
                      for (int i = 0; i < photos.length; i++) ...[
                        Expanded(
                          flex: i == 0 ? 13 : 10,
                          child: _playPhotoTile(photos[i], isFirst: i == 0),
                        ),
                        if (i < photos.length - 1) const SizedBox(width: 10),
                      ],
                    ],
                  ),
                )
              : Column(
                  children: [
                    _playIntroCard(settings, badges),
                    const SizedBox(height: 12),
                    SizedBox(
                      height: 168,
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        itemCount: photos.length,
                        separatorBuilder: (_, _) => const SizedBox(width: 10),
                        itemBuilder: (_, i) => SizedBox(
                          width: i == 0 ? 220 : 180,
                          child: _playPhotoTile(photos[i], isFirst: i == 0),
                        ),
                      ),
                    ),
                  ],
                ),
        ),
      ),
    );
  }

  Widget _playIntroCard(
    SiteSettings settings,
    List<PlayShowcaseItem> badges,
  ) {
    Color badgeColor(String? key) {
      switch (key) {
        case 'games':
          return const Color(0xFF2B7DE9);
        case 'heart':
          return AppColors.crimsonBright;
        default:
          return const Color(0xFFF28B50);
      }
    }

    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: AppColors.creamStrip,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.blushBorder),
        boxShadow: AppColors.softCardShadow,
      ),
      child: Stack(
        children: [
          // Glossy strawberry frosting drip on top-right corner of the card!
          const Positioned.fill(
            child: CustomPaint(painter: CardCornerDripPainter()),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 18, 16, 14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      settings.playSectionTitle,
                      style: AppTypography.script(
                        size: 25,
                        color: AppColors.crimsonPrimary,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      settings.playSectionSubtitle,
                      style: AppTypography.body(
                        size: 12,
                        color: AppColors.cocoaMid,
                        height: 1.32,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 10,
                  runSpacing: 6,
                  children: [
                    for (final b in badges)
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            mapIconKey(b.iconKey ?? 'games'),
                            size: 14,
                            color: badgeColor(b.iconKey),
                          ),
                          const SizedBox(width: 4),
                          Text(
                            b.title,
                            style: AppTypography.body(
                              size: 11,
                              weight: FontWeight.w800,
                              color: AppColors.cocoaDark,
                            ),
                          ),
                        ],
                      ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _playPhotoTile(PlayShowcaseItem photo, {bool isFirst = false}) {
    return InkWell(
      onTap: () => state.navigateTo(AppPage.gallery),
      borderRadius: BorderRadius.circular(18),
      child: Stack(
        fit: StackFit.expand,
        children: [
          Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(18),
              boxShadow: AppColors.softCardShadow,
            ),
            child: SmartImage(
              url: photo.imageUrl ?? '',
              borderRadius: BorderRadius.circular(18),
              fit: BoxFit.cover,
            ),
          ),
          if (isFirst && photo.subtitle != null)
            Positioned(
              left: 8,
              right: 8,
              bottom: 8,
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.96),
                  borderRadius: BorderRadius.circular(999),
                  boxShadow: AppColors.floatingShadow,
                ),
                child: Row(
                  children: [
                    const CircleAvatar(
                      radius: 8,
                      backgroundColor: Color(0xFF2B6CB0),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            photo.title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTypography.body(
                              size: 11,
                              weight: FontWeight.w800,
                              color: AppColors.cocoaDark,
                              height: 1.1,
                            ),
                          ),
                          Text(
                            photo.subtitle!,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTypography.body(
                              size: 9.5,
                              color: AppColors.cocoaMuted,
                              height: 1.1,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const Icon(
                      Icons.double_arrow_rounded,
                      size: 14,
                      color: AppColors.cocoaMuted,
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

class _BestsellersUnderlinePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()
      ..color = AppColors.crimsonPrimary.withValues(alpha: 0.8)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.4
      ..strokeCap = StrokeCap.round;
    final path = Path()
      ..moveTo(2, size.height * 0.75)
      ..quadraticBezierTo(size.width * 0.5, 0, size.width - 2, size.height * 0.6);
    canvas.drawPath(path, p);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
