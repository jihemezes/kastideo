import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Dernières recherches (12 au plus, la plus récente en tête), proposées sous la ligne de saisie pour les relancer
/// sans rien retaper à la télécommande.
class SearchHistory {
  SearchHistory._();

  static const _key = 'search.history.v1';
  static const max = 12;
  static final ValueNotifier<List<String>> items = ValueNotifier(const []);
  static bool _loaded = false;

  static Future<void> load() async {
    if (_loaded) return;
    _loaded = true;
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_key);
      if (raw != null) items.value = List<String>.from(jsonDecode(raw) as List);
    } catch (_) {}
  }

  /// Liste après ajout de [text] : sans doublon (casse ignorée), la plus récente en tête.
  static List<String> added(List<String> list, String text) {
    final t = text.trim();
    if (t.length < 2) return list;
    final next = [t, ...list.where((e) => e.toLowerCase() != t.toLowerCase())];
    return next.length > max ? next.sublist(0, max) : next;
  }

  static void add(String text) => _set(added(items.value, text));
  static void remove(String text) => _set(items.value.where((e) => e != text).toList());
  static void clear() => _set(const []);

  static void _set(List<String> list) {
    items.value = list;
    SharedPreferences.getInstance().then((p) => p.setString(_key, jsonEncode(list))).catchError((_) => true);
  }
}
