import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'api/favorites_api.dart';
import 'models/factory_listing_model.dart';
import 'profile_data_store.dart';

class FavoritesManager {
  FavoritesManager._();
  static final FavoritesManager instance = FavoritesManager._();

  static const _storageKey = 'favorite_factories';

  final ValueNotifier<List<FactoryListingModel>> favoritesNotifier =
      ValueNotifier<List<FactoryListingModel>>([]);
  final Set<String> _favoriteIds = <String>{};
  final Map<String, FactoryListingModel> _favoriteMap = {};

  bool _initialized = false;
  SharedPreferences? _prefs;

  Future<void> _initialize() async {
    if (_initialized) {
      return;
    }

    try {
      _prefs = await SharedPreferences.getInstance();
      await _loadLocalFavorites();
    } catch (_) {
      // If the plugin is not registered or unavailable, keep using in-memory favorites.
      _prefs = null;
    }

    await _loadRemoteFavorites();
    _initialized = true;
  }

  Future<void> loadFavorites() async {
    await _initialize();
  }

  bool isFavorite(String id) => _favoriteIds.contains(id);

  List<FactoryListingModel> get favorites => favoritesNotifier.value;

  Future<void> toggleFavorite(FactoryListingModel factory) async {
    if (isFavorite(factory.id)) {
      await removeFavorite(factory.id);
    } else {
      await addFavorite(factory);
    }
  }

  Future<void> addFavorite(FactoryListingModel factory) async {
    _favoriteIds.add(factory.id);
    _favoriteMap[factory.id] = factory;
    _notifyListeners();
    await _persistLocalFavorites();
    await _syncAddFavorite(factory.id);
  }

  Future<void> removeFavorite(String factoryId) async {
    _favoriteIds.remove(factoryId);
    _favoriteMap.remove(factoryId);
    _notifyListeners();
    await _persistLocalFavorites();
    await _syncRemoveFavorite(factoryId);
  }

  Future<void> _loadLocalFavorites() async {
    final raw = _prefs?.getString(_storageKey);
    if (raw == null || raw.isEmpty) {
      return;
    }

    final recovered = jsonDecode(raw);
    if (recovered is List) {
      for (final item in recovered.cast<Map<dynamic, dynamic>>()) {
        final map = Map<String, dynamic>.from(item);
        final factory = FactoryListingModel.fromJson(map);
        _favoriteIds.add(factory.id);
        _favoriteMap[factory.id] = factory;
      }
    }

    _notifyListeners();
  }

  Future<void> _persistLocalFavorites() async {
    _prefs ??= await SharedPreferences.getInstance();
    final list = _favoriteMap.values
        .map((factory) => factory.toJson())
        .toList(growable: false);
    await _prefs?.setString(_storageKey, jsonEncode(list));
  }

  Future<void> _loadRemoteFavorites() async {
    final token = UserProfileStore.instance.authToken;
    if (token == null || token.isEmpty) {
      return;
    }

    try {
      final remoteFavorites = await FavoritesApi.fetchFavorites(token);
      for (final factory in remoteFavorites) {
        _favoriteIds.add(factory.id);
        _favoriteMap[factory.id] = factory;
      }
      _notifyListeners();
      await _persistLocalFavorites();
    } catch (_) {
      // Keep local favorites if remote sync is unavailable.
    }
  }

  Future<void> _syncAddFavorite(String factoryId) async {
    final token = UserProfileStore.instance.authToken;
    if (token == null || token.isEmpty) {
      return;
    }

    try {
      await FavoritesApi.addFavorite(factoryId, token);
    } catch (_) {
      // Ignore sync error; local state is already updated.
    }
  }

  Future<void> _syncRemoveFavorite(String factoryId) async {
    final token = UserProfileStore.instance.authToken;
    if (token == null || token.isEmpty) {
      return;
    }

    try {
      await FavoritesApi.removeFavorite(factoryId, token);
    } catch (_) {
      // Ignore sync error; local state is already updated.
    }
  }

  void _notifyListeners() {
    favoritesNotifier.value = List<FactoryListingModel>.unmodifiable(
      _favoriteMap.values.toList(),
    );
  }
}
