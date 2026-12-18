import 'dart:convert';

import 'package:logger/logger.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../enum/EnumUserProp.dart';
import '../model/User.dart';

class SharedPrefUtils {
  static var _sp;
  static var log = Logger(printer: PrettyPrinter(colors: false));

  static Future<void> setLoginDataUser(User user, String token) async {
    await initiliazeSharedPref();
    _addDataToSP(user);
    await _sp.setString(EnumUserProp.TOKEN.name, token);
  }

  static Future<void> initiliazeSharedPref() async {
    _sp ??= await SharedPreferences.getInstance(); // if null, create instance
    await _sp.remove("password"); // older versions stored the password
  }

  static void _addDataToSP(User user) {
    _sp.setInt(EnumUserProp.ID.name, user.id);
    _sp.setString(EnumUserProp.USERNAME.name, user.username);
    _sp.setString(EnumUserProp.NAME.name, user.name);
    _sp.setString(EnumUserProp.LASTNAME.name, user.lastname);
    _sp.setString(EnumUserProp.GENDER.name, user.gender);
    _sp.setInt(EnumUserProp.TOTAL_Following.name, user.following);
    _sp.setInt(EnumUserProp.TOTAL_FOLLOWERS.name, user.followers);
    _sp.setString(EnumUserProp.IMG_URL.name, user.imgUrl);
  }

  static User getUser() {
    return User(
        id: _sp.getInt(EnumUserProp.ID.name),
        name: _sp.getString(EnumUserProp.NAME.name),
        lastname: _sp.getString(EnumUserProp.LASTNAME.name),
        username: _sp.getString(EnumUserProp.USERNAME.name),
        gender: _sp.getString(EnumUserProp.GENDER.name),
        followers: _sp.getInt(EnumUserProp.TOTAL_FOLLOWERS.name),
        following: _sp.getInt(EnumUserProp.TOTAL_Following.name),
        imgUrl: _sp.getString(EnumUserProp.IMG_URL.name));
  }

  static int getUserId() {
    var value = _sp.getInt(EnumUserProp.ID.name);
    return value ?? -1;
  }

  static String getToken() {
    return _sp?.getString(EnumUserProp.TOKEN.name) ?? "";
  }

  /// True when there is a saved token that stays valid for at least a day.
  static bool hasValidSession() {
    final parts = getToken().split('.');
    if (parts.length != 3) return false;
    try {
      final payload = json.decode(
          utf8.decode(base64Url.decode(base64Url.normalize(parts[1]))));
      final expiry =
          DateTime.fromMillisecondsSinceEpoch((payload['exp'] as int) * 1000);
      return expiry.isAfter(DateTime.now().add(const Duration(days: 1)));
    } catch (e) {
      return false;
    }
  }

  static get sp => _sp;
}
