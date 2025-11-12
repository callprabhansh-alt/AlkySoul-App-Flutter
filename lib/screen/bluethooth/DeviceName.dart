
import 'dart:convert';
import 'package:http/http.dart' as http;
import '../../utils/Extensions/shared_pref.dart';


class ApiService {
  static const String baseUrl = 'https://squaretech.info/alkylifeapp/api';
  // https://squaretech.info/alkylifeapp/api

  // Singleton instance
  static final ApiService _instance = ApiService._internal();

  factory ApiService() {
    return _instance;
  }

  ApiService._internal();

  // Updated method to accept device ID as a parameter
  Future<Map<String, dynamic>> fetchAppConfigData({String? deviceId}) async {
    try {
      // If deviceId is not provided, try to get it from shared preferences
      String userId = await getStringAsync('USER_ID', defaultValue: '');
      String deviceIdToUse = deviceId ?? await getStringAsync('DEVICE_ID', defaultValue: 'unknown');
      print("Using device ID: $userId");
      print("Using device ID: $userId");
      print("Using device ID: $userId");
      print("Using device ID: $userId");
      print("Using device ID: $deviceIdToUse");
      print("Using device ID: $deviceIdToUse");
      print("Using device ID: $deviceIdToUse");
      print("Using device ID: $deviceIdToUse");
      print("Using device ID: $deviceIdToUse");
      print("Using device ID: $deviceIdToUse");
      final response = await http.post(
        Uri.parse('${baseUrl}/dashboard.php'),
        headers: {
          'Content-Type': 'application/x-www-form-urlencoded',
        },
        body: {
         'user_id': userId.toString(),

        },
      );

      print("📡 API Response: ${response.body}");

      if (response.statusCode == 200) {
        print("API hit successfully");
        print("================================++++++++++++++++++++++++===========");
        print(response.body);
        print("===========================================");
        try {
          return json.decode(response.body);
        } catch (e) {
          throw Exception("API did not return valid JSON.");
        }
      } else {
        throw Exception('Failed to load app config: ${response.statusCode}');
      }
    } catch (e) {
      print("⚠️ Error fetching app config: $e");
      return {}; // Return an empty map instead of crashing
    }
  }

  // Updated to accept device ID as a parameter
  Future<String> getDeviceName({String? deviceId}) async {
    try {
      final configData = await fetchAppConfigData(deviceId: deviceId);
      if (configData.containsKey('devicename') && configData['devicename'].containsKey('name')) {
        return configData['devicename']['name'];
      } else {
        return 'Unknown Device';
      }
    } catch (e) {
      print('Error getting device name: $e');
      return 'Unknown Device';
    }
  }

  // Updated to accept device ID as a parameter
  Future<void> printDeviceName({String? deviceId}) async {
    try {
      final deviceName = await getDeviceName(deviceId: deviceId);
      print('Device Name: $deviceName');
    } catch (e) {
      print('Error printing device name: $e');
    }
  }
}