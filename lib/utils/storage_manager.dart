import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

class StorageManager {
  static late SharedPreferences _prefs;

  static Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
  }

  // --- High Score ---
  static int get highScore => _prefs.getInt('highScore') ?? 0;
  static Future<void> setHighScore(int value) => _prefs.setInt('highScore', value);

  // --- Total Shards ---
  static int get totalShards => _prefs.getInt('totalShards') ?? 0;
  static Future<void> setTotalShards(int value) => _prefs.setInt('totalShards', value);
  static Future<void> addShards(int amount) => setTotalShards(totalShards + amount);

  // --- Ghost Data ---
  static String? get ghostDataJson => _prefs.getString('ghostData');
  static Future<void> setGhostData(String json) => _prefs.setString('ghostData', json);

  static List<Map<String, dynamic>>? getGhostFrames() {
    final json = ghostDataJson;
    if (json == null) return null;
    try {
      final list = jsonDecode(json) as List;
      return list.cast<Map<String, dynamic>>();
    } catch (_) {
      return null;
    }
  }

  static Future<void> saveGhostFrames(List<Map<String, dynamic>> frames) async {
    await setGhostData(jsonEncode(frames));
  }

  // --- Shop Items ---
  static List<String> get ownedItems {
    final raw = _prefs.getStringList('ownedItems');
    return raw ?? [];
  }

  static Future<void> setOwnedItems(List<String> items) =>
      _prefs.setStringList('ownedItems', items);

  static Future<void> purchaseItem(String itemId, int cost) async {
    final items = ownedItems;
    if (!items.contains(itemId)) {
      items.add(itemId);
      await setOwnedItems(items);
      await addShards(-cost);
    }
  }

  static String get equippedTrail => _prefs.getString('equippedTrail') ?? 'trail_default';
  static Future<void> setEquippedTrail(String id) => _prefs.setString('equippedTrail', id);

  static String get equippedPalette => _prefs.getString('equippedPalette') ?? 'palette_neon';
  static Future<void> setEquippedPalette(String id) => _prefs.setString('equippedPalette', id);

  // --- Settings ---
  static bool get hapticsEnabled => _prefs.getBool('hapticsEnabled') ?? true;
  static Future<void> setHapticsEnabled(bool value) => _prefs.setBool('hapticsEnabled', value);

  static bool get soundEnabled => _prefs.getBool('soundEnabled') ?? true;
  static Future<void> setSoundEnabled(bool value) => _prefs.setBool('soundEnabled', value);
}
