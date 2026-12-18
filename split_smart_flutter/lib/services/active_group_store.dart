import 'package:shared_preferences/shared_preferences.dart';

/// The group the app is currently working with.
class ActiveGroup {
  const ActiveGroup({
    required this.id,
    required this.name,
    required this.code,
  });

  final int id;
  final String name;
  final String code;
}

/// Keeps the active group available across app restarts.
class ActiveGroupStore {
  static const _idKey = 'active_group_id';
  static const _nameKey = 'active_group_name';
  static const _codeKey = 'active_group_code';

  static Future<ActiveGroup?> load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final id = prefs.getInt(_idKey);
      final name = prefs.getString(_nameKey);
      final code = prefs.getString(_codeKey);
      if (id == null ||
          name == null ||
          name.trim().isEmpty ||
          code == null ||
          code.trim().isEmpty) {
        return null;
      }
      return ActiveGroup(
        id: id,
        name: name,
        code: code.trim().toUpperCase(),
      );
    } catch (_) {
      // Local storage can be unavailable; the user can pick a group again.
      return null;
    }
  }

  static Future<void> save(ActiveGroup group) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setInt(_idKey, group.id);
      await prefs.setString(_nameKey, group.name);
      await prefs.setString(_codeKey, group.code);
    } catch (_) {
      // Keep the group in memory even if persistence fails.
    }
  }

  static Future<void> clear() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_idKey);
      await prefs.remove(_nameKey);
      await prefs.remove(_codeKey);
    } catch (_) {
      // Nothing to clear when local storage is unavailable.
    }
  }
}
