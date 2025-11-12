import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:mighty_meditation/utils/Extensions/shared_pref.dart';

class CheckInResponse {
  final bool isCheckedIn;
  final bool isFirstDay;
  final bool userSelectCategory; // Add this field

  CheckInResponse({
    required this.isCheckedIn,
    required this.isFirstDay,
    required this.userSelectCategory, // Add to constructor
  });
}

class CheckInService {
  final String apiUrl = 'https://squaretech.info/alkylifeapp/api/check_in_status.php';

  Future<CheckInResponse> getUserCheckInStatus() async {
    try {
      String userId = await getStringAsync('USER_ID', defaultValue: '');
      final response = await http.post(
        Uri.parse(apiUrl),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'user_id': userId}),
      );

      print(userId);
      if (response.statusCode == 200) {
        print("Api Status Homeeeeeeeeeeeee");
        print(response.body);
        final data = json.decode(response.body);
        if (data['success'] == true) {
          return CheckInResponse(
            isCheckedIn: data['checked_in'] ?? false,
            isFirstDay: data['first_day'] ?? false,
            userSelectCategory: data['user_select_category'] ?? false, // Parse the new field
          );
        } else {
          print('API error: ${data["message"]}');
          return CheckInResponse(
            isCheckedIn: false,
            isFirstDay: false,
            userSelectCategory: false, // Default value on error
          );
        }
      } else {
        print('HTTP error: ${response.statusCode}');
        return CheckInResponse(
          isCheckedIn: false,
          isFirstDay: false,
          userSelectCategory: false, // Default value on HTTP error
        );
      }
    } catch (e) {
      print('Exception: $e');
      return CheckInResponse(
        isCheckedIn: false,
        isFirstDay: false,
        userSelectCategory: false, // Default value on exception
      );
    }
  }

  // Keep the old method for backward compatibility
  Future<bool> isUserCheckedIn() async {
    CheckInResponse response = await getUserCheckInStatus();
    return response.isCheckedIn;
  }


}

