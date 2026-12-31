class SiteSettings {
  const SiteSettings({
    required this.id,
    required this.brandName,
    required this.brandFirst,
    required this.brandSecond,
    required this.brandTagline,
    required this.footerTagline,
    required this.city,
    required this.addressShort,
    required this.addressFull,
    required this.openingHoursLabel,
    required this.openingHoursShort,
    required this.openingHoursDetailed,
    required this.isOpenNow,
    required this.primaryPhone,
    required this.secondaryPhone,
    required this.whatsappNumber,
    required this.instagramHandle,
    required this.instagramHandleAlt,
    required this.instagramHashtag,
    required this.instagramCta,
    required this.facebookUrl,
    required this.instagramUrl,
    required this.mapsUrl,
    required this.latitude,
    required this.longitude,
    required this.currencySymbol,
    required this.mascotImageUrl,
    required this.orderCtaLabel,
    required this.footerFindTitle,
    required this.footerFindSubtitle,
    required this.bestsellersEyebrow,
    required this.bestsellersTitle,
    required this.bestsellersSubtitle,
    required this.savouryTitle,
    required this.savourySubtitle,
    required this.savouryPill,
    required this.menuMetaNote,
    required this.playSectionTitle,
    required this.playSectionSubtitle,
    required this.aboutQuoteLine1,
    required this.aboutQuoteLine2,
    required this.aboutQuoteSubtext,
    required this.aboutQuoteImageUrl,
    required this.galleryStripText,
    required this.galleryStripCta,
    required this.galleryStripImageUrl,
    required this.orderCardTitle,
    required this.orderCardSubtitle,
    required this.orderPaymentNote,
    required this.orderWhatsappCta,
    required this.orderSecurityNote,
    required this.developedByLabel,
    required this.developedByName,
  });

  final int id;
  final String brandName;
  final String brandFirst;
  final String brandSecond;
  final String brandTagline;
  final String footerTagline;
  final String city;
  final String addressShort;
  final String addressFull;
  final String openingHoursLabel;
  final String openingHoursShort;
  final String openingHoursDetailed;
  final bool isOpenNow;
  final String primaryPhone;
  final String secondaryPhone;
  final String whatsappNumber;
  final String instagramHandle;
  final String instagramHandleAlt;
  final String instagramHashtag;
  final String instagramCta;
  final String facebookUrl;
  final String instagramUrl;
  final String mapsUrl;
  final double latitude;
  final double longitude;
  final String currencySymbol;
  final String mascotImageUrl;
  final String orderCtaLabel;
  final String footerFindTitle;
  final String footerFindSubtitle;
  final String bestsellersEyebrow;
  final String bestsellersTitle;
  final String bestsellersSubtitle;
  final String savouryTitle;
  final String savourySubtitle;
  final String savouryPill;
  final String menuMetaNote;
  final String playSectionTitle;
  final String playSectionSubtitle;
  final String aboutQuoteLine1;
  final String aboutQuoteLine2;
  final String aboutQuoteSubtext;
  final String aboutQuoteImageUrl;
  final String galleryStripText;
  final String galleryStripCta;
  final String galleryStripImageUrl;
  final String orderCardTitle;
  final String orderCardSubtitle;
  final String orderPaymentNote;
  final String orderWhatsappCta;
  final String orderSecurityNote;
  final String developedByLabel;
  final String developedByName;

  factory SiteSettings.fromJson(Map<String, dynamic> j) => SiteSettings(
        id: (j['id'] as num).toInt(),
        brandName: j['brand_name'] as String,
        brandFirst: j['brand_first'] as String,
        brandSecond: j['brand_second'] as String,
        brandTagline: j['brand_tagline'] as String,
        footerTagline: j['footer_tagline'] as String,
        city: j['city'] as String,
        addressShort: j['address_short'] as String,
        addressFull: j['address_full'] as String,
        openingHoursLabel: j['opening_hours_label'] as String,
        openingHoursShort: j['opening_hours_short'] as String,
        openingHoursDetailed: j['opening_hours_detailed'] as String,
        isOpenNow: j['is_open_now'] as bool? ?? true,
        primaryPhone: j['primary_phone'] as String,
        secondaryPhone: j['secondary_phone'] as String,
        whatsappNumber: j['whatsapp_number'] as String,
        instagramHandle: j['instagram_handle'] as String,
        instagramHandleAlt: j['instagram_handle_alt'] as String,
        instagramHashtag: j['instagram_hashtag'] as String,
        instagramCta: j['instagram_cta'] as String,
        facebookUrl: j['facebook_url'] as String,
        instagramUrl: j['instagram_url'] as String,
        mapsUrl: j['maps_url'] as String,
        latitude: (j['latitude'] as num).toDouble(),
        longitude: (j['longitude'] as num).toDouble(),
        currencySymbol: j['currency_symbol'] as String? ?? '₹',
        mascotImageUrl: j['mascot_image_url'] as String,
        orderCtaLabel: j['order_cta_label'] as String,
        footerFindTitle: j['footer_find_title'] as String,
        footerFindSubtitle: j['footer_find_subtitle'] as String,
        bestsellersEyebrow: j['bestsellers_eyebrow'] as String,
        bestsellersTitle: j['bestsellers_title'] as String,
        bestsellersSubtitle: j['bestsellers_subtitle'] as String,
        savouryTitle: j['savoury_title'] as String,
        savourySubtitle: j['savoury_subtitle'] as String,
        savouryPill: j['savoury_pill'] as String,
        menuMetaNote: j['menu_meta_note'] as String,
        playSectionTitle: j['play_section_title'] as String,
        playSectionSubtitle: j['play_section_subtitle'] as String,
        aboutQuoteLine1: j['about_quote_line1'] as String,
        aboutQuoteLine2: j['about_quote_line2'] as String,
        aboutQuoteSubtext: j['about_quote_subtext'] as String,
        aboutQuoteImageUrl: j['about_quote_image_url'] as String,
        galleryStripText: j['gallery_strip_text'] as String,
        galleryStripCta: j['gallery_strip_cta'] as String,
        galleryStripImageUrl: j['gallery_strip_image_url'] as String,
        orderCardTitle: j['order_card_title'] as String,
        orderCardSubtitle: j['order_card_subtitle'] as String,
        orderPaymentNote: j['order_payment_note'] as String,
        orderWhatsappCta: j['order_whatsapp_cta'] as String,
        orderSecurityNote: j['order_security_note'] as String,
        developedByLabel: j['developed_by_label'] as String? ?? 'Developed by',
        developedByName:
            j['developed_by_name'] as String? ?? 'Thirumani IT Solutions',
      );
}

