import 'dart:async';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:intl/intl.dart';
import '../utils/Extensions/shared_pref.dart';
import '../utils/loderr.dart';
import 'Auth/Profile/Leaderboard.dart';
import 'Auth/color_codee.dart';
import 'DashboardScreen.dart';

class WaterCheckIn extends StatefulWidget {
  const WaterCheckIn({Key? key}) : super(key: key);

  @override
  _WaterCheckInState createState() => _WaterCheckInState();
}

class _WaterCheckInState extends State<WaterCheckIn> {
  // Form state
  int _currentStep = -1; // Start at -1 for welcome screen, 0-5 for steps, 6 for thank you screen
  int _selectedWaterAmount = 0;
  int _selectedMood = 0;
  int _selectedSleepQuality = 0;
  int _selectedEnergyLevel = 0;
  List<String> _selectedChanges = [];
  final _notesController = TextEditingController();
  bool _isSubmitting = false;
  String _userName = ""; // Store user name

  // Step titles
  final _questionTitles = const [
    'How much water did you drink yesterday?',        // 8 words
    'How are you feeling right now today?',          // 8 words
    'How well did you sleep last night?',            // 8 words
    'What is your current energy level today?',      // 8 words
    'Any physical or emotional changes you noticed?', // 7 words
    'Want to add any additional notes today?',       // 8 words
    'Thank You' // Added thank you step
  ];

  // Options for each step
  final _waterOptions = const ['1ltr', '1.5ltr', '2ltr', '2.5ltr', '3ltr', '3.5ltr','4ltr','4.5ltr','5ltr'];

// Mood options - already 6 options
  final _moodEmojis = const ['😊', '😌', '😰', '😔', '⚡', '😴'];
  final _moodLabels = const ['Happy', 'Calm', 'Anxious', 'Sad', 'Energetic', 'Tired'];
  final _moodApiValues = const {
    'Happy': 'happy', 'Calm': 'calm', 'Anxious': 'anxious',
    'Sad': 'sad', 'Energetic': 'energetic', 'Tired': 'tired'
  };

// Sleep quality options - expand to 6 options
  final _sleepQualityOptions = const [1, 2, 3, 4, 5, 6];
  final _sleepQualityLabels = const ['Very Poor', 'Poor', 'Fair', 'Good', 'Very Good', 'Excellent'];

// Energy options - expand to 6 options
  final _energyOptions = const ['Very Low', 'Low', 'Moderate', 'Good', 'High', 'Very High'];

// Changes options - already 6 options
  final _changesOptions = const ['Relaxed', 'Focused', 'Less Pain', 'Calmer', 'Stressed', 'Irritable'];

  @override
  void initState() {
    super.initState();
    _loadUserName();
  }

  Future<void> _loadUserName() async {
    final name = await getStringAsync('USER_NAME', defaultValue: 'User');
    setState(() {
      _userName = name;
    });
  }

  @override
  void dispose() {
    _notesController.dispose();
    super.dispose();
  }

  void _nextStep() {
    if (_currentStep < _questionTitles.length - 1) {
      setState(() => _currentStep++);
    } else if (_currentStep == _questionTitles.length - 1) {
      // Close the bottom sheet
      Navigator.pop(context, {
        'waterAmount': _selectedWaterAmount > 0 ? _waterOptions[_selectedWaterAmount - 1] : '0ltr',
        'mood': _selectedMood > 0 ? _moodLabels[_selectedMood - 1] : 'Not selected',
        'apiSuccess': true
      });
    }
  }

  void _previousStep() {
    if (_currentStep > -1) setState(() => _currentStep--);
  }

  bool _canProceed() {
    switch (_currentStep) {
      case -1: return true;
      case 0: return _selectedWaterAmount > 0;
      case 1: return _selectedMood > 0;
      case 2: return _selectedSleepQuality > 0;
      case 3: return _selectedEnergyLevel > 0;
      case 4: return true;
      case 5: return true;
      case 6: return true;
      default: return true;
    }}

