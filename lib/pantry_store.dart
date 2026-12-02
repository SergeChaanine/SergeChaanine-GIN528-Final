import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import 'pantry_item.dart';

class PantryStore {
  static const _key = 'pantry_items';
  final _preferences = SharedPreferencesAsync();

  Future<List<PantryItem>> load() async {
    final json = await _preferences.getString(_key);
    if (json == null) return [];

    final records = jsonDecode(json) as List<dynamic>;
    return records
        .map((record) => PantryItem.fromJson(record as Map<String, dynamic>))
        .toList();
  }

  Future<void> save(List<PantryItem> items) async {
    final records = items.map((item) => item.toJson()).toList();
    await _preferences.setString(_key, jsonEncode(records));
  }
}