class PageHero {
  const PageHero({
    required this.id,
    required this.pageSlug,
    required this.pillBadge,
    required this.titleLine1,
    required this.titleAccent1,
    this.titleLine2,
    this.titleAccent2,
    required this.subtitle,
    this.primaryCtaLabel,
    this.primaryCtaTarget,
    this.secondaryCtaLabel,
    this.secondaryCtaTarget,
    required this.stickerLines,
    this.calloutTitle,
    this.calloutSubtitle,
    this.reviewQuote,
    required this.reviewStars,
    required this.heroImageUrl,
    this.secondaryImageUrl,
  });

  final int id;
  final String pageSlug;
  final String pillBadge;
  final String titleLine1;
  final String titleAccent1;
  final String? titleLine2;
  final String? titleAccent2;
  final String subtitle;
  final String? primaryCtaLabel;
  final String? primaryCtaTarget;
  final String? secondaryCtaLabel;
  final String? secondaryCtaTarget;
  final List<String> stickerLines;
  final String? calloutTitle;
  final String? calloutSubtitle;
  final String? reviewQuote;
  final int reviewStars;
  final String heroImageUrl;
  final String? secondaryImageUrl;

  factory PageHero.fromJson(Map<String, dynamic> j) => PageHero(
        id: (j['id'] as num).toInt(),
        pageSlug: j['page_slug'] as String,
        pillBadge: j['pill_badge'] as String,
        titleLine1: j['title_line1'] as String,
        titleAccent1: j['title_accent1'] as String,
        titleLine2: j['title_line2'] as String?,
        titleAccent2: j['title_accent2'] as String?,
        subtitle: j['subtitle'] as String,
        primaryCtaLabel: j['primary_cta_label'] as String?,
        primaryCtaTarget: j['primary_cta_target'] as String?,
        secondaryCtaLabel: j['secondary_cta_label'] as String?,
        secondaryCtaTarget: j['secondary_cta_target'] as String?,
        stickerLines: (j['sticker_lines'] as List<dynamic>? ?? [])
            .map((e) => e.toString())
            .toList(),
        calloutTitle: j['callout_title'] as String?,
        calloutSubtitle: j['callout_subtitle'] as String?,
        reviewQuote: j['review_quote'] as String?,
        reviewStars: (j['review_stars'] as num?)?.toInt() ?? 5,
        heroImageUrl: j['hero_image_url'] as String,
        secondaryImageUrl: j['secondary_image_url'] as String?,
      );
}

