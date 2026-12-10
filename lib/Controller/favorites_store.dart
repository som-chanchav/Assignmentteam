import 'dart:convert';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/hotel_model.dart';

class FavoritesStore extends ChangeNotifier {
  FavoritesStore._(this._key) {
    _pending = _load();
  }

  static final _stores = <String, FavoritesStore>{};

  static FavoritesStore get current {
    final uid = Firebase.apps.isEmpty
        ? null
        : FirebaseAuth.instance.currentUser?.uid;
    final key = 'favorites.v1.${uid ?? 'guest'}';
    return _stores.putIfAbsent(key, () => FavoritesStore._(key));
  }

  final String _key;
  SharedPreferencesAsync? _preferences;

  SharedPreferencesAsync get _storage =>
      _preferences ??= SharedPreferencesAsync();
  final _hotels = <String, HotelModel>{};
  late Future<void> _pending;

  bool isLoading = true;
  bool _loaded = false;

  List<HotelModel> get hotels => List.unmodifiable(_hotels.values);

  bool contains(String id) => _hotels.containsKey(id);

  Future<void> _load() async {
    try {
      final entries = await _storage.getStringList(_key) ?? [];
      for (final entry in entries) {
        try {
          final data = jsonDecode(entry) as Map<String, dynamic>;
          final id = data['id'] as String;
          _hotels[id] = HotelModel.fromMap(id, data);
        } on FormatException {
          continue;
        } on TypeError {
          continue;
        }
      }
      _loaded = true;
    } catch (error) {
      debugPrint('Failed to read favorites: $error');
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  Future<bool?> setFavorite(HotelModel hotel, bool selected) async {
    bool? result;
    _pending = _pending.then((_) async {
      if (!_loaded) {
        await _load();
        if (!_loaded) return;
      }
      final updated = Map<String, HotelModel>.of(_hotels);
      if (selected) {
        updated[hotel.id] = hotel;
      } else {
        updated.remove(hotel.id);
      }
      try {
        await _storage.setStringList(_key, [
          for (final item in updated.values)
            jsonEncode({...item.toMap(), 'id': item.id}),
        ]);
        _hotels
          ..clear()
          ..addAll(updated);
        result = selected;
        notifyListeners();
      } catch (error) {
        debugPrint('Failed to save favorites: $error');
      }
    });
    await _pending;
    return result;
  }
}
