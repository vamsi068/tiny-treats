import 'package:material_ui/material_ui.dart';

import '../models/tiny_treats_models.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/decorative_painters.dart';
import '../widgets/live_location_map.dart';
import '../widgets/site_shell.dart';

class VisitUsPage extends StatefulWidget {
  const VisitUsPage({super.key, required this.state, required this.data});

  final AppState state;
  final TinyTreatsData data;

  @override
  State<VisitUsPage> createState() => _VisitUsPageState();
}

class _VisitUsPageState extends State<VisitUsPage> {
  final _nameCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _noteCtrl = TextEditingController();

  late int _selectedItemId;
  int _quantity = 1;
  int _mapZoom = 16;
  bool _submitting = false;
  String? _statusMessage;
  bool _isError = false;

  @override
  void initState() {
    super.initState();
    _selectedItemId = widget.data.menuItems.first.id;
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _phoneCtrl.dispose();
    _noteCtrl.dispose();
    super.dispose();
  }

  MenuItemModel get _selectedItem => widget.data.menuItems.firstWhere(
        (m) => m.id == _selectedItemId,
        orElse: () => widget.data.menuItems.first,
      );

  Future<void> _submitOrder() async {
    final name = _nameCtrl.text.trim();
    final phone = _phoneCtrl.text.trim();

    if (name.length < 2) {
      setState(() {
        _isError = true;
        _statusMessage = 'Please enter your name.';
      });
      return;
    }
    if (phone.length < 8) {
      setState(() {
        _isError = true;
        _statusMessage = 'Please enter a valid phone number.';
      });
      return;
    }

    setState(() {
      _submitting = true;
      _statusMessage = null;
      _isError = false;
    });

    final item = _selectedItem;
    final settings = widget.data.settings;
    final total = item.price * _quantity;

    try {
      await widget.state.submitSingleOrder(
        customerName: name,
        customerPhone: phone,
        item: item,
        quantity: _quantity,
        note: _noteCtrl.text,
      );

      if (!mounted) return;
      setState(() {
        _isError = false;
        _statusMessage =
            'Order saved! Redirecting to WhatsApp confirmation...';
      });

      final totalStr = formatPrice(total, settings.currencySymbol);
      final noteStr = _noteCtrl.text.trim().isNotEmpty
          ? '\nNote: ${_noteCtrl.text.trim()}'
          : '';
      final msg = Uri.encodeComponent(
        'Hi ${settings.brandName}! I would like to place an order:\n'
        'Name: $name\n'
        'Phone: $phone\n'
        'Item: ${item.name} x$_quantity\n'
        'Total (approx.): $totalStr$noteStr',
      );

      await launchExternalUrl(
        context,
        'https://wa.me/${settings.whatsappNumber}?text=$msg',
      );
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isError = true;
        _statusMessage = 'Could not save order: $e';
      });
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final hero = widget.data.heroes['visit_us'];
    final settings = widget.data.settings;