class TrustBadge {
  const TrustBadge({
    required this.id,
    required this.iconKey,
    required this.label,
    required this.displayOrder,
  });

  final int id;
  final String iconKey;
  final String label;
  final int displayOrder;

  factory TrustBadge.fromJson(Map<String, dynamic> j) => TrustBadge(
        id: (j['id'] as num).toInt(),
        iconKey: j['icon_key'] as String,
        label: j['label'] as String,
        displayOrder: (j['display_order'] as num?)?.toInt() ?? 0,
      );
}

class MenuCategory {
  const MenuCategory({
    required this.id,
    required this.slug,
    required this.name,
    required this.shortName,
    required this.subtitle,
    required this.iconKey,
    required this.section,
    required this.imageUrl,
    required this.showOnHomeStrip,
    required this.displayOrder,
  });

  final int id;
  final String slug;
  final String name;
  final String shortName;
  final String subtitle;
  final String iconKey;
  final String section;
  final String imageUrl;
  final bool showOnHomeStrip;
  final int displayOrder;

  factory MenuCategory.fromJson(Map<String, dynamic> j) => MenuCategory(
        id: (j['id'] as num).toInt(),
        slug: j['slug'] as String,
        name: j['name'] as String,
        shortName: j['short_name'] as String,
        subtitle: j['subtitle'] as String,
        iconKey: j['icon_key'] as String,
        section: j['section'] as String,
        imageUrl: j['image_url'] as String,
        showOnHomeStrip: j['show_on_home_strip'] as bool? ?? false,
        displayOrder: (j['display_order'] as num?)?.toInt() ?? 0,
      );
}

class MenuItemModel {
  const MenuItemModel({
    required this.id,
    required this.categoryId,
    required this.slug,
    required this.name,
    required this.description,
    required this.price,
    required this.rating,
    this.badgeText,
    this.badgeStyle,
    required this.imageUrl,
    required this.isBestseller,
    required this.isFeaturedMenu,
    required this.isSavoury,
    required this.isDefaultFavorite,
    required this.displayOrder,
  });

  final int id;
  final int categoryId;
  final String slug;
  final String name;
  final String description;
  final double price;
  final double rating;
  final String? badgeText;
  final String? badgeStyle;
  final String imageUrl;
  final bool isBestseller;
  final bool isFeaturedMenu;
  final bool isSavoury;
  final bool isDefaultFavorite;
  final int displayOrder;

  factory MenuItemModel.fromJson(Map<String, dynamic> j) => MenuItemModel(
        id: (j['id'] as num).toInt(),
        categoryId: (j['category_id'] as num).toInt(),
        slug: j['slug'] as String,
        name: j['name'] as String,
        description: j['description'] as String,
        price: (j['price'] as num).toDouble(),
        rating: (j['rating'] as num?)?.toDouble() ?? 4.8,
        badgeText: j['badge_text'] as String?,
        badgeStyle: j['badge_style'] as String?,
        imageUrl: j['image_url'] as String,
        isBestseller: j['is_bestseller'] as bool? ?? false,
        isFeaturedMenu: j['is_featured_menu'] as bool? ?? true,
        isSavoury: j['is_savoury'] as bool? ?? false,
        isDefaultFavorite: j['is_default_favorite'] as bool? ?? false,
        displayOrder: (j['display_order'] as num?)?.toInt() ?? 0,
      );
}

class ComboModel {
  const ComboModel({
    required this.id,
    required this.slug,
    required this.eyebrow,
    required this.title,
    required this.description,
    required this.price,
    required this.ctaLabel,
    required this.ratingText,
    required this.ratingSubtext,
    required this.imageUrl,
    required this.displayOrder,
  });

  final int id;
  final String slug;
  final String eyebrow;
  final String title;
  final String description;
  final double price;
  final String ctaLabel;
  final String ratingText;
  final String ratingSubtext;
  final String imageUrl;
  final int displayOrder;

