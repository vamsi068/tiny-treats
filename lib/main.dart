import 'package:material_ui/material_ui.dart';
import 'models/tiny_treats_models.dart';

import 'config/supabase_config.dart';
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
  final ScrollController _scrollController = ScrollController();
  AppPage _lastPage = AppPage.home;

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
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          0,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOutCubic,
        );
      }
    }
  }

  @override
  void dispose() {
    _appState.removeListener(_onStateChanged);
    _scrollController.dispose();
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
            return const _LoadingScreen();
          }
          final data = _appState.data;
          if (_appState.errorMessage != null || data == null) {
            return _SetupRequiredScreen(
              error: _appState.errorMessage ?? 'No data returned from Supabase.',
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
                Positioned.fill(
                  child: SingleChildScrollView(
                    controller: _scrollController,
                    padding: const EdgeInsets.only(top: 70),
                    child: Column(
                      children: [
                        AnimatedSwitcher(
                          duration: const Duration(milliseconds: 240),
                          child: KeyedSubtree(
                            key: ValueKey(_appState.currentPage),
                            child: _buildActivePage(data),
                          ),
                        ),
                        TinyTreatsFooter(
                          state: _appState,
                          settings: data.settings,
                        ),
                      ],
                    ),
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

  Widget _buildActivePage(TinyTreatsData data) {
    switch (_appState.currentPage) {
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

class _LoadingScreen extends StatelessWidget {
  const _LoadingScreen();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.creamBg,
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 84,
              height: 84,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white,
                border: Border.all(color: AppColors.blushBorder, width: 2),
                boxShadow: AppColors.floatingShadow,
              ),
              child: const ClipOval(
                child: SmartImage(
                  url: 'assets/images/mascot_cone.jpg',
                  width: 84,
                  height: 84,
                ),
              ),
            ),
            const SizedBox(height: 18),
            const SizedBox(
              width: 28,
              height: 28,
              child: CircularProgressIndicator(
                strokeWidth: 3,
                color: AppColors.crimsonPrimary,
              ),
            ),
            const SizedBox(height: 14),
            Text(
              'Scooping fresh data from Supabase...',
              style: AppTypography.body(
                size: 15,
                weight: FontWeight.w800,
                color: AppColors.cocoaDark,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SetupRequiredScreen extends StatelessWidget {
  const _SetupRequiredScreen({
    required this.error,
    required this.onRetry,
  });

  final String error;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.creamBg,
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 560),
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
                const Icon(
                  Icons.storage_rounded,
                  size: 48,
                  color: AppColors.crimsonPrimary,
                ),
                const SizedBox(height: 14),
                Text(
                  'Connect Your Supabase Database',
                  textAlign: TextAlign.center,
                  style: AppTypography.display(size: 24),
                ),
                const SizedBox(height: 8),
                Text(
                  'Tiny Treats loads 100% of its UI content from Supabase (${SupabaseConfig.restBaseUrl}). '
                  'Run supabase/tiny_treats_schema.sql in your Supabase Dashboard SQL Editor, then tap Retry.',
                  textAlign: TextAlign.center,
                  style: AppTypography.body(size: 13.5, color: AppColors.cocoaMid),
                ),
                const SizedBox(height: 14),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.blushLight,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: SelectableText(
                    error,
                    style: AppTypography.body(
                      size: 11.5,
                      color: AppColors.crimsonDeep,
                    ),
                  ),
                ),
                const SizedBox(height: 18),
                CrimsonPillButton(
                  label: 'Retry Connection',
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
