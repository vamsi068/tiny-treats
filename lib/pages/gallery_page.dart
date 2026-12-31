import 'package:material_ui/material_ui.dart';

import '../models/tiny_treats_models.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/decorative_painters.dart';
import '../widgets/site_shell.dart';

class GalleryPage extends StatelessWidget {
  const GalleryPage({super.key, required this.state, required this.data});

  final AppState state;
  final TinyTreatsData data;

  @override
  Widget build(BuildContext context) {
    final hero = data.heroes['gallery'];
    final settings = data.settings;

    final categories = ['All', 'Cafe', 'Ice Cream', 'Friends', 'Games'];
    final photos = state.selectedGalleryCategory == 'All'
        ? data.galleryPhotos
        : data.galleryPhotos
            .where((p) => p.category == state.selectedGalleryCategory)
            .toList();
    final instagramPhotos =
        data.galleryPhotos.where((p) => p.isInstagram).take(6).toList();

    return Column(
      children: [
        if (hero != null) _buildHero(context, hero, settings),
        _buildFilterBar(context, categories),
        _buildPhotoBentoGrid(context, photos),
        _buildVibesBanner(context, settings, photos),
        _buildInstagramSection(context, settings, instagramPhotos),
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
                22,
              ),
              child: isWide
                  ? Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Expanded(flex: 10, child: _heroLeft(hero, settings)),
                        const SizedBox(width: 24),
                        Expanded(flex: 11, child: _heroRight(hero, settings)),
                      ],
                    )
                  : Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _heroLeft(hero, settings),
                        const SizedBox(height: 20),
                        _heroRight(hero, settings),
                      ],
                    ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _heroLeft(PageHero hero, SiteSettings settings) {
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
                size: 54,
                color: AppColors.cocoaDark,
                height: 1.0,
              ),
            ),
            ScriptAccentText(
              text: hero.titleAccent1,
              fontSize: 58,
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: Text(
                hero.subtitle,
                style: AppTypography.body(
                  size: 15.5,
                  weight: FontWeight.w700,
                  color: AppColors.cocoaMid,
                ),
              ),
            ),
            const SizedBox(width: 12),
            ClipOval(
              child: SmartImage(
                url: settings.mascotImageUrl,
                width: 56,
                height: 56,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _heroRight(PageHero hero, SiteSettings settings) {
    return SizedBox(
      height: 230,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned(
            left: 90,
            top: 8,
            child: Transform.rotate(
              angle: -0.06,
              child: _polaroidFrame(hero.heroImageUrl, 175, 165),
            ),
          ),
          if (hero.secondaryImageUrl != null)
            Positioned(
              left: 230,
              top: 52,
              child: Transform.rotate(
                angle: 0.08,
                child: _polaroidFrame(hero.secondaryImageUrl!, 135, 130),
              ),
            ),
          if (hero.stickerLines.isNotEmpty)
            Positioned(
              right: 8,
              top: 16,
              child: ScallopedStickerBadge(
                lines: hero.stickerLines,
                mascotUrl: settings.mascotImageUrl,
              ),
            ),
          if (hero.calloutTitle != null)
            Positioned(
              left: 0,
              bottom: 6,
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.blushBorder),
                  boxShadow: AppColors.floatingShadow,
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.photo_camera_outlined,
                      size: 18,
                      color: AppColors.cocoaDark,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      hero.calloutTitle!,
                      style: AppTypography.body(
                        size: 12.5,
                        weight: FontWeight.w800,
                        color: AppColors.cocoaDark,
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _polaroidFrame(String url, double w, double h) {
    return Container(
      width: w,
      height: h,
      padding: const EdgeInsets.fromLTRB(7, 7, 7, 18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        boxShadow: AppColors.floatingShadow,
      ),
      child: SmartImage(
        url: url,
        borderRadius: BorderRadius.circular(6),
      ),
    );
  }

  Widget _buildFilterBar(BuildContext context, List<String> categories) {
    IconData iconFor(String c) {
      switch (c) {
        case 'Cafe':
          return Icons.storefront_rounded;
        case 'Ice Cream':
          return Icons.icecream_rounded;
        case 'Friends':
          return Icons.favorite_rounded;
        case 'Games':
          return Icons.sports_esports_rounded;
        default:
          return Icons.auto_awesome_rounded;
      }
    }

    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
        child: Wrap(
          spacing: 10,
          runSpacing: 10,
          alignment: WrapAlignment.center,
          children: [
            for (final cat in categories)
              InkWell(
                onTap: () => state.selectGalleryCategory(cat),
                borderRadius: BorderRadius.circular(999),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 18,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    gradient: state.selectedGalleryCategory == cat
                        ? AppColors.crimsonGradient
                        : null,
                    color: state.selectedGalleryCategory == cat
                        ? null
                        : Colors.white,
                    borderRadius: BorderRadius.circular(999),
                    border: Border.all(
                      color: state.selectedGalleryCategory == cat
                          ? AppColors.crimsonPrimary
                          : AppColors.blushBorder,
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        iconFor(cat),
                        size: 16,
                        color: state.selectedGalleryCategory == cat
                            ? Colors.white
                            : AppColors.crimsonPrimary,
                      ),
                      const SizedBox(width: 7),
                      Text(
                        cat,
                        style: AppTypography.body(
                          size: 13.5,
                          weight: FontWeight.w800,
                          color: state.selectedGalleryCategory == cat
                              ? Colors.white
                              : AppColors.cocoaDark,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildPhotoBentoGrid(BuildContext context, List<GalleryPhoto> photos) {
    final width = MediaQuery.sizeOf(context).width;
    final isWide = width >= 980;
    if (photos.isEmpty) return const SizedBox.shrink();

    final featured = photos.first;
    final others = photos.skip(1).take(6).toList();

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 1320),
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: isWide ? 36 : 18,
            vertical: 8,
          ),
          child: isWide && state.selectedGalleryCategory == 'All' && others.length >= 4
              ? SizedBox(
                  height: 380,
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Expanded(
                        flex: 10,
                        child: _galleryCard(context, featured, showInset: true),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        flex: 22,
                        child: Column(
                          children: [
                            Expanded(
                              child: Row(
                                children: [
                                  for (int i = 0; i < 3 && i < others.length; i++) ...[
                                    Expanded(
                                      child: _galleryCard(context, others[i]),
                                    ),
                                    if (i < 2) const SizedBox(width: 12),
                                  ],
                                ],
                              ),
                            ),
                            const SizedBox(height: 12),
                            Expanded(
                              child: Row(
                                children: [
                                  for (int i = 3; i < 6 && i < others.length; i++) ...[
                                    Expanded(
                                      child: _galleryCard(context, others[i]),
                                    ),
                                    if (i < 5) const SizedBox(width: 12),
                                  ],
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                )
              : LayoutBuilder(
                  builder: (context, constraints) {
                    final cols = isWide ? 3 : (width >= 600 ? 2 : 1);
                    const gap = 14.0;
                    final itemW =
                        (constraints.maxWidth - gap * (cols - 1)) / cols;
                    return Wrap(
                      spacing: gap,
                      runSpacing: gap,
                      children: [
                        for (final p in photos)
                          SizedBox(
                            width: itemW,
                            height: 210,
                            child: _galleryCard(context, p),
                          ),
                      ],
                    );
                  },
                ),
        ),
      ),
    );
  }

  Widget _galleryCard(
    BuildContext context,
    GalleryPhoto photo, {
    bool showInset = false,
  }) {
    final liked = state.isPhotoLiked(photo.id);
    final likeCount = state.photoLikeCount(photo);

    return InkWell(
      onTap: () => _openLightbox(context, photo),
      borderRadius: BorderRadius.circular(20),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          boxShadow: AppColors.softCardShadow,
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(20),
          child: Stack(
            fit: StackFit.expand,
            children: [
              SmartImage(url: photo.imageUrl, fit: BoxFit.cover),
              // Subtle gradient for caption readability
              Positioned.fill(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        Colors.transparent,
                        Colors.black.withValues(alpha: 0.28),
                      ],
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      stops: const [0.55, 1.0],
                    ),
                  ),
                ),
              ),
              if (showInset && photo.insetImageUrl != null)
                Positioned(
                  right: 10,
                  bottom: 10,
                  width: 150,
                  height: 120,
                  child: Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: Colors.white, width: 3),
                      boxShadow: AppColors.floatingShadow,
                    ),
                    child: SmartImage(
                      url: photo.insetImageUrl!,
                      borderRadius: BorderRadius.circular(11),
                    ),
                  ),
                ),
              // Top-right like button backed by Supabase `gallery_photo_likes`
              Positioned(
                top: 10,
                right: 10,
                child: InkWell(
                  onTap: () => state.togglePhotoLike(photo.id),
                  borderRadius: BorderRadius.circular(999),
                  child: Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 9, vertical: 6),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.92),
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          liked
                              ? Icons.favorite_rounded
                              : Icons.favorite_border_rounded,
                          size: 16,
                          color: AppColors.crimsonBright,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          '$likeCount',
                          style: AppTypography.body(
                            size: 11,
                            weight: FontWeight.w800,
                            color: AppColors.cocoaDark,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              // Bottom-left caption pill
              Positioned(
                left: 10,
                bottom: 10,
                right: showInset ? 170 : 14,
                child: Align(
                  alignment: Alignment.bottomLeft,
                  child: Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.94),
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          mapIconKey(photo.iconKey),
                          size: 14,
                          color: AppColors.crimsonPrimary,
                        ),
                        const SizedBox(width: 6),
                        Flexible(
                          child: Text(
                            photo.caption,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTypography.body(
                              size: 11.5,
                              weight: FontWeight.w800,
                              color: AppColors.cocoaDark,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildVibesBanner(
    BuildContext context,
    SiteSettings settings,
    List<GalleryPhoto> photos,
  ) {
    final width = MediaQuery.sizeOf(context).width;
    final isWide = width >= 980;

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 1320),
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: isWide ? 36 : 18,
            vertical: 12,
          ),
          child: Container(
            height: 62,
            clipBehavior: Clip.antiAlias,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: AppColors.blushBorder),
              color: AppColors.creamStrip,
            ),
            child: Stack(
              fit: StackFit.expand,
              children: [
                Opacity(
                  opacity: 0.28,
                  child: SmartImage(
                    url: settings.galleryStripImageUrl,
                    fit: BoxFit.cover,
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Row(
                    children: [
                      Text(
                        settings.galleryStripText,
                        style: AppTypography.display(
                          size: 16,
                          color: AppColors.cocoaDark,
                        ),
                      ),
                      const Spacer(),
                      InkWell(
                        onTap: () {
                          if (photos.isNotEmpty) {
                            _openLightbox(context, photos.first);
                          }
                        },
                        borderRadius: BorderRadius.circular(999),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 8,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(999),
                            boxShadow: AppColors.softCardShadow,
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                settings.galleryStripCta,
                                style: AppTypography.body(
                                  size: 12.5,
                                  weight: FontWeight.w800,
                                  color: AppColors.crimsonPrimary,
                                ),
                              ),
                              const SizedBox(width: 6),
                              const Icon(
                                Icons.arrow_forward_rounded,
                                size: 14,
                                color: AppColors.crimsonPrimary,
                              ),
                            ],
                          ),
                        ),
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

  Widget _buildInstagramSection(
    BuildContext context,
    SiteSettings settings,
    List<GalleryPhoto> igPhotos,
  ) {
    final width = MediaQuery.sizeOf(context).width;
    final isWide = width >= 980;

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 1120),
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: isWide ? 36 : 18,
            vertical: 16,
          ),
          child: Column(
            children: [
              Text(
                'FOLLOW US ON INSTAGRAM',
                style: AppTypography.body(
                  size: 11.5,
                  weight: FontWeight.w800,
                  color: AppColors.cocoaMuted,
                ),
              ),
              const SizedBox(height: 6),
              InkWell(
                onTap: () => launchExternalUrl(context, settings.instagramUrl),
                borderRadius: BorderRadius.circular(14),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(7),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [
                            Color(0xFFF58529),
                            Color(0xFFDD2A7B),
                            Color(0xFF8134AF),
                          ],
                          begin: Alignment.bottomLeft,
                          end: Alignment.topRight,
                        ),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Icon(
                        Icons.camera_alt_rounded,
                        color: Colors.white,
                        size: 22,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Text(
                      settings.instagramHandle,
                      style: AppTypography.display(
                        size: isWide ? 34 : 26,
                        color: AppColors.cocoaDark,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 6),
              Text(
                settings.instagramCta,
                textAlign: TextAlign.center,
                style: AppTypography.body(
                  size: 13.5,
                  color: AppColors.cocoaMid,
                ),
              ),
              const SizedBox(height: 16),
              Wrap(
                spacing: 12,
                runSpacing: 12,
                alignment: WrapAlignment.center,
                children: [
                  for (final photo in igPhotos)
                    InkWell(
                      onTap: () => _openLightbox(context, photo),
                      borderRadius: BorderRadius.circular(16),
                      child: SizedBox(
                        width: isWide ? 148 : 112,
                        height: isWide ? 114 : 96,
                        child: Stack(
                          fit: StackFit.expand,
                          children: [
                            SmartImage(
                              url: photo.imageUrl,
                              borderRadius: BorderRadius.circular(16),
                            ),
                            Positioned(
                              top: 6,
                              right: 6,
                              child: Container(
                                padding: const EdgeInsets.all(4),
                                decoration: BoxDecoration(
                                  gradient: const LinearGradient(
                                    colors: [
                                      Color(0xFFF58529),
                                      Color(0xFFDD2A7B),
                                    ],
                                  ),
                                  borderRadius: BorderRadius.circular(7),
                                ),
                                child: const Icon(
                                  Icons.camera_alt_rounded,
                                  size: 12,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _openLightbox(BuildContext context, GalleryPhoto photo) {
    showDialog(
      context: context,
      builder: (_) => Dialog(
        backgroundColor: Colors.transparent,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 720),
          child: Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(24),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(18),
                  child: SmartImage(
                    url: photo.imageUrl,
                    height: 380,
                    width: double.infinity,
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Icon(mapIconKey(photo.iconKey),
                        color: AppColors.crimsonPrimary),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        photo.caption,
                        style: AppTypography.display(size: 18),
                      ),
                    ),
                    TextButton(
                      onPressed: () => Navigator.of(context).pop(),
                      child: const Text('Close'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
