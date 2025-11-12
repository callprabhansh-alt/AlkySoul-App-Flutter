import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;

import '../../../utils/Extensions/shared_pref.dart';
import '../../../utils/loderr.dart';
import '../color_codee.dart';

class LeaderboardScreen extends StatefulWidget {
  const LeaderboardScreen({Key? key}) : super(key: key);

  @override
  State<LeaderboardScreen> createState() => _WaterCheckInReportLeaderboardScreenState();
}

class _WaterCheckInReportLeaderboardScreenState extends State<LeaderboardScreen> {
  List<Map<String, dynamic>> waterData = [];
  bool isLoading = true;
  String errorMessage = '';
  int _selectedDateIndex = 0;

  // Daily water goal in liters
  final double dailyGoal = 4.0;

  @override
  void initState() {
    super.initState();
    _selectedDateIndex = -1;
    waterData = [];
    fetchCheckInData();
  }

  Future<void> fetchCheckInData() async {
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
        print("11111111111111111111111111111111111111111111111111111111111111111111111");
        print(response.body);
        print("11111111111111111111111111111111111111111111111111111111111111111111111");
        final jsonData = json.decode(response.body);

        if (jsonData['success'] == true) {
          if (jsonData['report'] == null ||
              (jsonData['report'] is List && jsonData['report'].isEmpty) ||
              (jsonData['report'] is Map && jsonData['report'].isEmpty)) {
            setState(() {
              errorMessage = 'No data available';
              isLoading = false;
            });
            return;
          }

          Map<String, dynamic> reportData = jsonData['report'];
          List<Map<String, dynamic>> processedData = [];
          final now = DateTime.now();
          final todayString = "${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}";

          reportData.forEach((month, entries) {
            for (var item in entries) {
              if (item['date'] == null) {
                continue;
              }

              try {
                String dateString = item['date'].toString();
                DateTime date = DateTime.parse(dateString);
                double waterConsumption = double.tryParse(item['water'].toString()) ?? 0.0;
                bool goalReached = waterConsumption >= dailyGoal;
                String moodText = item['mood']?.toString() ?? "---";
                IconData moodIcon = _getMoodIcon(moodText);

                Map<String, dynamic> processedItem = {
                  'date': date,
                  'consumption': waterConsumption,
                  'mood': moodText,
                  'moodIcon': moodIcon,
                  'goal': dailyGoal,
                  'goalReached': goalReached,
                  'energy_level': item['energy_level']?.toString() ?? "---",
                  'notes': item['notes']?.toString() ?? "---",
                  'sleep_quality': item['sleep_quality'],
                  'changes': item['changes']?.toString() ?? "---",
                  'isToday': dateString == todayString,
                  'hasData': true,
                };

                processedData.add(processedItem);
              } catch (e) {
                print('Error processing entry: ${e.toString()}');
              }
            }
          });

          // Sort data chronologically (newest first for display)
          processedData.sort((a, b) {
            // If 'a' is today, it should come first (return -1)
            if (a['isToday'] == true && b['isToday'] != true) return -1;
            // If 'b' is today, it should come first (return 1)
            if (b['isToday'] == true && a['isToday'] != true) return 1;
            // For non-today dates, sort newest first
            return (b['date'] as DateTime).compareTo(a['date'] as DateTime);
          });
          setState(() {
            waterData = processedData;
            isLoading = false;
            // Today will be at index 0 after sorting
            _selectedDateIndex = 0;
          });

        } else {
          setState(() {
            waterData = [];
            errorMessage = 'No data available';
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







  IconData _getMoodIcon(String mood) {
    switch (mood?.toLowerCase() ?? '') {
      case 'happy':
        return Icons.sentiment_very_satisfied;
      case 'calm':
        return Icons.sentiment_satisfied_alt;
      case 'energetic':
        return Icons.energy_savings_leaf;
      case 'anxious':
        return Icons.sentiment_dissatisfied;
      case 'sad':
        return Icons.sentiment_very_dissatisfied;
      case 'tired':
        return Icons.nights_stay;
      default:
        return Icons.sentiment_neutral;
    }
  }

  Color _getMoodColor(String mood) {
    switch (mood?.toLowerCase() ?? '') {
      case 'happy':
        return GopalCode.successColor;
      case 'calm':
        return GopalCode.accentColor;
      case 'energetic':
        return GopalCode.buttonGradientStart;
      case 'anxious':
        return GopalCode.warningColor;
      case 'sad':
        return GopalCode.errorColor;
      case 'tired':
        return GopalCode.descriptionTextColor;
      default:
        return GopalCode.disabledColor;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: GopalCode.backgroundColor,
      appBar: AppBar(
        backgroundColor: GopalCode.cardBackgroundColor,
        elevation: 0,
        centerTitle: true,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios, color: GopalCode.iconColor, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'Water Check-in Report',
          style: GoogleFonts.poppins(
            fontSize: 18,
            fontWeight: FontWeight.w600,
            color: GopalCode.headingTextColor,
          ),
        ),
      ),
      // Update the body section in the build method
      body: isLoading
          ? _buildLoadingIndicator()
          : errorMessage.isNotEmpty
          ? _buildErrorMessage()
          : waterData.isEmpty
          ? _buildNoDataMessage()
          : SingleChildScrollView(
        child: Column(
          children: [
            // Date selector
            _buildDateSelector(),

            // Water consumption card
            _buildWaterConsumptionCard(),

            // Mood card
            _buildMoodCard(),
// Add this line:
            _buildAdditionalDetailsCard(),

            // Weekly progress
            _buildMonthlyProgressCard(),


          ],
        ),
      ),
    );
  }
  Widget _buildAdditionalDetailsCard() {
    final selectedData = waterData[_selectedDateIndex];
    final sleepQuality = selectedData['sleep_quality'];
    int sleepQualityValue = 0;

    // Parse sleep quality value from API
    if (sleepQuality is int) {
      sleepQualityValue = sleepQuality;
    } else if (sleepQuality is String) {
      sleepQualityValue = int.tryParse(sleepQuality) ?? 0;
    }

    final energyLevel = selectedData['energy_level'] as String;
    final notes = selectedData['notes'] as String;

    return Container(
      margin: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      padding: EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: GopalCode.cardBackgroundColor,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: Offset(0, 5),
          )
        ],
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
              // Sleep Quality Box
              Expanded(
                flex: 1,
                child: Container(
                  padding: EdgeInsets.all(12),
                  height: 120,
                  decoration: BoxDecoration(
                    color: GopalCode.backgroundColor,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: GopalCode.cardBorderColor,
                      width: 1,
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        height: 36,
                        width: 36,
                        decoration: BoxDecoration(
                          color: GopalCode.buttonGradientStart.withOpacity(0.1),
                          shape: BoxShape.circle,
                        ),
                        child: Center(
                          child: Icon(
                            Icons.nightlight_outlined,
                            color: GopalCode.buttonGradientStart,
                            size: 20,
                          ),
                        ),
                      ),
                      SizedBox(height: 8),
                      Text(
                        'Sleep Quality',
                        style: GoogleFonts.poppins(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: GopalCode.headingTextColor,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      SizedBox(height: 8),
                      // Fixed: Show exact number of yellow stars based on API value
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: List.generate(5, (index) {
                          return Padding(
                            padding: EdgeInsets.symmetric(horizontal: 1),
                            child: Icon(
                              // Show filled star if index is less than sleepQualityValue
                              index < sleepQualityValue ? Icons.star : Icons.star_border,
                              // Yellow for filled stars, gray for empty
                              color: index < sleepQualityValue
                                  ? Colors.amber
                                  : GopalCode.disabledColor,
                              size: 16,
                            ),
                          );
                        }),
                      ),
                    ],
                  ),
                ),
              ),

              SizedBox(width: 12),

              // Energy Level Box - Right Side
              Expanded(
                flex: 1,
                child: Container(
                  padding: EdgeInsets.all(12),
                  height: 120,
                  decoration: BoxDecoration(
                    color: GopalCode.backgroundColor,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: GopalCode.cardBorderColor,
                      width: 1,
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        height: 36,
                        width: 36,
                        decoration: BoxDecoration(
                          color: GopalCode.accentColor.withOpacity(0.1),
                          shape: BoxShape.circle,
                        ),
                        child: Center(
                          child: Icon(
                            Icons.bolt,
                            color: GopalCode.accentColor,
                            size: 20,
                          ),
                        ),
                      ),
                      SizedBox(height: 8),
                      Text(
                        'Energy Level',
                        style: GoogleFonts.poppins(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: GopalCode.headingTextColor,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      SizedBox(height: 8),
                      Text(
                        energyLevel,
                        style: GoogleFonts.poppins(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: Colors.green,
                        ),
                        textAlign: TextAlign.center,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),

          SizedBox(height: 16),

          // Notes Box
          if (notes.isNotEmpty && notes != "---")
            Container(
              width: double.infinity,
              padding: EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: GopalCode.backgroundColor,
                borderRadius: BorderRadius.circular(8),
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
                        height: 36,
                        width: 36,
                        decoration: BoxDecoration(
                          color: GopalCode.buttonGradientEnd.withOpacity(0.1),
                          shape: BoxShape.circle,
                        ),
                        child: Center(
                          child: Icon(
                            Icons.notes,
                            color: GopalCode.buttonGradientEnd,
                            size: 20,
                          ),
                        ),
                      ),
                      SizedBox(width: 12),
                      Text(
                        'Notes',
                        style: GoogleFonts.poppins(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: GopalCode.headingTextColor,
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 12),
                  Text(
                    notes,
                    style: GoogleFonts.poppins(
                      fontSize: 14,
                      color: GopalCode.descriptionTextColor,
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
  Widget _buildLoadingIndicator() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          GopalLoader.newtonLoader(),
          SizedBox(height: 16),
          Text(
            'Loading your water check-in data...',
            style: GoogleFonts.poppins(
              fontSize: 16,
              color: GopalCode.descriptionTextColor,
            ),
          ),
        ],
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
            onPressed: fetchCheckInData,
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

  Widget _buildNoDataMessage() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.water_drop_outlined,
            size: 60,
            color: GopalCode.accentColor.withOpacity(0.7),
          ),
          SizedBox(height: 16),
          Text(
            'No water check-in data available',
            style: GoogleFonts.poppins(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: GopalCode.headingTextColor,
            ),
          ),
          SizedBox(height: 8),
          Text(
            'Start tracking your water intake to see your progress here.',
            style: GoogleFonts.poppins(
              fontSize: 14,
              color: GopalCode.descriptionTextColor,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildDateSelector() {
    return Container(
      height: 60,
      margin: EdgeInsets.symmetric(vertical: 16),
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: EdgeInsets.symmetric(horizontal: 16),
        itemCount: waterData.length,
        // Add controller to scroll to today's date
        controller: ScrollController(),
        itemBuilder: (context, index) {
          final date = waterData[index]['date'] as DateTime;
          final isSelected = _selectedDateIndex == index;
          final isToday = waterData[index]['isToday'] == true;

          return GestureDetector(
            onTap: () {
              setState(() {
                _selectedDateIndex = index;
              });
            },
            child: Container(
              width: 70,
              margin: EdgeInsets.only(right: 12),
              decoration: BoxDecoration(
                gradient: isSelected ? GopalCode.buttonGradient : null,
                color: isSelected ? null : GopalCode.cardBackgroundColor,
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  BoxShadow(
                    color: GopalCode.accentColor.withOpacity(isSelected ? 0.25 : 0.1),
                    blurRadius: 6,
                    offset: Offset(0, 2),
                  )
                ],
                border: Border.all(
                  color: isToday && !isSelected
                      ? GopalCode.accentColor
                      : (isSelected ? Colors.transparent : GopalCode.cardBorderColor),
                  width: isToday && !isSelected ? 2 : 1,
                ),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    DateFormat('dd').format(date),
                    style: GoogleFonts.poppins(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: isSelected ? Colors.white : GopalCode.headingTextColor,
                    ),
                  ),
                  SizedBox(height: 2),
                  Text(
                    DateFormat('EEE').format(date),
                    style: GoogleFonts.poppins(
                      fontSize: 12,
                      fontWeight: FontWeight.w400,
                      color: isSelected ? Colors.white.withOpacity(0.9) : GopalCode.descriptionTextColor,
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }


  Widget _buildWaterConsumptionCard() {
    final selectedData = waterData[_selectedDateIndex];
    final consumption = selectedData['consumption'] as double;
    final goal = selectedData['goal'] as double;
    final goalReached = selectedData['goalReached'] as bool;
    final progress = (consumption / goal).clamp(0.0, 1.0);

    return Container(
      margin: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      padding: EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: GopalCode.cardBackgroundColor,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: Offset(0, 5),
          )
        ],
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
                      'Yesterday water Consumption',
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
                ? 'Great job! You reached your water goal yesterday.'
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

  Widget _buildMoodCard() {
    final selectedData = waterData[_selectedDateIndex];
    final mood = selectedData['mood'] as String;
    final moodIcon = selectedData['moodIcon'] as IconData;
    final energyLevel = selectedData['energy_level'] as String;
    final changes = selectedData['changes'] as String;

    // Determine mood color
    Color moodColor = _getMoodColor(mood);

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 1),
      padding: const EdgeInsets.all(11),
      decoration: BoxDecoration(
        color: GopalCode.cardBackgroundColor,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 5),
          )
        ],
        border: Border.all(
          color: GopalCode.cardBorderColor,
          width: 1,
        ),
      ),
      child: Column(
        children: [
          // Header Row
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
                    Icons.emoji_emotions_outlined,
                    color: GopalCode.accentColor,
                    size: 24,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Text(
                'Mood Report',
                style: GoogleFonts.poppins(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: GopalCode.headingTextColor,
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),

          // Mood Icon and Text
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: moodColor.withOpacity(0.15),
                  shape: BoxShape.circle,
                ),
                child: Center(
                  child: Icon(
                    moodIcon,
                    color: moodColor,
                    size: 42,
                  ),
                ),
              ),
              const SizedBox(width: 20),
              Text(
                mood,
                style: GoogleFonts.poppins(
                  fontSize: 28,
                  fontWeight: FontWeight.w600,
                  color: moodColor,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),

          // Mood Description
          if(mood != '---')
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: Text(
              'Your mood seems to be ${mood.toLowerCase()} on this day with ${energyLevel.toLowerCase()} energy levels. ${_getMoodMessage(mood)}',
              style: GoogleFonts.poppins(
                fontSize: 12,
                fontWeight: FontWeight.w500,
                color: GopalCode.descriptionTextColor,
                height: 1.5,
              ),
              textAlign: TextAlign.center,
            ),
          ),
          if(mood == '---')
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8,vertical: 8),
              child: Text(
                'Your mood report will start tomorrow',
                style: GoogleFonts.poppins(
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                  color: GopalCode.descriptionTextColor,
                  height: 1.5,
                ),
                textAlign: TextAlign.center,
              ),
            ),

          // Changes Text (if available)
          if(mood != '---')
          if (changes.isNotEmpty && changes != "Focused")
            Padding(
              padding: const EdgeInsets.only(top: 6.0, left: 8, right: 8),
              child: Text(
                'Changes: $changes',
                style: GoogleFonts.poppins(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: GopalCode.descriptionTextColor,
                  height: 1.5,
                ),
                textAlign: TextAlign.center,
              ),
            ),
        ],
      ),
    );
  }

  String _getMoodMessage(String mood) {
    switch (mood.toLowerCase()) {
      case 'happy':
        return 'Perfect hydration may be contributing to your great mood!';
      case 'calm':
        return 'Staying hydrated is helping you feel balanced.';
      case 'energetic':
        return 'Consistent water intake helps maintain positive energy.';
      case 'anxious':
        return 'Try increasing your water intake to help reduce anxiety.';
      case 'sad':
        return 'Drinking more water might help improve your mood and energy levels.';
      case 'tired':
        return 'Dehydration can increase fatigue. Consider drinking more water.';
      default:
        return 'Proper hydration contributes to overall well-being.';
    }
  }

  Widget _buildMonthlyProgressCard() {
    // Calculate monthly stats
    double monthlyAverage = 0;
    double bestDay = 0;
    int goalMetCount = 0;

    for (var data in waterData) {
      double consumption = data['consumption'] as double;
      monthlyAverage += consumption;

      if (consumption > bestDay) {
        bestDay = consumption;
      }

      if (data['goalReached'] as bool) {
        goalMetCount++;
      }
    }

    monthlyAverage = waterData.isNotEmpty ? monthlyAverage / waterData.length : 0;

    // Group by week for better visualization
    // We'll show up to 5 weeks of data (or current month's weeks)
    List<List<Map<String, dynamic>>> weeklyGroupedData = [];

    if (waterData.isNotEmpty) {
      // Sort data by date (oldest first) for grouping
      List<Map<String, dynamic>> sortedData = List.from(waterData);
      sortedData.sort((a, b) => (a['date'] as DateTime).compareTo(b['date'] as DateTime));

      // Group into weeks
      List<Map<String, dynamic>> currentWeek = [];
      DateTime currentWeekStart = (sortedData.first['date'] as DateTime);

      for (var data in sortedData) {
        DateTime date = data['date'] as DateTime;

        // If this is a new week or we've hit max items per week
        if (date.difference(currentWeekStart).inDays >= 7 || currentWeek.length >= 7) {
          if (currentWeek.isNotEmpty) {
            weeklyGroupedData.add(currentWeek);
          }
          currentWeek = [data];
          currentWeekStart = date;
        } else {
          currentWeek.add(data);
        }
      }

      // Add the last week if not empty
      if (currentWeek.isNotEmpty) {
        weeklyGroupedData.add(currentWeek);
      }

      // Limit to 5 most recent weeks for display
      if (weeklyGroupedData.length > 5) {
        weeklyGroupedData = weeklyGroupedData.sublist(weeklyGroupedData.length - 5);
      }
    }

    return Container(
      margin: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      padding: EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: GopalCode.cardBackgroundColor,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: Offset(0, 5),
          )
        ],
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
                    Icons.calendar_month,
                    color: GopalCode.accentColor,
                    size: 20,
                  ),
                ),
              ),
              SizedBox(width: 12),
              Text(
                'Monthly Overview',
                style: GoogleFonts.poppins(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: GopalCode.headingTextColor,
                ),
              ),
            ],
          ),
          SizedBox(height: 20),
          Container(
            height: 200,
            child: weeklyGroupedData.isEmpty
                ? Center(child: Text("No data available", style: GoogleFonts.poppins(color: GopalCode.descriptionTextColor)))
                : ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: weeklyGroupedData.length,
              itemBuilder: (context, weekIndex) {
                List<Map<String, dynamic>> weekData = weeklyGroupedData[weekIndex];
                DateTime weekStartDate = weekData.first['date'] as DateTime;

                return Container(
                  margin: EdgeInsets.only(right: 12),
                  padding: EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: GopalCode.cardBackgroundColor,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: GopalCode.cardBorderColor.withOpacity(0.5),
                      width: 1,
                    ),
                  ),
                  child: Column(
                    children: [
                      // Week label
                      Text(
                        "Week ${weekIndex + 1}",
                        style: GoogleFonts.poppins(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: GopalCode.headingTextColor,
                        ),
                      ),
                      Text(
                        "${DateFormat('MM/dd').format(weekStartDate)}",
                        style: GoogleFonts.poppins(
                          fontSize: 10,
                          color: GopalCode.descriptionTextColor,
                        ),
                      ),
                      SizedBox(height: 8),
                      // Daily bars
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: List.generate(weekData.length, (index) {
                          final data = weekData[index];
                          final consumption = data['consumption'] as double;
                          final goal = data['goal'] as double;
                          final date = data['date'] as DateTime;
                          final progress = (consumption / goal).clamp(0.0, 1.0);
                          final isSelected = _selectedDateIndex == waterData.indexOf(data);

                          return GestureDetector(
                            onTap: () {
                              setState(() {
                                _selectedDateIndex = waterData.indexOf(data);
                              });
                            },
                            child: Container(
                              margin: EdgeInsets.symmetric(horizontal: 4),
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.end,
                                children: [
                                  Container(
                                    width: 24, // Narrower bars to fit more
                                    height: 100 * progress,
                                    decoration: BoxDecoration(
                                      color: isSelected
                                          ? GopalCode.accentColor
                                          : GopalCode.buttonGradientStart,
                                      borderRadius: BorderRadius.circular(4),
                                      boxShadow: isSelected ? [
                                        BoxShadow(
                                          color: GopalCode.accentColor.withOpacity(0.3),
                                          blurRadius: 6,
                                          offset: Offset(0, 3),
                                        )
                                      ] : null,
                                    ),
                                  ),
                                  SizedBox(height: 4),
                                  Text(
                                    DateFormat('E').format(date).substring(0, 1),
                                    style: GoogleFonts.poppins(
                                      fontSize: 10,
                                      fontWeight: FontWeight.w500,
                                      color: isSelected
                                          ? GopalCode.headingTextColor
                                          : GopalCode.descriptionTextColor,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        }),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
          SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _buildStat('Monthly Avg', '${monthlyAverage.toStringAsFixed(1)}L'),
              _buildStat('Best Day', '${bestDay.toStringAsFixed(1)}L'),
              _buildStat('Goal Met', '$goalMetCount/${waterData.length} days'),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStat(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: GoogleFonts.poppins(
            fontSize: 12,
            fontWeight: FontWeight.w500,
            color: GopalCode.descriptionTextColor,
          ),
        ),
        SizedBox(height: 4),
        Text(
          value,
          style: GoogleFonts.poppins(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: GopalCode.headingTextColor,
          ),
        ),
      ],
    );
  }
}