  factory ComboModel.fromJson(Map<String, dynamic> j) => ComboModel(
        id: (j['id'] as num).toInt(),
        slug: j['slug'] as String,
        eyebrow: j['eyebrow'] as String,
        title: j['title'] as String,
        description: j['description'] as String,
        price: (j['price'] as num).toDouble(),
        ctaLabel: j['cta_label'] as String,
        ratingText: j['rating_text'] as String,
        ratingSubtext: j['rating_subtext'] as String,
        imageUrl: j['image_url'] as String,
        displayOrder: (j['display_order'] as num?)?.toInt() ?? 0,
      );
}

class PlayShowcaseItem {
  const PlayShowcaseItem({
    required this.id,
    required this.itemType,
    required this.title,
    this.subtitle,
    this.iconKey,
    this.imageUrl,
    required this.displayOrder,
  });

  final int id;
  final String itemType;
  final String title;
  final String? subtitle;
  final String? iconKey;
  final String? imageUrl;
  final int displayOrder;

  factory PlayShowcaseItem.fromJson(Map<String, dynamic> j) => PlayShowcaseItem(
        id: (j['id'] as num).toInt(),
        itemType: j['item_type'] as String,
        title: j['title'] as String,
        subtitle: j['subtitle'] as String?,
        iconKey: j['icon_key'] as String?,
        imageUrl: j['image_url'] as String?,
        displayOrder: (j['display_order'] as num?)?.toInt() ?? 0,
      );
}

class StoryBullet {
  const StoryBullet({required this.icon, required this.text});

  final String icon;
  final String text;

  factory StoryBullet.fromJson(Map<String, dynamic> j) => StoryBullet(
        icon: j['icon'] as String? ?? 'heart',
        text: j['text'] as String? ?? '',
      );
}

class AboutStory {
  const AboutStory({
    required this.id,
    required this.eyebrow,
    required this.titlePrefix,
    required this.titleAccent,
    required this.paragraph1,
    required this.paragraph2,
    required this.bullets,
    required this.signature,
    required this.badgeText,
    required this.primaryImageUrl,
    required this.secondaryImageUrl,
  });

  final int id;
  final String eyebrow;
  final String titlePrefix;
  final String titleAccent;
  final String paragraph1;
  final String paragraph2;
  final List<StoryBullet> bullets;
  final String signature;
  final String badgeText;
  final String primaryImageUrl;
  final String secondaryImageUrl;

  factory AboutStory.fromJson(Map<String, dynamic> j) => AboutStory(
        id: (j['id'] as num).toInt(),
        eyebrow: j['eyebrow'] as String,
        titlePrefix: j['title_prefix'] as String,
        titleAccent: j['title_accent'] as String,
        paragraph1: j['paragraph_1'] as String,
        paragraph2: j['paragraph_2'] as String,
        bullets: (j['bullets'] as List<dynamic>? ?? [])
            .map((e) => StoryBullet.fromJson(e as Map<String, dynamic>))
            .toList(),
        signature: j['signature'] as String,
        badgeText: j['badge_text'] as String,
        primaryImageUrl: j['primary_image_url'] as String,
        secondaryImageUrl: j['secondary_image_url'] as String,
      );
}

class AboutValueCard {
  const AboutValueCard({
    required this.id,
    required this.iconKey,
    required this.title,
    required this.description,
    required this.tags,
    required this.displayOrder,
  });

  final int id;
  final String iconKey;
  final String title;
  final String description;
  final String tags;
  final int displayOrder;

  factory AboutValueCard.fromJson(Map<String, dynamic> j) => AboutValueCard(
        id: (j['id'] as num).toInt(),
        iconKey: j['icon_key'] as String,
        title: j['title'] as String,
        description: j['description'] as String,
        tags: j['tags'] as String,
        displayOrder: (j['display_order'] as num?)?.toInt() ?? 0,
      );
}

class CafeStat {
  const CafeStat({
    required this.id,
    required this.iconKey,
    required this.accentColor,
    required this.valueText,
    required this.labelText,
    required this.displayOrder,
  });

  final int id;
  final String iconKey;
  final String accentColor;
  final String valueText;
  final String labelText;
  final int displayOrder;

