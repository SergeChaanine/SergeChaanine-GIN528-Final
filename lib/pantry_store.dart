import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import 'pantry_item.dart';

/// Saves the pantry on this device as a single JSON list in preferences.
class PantryStore {
  static const _key = 'pantry_items';
  final _preferences = SharedPreferencesAsync();

  Future<List<PantryItem>> load() async {
    final json = await _preferences.getString(_key);
    // The first launch has no saved list yet.
    if (json == null) return [];

    // Decode the string before turning each map back into a PantryItem.
    final records = jsonDecode(json) as List<dynamic>;
    return records
        .map((record) => PantryItem.fromJson(record as Map<String, dynamic>))
        .toList();
  }

  Future<void> save(List<PantryItem> items) async {
    // Convert each Dart object to a map before encoding the whole list.
    final records = items.map((item) => item.toJson()).toList();
    await _preferences.setString(_key, jsonEncode(records));
  }
}