  Future<void> _submitData() async {
    if (_isSubmitting) return;
    setState(() => _isSubmitting = true);

    try {
      final userId = await getStringAsync('USER_ID', defaultValue: '');
      // Format date as MM-dd-yyyy to match your successful Postman example
      final todayDate = DateFormat('dd-MM-yyyy').format(DateTime.now());

      // Convert the numeric selections to actual values
      final String waterAmount = _selectedWaterAmount > 0 ? _waterOptions[_selectedWaterAmount - 1] : '0';
      final String energyLevel = _selectedEnergyLevel > 0 ? _energyOptions[_selectedEnergyLevel - 1] : 'Medium';
     // final String sleepQuality = _selectedSleepQuality > 0 ? _sleepQualityLabels[_selectedSleepQuality - 1] : 'Average';
      final int sleepQuality = _selectedSleepQuality > 0 ? _selectedSleepQuality : 3; // Default to 3 if not selected


      // Create a map that matches your successful Postman example format
      final Map<String, dynamic> formData = {
        'user_id': userId,
        'date': todayDate,
        'water': waterAmount, // Use the actual water amount value (e.g., "2ltr")
        // Make sure mood is one of the valid values the API expects
        'mood': _selectedMood > 0
            ? _moodApiValues[_moodLabels[_selectedMood - 1]] ?? 'neutral'
            : 'neutral',
        'sleep_quality': sleepQuality, // Use the actual sleep quality text
        'energy_level': energyLevel, // Use the actual energy level text
        'changes': _selectedChanges.isEmpty ? 'none' : _selectedChanges.join(','),
        'notes': _notesController.text.isEmpty ? 'none' : _notesController.text.trim(),
      };

      print('33333333333333333333333333333333333333333333333333333333');
      print('Submitting form data: $formData');
      print('33333333333333333333333333333333333333333333333333333333');

      // Try JSON format first since that worked in Postman
      final jsonResponse = await http.post(
        Uri.parse('https://squaretech.info/alkylifeapp/api/water_checkin.php'),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
        body: jsonEncode(formData),
      ).timeout(const Duration(seconds: 15));

      print('JSON Response status: ${jsonResponse.statusCode}');
      print('JSON Response body: ${jsonResponse.body}');

      if (jsonResponse.statusCode == 200) {
        // Success with JSON
        setState(() {
          _currentStep = 6;
          _isSubmitting = false;
        });
        await Future.delayed(const Duration(seconds: 2));

        //Navigate to dashboard and PREVENT going back (replaces current screen)
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => DashboardScreen()),
        );
        return;
      }

      // If JSON fails, try form-urlencoded as fallback
      final response = await http.post(
        Uri.parse('https://squaretech.info/alkylifeapp/api/api/water_checkin.php'),
        headers: {
          'Content-Type': 'application/x-www-form-urlencoded',
          'Accept': 'application/json',
        },
        body: formData,
      ).timeout(const Duration(seconds: 15));

      print('Form Response status: ${response.statusCode}');
      print('Form Response body: ${response.body}');

