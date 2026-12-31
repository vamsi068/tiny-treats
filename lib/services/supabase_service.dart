import 'dart:convert';
import 'package:http/http.dart' as http;

import '../config/supabase_config.dart';
import '../models/tiny_treats_models.dart';

class SupabaseApiException implements Exception {
  const SupabaseApiException(this.message, {this.statusCode, this.details});

  final String message;
  final int? statusCode;
  final String? details;

  @override
  String toString() =>
      'SupabaseApiException($statusCode): $message${details != null ? ' — $details' : ''}';
}

class SupabaseService {
  SupabaseService({http.Client? client}) : _client = client ?? http.Client();

  final http.Client _client;

  Uri _buildUri(String table, [Map<String, String>? queryParameters]) {
    final base = SupabaseConfig.restBaseUrl.endsWith('/')
        ? SupabaseConfig.restBaseUrl.substring(
            0,
            SupabaseConfig.restBaseUrl.length - 1,
          )
        : SupabaseConfig.restBaseUrl;
    return Uri.parse('$base/$table').replace(queryParameters: queryParameters);
  }

  Future<List<Map<String, dynamic>>> _getList(
    String table, {
    String? order,
    String select = '*',
    int? limit,
  }) async {
    final params = <String, String>{'select': select};
    if (order != null) params['order'] = order;
    if (limit != null) params['limit'] = '$limit';

    final response = await _client.get(
      _buildUri(table, params),
      headers: SupabaseConfig.headers,
    );

    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw SupabaseApiException(
        'Failed to load "$table" from Supabase',
        statusCode: response.statusCode,
        details: response.body,
      );
    }

    final decoded = jsonDecode(response.body);
    if (decoded is! List) {
      throw SupabaseApiException('Unexpected payload for "$table"');
    }
    return decoded.cast<Map<String, dynamic>>();
  }

  /// Fetches the entire storefront state in parallel from Supabase REST API.
  Future<TinyTreatsData> fetchStorefrontData() async {
    final results = await Future.wait<List<Map<String, dynamic>>>([
      _getList('site_settings', order: 'id.asc', limit: 1),
      _getList('page_heroes', order: 'id.asc'),
      _getList('trust_badges', order: 'display_order.asc'),
      _getList('menu_categories', order: 'display_order.asc'),
      _getList('menu_items', order: 'display_order.asc'),
      _getList('combos', order: 'display_order.asc'),
      _getList('play_showcase', order: 'display_order.asc'),
      _getList('about_story', order: 'id.asc', limit: 1),
      _getList('about_values', order: 'display_order.asc'),
      _getList('cafe_stats', order: 'display_order.asc'),
      _getList('gallery_photos', order: 'display_order.asc'),
      _getList('gallery_photo_likes', select: 'photo_id'),
      _getList('contact_cards', order: 'display_order.asc'),
    ]);

    if (results[0].isEmpty) {
      throw const SupabaseApiException(
        'site_settings table is empty. Run supabase/tiny_treats_schema.sql in your Supabase SQL Editor.',
      );
    }
    if (results[7].isEmpty) {
      throw const SupabaseApiException(
        'about_story table is empty. Run supabase/tiny_treats_schema.sql in your Supabase SQL Editor.',
      );
    }

    final settings = SiteSettings.fromJson(results[0].first);
    final heroesList = results[1].map(PageHero.fromJson).toList();
    final heroesMap = {for (final h in heroesList) h.pageSlug: h};

    final likeCounts = <int, int>{};
    for (final row in results[11]) {
      final pid = (row['photo_id'] as num).toInt();
      likeCounts[pid] = (likeCounts[pid] ?? 0) + 1;
    }

    return TinyTreatsData(
      settings: settings,
      heroes: heroesMap,
      trustBadges: results[2].map(TrustBadge.fromJson).toList(),
      categories: results[3].map(MenuCategory.fromJson).toList(),
      menuItems: results[4].map(MenuItemModel.fromJson).toList(),
      combos: results[5].map(ComboModel.fromJson).toList(),
      playShowcase: results[6].map(PlayShowcaseItem.fromJson).toList(),
      aboutStory: AboutStory.fromJson(results[7].first),
      aboutValues: results[8].map(AboutValueCard.fromJson).toList(),
      cafeStats: results[9].map(CafeStat.fromJson).toList(),
      galleryPhotos: results[10].map(GalleryPhoto.fromJson).toList(),
      galleryLikeCounts: likeCounts,
      contactCards: results[12].map(ContactCardModel.fromJson).toList(),
    );
  }

  /// Inserts a customer order into Supabase `public.orders`.
  /// Uses `Prefer: return=minimal` so public clients only need INSERT permission
  /// and customer phone numbers are never publicly readable via SELECT.
  Future<void> submitOrder({
    required String customerName,
    required String customerPhone,
    int? menuItemId,
    required String itemName,
    required int quantity,
    required List<Map<String, dynamic>> orderItems,
    String? note,
    required double totalAmount,
    String source = 'visit_us_form',
  }) async {
    final headers = Map<String, String>.from(SupabaseConfig.headers)
      ..['Prefer'] = 'return=minimal';

    final response = await _client.post(
      _buildUri('orders'),
      headers: headers,
      body: jsonEncode({
        'customer_name': customerName.trim(),
        'customer_phone': customerPhone.trim(),
        'menu_item_id': menuItemId,
        'item_name': itemName,
        'quantity': quantity,
        'order_items': orderItems,
        'note': (note != null && note.trim().isNotEmpty) ? note.trim() : null,
        'total_amount': totalAmount,
        'source': source,
      }),
    );

    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw SupabaseApiException(
        'Could not save your order to Supabase',
        statusCode: response.statusCode,
        details: response.body,
      );
    }
  }

  /// Records a like on a gallery photo in Supabase `public.gallery_photo_likes`.
  Future<void> likeGalleryPhoto(int photoId) async {
    final headers = Map<String, String>.from(SupabaseConfig.headers)
      ..['Prefer'] = 'return=minimal';

    final response = await _client.post(
      _buildUri('gallery_photo_likes'),
      headers: headers,
      body: jsonEncode({'photo_id': photoId}),
    );

    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw SupabaseApiException(
        'Failed to record photo like',
        statusCode: response.statusCode,
        details: response.body,
      );
    }
  }
}
