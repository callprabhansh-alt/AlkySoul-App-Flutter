import 'dart:convert';
import 'package:http/http.dart' as http;

class ApiService {
  static const String baseUrl = 'https://squaretech.info/alkylifeapp/api';

  // Send OTP API
  Future<Map<String, dynamic>> sendOTP(String mobile) async {
    try {
      final url = Uri.parse('$baseUrl/send_otp.php');

      final response = await http.post(
        url,
        headers: {
          'Content-Type': 'application/json',
        },
        body: jsonEncode({
          'mobile': mobile,
        }),
      );

      print('📤 Send OTP Request URL: $url');
      print('📤 Send OTP Request Body: {"mobile": "$mobile"}');
      print('📥 Send OTP Response Status: ${response.statusCode}');
      print('📥 Send OTP Response Body: ${response.body}');

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);

        if (data['success'] == true) {
          return {
            'success': true,
            'message': data['message'],
            'mobile': data['mobile'],
            'expires_in': data['expires_in'],
          };
        } else {
          return {
            'success': false,
            'message': data['message'] ?? 'Failed to send OTP',
          };
        }
      } else {
        return {
          'success': false,
          'message': 'Server error: ${response.statusCode}',
        };
      }
    } catch (e) {
      print('❌ Error in sendOTP: $e');
      return {
        'success': false,
        'message': 'Network error: $e',
      };
    }
  }

  // Verify OTP API
  Future<Map<String, dynamic>> verifyOTP(String mobile, String otp) async {
    try {
      final url = Uri.parse('$baseUrl/verify_otp.php');

      final response = await http.post(
        url,
        headers: {
          'Content-Type': 'application/json',
        },
        body: jsonEncode({
          'mobile': mobile,
          'otp': otp,
        }),
      );

      print('📤 Verify OTP Request URL: $url');
      print('📤 Verify OTP Request Body: {"mobile": "$mobile", "otp": "$otp"}');
      print('📥 Verify OTP Response Status: ${response.statusCode}');
      print('📥 Verify OTP Response Body: ${response.body}');

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);

        if (data['success'] == true) {
          return {
            'success': true,
            'message': data['message'],
            'token': data['token'],
            'user_id': data['user_id'],
            'profile_completed': data['profile_completed'],
          };
        } else {
          return {
            'success': false,
            'message': data['message'] ?? 'Invalid OTP',
          };
        }
      } else {
        return {
          'success': false,
          'message': 'Server error: ${response.statusCode}',
        };
      }
    } catch (e) {
      print('❌ Error in verifyOTP: $e');
      return {
        'success': false,
        'message': 'Network error: $e',
      };
    }
  }

  // Update Profile API
  Future<Map<String, dynamic>> updateProfile({
    required String token,
    required int userId,
    required String name,
    required int age,
    required String gender,
    required String emailId,
    required String password,
  }) async {
    try {
      final url = Uri.parse('$baseUrl/update_profile.php');

      final requestBody = {
        'user_id': userId.toString(),
        'name': name,
        'age': age,
        'gender': gender,
        'email_id': emailId,
        'password': password,
      };

      final response = await http.post(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode(requestBody),
      );

      print('📤 Update Profile Request URL: $url');
      print('📤 Update Profile Request Headers: {"Authorization": "Bearer $token"}');
      print('📤 Update Profile Request Body: ${jsonEncode(requestBody)}');
      print('📥 Update Profile Response Status: ${response.statusCode}');
      print('📥 Update Profile Response Body: ${response.body}');

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);

        if (data['success'] == true) {
          return {
            'success': true,
            'message': data['message'],
            'user_data': data['user_data'],
          };
        } else {
          return {
            'success': false,
            'message': data['message'] ?? 'Failed to update profile',
          };
        }
      } else {
        return {
          'success': false,
          'message': 'Server error: ${response.statusCode}',
        };
      }
    } catch (e) {
      print('❌ Error in updateProfile: $e');
      return {
        'success': false,
        'message': 'Network error: $e',
      };
    }
  }
}