  factory CafeStat.fromJson(Map<String, dynamic> j) => CafeStat(
        id: (j['id'] as num).toInt(),
        iconKey: j['icon_key'] as String,
        accentColor: j['accent_color'] as String,
        valueText: j['value_text'] as String,
        labelText: j['label_text'] as String,
        displayOrder: (j['display_order'] as num?)?.toInt() ?? 0,
      );
}

class GalleryPhoto {
  const GalleryPhoto({
    required this.id,
    required this.category,
    required this.caption,
    required this.iconKey,
    required this.imageUrl,
    this.insetImageUrl,
    required this.isFeaturedLarge,
    required this.isInstagram,
    required this.baseLikes,
    required this.displayOrder,
  });

  final int id;
  final String category;
  final String caption;
  final String iconKey;
  final String imageUrl;
  final String? insetImageUrl;
  final bool isFeaturedLarge;
  final bool isInstagram;
  final int baseLikes;
  final int displayOrder;

  factory GalleryPhoto.fromJson(Map<String, dynamic> j) => GalleryPhoto(
        id: (j['id'] as num).toInt(),
        category: j['category'] as String,
        caption: j['caption'] as String,
        iconKey: j['icon_key'] as String,
        imageUrl: j['image_url'] as String,
        insetImageUrl: j['inset_image_url'] as String?,
        isFeaturedLarge: j['is_featured_large'] as bool? ?? false,
        isInstagram: j['is_instagram'] as bool? ?? false,
        baseLikes: (j['base_likes'] as num?)?.toInt() ?? 0,
        displayOrder: (j['display_order'] as num?)?.toInt() ?? 0,
      );
}

class ContactCardModel {
  const ContactCardModel({
    required this.id,
    required this.iconKey,
    required this.title,
    required this.line1,
    this.line2,
    this.statusBadge,
    this.actionLabel,
    required this.actionType,
    this.actionValue,
    required this.displayOrder,
  });

  final int id;
  final String iconKey;
  final String title;
  final String line1;
  final String? line2;
  final String? statusBadge;
  final String? actionLabel;
  final String actionType;
  final String? actionValue;
  final int displayOrder;

  factory ContactCardModel.fromJson(Map<String, dynamic> j) => ContactCardModel(
        id: (j['id'] as num).toInt(),
        iconKey: j['icon_key'] as String,
        title: j['title'] as String,
        line1: j['line_1'] as String,
        line2: j['line_2'] as String?,
        statusBadge: j['status_badge'] as String?,
        actionLabel: j['action_label'] as String?,
        actionType: j['action_type'] as String,
        actionValue: j['action_value'] as String?,
        displayOrder: (j['display_order'] as num?)?.toInt() ?? 0,
      );
}

class CartEntry {
  const CartEntry({
    required this.id,
    required this.name,
    required this.price,
    required this.imageUrl,
    required this.quantity,
    this.menuItemId,
  });

  final String id;
  final int? menuItemId;
  final String name;
  final double price;
  final String imageUrl;
  final int quantity;

  CartEntry copyWith({int? quantity}) => CartEntry(
        id: id,
        menuItemId: menuItemId,
        name: name,
        price: price,
        imageUrl: imageUrl,
        quantity: quantity ?? this.quantity,
      );

  Map<String, dynamic> toOrderJson() => {
        'menu_item_id': menuItemId,
        'name': name,
        'price': price,
        'quantity': quantity,
        'subtotal': price * quantity,
      };
}

class TinyTreatsData {
  const TinyTreatsData({
    required this.settings,
    required this.heroes,
    required this.trustBadges,
    required this.categories,
    required this.menuItems,
    required this.combos,
    required this.playShowcase,
    required this.aboutStory,
    required this.aboutValues,
    required this.cafeStats,
    required this.galleryPhotos,
    required this.galleryLikeCounts,
    required this.contactCards,
  });

  final SiteSettings settings;
  final Map<String, PageHero> heroes;
  final List<TrustBadge> trustBadges;
  final List<MenuCategory> categories;
  final List<MenuItemModel> menuItems;
  final List<ComboModel> combos;
  final List<PlayShowcaseItem> playShowcase;
  final AboutStory aboutStory;
  final List<AboutValueCard> aboutValues;
  final List<CafeStat> cafeStats;
  final List<GalleryPhoto> galleryPhotos;
  final Map<int, int> galleryLikeCounts;
  final List<ContactCardModel> contactCards;
}
