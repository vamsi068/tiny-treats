import 'package:material_ui/material_ui.dart';

import '../models/tiny_treats_models.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/decorative_painters.dart';

class AboutPage extends StatelessWidget {
  const AboutPage({super.key, required this.state, required this.data});

  final AppState state;
  final TinyTreatsData data;

  @override
  Widget build(BuildContext context) {
    final hero = data.heroes['about'];
    final settings = data.settings;

    return Column(
      children: [
        if (hero != null) _buildHero(context, hero, settings),
        _buildOurStory(context, data.aboutStory, settings),
        _buildWhyVisitAndQuote(context, settings, data.aboutValues),
        _buildStatsRow(context, data.cafeStats),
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
    final isWide = width >= 920;

    return Stack(
      children: [
        const Positioned.fill(
          child: CustomPaint(painter: CreamSprinklesPainter()),
        ),
        Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1320),
            child: Padding(
              padding: EdgeInsets.fromLTRB(
                isWide ? 36 : 18,
                26,
                isWide ? 36 : 18,
                26,
              ),
              child: isWide
                  ? Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Expanded(flex: 10, child: _heroLeft(hero)),
                        const SizedBox(width: 28),
                        Expanded(
                          flex: 12,
                          child: _heroRight(hero, settings),
                        ),
                      ],
                    )
                  : Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _heroLeft(hero),
                        const SizedBox(height: 24),
                        _heroRight(hero, settings),
                      ],
                    ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _heroLeft(PageHero hero) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        HeroPillBadge(text: hero.pillBadge),
        const SizedBox(height: 14),
        Text(
          hero.titleLine1,
          style: AppTypography.display(
            size: 48,
            color: AppColors.cocoaDark,
            height: 1.05,
          ),
        ),
        ScriptAccentText(
          text: hero.titleAccent1,
          fontSize: 52,
        ),
        const SizedBox(height: 10),
        if (hero.titleLine2 != null)
          Wrap(
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 8,
            children: [
              Text(
                hero.titleLine2!,
                style: AppTypography.display(
                  size: 24,
                  color: AppColors.cocoaDark,
                ),
              ),
              if (hero.titleAccent2 != null)
                Text(
                  hero.titleAccent2!,
                  style: AppTypography.script(
                    size: 26,
                    color: AppColors.crimsonPrimary,
                  ),
                ),
            ],
          ),
        const SizedBox(height: 12),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 440),
          child: Text(
            hero.subtitle,
            style: AppTypography.body(
              size: 14.5,
              color: AppColors.cocoaMid,
            ),
          ),
        ),
        const SizedBox(height: 20),
        Wrap(
          spacing: 12,
          runSpacing: 12,
          children: [
            if (hero.primaryCtaLabel != null)
              CrimsonPillButton(
                label: hero.primaryCtaLabel!,
                onTap: () => state.navigateBySlug(hero.primaryCtaTarget),
              ),
            if (hero.secondaryCtaLabel != null)
              OutlinedCreamButton(
                label: hero.secondaryCtaLabel!,
                icon: Icons.favorite_border_rounded,
                onTap: () => state.navigateBySlug(hero.secondaryCtaTarget),
              ),
          ],
        ),
        const SizedBox(height: 18),
        Wrap(
          spacing: 16,
          runSpacing: 8,
          children: [
            for (final b in data.trustBadges)
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    mapIconKey(b.iconKey),
                    size: 15,
                    color: b.iconKey == 'star'
                        ? AppColors.goldStar
                        : AppColors.crimsonPrimary,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    b.label,
                    style: AppTypography.body(
                      size: 12.5,
                      weight: FontWeight.w700,
                      color: AppColors.cocoaDark,
                    ),
                  ),
                ],
              ),
          ],
        ),
      ],
    );
  }

  Widget _heroRight(PageHero hero, SiteSettings settings) {
    return SizedBox(
      height: 360,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned.fill(
            left: 24,
            bottom: 18,
            child: Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(32),
                border: Border.all(color: Colors.white, width: 6),
                boxShadow: AppColors.floatingShadow,
              ),
              child: SmartImage(
                url: hero.heroImageUrl,
                borderRadius: BorderRadius.circular(26),
              ),
            ),
          ),
          if (hero.stickerLines.isNotEmpty)
            Positioned(
              top: 16,
              right: 14,
              child: ScallopedStickerBadge(
                lines: hero.stickerLines,
                mascotUrl: settings.mascotImageUrl,
              ),
            ),
          if (hero.calloutTitle != null)
            Positioned(
              left: 0,
              bottom: 0,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: AppColors.crimsonBright.withValues(alpha: 0.7),
                    width: 2,
                  ),
                  boxShadow: AppColors.floatingShadow,
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    ClipOval(
                      child: SmartImage(
                        url: settings.mascotImageUrl,
                        width: 42,
                        height: 42,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          hero.calloutTitle!,
                          style: AppTypography.display(
                            size: 14.5,
                            color: AppColors.cocoaDark,
                          ),
                        ),
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Icons.favorite_rounded,
                                size: 13, color: AppColors.crimsonBright),
                            const SizedBox(width: 4),
                            const Icon(Icons.location_on_rounded,
                                size: 14, color: AppColors.crimsonPrimary),
                          ],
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

  Widget _buildOurStory(
    BuildContext context,
    AboutStory story,
    SiteSettings settings,
  ) {
    final width = MediaQuery.sizeOf(context).width;
    final isWide = width >= 920;

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 1320),
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: isWide ? 36 : 18,
            vertical: 22,
          ),
          child: isWide
              ? Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    SizedBox(
                      width: 310,
                      height: 220,
                      child: _storyCollage(story, settings),
                    ),
                    const SizedBox(width: 36),
                    Expanded(child: _storyContent(story)),
                  ],
                )
              : Column(
                  children: [
                    SizedBox(
                      height: 210,
                      child: _storyCollage(story, settings),
                    ),
                    const SizedBox(height: 20),
                    _storyContent(story),
                  ],
                ),
        ),
      ),
    );
  }

  Widget _storyCollage(AboutStory story, SiteSettings settings) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Positioned(
          right: 0,
          top: 8,
          bottom: 12,
          width: 190,
          child: Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: Colors.white, width: 4),
              boxShadow: AppColors.softCardShadow,
            ),
            child: SmartImage(
              url: story.primaryImageUrl,
              borderRadius: BorderRadius.circular(16),
            ),
          ),
        ),
        Positioned(
          left: 0,
          bottom: 0,
          width: 148,
          height: 100,
          child: Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: Colors.white, width: 4),
              boxShadow: AppColors.floatingShadow,
            ),
            child: SmartImage(
              url: story.secondaryImageUrl,
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        ),
        Positioned(
          left: 8,
          top: 24,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: AppColors.blushBorder),
              boxShadow: AppColors.softCardShadow,
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                ClipOval(
                  child: SmartImage(
                    url: settings.mascotImageUrl,
                    width: 24,
                    height: 24,
                  ),
                ),
                const SizedBox(width: 6),
                Text(
                  story.badgeText,
                  style: AppTypography.body(
                    size: 11.5,
                    weight: FontWeight.w800,
                    color: AppColors.cocoaDark,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _storyContent(AboutStory story) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(width: 26, height: 1.4, color: AppColors.blushBorder),
            const SizedBox(width: 8),
            Text(
              '♡ ${story.eyebrow} ♡',
              style: AppTypography.body(
                size: 12,
                weight: FontWeight.w800,
                color: AppColors.crimsonPrimary,
              ),
            ),
            const SizedBox(width: 8),
            Container(width: 26, height: 1.4, color: AppColors.blushBorder),
          ],
        ),
        const SizedBox(height: 6),
        Wrap(
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 10,
          children: [
            Text(
              story.titlePrefix,
              style: AppTypography.display(
                size: 32,
                color: AppColors.cocoaDark,
              ),
            ),
            ScriptAccentText(
              text: story.titleAccent.replaceAll('♡', '').trim(),
              fontSize: 32,
            ),
          ],
        ),
        const SizedBox(height: 12),
        Text(
          story.paragraph1,
          style: AppTypography.body(size: 14.5, color: AppColors.cocoaMid),
        ),
        const SizedBox(height: 6),
        Text(
          story.paragraph2,
          style: AppTypography.body(size: 14.5, color: AppColors.cocoaMid),
        ),
        const SizedBox(height: 14),
        Wrap(
          spacing: 22,
          runSpacing: 10,
          children: [
            for (final bullet in story.bullets)
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 26,
                    height: 26,
                    decoration: const BoxDecoration(
                      color: AppColors.crimsonPrimary,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      mapIconKey(bullet.icon),
                      size: 14,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    bullet.text,
                    style: AppTypography.body(
                      size: 13.5,
                      weight: FontWeight.w700,
                      color: AppColors.cocoaDark,
                    ),
                  ),
                ],
              ),
          ],
        ),
        const SizedBox(height: 10),
        Align(
          alignment: Alignment.centerRight,
          child: Text(
            story.signature,
            style: AppTypography.script(
              size: 20,
              color: AppColors.crimsonPrimary,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildWhyVisitAndQuote(
    BuildContext context,
    SiteSettings settings,
    List<AboutValueCard> values,
  ) {
    final width = MediaQuery.sizeOf(context).width;
    final isWide = width >= 1020;

    return Container(
      width: double.infinity,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFFD62435), Color(0xFFA71523)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1320),
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: isWide ? 36 : 18,
              vertical: 26,
            ),
            child: isWide
                ? Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Expanded(
                        flex: 12,
                        child: _whyVisitPanel(values),
                      ),
                      const SizedBox(width: 24),
                      Expanded(
                        flex: 11,
                        child: _quoteBannerPanel(settings),
                      ),
                    ],
                  )
                : Column(
                    children: [
                      _whyVisitPanel(values),
                      const SizedBox(height: 22),
                      _quoteBannerPanel(settings),
                    ],
                  ),
          ),
        ),
      ),
    );
  }

  Widget _whyVisitPanel(List<AboutValueCard> values) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.creamSoft,
        borderRadius: BorderRadius.circular(24),
        boxShadow: AppColors.floatingShadow,
      ),
      child: Column(
        children: [
          Text(
            'WHY VISIT US',
            style: AppTypography.body(
              size: 11.5,
              weight: FontWeight.w800,
              color: AppColors.crimsonPrimary,
            ),
          ),
          Wrap(
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 6,
            children: [
              Text(
                'Made to Make You',
                style: AppTypography.display(size: 24),
              ),
              Text(
                'Smile ♡',
                style: AppTypography.script(
                  size: 26,
                  color: AppColors.crimsonPrimary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          LayoutBuilder(
            builder: (context, constraints) {
              final cols = constraints.maxWidth > 500 ? 3 : 1;
              const gap = 12.0;
              final itemW = (constraints.maxWidth - gap * (cols - 1)) / cols;
              return Wrap(
                spacing: gap,
                runSpacing: gap,
                children: [
                  for (final v in values)
                    SizedBox(
                      width: itemW,
                      child: Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(color: AppColors.blushBorder),
                        ),
                        child: Column(
                          children: [
                            Container(
                              width: 44,
                              height: 44,
                              decoration: BoxDecoration(
                                color: AppColors.blushLight,
                                borderRadius: BorderRadius.circular(14),
                              ),
                              child: Icon(
                                mapIconKey(v.iconKey),
                                color: AppColors.crimsonPrimary,
                                size: 24,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              v.title,
                              textAlign: TextAlign.center,
                              style: AppTypography.display(size: 15),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              v.description,
                              textAlign: TextAlign.center,
                              style: AppTypography.body(
                                size: 11.5,
                                color: AppColors.cocoaMuted,
                                height: 1.3,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              v.tags,
                              textAlign: TextAlign.center,
                              style: AppTypography.body(
                                size: 10.5,
                                weight: FontWeight.w800,
                                color: AppColors.crimsonPrimary,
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
        ],
      ),
    );
  }

  Widget _quoteBannerPanel(SiteSettings settings) {
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  ClipOval(
                    child: SmartImage(
                      url: settings.mascotImageUrl,
                      width: 56,
                      height: 56,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Flexible(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          settings.aboutQuoteLine1,
                          style: AppTypography.script(
                            size: 28,
                            color: Colors.white,
                            height: 1.15,
                          ),
                        ),
                        Text(
                          settings.aboutQuoteLine2,
                          style: AppTypography.script(
                            size: 28,
                            color: Colors.white,
                            height: 1.15,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Text(
                settings.aboutQuoteSubtext,
                textAlign: TextAlign.center,
                style: AppTypography.body(
                  size: 13.5,
                  color: Colors.white.withValues(alpha: 0.92),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 16),
        Container(
          width: 165,
          height: 165,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: Colors.white, width: 4),
            boxShadow: AppColors.floatingShadow,
          ),
          child: SmartImage(
            url: settings.aboutQuoteImageUrl,
            borderRadius: BorderRadius.circular(20),
          ),
        ),
      ],
    );
  }

  Widget _buildStatsRow(BuildContext context, List<CafeStat> stats) {
    final width = MediaQuery.sizeOf(context).width;
    final isWide = width >= 900;

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 1180),
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: isWide ? 36 : 18,
            vertical: 22,
          ),
          child: LayoutBuilder(
            builder: (context, constraints) {
              final cols = isWide ? 4 : 2;
              const gap = 16.0;
              final itemW = (constraints.maxWidth - gap * (cols - 1)) / cols;
              return Wrap(
                spacing: gap,
                runSpacing: gap,
                children: [
                  for (final stat in stats)
                    SizedBox(
                      width: itemW,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Container(
                            width: 44,
                            height: 44,
                            decoration: BoxDecoration(
                              color: parseHexColor(stat.accentColor)
                                  .withValues(alpha: 0.16),
                              shape: BoxShape.circle,
                            ),
                            child: Icon(
                              mapIconKey(stat.iconKey),
                              color: parseHexColor(stat.accentColor),
                              size: 22,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Flexible(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  stat.valueText,
                                  style: AppTypography.display(
                                    size: 24,
                                    color: AppColors.cocoaDark,
                                    height: 1.05,
                                  ),
                                ),
                                Text(
                                  stat.labelText,
                                  style: AppTypography.body(
                                    size: 12,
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
              );
            },
          ),
        ),
      ),
    );
  }
}
