import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../models/tiny_treats_models.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import 'decorative_painters.dart';

Future<void> launchExternalUrl(BuildContext context, String rawUrl) async {
  final uri = Uri.tryParse(rawUrl);
  if (uri == null) return;
  try {
    await launchUrl(uri, mode: LaunchMode.externalApplication);
  } catch (_) {
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not open $rawUrl')),
      );
    }
  }
}

/// Top navigation bar shared across all 5 screens.
class TinyTreatsNavbar extends StatelessWidget {
  const TinyTreatsNavbar({
    super.key,
    required this.state,
    required this.settings,
    required this.onOpenCart,
  });

  final AppState state;
  final SiteSettings settings;
  final VoidCallback onOpenCart;

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final isDesktop = width >= 920;
    final isWideDesktop = width >= 1160;
    final showCityPill = width >= 1080;

    return CustomPaint(
      painter: const HeaderWavePainter(),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1360),
          child: Padding(
            padding: EdgeInsets.fromLTRB(
              isWideDesktop ? 34 : (isDesktop ? 18 : 14),
              10,
              isWideDesktop ? 34 : (isDesktop ? 18 : 14),
              16,
            ),
            child: Row(
              children: [
                // Brand Logo (outlined TINY + bold cocoa TREATS + mascot)
                Flexible(
                  flex: isDesktop ? 0 : 1,
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: InkWell(
                      onTap: () => state.navigateTo(AppPage.home),
                      borderRadius: BorderRadius.circular(14),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          ClipRRect(
                            borderRadius: BorderRadius.circular(16),
                            child: SmartImage(
                              url: settings.mascotImageUrl,
                              width: isWideDesktop ? 54 : 44,
                              height: isWideDesktop ? 54 : 44,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              OutlinedBrandWordmark(
                                first: settings.brandFirst,
                                second: settings.brandSecond,
                                fontSize: isWideDesktop ? 27 : 22,
                              ),
                              const SizedBox(height: 2),
                              Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    settings.brandTagline,
                                    style: AppTypography.body(
                                      size: isWideDesktop ? 9.5 : 8.2,
                                      weight: FontWeight.w800,
                                      color: AppColors.cocoaMuted,
                                    ),
                                  ),
                                  const SizedBox(width: 4),
                                  const Icon(
                                    Icons.favorite_rounded,
                                    size: 10,
                                    color: AppColors.crimsonBright,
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

                // Center navigation links (Desktop — scales cleanly without ever overflowing)
                if (isDesktop) ...[
                  Expanded(
                    child: Padding(
                      padding: EdgeInsets.symmetric(
                        horizontal: isWideDesktop ? 16 : 8,
                      ),
                      child: Center(
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              for (final page in AppPage.values)
                                _NavLink(
                                  label: page.label,
                                  isActive: state.currentPage == page,
                                  horizontalPadding: isWideDesktop ? 14 : 9,
                                  onTap: () => state.navigateTo(page),
                                ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                  // Location pill (shown when viewport has comfortable room)
                  if (showCityPill) ...[
                    InkWell(
                      onTap: () => state.navigateTo(AppPage.visitUs),
                      borderRadius: BorderRadius.circular(999),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFAF1EA),
                          borderRadius: BorderRadius.circular(999),
                          border: Border.all(
                            color: AppColors.blushBorder.withValues(alpha: 0.7),
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.location_on_rounded,
                              size: 16,
                              color: AppColors.crimsonPrimary,
                            ),
                            const SizedBox(width: 5),
                            Text(
                              settings.city,
                              style: AppTypography.body(
                                size: 13,
                                weight: FontWeight.w800,
                                color: AppColors.cocoaDark,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                  ],
                  CrimsonPillButton(
                    label: settings.orderCtaLabel,
                    compact: true,
                    solidArrowCircle: false,
                    onTap: () => state.navigateTo(AppPage.visitUs),
                  ),
                  const SizedBox(width: 10),
                ] else
                  const SizedBox(width: 8),

                // Cart Bag Button
                _CartBagButton(
                  count: state.cartCount,
                  onTap: onOpenCart,
                ),

                if (!isDesktop) ...[
                  const SizedBox(width: 6),
                  IconButton(
                    icon: const Icon(
                      Icons.menu_rounded,
                      color: AppColors.cocoaDark,
                    ),
                    onPressed: () => Scaffold.of(context).openEndDrawer(),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _NavLink extends StatelessWidget {
  const _NavLink({
    required this.label,
    required this.isActive,
    required this.onTap,
    this.horizontalPadding = 14,
  });

  final String label;
  final bool isActive;
  final VoidCallback onTap;
  final double horizontalPadding;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: horizontalPadding),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 4),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                label,
                style: AppTypography.body(
                  size: 14.5,
                  weight: isActive ? FontWeight.w800 : FontWeight.w700,
                  color:
                      isActive ? AppColors.crimsonPrimary : AppColors.cocoaDark,
                ),
              ),
              const SizedBox(height: 4),
              AnimatedContainer(
                duration: const Duration(milliseconds: 220),
                height: 3,
                width: isActive ? 28 : 0,
                decoration: BoxDecoration(
                  color: AppColors.crimsonPrimary,
                  borderRadius: BorderRadius.circular(999),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CartBagButton extends StatelessWidget {
  const _CartBagButton({required this.count, required this.onTap});
  final int count;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(999),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
              border: Border.all(color: AppColors.blushBorder),
              boxShadow: [
                BoxShadow(
                  color: AppColors.cocoaDark.withValues(alpha: 0.06),
                  blurRadius: 8,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            child: const Icon(
              Icons.shopping_bag_outlined,
              size: 20,
              color: AppColors.cocoaDark,
            ),
          ),
          if (count > 0)
            Positioned(
              top: -4,
              right: -4,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: const BoxDecoration(
                  color: AppColors.crimsonBright,
                  shape: BoxShape.circle,
                ),
                child: Text(
                  '$count',
                  style: AppTypography.body(
                    size: 10.5,
                    weight: FontWeight.w900,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Mobile Navigation Drawer
class TinyTreatsMobileDrawer extends StatelessWidget {
  const TinyTreatsMobileDrawer({
    super.key,
    required this.state,
    required this.settings,
  });

  final AppState state;
  final SiteSettings settings;

  @override
  Widget build(BuildContext context) {
    return Drawer(
      backgroundColor: AppColors.creamBg,
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  ClipOval(
                    child: SmartImage(
                      url: settings.mascotImageUrl,
                      width: 44,
                      height: 44,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      settings.brandName,
                      style: AppTypography.display(
                        size: 22,
                        color: AppColors.crimsonPrimary,
                      ),
                    ),
                  ),
                ],
              ),
              const Divider(height: 30, color: AppColors.blushBorder),
              for (final page in AppPage.values)
                ListTile(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                  selected: state.currentPage == page,
                  selectedTileColor: AppColors.blushLight,
                  title: Text(
                    page.label,
                    style: AppTypography.body(
                      size: 16,
                      weight: FontWeight.w800,
                      color: state.currentPage == page
                          ? AppColors.crimsonPrimary
                          : AppColors.cocoaDark,
                    ),
                  ),
                  onTap: () {
                    Navigator.of(context).pop();
                    state.navigateTo(page);
                  },
                ),
              const Spacer(),
              SizedBox(
                width: double.infinity,
                child: CrimsonPillButton(
                  label: settings.orderCtaLabel,
                  onTap: () {
                    Navigator.of(context).pop();
                    state.navigateTo(AppPage.visitUs);
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Crimson dripping wave footer shared across all 5 screens.
class TinyTreatsFooter extends StatelessWidget {
  const TinyTreatsFooter({
    super.key,
    required this.state,
    required this.settings,
  });

  final AppState state;
  final SiteSettings settings;

  @override
  Widget build(BuildContext context) {
    final isWide = MediaQuery.sizeOf(context).width >= 900;

    return CustomPaint(
      painter: const FooterDripPainter(),
      child: Padding(
        padding: const EdgeInsets.only(top: 32, bottom: 22),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1320),
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: isWide ? 32 : 18),
              child: isWide
                  ? Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        _footerBrand(context),
                        const SizedBox(width: 36),
                        Expanded(child: _footerLocation()),
                        const SizedBox(width: 24),
                        _footerNav(),
                        const SizedBox(width: 24),
                        _footerOrderBtn(),
                      ],
                    )
                  : Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _footerBrand(context),
                        const SizedBox(height: 16),
                        _footerLocation(),
                        const SizedBox(height: 16),
                        _footerNav(),
                        const SizedBox(height: 16),
                        _footerOrderBtn(),
                      ],
                    ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _footerBrand(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(16),
          child: SmartImage(
            url: settings.mascotImageUrl,
            width: 48,
            height: 48,
          ),
        ),
        const SizedBox(width: 10),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              settings.brandName,
              style: AppTypography.display(
                size: 18,
                color: Colors.white,
                letterSpacing: 0.6,
              ),
            ),
            Text(
              settings.footerTagline,
              style: AppTypography.body(
                size: 11,
                color: Colors.white.withValues(alpha: 0.88),
              ),
            ),
            const SizedBox(height: 6),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                _SocialIconButton(
                  icon: Icons.camera_alt_outlined,
                  onTap: () => launchExternalUrl(context, settings.instagramUrl),
                ),
                const SizedBox(width: 8),
                _SocialIconButton(
                  icon: Icons.facebook_rounded,
                  onTap: () => launchExternalUrl(context, settings.facebookUrl),
                ),
                const SizedBox(width: 8),
                _SocialIconButton(
                  icon: Icons.chat_bubble_outline_rounded,
                  onTap: () => launchExternalUrl(
                    context,
                    'https://wa.me/${settings.whatsappNumber}',
                  ),
                ),
              ],
            ),
          ],
        ),
      ],
    );
  }

  Widget _footerLocation() {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Icon(Icons.location_on_rounded, color: Colors.white, size: 22),
        const SizedBox(width: 8),
        Flexible(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                settings.footerFindTitle,
                style: AppTypography.body(
                  size: 13.5,
                  weight: FontWeight.w800,
                  color: Colors.white,
                ),
              ),
              Text(
                settings.footerFindSubtitle,
                style: AppTypography.body(
                  size: 12,
                  weight: FontWeight.w600,
                  color: Colors.white.withValues(alpha: 0.88),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _footerNav() {
    return Wrap(
      spacing: 8,
      runSpacing: 6,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        for (int i = 0; i < AppPage.values.length; i++) ...[
          InkWell(
            onTap: () => state.navigateTo(AppPage.values[i]),
            child: Text(
              AppPage.values[i].label,
              style: AppTypography.body(
                size: 13,
                weight: state.currentPage == AppPage.values[i]
                    ? FontWeight.w900
                    : FontWeight.w700,
                color: Colors.white,
              ),
            ),
          ),
          if (i < AppPage.values.length - 1)
            Text(
              '•',
              style: AppTypography.body(
                size: 12,
                color: Colors.white.withValues(alpha: 0.7),
              ),
            ),
        ],
      ],
    );
  }

  Widget _footerOrderBtn() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      mainAxisSize: MainAxisSize.min,
      children: [
        Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: () => state.navigateTo(AppPage.visitUs),
            borderRadius: BorderRadius.circular(999),
            child: Ink(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(999),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.14),
                    blurRadius: 8,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    settings.orderCtaLabel,
                    style: AppTypography.body(
                      size: 13,
                      weight: FontWeight.w800,
                      color: AppColors.crimsonPrimary,
                    ),
                  ),
                  const SizedBox(width: 6),
                  const Icon(
                    Icons.arrow_forward_rounded,
                    size: 15,
                    color: AppColors.crimsonPrimary,
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: 8),
        RichText(
          text: TextSpan(
            children: [
              TextSpan(
                text: '${settings.developedByLabel} ',
                style: AppTypography.body(
                  size: 11.5,
                  weight: FontWeight.w600,
                  color: Colors.white.withValues(alpha: 0.85),
                ),
              ),
              TextSpan(
                text: settings.developedByName,
                style: AppTypography.serifCredit(
                  size: 12.5,
                  color: const Color(0xFFF0CE7A),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _SocialIconButton extends StatelessWidget {
  const _SocialIconButton({required this.icon, required this.onTap});
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(999),
      child: Container(
        width: 26,
        height: 26,
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.18),
          shape: BoxShape.circle,
        ),
        child: Icon(icon, size: 15, color: Colors.white),
      ),
    );
  }
}

/// Interactive Cart & Order Modal backed directly by Supabase `public.orders`.
class CartOrderModal extends StatefulWidget {
  const CartOrderModal({
    super.key,
    required this.state,
    required this.settings,
  });

  final AppState state;
  final SiteSettings settings;

  @override
  State<CartOrderModal> createState() => _CartOrderModalState();
}

class _CartOrderModalState extends State<CartOrderModal> {
  final _nameCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _noteCtrl = TextEditingController();
  bool _submitting = false;
  String? _feedback;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _phoneCtrl.dispose();
    _noteCtrl.dispose();
    super.dispose();
  }

  Future<void> _placeCartOrder() async {
    if (_nameCtrl.text.trim().length < 2 || _phoneCtrl.text.trim().length < 8) {
      setState(() => _feedback = 'Please enter your name and valid phone number.');
      return;
    }
    setState(() {
      _submitting = true;
      _feedback = null;
    });

    final summaryLines = widget.state.cartItems
        .map((e) =>
            '• ${e.name} x${e.quantity} (${formatPrice(e.price * e.quantity, widget.settings.currencySymbol)})')
        .join('\n');
    final totalFormatted =
        formatPrice(widget.state.cartTotal, widget.settings.currencySymbol);

    try {
      await widget.state.submitCartOrder(
        customerName: _nameCtrl.text,
        customerPhone: _phoneCtrl.text,
        note: _noteCtrl.text,
      );

      final msg = Uri.encodeComponent(
        'Hi ${widget.settings.brandName}! New order from ${_nameCtrl.text.trim()} (${_phoneCtrl.text.trim()}):\n$summaryLines\nTotal: $totalFormatted${_noteCtrl.text.trim().isNotEmpty ? '\nNote: ${_noteCtrl.text.trim()}' : ''}',
      );
      if (mounted) {
        Navigator.of(context).pop();
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            backgroundColor: AppColors.whatsappGreen,
            content: Text('Order saved to Supabase! Opening WhatsApp...'),
          ),
        );
        launchExternalUrl(
          context,
          'https://wa.me/${widget.settings.whatsappNumber}?text=$msg',
        );
      }
    } catch (e) {
      setState(() => _feedback = e.toString());
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.state,
      builder: (context, _) {
        final items = widget.state.cartItems;
        return Dialog(
          backgroundColor: AppColors.creamSoft,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
          ),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480, maxHeight: 680),
            child: Padding(
              padding: const EdgeInsets.all(22),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      ClipOval(
                        child: SmartImage(
                          url: widget.settings.mascotImageUrl,
                          width: 38,
                          height: 38,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          'Your Sweet Bag',
                          style: AppTypography.display(size: 22),
                        ),
                      ),
                      IconButton(
                        onPressed: () => Navigator.of(context).pop(),
                        icon: const Icon(Icons.close_rounded),
                      ),
                    ],
                  ),
                  const Divider(color: AppColors.blushBorder),
                  if (items.isEmpty)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 36),
                      child: Center(
                        child: Column(
                          children: [
                            const Icon(
                              Icons.icecream_outlined,
                              size: 46,
                              color: AppColors.crimsonPrimary,
                            ),
                            const SizedBox(height: 10),
                            Text(
                              'Your bag is empty! Add a scoop from our Menu.',
                              textAlign: TextAlign.center,
                              style: AppTypography.body(size: 14),
                            ),
                          ],
                        ),
                      ),
                    )
                  else ...[
                    Flexible(
                      child: ListView.separated(
                        shrinkWrap: true,
                        itemCount: items.length,
                        separatorBuilder: (_, _) => const SizedBox(height: 10),
                        itemBuilder: (_, i) {
                          final entry = items[i];
                          return Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(color: AppColors.blushBorder),
                            ),
                            child: Row(
                              children: [
                                SmartImage(
                                  url: entry.imageUrl,
                                  width: 48,
                                  height: 48,
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        entry.name,
                                        style: AppTypography.body(
                                          size: 13.5,
                                          weight: FontWeight.w800,
                                          color: AppColors.cocoaDark,
                                        ),
                                      ),
                                      Text(
                                        formatPrice(
                                          entry.price,
                                          widget.settings.currencySymbol,
                                        ),
                                        style: AppTypography.body(
                                          size: 12.5,
                                          weight: FontWeight.w800,
                                          color: AppColors.crimsonPrimary,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                IconButton(
                                  icon: const Icon(Icons.remove_circle_outline,
                                      size: 20),
                                  onPressed: () =>
                                      widget.state.updateCartQuantity(
                                          entry.id, -1),
                                ),
                                Text(
                                  '${entry.quantity}',
                                  style: AppTypography.body(
                                    size: 14,
                                    weight: FontWeight.w900,
                                    color: AppColors.cocoaDark,
                                  ),
                                ),
                                IconButton(
                                  icon: const Icon(Icons.add_circle_outline,
                                      size: 20, color: AppColors.crimsonPrimary),
                                  onPressed: () =>
                                      widget.state.updateCartQuantity(
                                          entry.id, 1),
                                ),
                              ],
                            ),
                          );
                        },
                      ),
                    ),
                    const SizedBox(height: 14),
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: _nameCtrl,
                            decoration: _inputDeco('Your Name *'),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: TextField(
                            controller: _phoneCtrl,
                            keyboardType: TextInputType.phone,
                            decoration: _inputDeco('Phone Number *'),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    TextField(
                      controller: _noteCtrl,
                      decoration: _inputDeco('Add a Note (optional)'),
                    ),
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 14, vertical: 10),
                      decoration: BoxDecoration(
                        color: AppColors.blushLight,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Row(
                        children: [
                          Text(
                            'Total (approx.)',
                            style: AppTypography.body(
                              size: 14,
                              weight: FontWeight.w800,
                              color: AppColors.cocoaDark,
                            ),
                          ),
                          const Spacer(),
                          Text(
                            formatPrice(
                              widget.state.cartTotal,
                              widget.settings.currencySymbol,
                            ),
                            style: AppTypography.display(
                              size: 22,
                              color: AppColors.crimsonPrimary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (_feedback != null) ...[
                      const SizedBox(height: 8),
                      Text(
                        _feedback!,
                        style: AppTypography.body(
                          size: 12,
                          color: AppColors.crimsonPrimary,
                        ),
                      ),
                    ],
                    const SizedBox(height: 12),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        onPressed: _submitting ? null : _placeCartOrder,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.whatsappGreen,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                        icon: _submitting
                            ? const SizedBox(
                                width: 16,
                                height: 16,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: Colors.white,
                                ),
                              )
                            : const Icon(Icons.chat_rounded, size: 18),
                        label: Text(
                          widget.settings.orderWhatsappCta,
                          style: AppTypography.body(
                            size: 14.5,
                            weight: FontWeight.w800,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  InputDecoration _inputDeco(String hint) => InputDecoration(
        hintText: hint,
        filled: true,
        fillColor: Colors.white,
        isDense: true,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.blushBorder),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.blushBorder),
        ),
      );
}
