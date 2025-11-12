import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../testing.dart';
import 'Auth/Profile/Leaderboard.dart';
import 'Auth/color_codee.dart';
import 'TodaysWaterConsumption.dart';
import 'WaterCharegRecord.dart';

class WaterTrackerWidget extends StatelessWidget {
  final String userName;
  final Function showWaterCheckInBottomSheet;

  const WaterTrackerWidget({
    Key? key,
    required this.userName,
    required this.showWaterCheckInBottomSheet,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [

        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 15.0, vertical: 10.0),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,  // Use min to constrain the Column size
              children: [
                Container(
                  width: double.infinity,
                  decoration: BoxDecoration(
                    gradient: GopalCode.cardBackgroundGradient,
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.1),
                        blurRadius: 6,
                        offset: Offset(0, 1),
                      ),
                    ],
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,  // Use min to prevent expansion
                    children: [
                      SizedBox(height: 20),

                      // Header row with icon and greeting
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 20.0),
                        child: GestureDetector(
                          onTap: () {
                            showWaterCheckInBottomSheet(context);
                          },
                          child: Row(
                            children: [
                              // Water icon in circle
                              Container(
                                width: 60,
                                height: 60,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: GopalCode.accentColor.withOpacity(0.1),
                                  border: Border.all(
                                    color: GopalCode.accentColor.withOpacity(0.5),
                                    width: 2,
                                  ),
                                ),
                                child: Center(
                                  child: Text(
                                    '💧',
                                    style: TextStyle(fontSize: 24),
                                  ),
                                ),
                              ),
                              SizedBox(width: 15),
                              // Greeting
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      "Hi $userName,",
                                      style: GoogleFonts.poppins(
                                        fontSize: 18,
                                        fontWeight: FontWeight.w500,
                                        color: GopalCode.headingTextColor,
                                      ),
                                    ),
                                    Text(
                                      "Ready to check in Today",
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
                        ),
                      ),

                      SizedBox(height: 20),

                      // Divider
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 20.0),
                        child: Container(
                          height: 1,
                          color: GopalCode.cardBorderColor,
                        ),
                      ),

                      SizedBox(height: 20),

                      // Progress section
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 20.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Progress label
                            Text(
                              "Treated water progress tracker",
                              style: GoogleFonts.poppins(
                                fontSize: 14,
                                fontWeight: FontWeight.w500,
                                color: GopalCode.headingTextColor,
                              ),
                            ),

                            SizedBox(height: 10),

                            // Progress bar
                            ClipRRect(
                              borderRadius: BorderRadius.circular(10),
                              child: LinearProgressIndicator(
                                value: 0.5, // 50% progress
                                minHeight: 10,
                                backgroundColor: GopalCode.accentColor.withOpacity(0.1),
                                valueColor: AlwaysStoppedAnimation<Color>(GopalCode.accentColor),
                              ),
                            ),

                            SizedBox(height: 5),

