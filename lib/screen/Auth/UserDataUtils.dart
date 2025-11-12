import 'dart:convert';
import 'package:mighty_meditation/utils/Extensions/shared_pref.dart';

class UserDataUtils {
  // Static methods to access user data from anywhere in the app

  // Get the user's name
  static String getUserName() {
    return getStringAsync('USER_NAME', defaultValue: '');
  }

  // Get user's email
  static String getUserEmail() {
    return getStringAsync('USER_EMAIL', defaultValue: '');
  }

  // Get user's age
  static int getUserAge() {
    String ageStr = getStringAsync('USER_AGE', defaultValue: '0');
    return int.tryParse(ageStr) ?? 0;
  }

  // Get user ID
  static String getUserId() {
    return getStringAsync('USER_ID', defaultValue: '');
  }

  // Check if user has family members
  static bool hasFamilyMembers() {
    return getBoolAsync('HAS_FAMILY_MEMBERS', defaultValue: false);
  }

  // Get family members list
  static List<Map<String, dynamic>> getFamilyMembers() {
    String familyMembersJson = getStringAsync('FAMILY_MEMBERS_JSON', defaultValue: '[]');
    try {
      List<dynamic> familyList = json.decode(familyMembersJson);
      return familyList.map((item) => Map<String, dynamic>.from(item)).toList();
    } catch (e) {
      print("Error parsing family members: $e");
      return [];
    }
  }

  // Update user name (useful if user edits their profile)
  static Future<void> updateUserName(String newName) async {
    await setValue('USER_NAME', newName);
  }

  // Update user email
  static Future<void> updateUserEmail(String newEmail) async {
    await setValue('USER_EMAIL', newEmail);
  }

  // Update user age
  static Future<void> updateUserAge(int newAge) async {
    await setValue('USER_AGE', newAge.toString());
  }

  // Clear all user data (for logout)
  static Future<void> clearUserData() async {
    await removeKey('USER_NAME');
    await removeKey('USER_EMAIL');
    await removeKey('USER_AGE');
    await removeKey('HAS_FAMILY_MEMBERS');
    await removeKey('FAMILY_MEMBERS_JSON');
    // Don't remove USER_ID here if you want to keep the user logged in
  }

  // Full logout - clear everything including USER_ID
  static Future<void> logout() async {
    await clearUserData();
    await removeKey('USER_ID');
    await setValue('HAS_COMPLETED_SETUP', false);
  }
}