      if (response.statusCode == 200) {
        setState(() {
          _currentStep = 6;
          _isSubmitting = false;
        });

        await Future.delayed(const Duration(seconds: 2));

        // Navigate to dashboard and PREVENT going back (replaces current screen)
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => DashboardScreen()),
        );
        return;
      }

      // If both attempts fail, show error
      _showErrorSnackBar('Failed to submit data. Please check input values.');

    } on TimeoutException {
      _showErrorSnackBar('Request timed out. Please check your connection and try again.');
    } catch (e) {
      print('Error during submission: $e');
      _showErrorSnackBar('Error: ${e.toString()}');
    } finally {
      if (mounted) {
        setState(() => _isSubmitting = false);
      }
    }
  }



  void _showErrorSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
    setState(() => _isSubmitting = false);
  }

  @override
  Widget build(BuildContext context) {
    final screenSize = MediaQuery.of(context).size;
    final bottomPadding = MediaQuery.of(context).viewPadding.bottom;
    final isSmallScreen = screenSize.width < 360;
    final titleFontSize = isSmallScreen ? 20.0 : 24.0;
    final subtitleFontSize = isSmallScreen ? 14.0 : 16.0;
    final horizontalPadding = screenSize.width * 0.05;
    final verticalPadding = screenSize.height * 0.02;

    return Container(
      constraints: BoxConstraints(maxHeight: screenSize.height * 0.90),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Drag handle
          Container(
            margin: EdgeInsets.only(top: verticalPadding),
            width: 40, height: 5,
            decoration: BoxDecoration(
              color: GopalCode.accentColor.withOpacity(0.3),
              borderRadius: BorderRadius.circular(8),
            ),
          ),

          // Title and step indicator - hide on welcome and thank you screens
          if (_currentStep >= 0 && _currentStep < 6)
            Padding(
              padding: EdgeInsets.fromLTRB(
                  horizontalPadding, verticalPadding * 2,
                  horizontalPadding, verticalPadding
              ),
              child: Column(
                children: [
                  Text(
                    _questionTitles[_currentStep],
                    style: _getTitleStyle(titleFontSize),
                    textAlign: TextAlign.center,
                  ),


                ],
              ),
            ),

          // Current step content
          Expanded(
            child: SingleChildScrollView(
              physics: ClampingScrollPhysics(),
              child: AnimatedSwitcher(
                duration: Duration(milliseconds: 500),
                switchInCurve: Curves.easeOutQuint,
                switchOutCurve: Curves.easeInQuint,
                transitionBuilder: (Widget child, Animation<double> animation) {
                  return FadeTransition(
                    opacity: CurvedAnimation(parent: animation, curve: Interval(0.0, 0.8)),
                    child: SlideTransition(
                      position: Tween<Offset>(begin: Offset(0.3, 0), end: Offset.zero)
                          .animate(CurvedAnimation(parent: animation, curve: Curves.easeOut)),
                      child: child,
                    ),
                  );
                },
                child: _buildCurrentStep(context, subtitleFontSize, horizontalPadding),
              ),
            ),
          ),
          if (_currentStep >= 0 && _currentStep < 6)
            Padding(
              padding: EdgeInsets.only(bottom: 116),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(
                  _questionTitles.length - 1, // Don't include thank you screen in dots
                      (index) => Container(
                    margin: EdgeInsets.symmetric(horizontal: 3),
                    width: 8,
                    height: 8,
                    decoration: BoxDecoration(
                      color: _currentStep == index ? GopalCode.accentColor : Colors.grey.withOpacity(0.3),
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
              ),
            ),
          // Navigation buttons
          Padding(
            padding: EdgeInsets.all(horizontalPadding),
            child: Row(
              children: [
                // Welcome screen and first step don't need back button
                if (_currentStep > 0 && _currentStep < 6)
                  Expanded(
                    flex: 1,
                    child: OutlinedButton(
                      onPressed: _previousStep,
                      child: Text(
                        'Back',
                        style: TextStyle(
                          fontFamily: GoogleFonts.poppins().fontFamily,
                          fontSize: subtitleFontSize,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: GopalCode.accentColor,
                        side: BorderSide(color: GopalCode.accentColor),
                        minimumSize: Size(0, 56),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                      ),
                    ),
                  ),
                if (_currentStep > 0 && _currentStep < 6) SizedBox(width: 10),
                Expanded(
                  flex: 2,
                  child: ElevatedButton(
                    onPressed: (_isSubmitting || !_canProceed()) ? null :
                    (_currentStep == 5) ? _submitData : _nextStep,
                    child: _isSubmitting
                        ? SizedBox(
                      height: 20, width: 20,
                      child: GopalLoader.newtonLoader(),
                    )
                        : Text(
                      _getButtonText(),
                      style: TextStyle(
                        fontFamily: GoogleFonts.poppins().fontFamily,
                        fontSize: subtitleFontSize,
                        fontWeight: FontWeight.w500,
                        color: Colors.white,
                      ),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: GopalCode.accentColor,
                      disabledBackgroundColor: GopalCode.accentColor.withOpacity(0.3),
                      disabledForegroundColor: Colors.white.withOpacity(0.5),
                      minimumSize: Size(double.infinity, 56),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                      elevation: 3,
                    ),
                  ),
                ),


              ],
            ),
          ),
          SizedBox(height: bottomPadding > 0 ? bottomPadding : 16),
        ],
      ),
    );
  }

  String _getButtonText() {
    switch (_currentStep) {
      case -1: return "Start Check-in";
      case 5: return "Submit";
      case 6: return "Done";
      default: return "Next";
    }
  }

  TextStyle _getTitleStyle(double fontSize) => TextStyle(
    fontSize: fontSize,
    fontWeight: FontWeight.bold,
    color: GopalCode.headingTextColor,
    fontFamily: GoogleFonts.poppins().fontFamily,
    height: 1.2,
    shadows: [Shadow(offset: Offset(0, 2), blurRadius: 4, color: Colors.black.withOpacity(0.2))],
  );

  Widget _buildCurrentStep(BuildContext context, double subtitleFontSize, double horizontalPadding) {
    final screenWidth = MediaQuery.of(context).size.width;
    final key = ValueKey(_currentStep);

    if (_currentStep == -1) {
      // Get current time to personalize greeting
      final hour = DateTime.now().hour;
      String greeting;
      String timeIcon;

      if (hour < 12) {
        greeting = "Good morning";
        timeIcon = "🌅";
      } else if (hour < 17) {
        greeting = "Good afternoon";
        timeIcon = "☀️";
      } else if (hour < 21) {
        greeting = "Good evening";
        timeIcon = "🌆";
      } else {
        greeting = "Good night";
        timeIcon = "🌙";
      }

      return Padding(
        padding: const EdgeInsets.all(30.0),
        child: Container(
          key: key,
          //padding: EdgeInsets.symmetric(horizontal: horizontalPadding, vertical: 20),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(32),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.1),
                blurRadius: 20,
                offset: Offset(0, 10),
              ),
            ],
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Animated greeting bubble
              Container(
                margin: EdgeInsets.only(bottom: 20),
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    // Outer circle
                    Container(
                      width: 120,
                      height: 120,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: GopalCode.accentColor.withOpacity(0.1),
                      ),
                    ),

                    // Middle circle with animation
                    TweenAnimationBuilder(
                      tween: Tween<double>(begin: 0.0, end: 1.0),
                      duration: Duration(seconds: 2),
                      builder: (context, double value, child) {
                        return Transform.scale(
                          scale: 0.8 + (value * 0.1),
                          child: Container(
                            width: 100,
                            height: 100,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: GopalCode.accentColor.withOpacity(0.2),
                            ),
                          ),
                        );
                      },
                    ),

                    // Inner circle with icon
                    Container(
                      width: 80,
                      height: 80,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.white,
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
                          timeIcon,
                          style: TextStyle(fontSize: 36),
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              // Personalized greeting with animation
              TweenAnimationBuilder(
                tween: Tween<double>(begin: 0.0, end: 1.0),
                duration: Duration(milliseconds: 1000),
                builder: (context, double value, child) {
                  return Opacity(
                    opacity: value,
                    child: Transform.translate(
                      offset: Offset(0, 20 * (1 - value)),
                      child: child,
                    ),
                  );
                },
                child: Text(
                  "$greeting,",
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.w500,
                    color: GopalCode.headingTextColor,
                    fontFamily: GoogleFonts.poppins().fontFamily,
                    height: 1.2,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),

              // User name with stylish font
              Text(
                "$_userName",
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: GopalCode.headingTextColor,
                  fontFamily: GoogleFonts.poppins().fontFamily,
                  height: 1.2,
                ),
                textAlign: TextAlign.center,
              ),

              SizedBox(height: 30),

              // Divider
              Container(
                width: screenWidth * 0.4,
                height: 2,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      GopalCode.accentColor.withOpacity(0.3),
                      GopalCode.accentColor,
                      GopalCode.accentColor.withOpacity(0.3),
                    ],
                    stops: [0.0, 0.5, 1.0],
                  ),
                ),
              ),

              SizedBox(height: 30),

              // Wellness message
              Text(
                "Take a moment for your wellness check-in",
                style: TextStyle(
                  fontSize: subtitleFontSize,
                  color: GopalCode.descriptionTextColor,
                  fontFamily: GoogleFonts.poppins().fontFamily,
                  letterSpacing: 0.2,
                  height: 1.4,
                ),
                textAlign: TextAlign.center,
              ),

              SizedBox(height: 35),

              // Status message instead of button
              Container(
                padding: EdgeInsets.symmetric(vertical: 12, horizontal: 25),
                decoration: BoxDecoration(
                  color: GopalCode.accentColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: GopalCode.accentColor.withOpacity(0.5),
                    width: 1,
                  ),
                ),
                child: Text(
                  "Ready when you are",
                  style: TextStyle(
                    color: GopalCode.accentColor,
                    fontSize: subtitleFontSize,
                    fontWeight: FontWeight.w500,
                    fontFamily: GoogleFonts.poppins().fontFamily,
                  ),
                ),
              ),
              // Subtle indicator
              Padding(
                padding: EdgeInsets.only(top: 25),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.keyboard_arrow_down,
                      color: Colors.black26,
                      size: 20,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      );
    }
    // Thank you screen
    // Thank you screen
    if (_currentStep == 6) {
      return Padding(
        padding: const EdgeInsets.all(27.0),
        child: Container(
          key: key,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(32),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.1),
                blurRadius: 20,
                offset: Offset(0, 10),
              ),
            ],
          ),
          child: Padding(
            padding: const EdgeInsets.all(20.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Animated success bubble
                Container(
                  margin: EdgeInsets.only(bottom: 20),
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      // Outer circle
                      Container(
                        width: 120,
                        height: 120,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: GopalCode.successColor.withOpacity(0.1),
                        ),
                      ),

                      // Middle circle with animation
                      TweenAnimationBuilder(
                        tween: Tween<double>(begin: 0.0, end: 1.0),
                        duration: Duration(seconds: 2),
                        builder: (context, double value, child) {
                          return Transform.scale(
                            scale: 0.8 + (value * 0.1),
                            child: Container(
                              width: 100,
                              height: 100,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: GopalCode.successColor.withOpacity(0.2), // Light success
                              ),
                            ),
                          );
                        },
                      ),

                      // Inner circle with success icon
                      Container(
                        width: 80,
                        height: 80,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: Colors.white,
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
                            "✅",
                            style: TextStyle(
                              fontSize: 36,
                              color: Color(0xFF00B5AD),
                            ),
                          )
                        ),
                      ),
                    ],
                  ),
                ),

                // Thank you message with animation
                TweenAnimationBuilder(
                  tween: Tween<double>(begin: 0.0, end: 1.0),
                  duration: Duration(milliseconds: 1000),
                  builder: (context, double value, child) {
                    return Opacity(
                      opacity: value,
                      child: Transform.translate(
                        offset: Offset(0, 20 * (1 - value)),
                        child: child,
                      ),
                    );
                  },
                  child: Text(
                    "Thank You!",
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.w500,
                      color: GopalCode.headingTextColor,
                      fontFamily: GoogleFonts.poppins().fontFamily,
                      height: 1.2,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),

                // User name with stylish font
                Text(
                  "$_userName",
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: GopalCode.headingTextColor,
                    fontFamily: GoogleFonts.poppins().fontFamily,
                    height: 1.2,
                  ),
                  textAlign: TextAlign.center,
                ),

                SizedBox(height: 30),

                // Divider
                Container(
                  width: screenWidth * 0.4,
                  height: 2,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        GopalCode.accentColor.withOpacity(0.3),
                        GopalCode.accentColor,
                        GopalCode.accentColor.withOpacity(0.3),
                      ],
                      stops: [0.0, 0.5, 1.0],
                    ),
                  ),
                ),

                SizedBox(height: 30),

                // Success message
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Text(
                    "Thanks for checking in today. Your wellness journey matters to us.",
                    style: TextStyle(
                      fontSize: subtitleFontSize,
                      color: GopalCode.descriptionTextColor,
                      fontFamily: GoogleFonts.poppins().fontFamily,
                      letterSpacing: 0.2,
                      height: 1.4,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),

                SizedBox(height: 35),

                // Status container
                Container(
                  padding: EdgeInsets.symmetric(vertical: 12, horizontal: 20),
                  decoration: BoxDecoration(
                    color: GopalCode.accentColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(15),
                    border: Border.all(
                      color: GopalCode.accentColor.withOpacity(0.5),
                      width: 1,
                    ),
                  ),
                  child: Text(
                    "Progress saved successfully",
                    style: TextStyle(
                      color: GopalCode.accentColor,
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                      fontFamily: GoogleFonts.poppins().fontFamily,
                    ),
                  ),
                ),

                // Next session indicator
                Padding(
                  padding: EdgeInsets.only(top: 25),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.calendar_today,
                        color: GopalCode.disabledColor,
                        size: 16,
                      ),
                      SizedBox(width: 8),
                      Text(
                        "See you next time",
                        style: TextStyle(
                          color: GopalCode.descriptionTextColor,
                          fontSize: 14,
                          fontFamily: GoogleFonts.poppins().fontFamily,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    // Common step header
    Widget stepHeader(String title) => Column(
      children: [
        SizedBox(height: 16),
        Text(
          title,
          style: TextStyle(
            color: GopalCode.headingTextColor,
            fontSize: subtitleFontSize,
            fontFamily: GoogleFonts.poppins().fontFamily,
            fontWeight: FontWeight.w500,
          ),
          textAlign: TextAlign.center,
        ),
        SizedBox(height: 24),
      ],
    );



    // Build each step based on current index
    switch (_currentStep) {
      case 0: // Water consumption
        return Container(
          key: key,
          padding: EdgeInsets.symmetric(horizontal: horizontalPadding),
          child: Column(
            children: [
              stepHeader('Select your water intake today:'),
              _buildChipOptions(
                options: _waterOptions,
                selectedValue: _selectedWaterAmount,
                onChanged: (value) {
                  setState(() {
                    _selectedWaterAmount = value;
                  });
                },
                type: 'water',
              ),
              SizedBox(height: 20),
            ],
          ),
        );

      case 1: // Mood
        return Container(
          key: key,
          padding: EdgeInsets.symmetric(horizontal: horizontalPadding),
          child: Column(
            children: [
              stepHeader('Select how you feel today:'),
              _buildChipOptions(
                options: _moodEmojis,
                selectedValue: _selectedMood,
                onChanged: (value) {
                  setState(() {
                    _selectedMood = value;
                  });
                },
                type: 'mood',
                labels: _moodLabels,
              ),
              SizedBox(height: 20),
            ],
          ),
        );

      case 2: // Sleep quality
        return Container(
          key: key,
          padding: EdgeInsets.symmetric(horizontal: horizontalPadding),
          child: Column(
            children: [
              stepHeader('Rate your sleep quality last night:'),
              _buildChipOptions(
                options: _sleepQualityOptions.map((e) => e.toString()).toList(),
                selectedValue: _selectedSleepQuality,
                onChanged: (value) {
                  setState(() {
                    _selectedSleepQuality = value;
                  });
                },
                type: 'sleep',
                labels: _sleepQualityLabels,
              ),
              SizedBox(height: 20),
            ],
          ),
        );

      case 3: // Energy level
        return Container(
          key: key,
          padding: EdgeInsets.symmetric(horizontal: horizontalPadding),
          child: Column(
            children: [
              stepHeader('How\'s your energy level right now?'),
              _buildChipOptions(
                options: _energyOptions,
                selectedValue: _selectedEnergyLevel,
                onChanged: (value) {
                  setState(() {
                    _selectedEnergyLevel = value;
                  });
                },
                type: 'energy',
              ),
              SizedBox(height: 20),
            ],
          ),
        );

      case 4: // Changes (Multiple selection)
        return Container(
          key: key,
          padding: EdgeInsets.symmetric(horizontal: horizontalPadding),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              stepHeader('Notice any changes today? (optional)'),
              _buildChipOptions(
                options: _changesOptions,
                selectedValue: _selectedChanges,
                onChanged: (value) {
                  setState(() {
                    _selectedChanges = value;
                  });
                },
                type: 'changes',
                multiSelect: true,
              ),
              SizedBox(height: 20),
            ],
          ),
        );


      case 5: // Notes
        return Container(
          key: key,
          padding: EdgeInsets.symmetric(horizontal: horizontalPadding),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              stepHeader('Anything you want to share? (optional)'),
              TextField(
                controller: _notesController,
                maxLines: 4,
                decoration: InputDecoration(
                  hintText: 'Enter additional notes here...',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: BorderSide(color: GopalCode.textFieldBorderColor),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: BorderSide(color: GopalCode.accentColor),
                  ),
                ),
                style: TextStyle(
                  fontFamily: GoogleFonts.poppins().fontFamily,
                  fontSize: subtitleFontSize,
                ),
              ),
            ],
          ),
        );

      default:
        return SizedBox();
    }
  }

  Widget _buildChipOptions({
    required List<String> options,
    required dynamic selectedValue,
    required Function(dynamic) onChanged,
    required String type,
    List<String>? labels,
    bool multiSelect = false,
  }) {
    final screenWidth = MediaQuery.of(context).size.width;
    final horizontalPadding = screenWidth * 0.05;
    final availableWidth = screenWidth - (horizontalPadding * 2);
    final boxWidth = (availableWidth - 16) / 3;

    // Fixed height for all boxes
    const double boxHeight = 80.0; // Consistent height for all option boxes

    List<List<int>> rows = [];
    for (int i = 0; i < options.length; i += 3) {
      List<int> row = [];
      for (int j = i; j < i + 3 && j < options.length; j++) {
        row.add(j);
      }
      rows.add(row);
    }

    return Column(
      children: rows.map((row) {
        return Padding(
          padding: EdgeInsets.only(bottom: 12),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: row.map((index) {
              String option = options[index];
              String displayText = labels != null && labels.length > index ? labels[index] : option;

              bool isSelected;
              if (multiSelect) {
                isSelected = (selectedValue as List<String>).contains(option);
              } else {
                isSelected = selectedValue == index + 1;
              }

              return InkWell(
                onTap: () {
                  if (multiSelect) {
                    List<String> currentList = List<String>.from(selectedValue as List<String>);
                    if (isSelected) {
                      currentList.remove(option);
                    } else {
                      currentList.add(option);
                    }
                    onChanged(currentList);
                  } else {
                    onChanged(index + 1);
                  }
                },
                borderRadius: BorderRadius.circular(20),
                child: AnimatedContainer(
                  duration: Duration(milliseconds: 200),
                  width: boxWidth,
                  height: boxHeight, // Fixed height for consistency
                  padding: EdgeInsets.symmetric(horizontal: 8, vertical: 8),
                  decoration: BoxDecoration(
                    color: isSelected
                        ? GopalCode.accentColor.withOpacity(0.2)
                        : GopalCode.disabledColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: isSelected
                          ? GopalCode.accentColor
                          : GopalCode.disabledColor.withOpacity(0.3),
                      width: 1.5,
                    ),
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      if (type == 'mood') ...[
                        Text(
                          option,
                          style: TextStyle(fontSize: 16,), // Slightly smaller emoji
                        ),
                        SizedBox(height: 2),
                        Flexible(
                          child: Text(
                            displayText,
                            style: TextStyle(
                              color: isSelected ? GopalCode.accentColor : GopalCode.headingTextColor,
                              fontFamily: GoogleFonts.poppins().fontFamily,
                              fontWeight: isSelected ? FontWeight.w900 : FontWeight.w700,
                              fontSize: 11, // Slightly smaller text
                            ),
                            textAlign: TextAlign.center,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ] else ...[
                        Flexible(
                          child: Text(
                            displayText,
                            style: TextStyle(
                              color: isSelected ? GopalCode.accentColor : GopalCode.headingTextColor,
                              fontFamily: GoogleFonts.poppins().fontFamily,
                              fontWeight: isSelected ? FontWeight.w900 : FontWeight.w700,
                              fontSize: 11, // Consistent smaller text size
                            ),
                            textAlign: TextAlign.center,
                            maxLines: 3, // Allow more lines for longer text
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              );
            }).toList(),
          ),
        );
      }).toList(),
    );
  }

}

void showWaterCheckInBottomSheet(BuildContext context) async {
  final result = await showModalBottomSheet<Map<String, dynamic>>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (context) => SafeArea(
      child: Container(
        padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
        child: WaterCheckIn(),
      ),
    ),
  );

  if (result != null) {
    if (result['apiSuccess'] == true) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Check-in completed successfully!'),
          backgroundColor: GopalCode.successColor,
        ),
      );

      // Handle view progress action if requested
      if (result['viewProgress'] == true) {
        // Navigate to progress screen
        // TODO: Implement navigation to progress screen
        // Navigator.push(context, MaterialPageRoute(builder: (context) => ProgressScreen()));
      }
    }
  }
}