                            // Small caption
                            Text(
                              "Complete 100% of your daily goal Today! Every step counts",
                              style: GoogleFonts.poppins(
                                fontSize: 12,
                                color: GopalCode.descriptionTextColor.withOpacity(0.7),
                              ),
                            ),
                          ],
                        ),
                      ),

                      SizedBox(height: 20),

                      // First Check-in Button
                      Padding(
                        padding: const EdgeInsets.only(left: 8.0,right: 8),
                        child: Row(
                          children: [
                            Expanded(
                              child: GestureDetector(
                                // onTap: () async {
                                //
                                //   //showWaterCheckInBottomSheet(context);
                                //   CheckInService checkInService = CheckInService();
                                //   bool isCheckedIn = await checkInService.isUserCheckedIn();
                                //
                                //
                                //
                                //   if (isCheckedIn) {
                                //     showWaterCheckInPopup(context, isCheckedIn);
                                //    // showWaterCheckInBottomSheet(context);
                                //   } else {
                                //     showWaterCheckInBottomSheet(context);
                                //   }
                                // },
                                onTap: () async {
                                  CheckInService checkInService = CheckInService();
                                  bool? isCheckedIn = await checkInService.isUserCheckedIn();

                                  // Handle null case (when API fails or returns no data)
                                  if (isCheckedIn == null) {
                                    // Show error message or default behavior when API fails
                                    print('Unable to get check-in status from API');
                                    showWaterCheckInBottomSheet(context); // Default behavior when API fails
                                    return;
                                  }

                                  // Now you can safely use the boolean value
                                  if (isCheckedIn) {
                                    showWaterCheckInPopup(context, isCheckedIn);
                                  } else {
                                    showWaterCheckInBottomSheet(context);
                                  }
                                },
                                child: Container(
                                  width: double.infinity,
                                  padding: EdgeInsets.symmetric(vertical: 12),
                                  decoration: BoxDecoration(
                                    gradient: GopalCode.buttonGradient,
                                    borderRadius: BorderRadius.circular(16),
                                  ),
                                  child: Center(
                                    child: Text(
                                      "Check-in",
                                      style: GoogleFonts.poppins(
                                        color: Colors.white,
                                        fontSize: 16,
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            SizedBox(width: 10), // Exactly 10 pixel spacing between buttons
                            Expanded(
                              child: GestureDetector(
                                onTap: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(builder: (context) => LeaderboardScreen()),
                                  );
                                },
                                child: Container(
                                  width: double.infinity,
                                  padding: EdgeInsets.symmetric(vertical: 12),
                                  decoration: BoxDecoration(
                                    gradient: GopalCode.buttonGradient,
                                    borderRadius: BorderRadius.circular(16),
                                  ),
                                  child: Center(
                                    child: Text(
                                      "Report",
                                      style: GoogleFonts.poppins(
                                        color: Colors.white,
                                        fontSize: 16,
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),

                      SizedBox(height: 20),
                    ],
                  ),
                ),

                SizedBox(height: 20),
                AudioAnalyticsDashboard(),
                SizedBox(height: 20),

                // Water consumption widget with fixed height
                Container(
                  decoration: BoxDecoration(
                    // color: GopalCode.cardBackgroundColor,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  height: MediaQuery.of(context).size.height * 0.45, // 39% of screen height
                  child: TodayWaterConsumtion(),
                ),
              ],
            ),
          ),
        ),

      ],
    );
  }
  void showWaterCheckInPopup(BuildContext context, bool isCheckedIn) {
    showGeneralDialog(
      context: context,
      barrierDismissible: true,
      barrierLabel: "Dialog",
      transitionDuration: const Duration(milliseconds: 300),
      pageBuilder: (context, animation, secondaryAnimation) {
        return Center(
          child: Material(
            color: Colors.transparent,
            child: Container(
              margin: const EdgeInsets.symmetric(horizontal: 24),
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: GopalCode.cardBackgroundColor,
                borderRadius: BorderRadius.circular(24),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.1),
                    blurRadius: 20,
                    offset: const Offset(0, 10),
                  ),
                ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Check-in icon with animation
                  Container(
                    margin: EdgeInsets.only(bottom: 20),
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        // Outer circle
                        Container(
                          width: 100,
                          height: 100,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: isCheckedIn ?
                            Colors.green.shade500.withOpacity(0.2) :
                            GopalCode.accentColor.withOpacity(0.2),
                          ),
                        ),

                        // Middle circle
                        Container(
                          width: 80,
                          height: 80,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: isCheckedIn ?
                            Colors.green.shade500.withOpacity(0.4) :
                            GopalCode.accentColor.withOpacity(0.4),
                          ),
                        ),

                        // Inner circle with icon
                        Container(
                          width: 60,
                          height: 60,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: GopalCode.cardBackgroundColor,
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.05),
                                blurRadius: 5,
                                offset: Offset(0, 3),
                              ),
                            ],
                          ),
                          child: Center(
                            child: Text(
                              isCheckedIn ? "✓" : "💧",
                              style: TextStyle(fontSize: 26),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  Text(
                    isCheckedIn ? "Check-in" : "Treated Water Check-in",
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: GopalCode.headingTextColor,
                      fontFamily: GoogleFonts.poppins().fontFamily,
                      height: 1.3,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 12),
                  Text(
                    isCheckedIn
                        ? "Your check-in process will start tomorrow."
                        : "Track your treated water consumption efficiently.",
                    style: TextStyle(
                      fontSize: 16,
                      color: GopalCode.descriptionTextColor,
                      fontFamily: GoogleFonts.poppins().fontFamily,
                    ),
                    textAlign: TextAlign.center,
                  ),

                  // Divider
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 20),
                    child: Container(
                      width: 80,
                      height: 2,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            isCheckedIn ? Colors.green.shade500.withOpacity(0.3) : GopalCode.accentColor.withOpacity(0.3),
                            isCheckedIn ? Colors.green.shade500 : GopalCode.accentColor,
                            isCheckedIn ? Colors.green.shade500.withOpacity(0.3) : GopalCode.accentColor.withOpacity(0.3),
                          ],
                          stops: [0.0, 0.5, 1.0],
                        ),
                      ),
                    ),
                  ),

                  // Description text
                  Text(
                    isCheckedIn
                        ? "Your water consumption tracking will begin with your next scheduled check-in."
                        : "Start tracking your water consumption for improved health and wellness monitoring.",
                    style: TextStyle(
                      fontSize: 14,
                      color: GopalCode.descriptionTextColor.withOpacity(0.7),
                      fontFamily: GoogleFonts.poppins().fontFamily,
                      height: 1.4,
                    ),
                    textAlign: TextAlign.center,
                  ),

                  const SizedBox(height: 24),

                  // Main action button
                  GestureDetector(
                    onTap: () {
                      if (!isCheckedIn) {
                        // Open check-in bottom sheet if not checked in
                        Navigator.of(context).pop();
                        showWaterCheckInBottomSheet(context);
                      } else {
                        // Just close if already checked in
                        Navigator.of(context).pop();
                      }
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      width: double.infinity,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            isCheckedIn ? Colors.green.shade500 : GopalCode.accentColor,
                            isCheckedIn ? Colors.green.shade500.withOpacity(0.8) : GopalCode.accentColor.withOpacity(0.8),
                          ],
                          begin: Alignment.centerLeft,
                          end: Alignment.centerRight,
                        ),
                        borderRadius: BorderRadius.circular(12),
                        boxShadow: [
                          BoxShadow(
                            color: isCheckedIn ?
                            Colors.green.shade500.withOpacity(0.3) :
                            GopalCode.accentColor.withOpacity(0.3),
                            blurRadius: 8,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Center(
                        child: Text(
                          isCheckedIn ? "OK, Got It" : "Check In Now",
                          style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w600,
                            fontSize: 16,
                            fontFamily: GoogleFonts.poppins().fontFamily,
                          ),
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 12),

                  // Secondary option
                  GestureDetector(
                    onTap: () {
                      Navigator.of(context).pop();
                    },
                    child: Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: Text(
                        "Cancel",
                        style: TextStyle(
                          color: GopalCode.descriptionTextColor.withOpacity(0.7),
                          fontSize: 14,
                          fontFamily: GoogleFonts.poppins().fontFamily,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
      transitionBuilder: (context, anim1, anim2, child) {
        return FadeTransition(
          opacity: anim1,
          child: SlideTransition(
            position: Tween<Offset>(
              begin: const Offset(0, 0.2),
              end: Offset.zero,
            ).animate(CurvedAnimation(
              parent: anim1,
              curve: Curves.easeOut,
            )),
            child: child,
          ),
        );
      },
    );
  }



}