    return Column(
      children: [
        if (hero != null) _buildHero(context, hero, settings),
        _buildMapAndOrderRow(context, settings),
        _buildContactCardsRow(context, settings),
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
                        Expanded(flex: 11, child: _heroLeft(hero)),
                        const SizedBox(width: 24),
                        Expanded(
                          flex: 11,
                          child: _heroRight(hero, settings),
                        ),
                      ],
                    )
                  : Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _heroLeft(hero),
                        const SizedBox(height: 22),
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
            size: 46,
            color: AppColors.cocoaDark,
            height: 1.05,
          ),
        ),
        ScriptAccentText(
          text: hero.titleAccent1,
          fontSize: 48,
        ),
        const SizedBox(height: 6),
        if (hero.titleLine2 != null)
          Wrap(
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 8,
            children: [
              Text(
                hero.titleLine2!,
                style: AppTypography.display(
                  size: 36,
                  color: AppColors.cocoaDark,
                  height: 1.1,
                ),
              ),
              if (hero.titleAccent2 != null)
                ScriptAccentText(
                  text: hero.titleAccent2!,
                  fontSize: 38,
                ),
            ],
          ),
        const SizedBox(height: 12),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 460),
          child: Text(
            hero.subtitle,
            style: AppTypography.body(size: 14.5, color: AppColors.cocoaMid),
          ),
        ),
        const SizedBox(height: 16),
        Wrap(
          spacing: 16,
          runSpacing: 8,
          children: [
            for (final b in widget.data.trustBadges)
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
      height: 300,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned.fill(
            left: 36,
            right: 26,
            top: 8,
            bottom: 14,
            child: Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: Colors.white, width: 6),
                boxShadow: AppColors.floatingShadow,
              ),
              child: SmartImage(
                url: hero.heroImageUrl,
                borderRadius: BorderRadius.circular(18),
              ),
            ),
          ),
          if (hero.stickerLines.isNotEmpty)
            Positioned(
              right: 0,
              top: 24,
              child: ScallopedStickerBadge(
                lines: hero.stickerLines,
                mascotUrl: settings.mascotImageUrl,
              ),
            ),
          if (hero.reviewQuote != null)
            Positioned(
              left: 0,
              bottom: 0,
              child: FloatingReviewCard(
                quote: hero.reviewQuote!,
                stars: hero.reviewStars,
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildMapAndOrderRow(BuildContext context, SiteSettings settings) {
    final width = MediaQuery.sizeOf(context).width;
    final isWide = width >= 980;

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 1320),
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: isWide ? 36 : 18,
            vertical: 14,
          ),
          child: isWide
              ? Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(flex: 12, child: _findUsMapCard(context, settings)),
                    const SizedBox(width: 22),
                    Expanded(flex: 10, child: _placeOrderCard(settings)),
                  ],
                )
              : Column(
                  children: [
                    _findUsMapCard(context, settings),
                    const SizedBox(height: 20),
                    _placeOrderCard(settings),
                  ],
                ),
        ),
      ),
    );
  }

  Widget _findUsMapCard(BuildContext context, SiteSettings settings) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: AppColors.blushBorder),
        boxShadow: AppColors.softCardShadow,
      ),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 16, 18, 12),
            child: Row(
              children: [
                Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    color: AppColors.blushLight,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.location_on_rounded,
                    color: AppColors.crimsonPrimary,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Find Us Here',
                        style: AppTypography.display(size: 19),
                      ),
                      Text(
                        settings.addressShort,
                        style: AppTypography.body(
                          size: 12,
                          color: AppColors.cocoaMuted,
                        ),
                      ),
                    ],
                  ),
                ),
                OutlinedButton.icon(
                  onPressed: () => launchExternalUrl(context, settings.mapsUrl),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.crimsonPrimary,
                    side: const BorderSide(color: AppColors.crimsonPrimary),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(999),
                    ),
                  ),
                  icon: const Icon(Icons.north_east_rounded, size: 15),
                  label: Text(
                    'Get Directions',
                    style: AppTypography.body(
                      size: 12.5,
                      weight: FontWeight.w800,
                      color: AppColors.crimsonPrimary,
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Real Live Interactive Map pinned to Supabase coordinates (16.499246, 80.669801)
          SizedBox(
            height: 310,
            width: double.infinity,
            child: Stack(
              children: [
                Positioned.fill(
                  child: LiveLocationMap(
                    latitude: settings.latitude,
                    longitude: settings.longitude,
                    brandName: settings.brandName,
                    tagline: settings.footerTagline,
                    mascotImageUrl: settings.mascotImageUrl,
                    zoom: _mapZoom,
                  ),
                ),
                // Quick zoom & recenter controls top-right
                Positioned(
                  right: 12,
                  top: 12,
                  child: Column(
                    children: [
                      _mapControlBtn(Icons.add_rounded, () {
                        setState(() => _mapZoom = (_mapZoom + 1).clamp(13, 19));
                      }),
                      const SizedBox(height: 6),
                      _mapControlBtn(Icons.remove_rounded, () {
                        setState(() => _mapZoom = (_mapZoom - 1).clamp(13, 19));
                      }),
                      const SizedBox(height: 6),
                      _mapControlBtn(Icons.my_location_rounded, () {
                        setState(() => _mapZoom = 16);
                      }),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // Bottom 3 mini details row
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            child: Wrap(
              spacing: 24,
              runSpacing: 12,
              alignment: WrapAlignment.spaceBetween,
              children: [
                _miniMapInfo(
                  Icons.access_time_rounded,
                  settings.openingHoursLabel,
                  settings.openingHoursShort,
                ),
                _miniMapInfo(
                  Icons.location_on_rounded,
                  settings.city,
                  settings.addressShort,
                ),
                _miniMapInfo(
                  Icons.call_rounded,
                  'Call Us',
                  settings.primaryPhone,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _mapControlBtn(IconData icon, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Container(
        width: 34,
        height: 34,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(10),
          boxShadow: AppColors.softCardShadow,
        ),
        child: Icon(icon, size: 18, color: AppColors.cocoaDark),
      ),
    );
  }

  Widget _miniMapInfo(IconData icon, String title, String subtitle) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 22, color: AppColors.crimsonPrimary),
        const SizedBox(width: 8),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: AppTypography.body(
                size: 12.5,
                weight: FontWeight.w800,
                color: AppColors.cocoaDark,
              ),
            ),
            Text(
              subtitle,
              style: AppTypography.body(
                size: 11.5,
                color: AppColors.cocoaMuted,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _placeOrderCard(SiteSettings settings) {
    final item = _selectedItem;
    final total = item.price * _quantity;

    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: AppColors.blushBorder),
        boxShadow: AppColors.softCardShadow,
      ),
      child: Stack(
        children: [
          // Sleek top-right glossy strawberry drip accent
          const Positioned(
            top: 0,
            right: 0,
            width: 240,
            height: 82,
            child: CustomPaint(
              painter: OrderCardDripPainter(),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(22),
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
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            settings.orderCardTitle,
                            style: AppTypography.display(size: 21),
                          ),
                          Text(
                            settings.orderCardSubtitle,
                            style: AppTypography.body(
                              size: 12.5,
                              color: AppColors.cocoaMuted,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const Icon(
                      Icons.favorite_rounded,
                      color: Color(0xFFF29A9A),
                      size: 20,
                    ),
                  ],
                ),
                const SizedBox(height: 18),

                // Name + Phone row
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _fieldLabel('Your Name *'),
                          TextField(
                            controller: _nameCtrl,
                            decoration: _fieldDeco(
                              'e.g. Priya Sharma',
                              Icons.person_outline_rounded,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _fieldLabel('Phone Number *'),
                          TextField(
                            controller: _phoneCtrl,
                            keyboardType: TextInputType.phone,
                            decoration: _fieldDeco(
                              'e.g. 63056 17779',
                              Icons.call_outlined,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),

                // Select Item + Quantity row
                Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Expanded(
                      flex: 15,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _fieldLabel('Select Item *'),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10),
                            decoration: BoxDecoration(
                              color: AppColors.creamSoft,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: AppColors.blushBorder),
                            ),
                            child: DropdownButtonHideUnderline(
                              child: DropdownButton<int>(
                                isExpanded: true,
                                value: _selectedItemId,
                                items: [
                                  for (final m in widget.data.menuItems)
                                    DropdownMenuItem<int>(
                                      value: m.id,
                                      child: Row(
                                        children: [
                                          SmartImage(
                                            url: m.imageUrl,
                                            width: 26,
                                            height: 26,
                                            borderRadius:
                                                BorderRadius.circular(6),
                                          ),
                                          const SizedBox(width: 8),
                                          Expanded(
                                            child: Text(
                                              m.name,
                                              overflow: TextOverflow.ellipsis,
                                              style: AppTypography.body(
                                                size: 13,
                                                weight: FontWeight.w700,
                                                color: AppColors.cocoaDark,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                ],
                                onChanged: (val) {
                                  if (val != null) {
                                    setState(() => _selectedItemId = val);
                                  }
                                },
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _fieldLabel('Quantity'),
                        Container(
                          height: 48,
                          decoration: BoxDecoration(
                            color: AppColors.creamSoft,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: AppColors.blushBorder),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              IconButton(
                                visualDensity: VisualDensity.compact,
                                icon: const Icon(Icons.remove_rounded, size: 18),
                                onPressed: _quantity > 1
                                    ? () => setState(() => _quantity--)
                                    : null,
                              ),
                              Text(
                                '$_quantity',
                                style: AppTypography.body(
                                  size: 14,
                                  weight: FontWeight.w900,
                                  color: AppColors.cocoaDark,
                                ),
                              ),
                              IconButton(
                                visualDensity: VisualDensity.compact,
                                icon: const Icon(Icons.add_rounded, size: 18),
                                onPressed: _quantity < 20
                                    ? () => setState(() => _quantity++)
                                    : null,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 14),

                // Optional Note
                _fieldLabel('Add a Note (optional)'),
                TextField(
                  controller: _noteCtrl,
                  decoration: _fieldDeco(
                    'Any special request? Extra toppings, less sweet...',
                    null,
                  ),
                ),
                const SizedBox(height: 16),

                // Total box
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 12,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.blushLight,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Row(
                    children: [
                      RichText(
                        text: TextSpan(
                          children: [
                            TextSpan(
                              text: 'Total ',
                              style: AppTypography.display(
                                size: 16,
                                color: AppColors.cocoaDark,
                              ),
                            ),
                            TextSpan(
                              text: '(approx.)',
                              style: AppTypography.body(
                                size: 12.5,
                                color: AppColors.cocoaMuted,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const Spacer(),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            formatPrice(total, settings.currencySymbol),
                            style: AppTypography.display(
                              size: 24,
                              color: AppColors.crimsonPrimary,
                              height: 1.0,
                            ),
                          ),
                          Text(
                            settings.orderPaymentNote,
                            style: AppTypography.body(
                              size: 10.5,
                              color: AppColors.cocoaMuted,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                if (_statusMessage != null) ...[
                  const SizedBox(height: 10),
                  Text(
                    _statusMessage!,
                    style: AppTypography.body(
                      size: 12.5,
                      weight: FontWeight.w700,
                      color: _isError
                          ? AppColors.crimsonPrimary
                          : AppColors.whatsappGreen,
                    ),
                  ),
                ],
                const SizedBox(height: 14),

                // WhatsApp Order Button (wrapped in Material so Ink gradient paints cleanly above white card)
                SizedBox(
                  width: double.infinity,
                  child: Material(
                    color: Colors.transparent,
                    borderRadius: BorderRadius.circular(14),
                    child: InkWell(
                      onTap: _submitting ? null : _submitOrder,
                      borderRadius: BorderRadius.circular(14),
                      child: Ink(
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        decoration: BoxDecoration(
                          gradient: AppColors.whatsappGradient,
                          borderRadius: BorderRadius.circular(14),
                          boxShadow: [
                            BoxShadow(
                              color: AppColors.whatsappGreen
                                  .withValues(alpha: 0.34),
                              blurRadius: 12,
                              offset: const Offset(0, 5),
                            ),
                          ],
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            if (_submitting)
                              const SizedBox(
                                width: 18,
                                height: 18,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: Colors.white,
                                ),
                              )
                            else
                              const Icon(
                                Icons.chat_rounded,
                                color: Colors.white,
                                size: 20,
                              ),
                            const SizedBox(width: 10),
                            Text(
                              settings.orderWhatsappCta,
                              style: AppTypography.display(
                                size: 16,
                                color: Colors.white,
                              ),
                            ),
                            const SizedBox(width: 8),
                            const Icon(
                              Icons.arrow_forward_rounded,
                              color: Colors.white,
                              size: 18,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                Center(
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.favorite_border_rounded,
                        size: 13,
                        color: AppColors.cocoaMuted,
                      ),
                      const SizedBox(width: 5),
                      Text(
                        settings.orderSecurityNote,
                        style: AppTypography.body(
                          size: 11.5,
                          color: AppColors.cocoaMuted,
                        ),
                      ),
                      const SizedBox(width: 5),
                      const Icon(
                        Icons.lock_outline_rounded,
                        size: 13,
                        color: AppColors.cocoaMuted,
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
  }

  Widget _fieldLabel(String label) => Padding(
        padding: const EdgeInsets.only(bottom: 5),
        child: Text(
          label,
          style: AppTypography.body(
            size: 12.5,
            weight: FontWeight.w800,
            color: AppColors.cocoaDark,
          ),
        ),
      );

  InputDecoration _fieldDeco(String hint, IconData? icon) => InputDecoration(
        hintText: hint,
        hintStyle: AppTypography.body(size: 13, color: AppColors.cocoaMuted),
        prefixIcon: icon != null
            ? Icon(icon, size: 18, color: AppColors.cocoaMuted)
            : null,
        filled: true,
        fillColor: AppColors.creamSoft,
        isDense: true,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.blushBorder),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.blushBorder),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.crimsonPrimary),
        ),
      );

  Widget _buildContactCardsRow(BuildContext context, SiteSettings settings) {
    final width = MediaQuery.sizeOf(context).width;
    final isWide = width >= 1020;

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
              final cols = isWide ? 4 : (width >= 600 ? 2 : 1);
              const gap = 14.0;
              final itemW = (constraints.maxWidth - gap * (cols - 1)) / cols;
              return Wrap(
                spacing: gap,
                runSpacing: gap,
                children: [
                  for (final card in widget.data.contactCards)
                    SizedBox(
                      width: itemW,
                      child: Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: AppColors.blushBorder),
                          boxShadow: AppColors.softCardShadow,
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              width: 44,
                              height: 44,
                              decoration: BoxDecoration(
                                color: AppColors.blushLight,
                                shape: BoxShape.circle,
                              ),
                              child: Icon(
                                mapIconKey(card.iconKey),
                                color: AppColors.crimsonPrimary,
                                size: 22,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    card.title,
                                    style: AppTypography.display(size: 16),
                                  ),
                                  const SizedBox(height: 3),
                                  Text(
                                    card.line1,
                                    style: AppTypography.body(
                                      size: 12,
                                      weight: FontWeight.w700,
                                      color: AppColors.cocoaMid,
                                    ),
                                  ),
                                  if (card.line2 != null)
                                    Text(
                                      card.line2!,
                                      style: AppTypography.body(
                                        size: 12,
                                        color: AppColors.cocoaMid,
                                      ),
                                    ),
                                  const SizedBox(height: 6),
                                  if (card.statusBadge != null)
                                    Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        const CircleAvatar(
                                          radius: 4,
                                          backgroundColor: AppColors.openGreen,
                                        ),
                                        const SizedBox(width: 6),
                                        Text(
                                          card.statusBadge!,
                                          style: AppTypography.body(
                                            size: 12,
                                            weight: FontWeight.w800,
                                            color: AppColors.openGreen,
                                          ),
                                        ),
                                      ],
                                    )
                                  else if (card.actionType == 'socials')
                                    Row(
                                      children: [
                                        _smallSocial(
                                          Icons.camera_alt_rounded,
                                          () => launchExternalUrl(
                                              context, settings.instagramUrl),
                                        ),
                                        const SizedBox(width: 8),
                                        _smallSocial(
                                          Icons.facebook_rounded,
                                          () => launchExternalUrl(
                                              context, settings.facebookUrl),
                                        ),
                                        const SizedBox(width: 8),
                                        _smallSocial(
                                          Icons.chat_rounded,
                                          () => launchExternalUrl(
                                            context,
                                            'https://wa.me/${settings.whatsappNumber}',
                                          ),
                                        ),
                                      ],
                                    )
                                  else if (card.actionLabel != null &&
                                      card.actionValue != null)
                                    InkWell(
                                      onTap: () => launchExternalUrl(
                                          context, card.actionValue!),
                                      child: Text(
                                        '${card.actionLabel!} →',
                                        style: AppTypography.body(
                                          size: 12.5,
                                          weight: FontWeight.w800,
                                          color: AppColors.crimsonPrimary,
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
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _smallSocial(IconData icon, VoidCallback onTap) => InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(999),
        child: Container(
          width: 26,
          height: 26,
          decoration: const BoxDecoration(
            color: AppColors.crimsonPrimary,
            shape: BoxShape.circle,
          ),
          child: Icon(icon, size: 14, color: Colors.white),
        ),
      );
}
