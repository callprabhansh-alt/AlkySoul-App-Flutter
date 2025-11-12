import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shimmer/shimmer.dart';

import '../../../utils/Extensions/shared_pref.dart';
import '../testing.dart';
import 'Auth/color_codee.dart';

class TodayWaterConsumtion extends StatefulWidget {
  const TodayWaterConsumtion({Key? key}) : super(key: key);

  @override
  State<TodayWaterConsumtion> createState() => _TodayWaterConsumtionState();
}

class _TodayWaterConsumtionState extends State<TodayWaterConsumtion> {
  Map<String, dynamic>? todayData;
  bool isLoading = true;
  String errorMessage = '';

  // Daily water goal in liters
  final double dailyGoal = 4.0;

  @override
  void initState() {
    super.initState();
    fetchTodayData();
  }

  Future<void> fetchTodayData() async {
    String userId = await getStringAsync('USER_ID', defaultValue: '');
    setState(() {
      isLoading = true;
      errorMessage = '';
    });

    try {
      final response = await http.post(
        Uri.parse('https://squaretech.info/alkylifeapp/api/get_check_in.php'),
        body: json.encode({'user_id': userId.toString()}),
        headers: {'Content-Type': 'application/json'},
      );

      if (response.statusCode == 200) {
        print("nnnnnnnnnnnnnnnnnnnnnnnnnnnnnn");
        print("nnnnnnnnnnnnnnnnnnnnnnnnnnnnnn");
        print("nnnnnnnnnnnnnnnnnnnnnnnnnnnnnn");
        print("nnnnnnnnnnnnnnnnnnnnnnnnnnnnnn");
        print("nnnnnnnnnnnnnnnnnnnnnnnnnnnnnn");
        print("nnnnnnnnnnnnnnnnnnnnnnnnnnnnnn");
        print("nnnnnnnnnnnnnnnnnnnnnnnnnnnnnn");
        print("nnnnnnnnnnnnnnnnnnnnnnnnnnnnnn");
        print("nnnnnnnnnnnnnnnnnnnnnnnnnnnnnn");
        print("nnnnnnnnnnnnnnnnnnnnnnnnnnnnnn");
        print("nnnnnnnnnnnnnnnnnnnnnnnnnnnnnn");
        print(response.body);
        final jsonData = json.decode(response.body);

        if (jsonData['success'] == true) {
          // Check if report is empty or null
          if (jsonData['report'] == null ||
              (jsonData['report'] is List && jsonData['report'].isEmpty) ||
              (jsonData['report'] is Map && jsonData['report'].isEmpty)) {
            setState(() {
              errorMessage = 'No data available';
              isLoading = false;
            });
            return;
          }

          // Get today's date in the format YYYY-MM-DD
          final today = DateFormat('yyyy-MM-dd').format(DateTime.now());

          // Find today's data in the response
          Map<String, dynamic>? foundTodayData;

          // Iterate through the months in the report
          if (jsonData['report'] is Map<String, dynamic>) {
            (jsonData['report'] as Map<String, dynamic>).forEach((month, entries) {
              if (entries is List) {
                for (var entry in entries) {
                  if (entry['date'] == today) {
                    foundTodayData = entry;
                    break;
                  }
                }
              }
            });
          }

          if (foundTodayData != null) {
            setState(() {
              todayData = foundTodayData;
              isLoading = false;
            });
          } else {
            setState(() {
              errorMessage = 'No data available for today';
              isLoading = false;
            });
          }
        } else {
          setState(() {
            errorMessage = 'Invalid data format received';
            isLoading = false;
          });
        }
      } else {
        setState(() {
          errorMessage = 'Failed to load data: ${response.statusCode}';
          isLoading = false;
        });
      }
    } catch (e) {
      setState(() {
        errorMessage = 'Error: ${e.toString()}';
        isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: isLoading
          ? _buildShimmerEffect()
          : errorMessage.isNotEmpty
          ? _buildErrorMessage()
          : todayData == null
          ? SizedBox()
          : Column(
        children: [
          _buildWaterConsumptionCard(),
        ],
      ),
    );
  }

  Widget _buildShimmerEffect() {
    return Shimmer.fromColors(
      baseColor: GopalCode.cardBackgroundColor.withOpacity(0.5),
      highlightColor: Colors.white,
      child: Container(
        margin: EdgeInsets.symmetric(horizontal: 1, vertical: 8),
        padding: EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: GopalCode.cardBackgroundColor,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  height: 40,
                  width: 40,
                  decoration: BoxDecoration(
                    color: Colors.grey[300],
                    shape: BoxShape.circle,
                  ),
                ),
                SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        height: 20,
                        width: 150,
                        color: Colors.grey[300],
                      ),
                      SizedBox(height: 8),
                      Container(
                        height: 12,
                        width: 200,
                        color: Colors.grey[300],
                      ),
                    ],
                  ),
                ),
              ],
            ),
            SizedBox(height: 24),
            Row(
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      height: 36,
                      width: 100,
                      color: Colors.grey[300],
                    ),
                    SizedBox(height: 8),
                    Container(
                      height: 14,
                      width: 120,
                      color: Colors.grey[300],
                    ),
                  ],
                ),
                Spacer(),
                Container(
                  width: 80,
                  height: 80,
                  decoration: BoxDecoration(
                    color: Colors.grey[300],
                    shape: BoxShape.circle,
                  ),
                ),
              ],
            ),
            SizedBox(height: 16),
            Container(
              height: 10,
              width: double.infinity,
              decoration: BoxDecoration(
                color: Colors.grey[300],
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            SizedBox(height: 12),
            Container(
              height: 14,
              width: 250,
              color: Colors.grey[300],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildErrorMessage() {
    return Container(
      width: double.infinity,
      margin: EdgeInsets.symmetric(horizontal: 1, vertical: 8),
      padding: EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: GopalCode.cardBackgroundColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: GopalCode.cardBorderColor,
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.water_drop_rounded,
            size: 60,
            color: GopalCode.descriptionTextColor.withOpacity(0.7),
          ),
          SizedBox(height: 16),
          Text(
            errorMessage,
            style: GoogleFonts.poppins(
              fontSize: 16,
              fontWeight: FontWeight.w500,
              color: GopalCode.descriptionTextColor,
            ),
            textAlign: TextAlign.center,
          ),
          SizedBox(height: 24),
          ElevatedButton(
            onPressed: fetchTodayData,
            style: ElevatedButton.styleFrom(
              backgroundColor: GopalCode.accentColor,
              padding: EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: Text(
              'Retry',
              style: GoogleFonts.poppins(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildWaterConsumptionCard() {
    // Parse the water consumption as double, defaulting to 0.0 if null or invalid
    double consumption = 0.0;
    if (todayData != null && todayData!['water'] != null) {
      if (todayData!['water'] is num) {
        consumption = (todayData!['water'] as num).toDouble();
      } else if (todayData!['water'] is String && todayData!['water'] != '---') {
        consumption = double.tryParse(todayData!['water'].toString()) ?? 0.0;
      }
    }

    final goal = dailyGoal;
    final goalReached = consumption >= goal;
    final progress = (consumption / goal).clamp(0.0, 1.0);

    // Get today's date
    final today = DateTime.now();

    return Container(
      margin: EdgeInsets.symmetric(horizontal: 1, vertical: 0),
      padding: EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: GopalCode.cardBackgroundColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: GopalCode.cardBorderColor,
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                height: 40,
                width: 40,
                decoration: BoxDecoration(
                  color: GopalCode.accentColor.withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
                child: Center(
                  child: Icon(
                    Icons.water_drop_rounded,
                    color: GopalCode.accentColor,
                    size: 24,
                  ),
                ),
              ),
              SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Yesterday\'s Water Consumption',
                      style: GoogleFonts.poppins(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: GopalCode.headingTextColor,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          SizedBox(height: 24),
          Row(
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        consumption.toString(),
                        style: GoogleFonts.poppins(
                          fontSize: 36,
                          fontWeight: FontWeight.w700,
                          color: GopalCode.headingTextColor,
                        ),
                      ),
                      SizedBox(width: 4),
                      Padding(
                        padding: EdgeInsets.only(bottom: 6),
                        child: Text(
                          'liters',
                          style: GoogleFonts.poppins(
                            fontSize: 16,
                            fontWeight: FontWeight.w400,
                            color: GopalCode.descriptionTextColor,
                          ),
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 6),
                  Text(
                    'Daily goal: ${goal.toString()} liters',
                    style: GoogleFonts.poppins(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                      color: GopalCode.descriptionTextColor,
                    ),
                  ),
                ],
              ),
              Spacer(),
              Container(
                width: 80,
                height: 80,
                child: Stack(
                  children: [
                    CircularProgressIndicator(
                      value: progress,
                      backgroundColor: GopalCode.disabledColor,
                      valueColor: AlwaysStoppedAnimation<Color>(
                        goalReached ? GopalCode.successColor : GopalCode.accentColor,
                      ),
                      strokeWidth: 8,
                    ),
                    Center(
                      child: Icon(
                        goalReached ? Icons.check_circle : Icons.water_drop,
                        color: goalReached ? GopalCode.successColor : GopalCode.accentColor,
                        size: 32,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          SizedBox(height: 16),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: progress,
              backgroundColor: GopalCode.disabledColor,
              valueColor: AlwaysStoppedAnimation<Color>(GopalCode.accentColor),
              minHeight: 10,
            ),
          ),
          SizedBox(height: 12),
          Text(
            goalReached
                ? 'Great job! You reached your water goal today.'
                : 'You drank ${(consumption / goal * 100).toStringAsFixed(0)}% of your daily goal.',
            style: GoogleFonts.poppins(
              fontSize: 14,
              fontWeight: FontWeight.w500,
              color: goalReached ? GopalCode.successColor : GopalCode.descriptionTextColor,
            ),
          ),

        ],
      ),
    );
  }
}