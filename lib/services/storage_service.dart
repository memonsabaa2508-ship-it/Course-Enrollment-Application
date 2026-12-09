
import 'package:shared_preferences/shared_preferences.dart';

class StorageService {
// User data keys
static const String nameKey = 'user_name';
static const String emailKey = 'user_email';
static const String passwordKey = 'user_password';
static const String addressKey = 'user_address';
static const String genderKey = 'user_gender';
static const String countryKey = 'user_country';
static const String stateKey = 'user_state';
static const String cityKey = 'user_city';
static const String registeredKey = 'is_registered';

// Admin login session key
static const String adminLoggedInKey = 'admin_logged_in';

// Save registration data
static Future<void> saveUserData({
required String name,
required String email,
required String password,
required String address,
required String gender,
required String country,
required String state,
required String city,
}) async {
final prefs = await SharedPreferences.getInstance();

await prefs.setString(nameKey, name);
await prefs.setString(emailKey, email);
await prefs.setString(passwordKey, password);
await prefs.setString(addressKey, address);
await prefs.setString(genderKey, gender);
await prefs.setString(countryKey, country);
await prefs.setString(stateKey, state);
await prefs.setString(cityKey, city);

await prefs.setBool(registeredKey, true);
}

// Check whether user is registered
static Future<bool> isRegistered() async {
final prefs = await SharedPreferences.getInstance();
return prefs.getBool(registeredKey) ?? false;
}

// Get user's name
static Future<String> getName() async {
final prefs = await SharedPreferences.getInstance();
return prefs.getString(nameKey) ?? '';
}

// Get user's email
static Future<String> getEmail() async {
final prefs = await SharedPreferences.getInstance();
return prefs.getString(emailKey) ?? '';
}

// Get user's password
static Future<String> getPassword() async {
final prefs = await SharedPreferences.getInstance();
return prefs.getString(passwordKey) ?? '';
}

// Get user's gender
static Future<String> getGender() async {
final prefs = await SharedPreferences.getInstance();
return prefs.getString(genderKey) ?? '';
}

// Get all additional profile details
static Future<Map<String, String>> getAllUserData() async {
final prefs = await SharedPreferences.getInstance();

return {
'address': prefs.getString(addressKey) ?? '',
'gender': prefs.getString(genderKey) ?? '',
'country': prefs.getString(countryKey) ?? '',
'state': prefs.getString(stateKey) ?? '',
'city': prefs.getString(cityKey) ?? '',
};
}

// Save admin login session
static Future<void> setAdminLoggedIn(bool value) async {
final prefs = await SharedPreferences.getInstance();
await prefs.setBool(adminLoggedInKey, value);
}

// Check admin login session
static Future<bool> isAdminLoggedIn() async {
final prefs = await SharedPreferences.getInstance();
return prefs.getBool(adminLoggedInKey) ?? false;
}

// Clear all locally saved data
static Future<void> clearUserData() async {
final prefs = await SharedPreferences.getInstance();
await prefs.clear();
}
}

