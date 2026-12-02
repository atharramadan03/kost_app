import 'package:shared_preferences/shared_preferences.dart';

const String _token = "token";
const String _userId = "userID";
const String _username = "username";
const String _passwordKey = "admin_password";

class UserInfo {
  Future setToken(String value) async {
    final SharedPreferences pref = await SharedPreferences.getInstance();
    return pref.setString(_token, value);
  }

  Future<String?> getToken() async {
    final SharedPreferences pref = await SharedPreferences.getInstance();
    return pref.getString(_token);
  }

  Future setUserID(String value) async {
    final SharedPreferences pref = await SharedPreferences.getInstance();
    return pref.setString(_userId, value);
  }

  Future<String?> getUserID() async {
    final SharedPreferences pref = await SharedPreferences.getInstance();
    return pref.getString(_userId);
  }

  Future setUsername(String value) async {
    final SharedPreferences pref = await SharedPreferences.getInstance();
    return pref.setString(_username, value);
  }

  Future<String?> getUsername() async {
    final SharedPreferences pref = await SharedPreferences.getInstance();
    return pref.getString(_username);
  }

  Future setPassword(String value) async {
    final SharedPreferences pref = await SharedPreferences.getInstance();
    return pref.setString(_passwordKey, value);
  }

  Future<String> getPassword() async {
    final SharedPreferences pref = await SharedPreferences.getInstance();
    return pref.getString(_passwordKey) ?? "admin";
  }

  Future<void> logout() async {
    final SharedPreferences pref = await SharedPreferences.getInstance();
    // Keep admin_password intact during logout
    String password = pref.getString(_passwordKey) ?? "admin";
    await pref.clear();
    await pref.setString(_passwordKey, password);
  }
}
