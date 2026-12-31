import 'package:material_ui/material_ui.dart';
import 'models/tiny_treats_models.dart';

import 'pages/about_page.dart';
import 'pages/gallery_page.dart';
import 'pages/home_page.dart';
import 'pages/menu_page.dart';
import 'pages/visit_us_page.dart';
import 'state/app_state.dart';
import 'theme/app_theme.dart';
import 'widgets/decorative_painters.dart';
import 'widgets/site_shell.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const TinyTreatsApp());
}

class TinyTreatsApp extends StatefulWidget {
  const TinyTreatsApp({super.key, this.state});

  final AppState? state;

  @override
  State<TinyTreatsApp> createState() => _TinyTreatsAppState();
}

class _TinyTreatsAppState extends State<TinyTreatsApp> {
  late final AppState _appState;
  final Map<AppPage, ScrollController> _scrollControllers = {
    for (final page in AppPage.values) page: ScrollController(),
  };
  AppPage _lastPage = AppPage.home;
  bool _precachedAssets = false;

  @override
  void initState() {
    super.initState();
    _appState = widget.state ?? AppState();
    _appState.addListener(_onStateChanged);
    if (widget.state == null) {
      _appState.loadFromSupabase();
    }
  }

  void _onStateChanged() {
    if (_appState.currentPage != _lastPage) {
      _lastPage = _appState.currentPage;
      final ctrl = _scrollControllers[_appState.currentPage];
      if (ctrl != null && ctrl.hasClients && ctrl.offset > 0) {
        ctrl.jumpTo(0);
      }
    }
    if (!_precachedAssets && _appState.data != null) {
      _precachedAssets = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        _precacheStorefrontImages(_appState.data!);
      });
    }
  }

  /// Decodes all storefront images once in the background so switching between
  /// Home, Menu, About, Gallery, and Visit Us is instant with zero pop-in.
  void _precacheStorefrontImages(TinyTreatsData data) {
    final urls = <String>{
      data.settings.mascotImageUrl,
      data.settings.aboutQuoteImageUrl,
      data.settings.galleryStripImageUrl,
      for (final h in data.heroes.values) h.heroImageUrl,
      for (final h in data.heroes.values)
        if (h.secondaryImageUrl != null) h.secondaryImageUrl!,
      for (final c in data.categories) c.imageUrl,
      for (final m in data.menuItems) m.imageUrl,
      for (final cb in data.combos) cb.imageUrl,
      for (final p in data.playShowcase)
        if (p.imageUrl != null) p.imageUrl!,
      data.aboutStory.primaryImageUrl,
      data.aboutStory.secondaryImageUrl,
      for (final g in data.galleryPhotos) g.imageUrl,
      for (final g in data.galleryPhotos)
        if (g.insetImageUrl != null) g.insetImageUrl!,
    };

    for (final url in urls) {
      if (url.isEmpty) continue;
      final provider = (url.startsWith('http://') || url.startsWith('https://'))
          ? NetworkImage(url) as ImageProvider
          : AssetImage(url);
      precacheImage(provider, context);
    }
  }

  @override
  void dispose() {
    _appState.removeListener(_onStateChanged);
    for (final ctrl in _scrollControllers.values) {
      ctrl.dispose();
    }
    if (widget.state == null) {
      _appState.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Tiny Treats — Cute Hidden Ice Cream Cafe, Vijayawada',
      debugShowCheckedModeBanner: false,
      theme: AppTypography.themeData,
      home: ListenableBuilder(
        listenable: _appState,
        builder: (context, _) {
          if (_appState.isLoading) {
            return const _BrandedSplashScreen();
          }
          final data = _appState.data;
          if (_appState.errorMessage != null || data == null) {
            return _ConnectionRetryScreen(
              onRetry: _appState.loadFromSupabase,
            );
          }

          return Scaffold(
            backgroundColor: AppColors.creamBg,
            endDrawer: TinyTreatsMobileDrawer(
              state: _appState,
              settings: data.settings,
            ),
            body: Stack(
              children: [
                // Keep all 5 pages alive in RepaintBoundaries for instant, smooth switching
                Positioned.fill(
                  child: IndexedStack(
                    index: _appState.currentPage.index,
                    children: [
                      for (final page in AppPage.values)
                        _KeepAlivePageViewport(
                          controller: _scrollControllers[page]!,
                          isActive: _appState.currentPage == page,
                          footer: TinyTreatsFooter(
                            state: _appState,
                            settings: data.settings,
                          ),
                          child: _buildPageContent(page, data),
                        ),
                    ],
                  ),
                ),
                Positioned(
                  top: 0,
                  left: 0,
                  right: 0,
                  child: Builder(
                    builder: (navContext) => TinyTreatsNavbar(
                      state: _appState,
                      settings: data.settings,
                      onOpenCart: () {
                        showDialog(
                          context: navContext,
                          builder: (_) => CartOrderModal(
                            state: _appState,
                            settings: data.settings,
                          ),
                        );
                      },
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildPageContent(AppPage page, TinyTreatsData data) {
    switch (page) {
      case AppPage.home:
        return HomePage(state: _appState, data: data);
      case AppPage.menu:
        return MenuPage(state: _appState, data: data);
      case AppPage.about:
        return AboutPage(state: _appState, data: data);
      case AppPage.gallery:
        return GalleryPage(state: _appState, data: data);
      case AppPage.visitUs:
        return VisitUsPage(state: _appState, data: data);
    }
  }
}

/// Keeps each page's GPU layer warm and adds a crisp 160ms fade-in on tab switch.
class _KeepAlivePageViewport extends StatelessWidget {
  const _KeepAlivePageViewport({
    required this.controller,
    required this.isActive,
    required this.child,
    required this.footer,
  });

  final ScrollController controller;
  final bool isActive;
  final Widget child;
  final Widget footer;

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: AnimatedOpacity(
        opacity: isActive ? 1.0 : 0.0,
        duration: const Duration(milliseconds: 160),
        curve: Curves.easeOut,
        child: SingleChildScrollView(
          controller: controller,
          physics: const BouncingScrollPhysics(
            parent: AlwaysScrollableScrollPhysics(),
          ),
          padding: const EdgeInsets.only(top: 70),
          child: Column(
            children: [
              child,
              footer,
            ],
          ),
        ),
      ),
    );
  }
}

/// Clean branded splash screen showing ONLY the Tiny Treats logo & brand name.
class _BrandedSplashScreen extends StatefulWidget {
  const _BrandedSplashScreen();

  @override
  State<_BrandedSplashScreen> createState() => _BrandedSplashScreenState();
}

class _BrandedSplashScreenState extends State<_BrandedSplashScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulseCtrl;
  late final Animation<double> _scaleAnim;

  @override
  void initState() {
    super.initState();
    _pulseCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1100),
    )..repeat(reverse: true);
    _scaleAnim = Tween<double>(begin: 0.96, end: 1.04).animate(
      CurvedAnimation(parent: _pulseCtrl, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _pulseCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.creamBg,
      body: Container(
        decoration: const BoxDecoration(
          gradient: RadialGradient(
            center: Alignment(0, -0.15),
            radius: 0.85,
            colors: [Color(0xFFFFFCF7), AppColors.creamBg],
          ),
        ),
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ScaleTransition(
                scale: _scaleAnim,
                child: Container(
                  width: 96,
                  height: 96,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.white,
                    border: Border.all(
                      color: AppColors.blushBorder,
                      width: 2.5,
                    ),
                    boxShadow: AppColors.floatingShadow,
                  ),
                  child: const ClipOval(
                    child: SmartImage(
                      url: 'assets/images/mascot_cone.jpg',
                      width: 96,
                      height: 96,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 18),
              const OutlinedBrandWordmark(
                first: 'TINY',
                second: 'TREATS',
                fontSize: 34,
              ),
              const SizedBox(height: 6),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'CUTE HIDDEN ICE CREAM CAFE • VIJAYAWADA',
                    style: AppTypography.body(
                      size: 11,
                      weight: FontWeight.w800,
                      color: AppColors.cocoaMuted,
                    ),
                  ),
                  const SizedBox(width: 5),
                  const Icon(
                    Icons.favorite_rounded,
                    size: 12,
                    color: AppColors.crimsonBright,
                  ),
                ],
              ),
              const SizedBox(height: 22),
              SizedBox(
                width: 140,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(999),
                  child: const LinearProgressIndicator(
                    minHeight: 4,
                    backgroundColor: AppColors.blushBorder,
                    valueColor:
                        AlwaysStoppedAnimation<Color>(AppColors.crimsonPrimary),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ConnectionRetryScreen extends StatelessWidget {
  const _ConnectionRetryScreen({required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.creamBg,
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 440),
          child: Container(
            margin: const EdgeInsets.all(24),
            padding: const EdgeInsets.all(28),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: AppColors.blushBorder),
              boxShadow: AppColors.floatingShadow,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const ClipOval(
                  child: SmartImage(
                    url: 'assets/images/mascot_cone.jpg',
                    width: 72,
                    height: 72,
                  ),
                ),
                const SizedBox(height: 14),
                const OutlinedBrandWordmark(
                  first: 'TINY',
                  second: 'TREATS',
                  fontSize: 26,
                ),
                const SizedBox(height: 10),
                Text(
                  'We could not load our menu right now. Please check your connection and try again.',
                  textAlign: TextAlign.center,
                  style: AppTypography.body(
                    size: 13.5,
                    color: AppColors.cocoaMid,
                  ),
                ),
                const SizedBox(height: 20),
                CrimsonPillButton(
                  label: 'Try Again',
                  onTap: onRetry,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
