import 'package:flutter/foundation.dart';

import '../models/tiny_treats_models.dart';
import '../services/supabase_service.dart';

enum AppPage {
  home('home', 'Home'),
  menu('menu', 'Menu'),
  about('about', 'About'),
  gallery('gallery', 'Gallery'),
  visitUs('visit_us', 'Visit Us');

  const AppPage(this.slug, this.label);
  final String slug;
  final String label;

  static AppPage fromSlug(String? slug) {
    return AppPage.values.firstWhere(
      (p) => p.slug == slug,
      orElse: () => AppPage.home,
    );
  }
}

class AppState extends ChangeNotifier {
  AppState({SupabaseService? service})
      : _service = service ?? SupabaseService();

  final SupabaseService _service;

  TinyTreatsData? _data;
  bool _isLoading = true;
  String? _errorMessage;

  AppPage _currentPage = AppPage.home;
  String _selectedMenuCategorySlug = 'ice-cream-bowls';
  String _selectedGalleryCategory = 'All';

  final Set<int> _favoriteMenuItemIds = {};
  final Set<int> _likedGalleryPhotoIds = {};
  final Map<int, int> _extraLikes = {};
  final Map<String, CartEntry> _cart = {};

  TinyTreatsData? get data => _data;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  AppPage get currentPage => _currentPage;
  String get selectedMenuCategorySlug => _selectedMenuCategorySlug;
  String get selectedGalleryCategory => _selectedGalleryCategory;

  List<CartEntry> get cartItems => _cart.values.toList();
  int get cartCount =>
      _cart.values.fold<int>(0, (sum, entry) => sum + entry.quantity);
  double get cartTotal => _cart.values
      .fold<double>(0, (sum, entry) => sum + entry.price * entry.quantity);

  Future<void> loadFromSupabase() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final fetched = await _service.fetchStorefrontData();
      _data = fetched;

      // Initialize default favorites from DB flags
      _favoriteMenuItemIds.clear();
      for (final item in fetched.menuItems) {
        if (item.isDefaultFavorite) {
          _favoriteMenuItemIds.add(item.id);
        }
      }

      if (fetched.categories.isNotEmpty) {
        _selectedMenuCategorySlug = fetched.categories.first.slug;
      }
    } catch (e) {
      _errorMessage = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void navigateTo(AppPage page) {
    if (_currentPage == page) return;
    _currentPage = page;
    notifyListeners();
  }

  void navigateBySlug(String? slug) {
    navigateTo(AppPage.fromSlug(slug));
  }

  void selectMenuCategory(String slug) {
    if (_selectedMenuCategorySlug == slug) return;
    _selectedMenuCategorySlug = slug;
    notifyListeners();
  }

  void openMenuWithCategory(String slug) {
    _selectedMenuCategorySlug = slug;
    _currentPage = AppPage.menu;
    notifyListeners();
  }

  void selectGalleryCategory(String category) {
    if (_selectedGalleryCategory == category) return;
    _selectedGalleryCategory = category;
    notifyListeners();
  }

  bool isMenuFavorite(int id) => _favoriteMenuItemIds.contains(id);

  void toggleMenuFavorite(int id) {
    if (_favoriteMenuItemIds.contains(id)) {
      _favoriteMenuItemIds.remove(id);
    } else {
      _favoriteMenuItemIds.add(id);
    }
    notifyListeners();
  }

  bool isPhotoLiked(int photoId) => _likedGalleryPhotoIds.contains(photoId);

  int photoLikeCount(GalleryPhoto photo) {
    final dbLikes = _data?.galleryLikeCounts[photo.id] ?? 0;
    final extra = _extraLikes[photo.id] ?? 0;
    return photo.baseLikes + dbLikes + extra;
  }

  Future<void> togglePhotoLike(int photoId) async {
    if (_likedGalleryPhotoIds.contains(photoId)) {
      return;
    }
    _likedGalleryPhotoIds.add(photoId);
    _extraLikes[photoId] = (_extraLikes[photoId] ?? 0) + 1;
    notifyListeners();

    try {
      await _service.likeGalleryPhoto(photoId);
    } catch (_) {
      // Keep optimistic UI state smoothly
    }
  }

  void addMenuItemToCart(MenuItemModel item) {
    final key = 'item_${item.id}';
    final existing = _cart[key];
    if (existing != null) {
      _cart[key] = existing.copyWith(quantity: existing.quantity + 1);
    } else {
      _cart[key] = CartEntry(
        id: key,
        menuItemId: item.id,
        name: item.name,
        price: item.price,
        imageUrl: item.imageUrl,
        quantity: 1,
      );
    }
    notifyListeners();
  }

  void addComboToCart(ComboModel combo) {
    final key = 'combo_${combo.id}';
    final existing = _cart[key];
    if (existing != null) {
      _cart[key] = existing.copyWith(quantity: existing.quantity + 1);
    } else {
      _cart[key] = CartEntry(
        id: key,
        menuItemId: null,
        name: combo.title.replaceAll('♡', '').trim(),
        price: combo.price,
        imageUrl: combo.imageUrl,
        quantity: 1,
      );
    }
    notifyListeners();
  }

  void updateCartQuantity(String key, int delta) {
    final existing = _cart[key];
    if (existing == null) return;
    final nextQty = existing.quantity + delta;
    if (nextQty <= 0) {
      _cart.remove(key);
    } else {
      _cart[key] = existing.copyWith(quantity: nextQty);
    }
    notifyListeners();
  }

  void clearCart() {
    _cart.clear();
    notifyListeners();
  }

  Future<void> submitSingleOrder({
    required String customerName,
    required String customerPhone,
    required MenuItemModel item,
    required int quantity,
    String? note,
  }) async {
    await _service.submitOrder(
      customerName: customerName,
      customerPhone: customerPhone,
      menuItemId: item.id,
      itemName: item.name,
      quantity: quantity,
      orderItems: [
        {
          'menu_item_id': item.id,
          'name': item.name,
          'price': item.price,
          'quantity': quantity,
          'subtotal': item.price * quantity,
        }
      ],
      note: note,
      totalAmount: item.price * quantity,
      source: 'visit_us_form',
    );
  }

  Future<void> submitCartOrder({
    required String customerName,
    required String customerPhone,
    String? note,
  }) async {
    if (_cart.isEmpty) return;
    final entries = cartItems;
    final summaryName = entries.length == 1
        ? entries.first.name
        : '${entries.first.name} + ${entries.length - 1} more';

    await _service.submitOrder(
      customerName: customerName,
      customerPhone: customerPhone,
      menuItemId: entries.first.menuItemId,
      itemName: summaryName,
      quantity: cartCount,
      orderItems: entries.map((e) => e.toOrderJson()).toList(),
      note: note,
      totalAmount: cartTotal,
      source: 'cart_drawer',
    );
    clearCart();
  }
}
