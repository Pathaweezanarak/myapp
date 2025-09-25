import 'package:shared_preferences/shared_preferences.dart';

class Session {
  static const _kOnboardingSeen = 'onboarding_seen_v1';
  static const _kUserId = 'user_id';

  static Future<void> setOnboardingSeen() async {
    final sp = await SharedPreferences.getInstance();
    await sp.setBool(_kOnboardingSeen, true);
  }

  static Future<bool> getOnboardingSeen() async {
    final sp = await SharedPreferences.getInstance();
    return sp.getBool(_kOnboardingSeen) ?? false;
  }

  static Future<void> setUserId(String uid) async {
    final sp = await SharedPreferences.getInstance();
    await sp.setString(_kUserId, uid);
  }

  static Future<String?> getUserId() async {
    final sp = await SharedPreferences.getInstance();
    return sp.getString(_kUserId);
  }

  static Future<void> clear() async {
    final sp = await SharedPreferences.getInstance();
    await sp.remove(_kUserId);
  }
}
