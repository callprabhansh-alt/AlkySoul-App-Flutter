
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'dart:math' as math;
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:intl/intl.dart';

import '../utils/Extensions/shared_pref.dart';
import 'Auth/color_codee.dart';

class AudioSession {
  final String userId;
  final String audioId;
  final String category;
  final bool isCompleted;
  final double completionPercentage;
  final int totalDuration;
  final int listenedDuration;
  final DateTime sessionStartTime;
  final DateTime sessionEndTime;

  AudioSession({
    required this.userId,
    required this.audioId,
    required this.category,
    required this.isCompleted,
    required this.completionPercentage,
    required this.totalDuration,
    required this.listenedDuration,
    required this.sessionStartTime,
    required this.sessionEndTime,
  });

  factory AudioSession.fromJson(Map<String, dynamic> json) {
    DateTime parsedDateTime = DateTime.now();

    if (json['date_time'] != null) {
      try {
        parsedDateTime = DateTime.parse(json['date_time'].toString());
      } catch (e) {
        print('Error parsing date: ${json['date_time']}, using current time');
        parsedDateTime = DateTime.now();
      }
    }

    return AudioSession(
      userId: json['user_id']?.toString() ?? '',
      audioId: json['category_name']?.toString() ?? 'Unknown Audio',
      category: json['category_name']?.toString() ?? 'Unknown',
      isCompleted: true,
      completionPercentage: 100.0,
      totalDuration: 180000,
      listenedDuration: 180000,
      sessionStartTime: parsedDateTime,
      sessionEndTime: parsedDateTime.add(Duration(hours: 1)),
    );
  }

  String get formattedDate {
    return DateFormat('MMM dd, yyyy').format(sessionStartTime);
  }

  String get formattedTime {
    return DateFormat('hh:mm a').format(sessionStartTime);
  }

  String get formattedDateTime {
    return DateFormat('MMM dd, yyyy • hh:mm a').format(sessionStartTime);
  }

  String get timeAgo {
    final now = DateTime.now();
    final difference = now.difference(sessionStartTime);

    if (difference.inDays > 0) {
      return '${difference.inDays} day${difference.inDays == 1 ? '' : 's'} ago';
    } else if (difference.inHours > 0) {
      return '${difference.inHours} hour${difference.inHours == 1 ? '' : 's'} ago';
    } else if (difference.inMinutes > 0) {
      return '${difference.inMinutes} minute${difference.inMinutes == 1 ? '' : 's'} ago';
    } else {
      return 'Just now';
    }
  }
}

class AudioAnalyticsDashboard extends StatefulWidget {
  // Add key parameter to help with widget identification
  const AudioAnalyticsDashboard({Key? key}) : super(key: key);

  @override
  _AudioAnalyticsDashboardState createState() => _AudioAnalyticsDashboardState();
}

class _AudioAnalyticsDashboardState extends State<AudioAnalyticsDashboard>
    with TickerProviderStateMixin, AutomaticKeepAliveClientMixin, WidgetsBindingObserver {

  DateTime selectedDate = DateTime.now();
  late AnimationController _animationController;
  late AnimationController _progressController;
  late AnimationController _statsController;
  late Animation<double> _animation;
  late Animation<double> _statsAnimation;

  List<AudioSession> sessions = [];
  bool isLoading = true;
  String? errorMessage;
  DateTime? _lastRefreshTime;

  @override
  bool get wantKeepAlive => true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this); // Add lifecycle observer

    _animationController = AnimationController(duration: Duration(milliseconds: 1500), vsync: this);
    _progressController = AnimationController(duration: Duration(milliseconds: 2000), vsync: this);
    _statsController = AnimationController(duration: Duration(milliseconds: 1800), vsync: this);
    _animation = CurvedAnimation(parent: _animationController, curve: Curves.easeInOut);
    _statsAnimation = CurvedAnimation(parent: _statsController, curve: Curves.elasticOut);

    _fetchCategoryLogs();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this); // Remove lifecycle observer
    _animationController.dispose();
    _progressController.dispose();
    _statsController.dispose();
    super.dispose();
  }

  // Handle app lifecycle changes
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    super.didChangeAppLifecycleState(state);
    if (state == AppLifecycleState.resumed) {
      // App came to foreground, refresh data
      _refreshDataIfNeeded();
    }
  }

  // Remove the problematic didChangeDependencies method and replace with this
  void _refreshDataIfNeeded() {
    final now = DateTime.now();
    if (_lastRefreshTime == null ||
        now.difference(_lastRefreshTime!).inMinutes >= 1) { // Refresh only if 1 minute has passed
      _fetchCategoryLogs();
      _lastRefreshTime = now;
    }
  }

  // Public method to be called from parent widget
  Future<void> refreshData() async {
    if (mounted) {
      _lastRefreshTime = null; // Force refresh
      await _fetchCategoryLogs();
    }
  }

  // Future<void> _fetchCategoryLogs() async {
  //   if (!mounted) return;
  //
  //   try {
  //     setState(() {
  //       isLoading = true;
  //       errorMessage = null;
  //     });
  //
  //     String userId = await getStringAsync('USER_ID', defaultValue: '');
  //
  //     if (userId.isEmpty) {
  //       if (mounted) {
  //         setState(() {
  //           isLoading = false;
  //           errorMessage = 'User ID not found';
  //         });
  //       }
  //       return;
  //     }
  //
  //     final response = await http.post(
  //       Uri.parse('https://squaretech.info/alkylifeapp/api/get_category_log.php'),
  //       headers: {
  //         'Content-Type': 'application/json',
  //       },
  //       body: jsonEncode({
  //         'user_id': userId,
  //       }),
  //     ).timeout(Duration(seconds: 10)); // Add timeout
  //
  //     if (!mounted) return; // Check if widget is still mounted
  //
  //     if (response.statusCode == 200) {
  //       print("---------------------API Response-----------------------------------");
  //       print(response.body);
  //       print("--------------------------------------------------------");
  //       final Map<String, dynamic> responseData = jsonDecode(response.body);
  //
  //       if (responseData['success'] == true) {
  //         final List<dynamic> data = responseData['data'] ?? [];
  //
  //         setState(() {
  //           sessions = data.map((json) => AudioSession.fromJson(json)).toList();
  //           sessions.sort((a, b) => b.sessionStartTime.compareTo(a.sessionStartTime));
  //           isLoading = false;
  //           _lastRefreshTime = DateTime.now(); // Update last refresh time
  //         });
  //
  //         for (var session in sessions) {
  //           print('Session: ${session.category}, DateTime: ${session.formattedDateTime}, Time ago: ${session.timeAgo}');
  //         }
  //
  //         _animationController.forward();
  //         _progressController.forward();
  //         _statsController.forward();
  //       } else {
  //         setState(() {
  //           isLoading = false;
  //           errorMessage = 'Failed to load data';
  //         });
  //       }
  //     } else {
  //       setState(() {
  //         isLoading = false;
  //         errorMessage = 'Server error: ${response.statusCode}';
  //       });
  //     }
  //   } catch (e) {
  //     if (mounted) {
  //       setState(() {
  //         isLoading = false;
  //         errorMessage = 'Network error: $e';
  //       });
  //     }
  //   }
  // }
  Future<void> _fetchCategoryLogs() async {
    if (!mounted) return;

    try {
      setState(() {
        isLoading = true;
      });

      String userId = await getStringAsync('USER_ID', defaultValue: '');

      if (userId.isEmpty) {
        if (mounted) {
          setState(() {
            isLoading = false;
            sessions = []; // Set empty sessions instead of error
          });
        }
        return;
      }

      final response = await http.post(
        Uri.parse('https://squaretech.info/alkylifeapp/api/get_category_log.php'),
        headers: {
          'Content-Type': 'application/json',
        },
        body: jsonEncode({
          'user_id': userId,
        }),
      ).timeout(Duration(seconds: 10));

      if (!mounted) return;

      if (response.statusCode == 200) {
        print("---------------------API Response-----------------------------------");
        print(response.body);
        print("--------------------------------------------------------");
        final Map<String, dynamic> responseData = jsonDecode(response.body);

        if (responseData['success'] == true) {
          final List<dynamic> data = responseData['data'] ?? [];

          setState(() {
            sessions = data.map((json) => AudioSession.fromJson(json)).toList();
            sessions.sort((a, b) => b.sessionStartTime.compareTo(a.sessionStartTime));
            isLoading = false;
            _lastRefreshTime = DateTime.now();
          });

          for (var session in sessions) {
            print('Session: ${session.category}, DateTime: ${session.formattedDateTime}, Time ago: ${session.timeAgo}');
          }

          _animationController.forward();
          _progressController.forward();
          _statsController.forward();
        } else {
          setState(() {
            isLoading = false;
            sessions = []; // Set empty sessions instead of error
          });
        }
      } else {
        setState(() {
          isLoading = false;
          sessions = []; // Set empty sessions instead of error
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          isLoading = false;
          sessions = []; // Set empty sessions instead of error
        });
      }
    }
  }

  List<DateTime> get availableDates {
    List<DateTime> dates = [];
    final today = DateTime.now();

    for (int i = 0; i < 30; i++) {
      final date = today.subtract(Duration(days: i));
      dates.add(DateTime(date.year, date.month, date.day));
    }

    return dates;
  }

  List<AudioSession> getSessionsForDate(DateTime date) {
    return sessions.where((s) =>
    s.sessionStartTime.year == date.year &&
        s.sessionStartTime.month == date.month &&
        s.sessionStartTime.day == date.day
    ).toList();
  }

  bool hasSessionsForDate(DateTime date) {
    return getSessionsForDate(date).isNotEmpty;
  }

  // Method to group sessions by category with all play times
  Map<String, List<AudioSession>> _groupSessionsByCategory(List<AudioSession> sessions) {
    Map<String, List<AudioSession>> groupedSessions = {};

    for (var session in sessions) {
      if (groupedSessions.containsKey(session.category)) {
        groupedSessions[session.category]!.add(session);
      } else {
        groupedSessions[session.category] = [session];
      }
    }

    // Sort sessions within each category by time (chronological order)
    groupedSessions.forEach((key, value) {
      value.sort((a, b) => a.sessionStartTime.compareTo(b.sessionStartTime));
    });

    return groupedSessions;
  }

  String formatDuration(int milliseconds) {
    final minutes = milliseconds ~/ 60000;
    final hours = minutes ~/ 60;
    if (hours > 0) {
      return '${hours}h ${minutes % 60}m';
    }
    return '${minutes}m';
  }

  Color getCategoryColor(String category) {
    switch (category.toLowerCase()) {
      case 'meditation':
        return Color(0xFF4CAF50);
      case 'emotional healing':
        return Color(0xFF9C27B0);
      case 'music':
        return Color(0xFF2196F3);
      case 'stories':
        return Color(0xFF9C27B0);
      case 'podcast':
        return Color(0xFFFF9800);
      case 'audiobook':
        return Color(0xFF795548);
      case 'nature':
        return Color(0xFF00BCD4);
      default:
        return GopalCode.accentColor;
    }
  }

  IconData getCategoryIcon(String category) {
    switch (category.toLowerCase()) {
      case 'meditation':
        return Icons.self_improvement;
      case 'emotional healing':
        return Icons.favorite;
      case 'music':
        return Icons.music_note;
      case 'stories':
        return Icons.auto_stories;
      case 'podcast':
        return Icons.auto_stories;
      case 'audiobook':
        return Icons.audiotrack;
      case 'nature':
        return Icons.nature_people;
      default:
        return Icons.headphones;
    }
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);

    return RefreshIndicator(
      onRefresh: () async {
        _lastRefreshTime = null; // Force refresh
        await _fetchCategoryLogs();
      },
      child: _buildContent(),
    );
  }

  Widget _buildContent() {
    if (isLoading) {
      return Center(
        child: CircularProgressIndicator(
          valueColor: AlwaysStoppedAnimation<Color>(GopalCode.accentColor),
        ),
      );
    }

    final selectedSessions = getSessionsForDate(selectedDate);

    return SingleChildScrollView(
      padding: EdgeInsets.only(right: 1, left: 1, bottom: 14),
      child: Container(
        decoration: BoxDecoration(
          //color: GopalCode.backgroundColor,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildMainCard(selectedSessions),
          ],
        ),
      ),
    );
  }

  Widget _buildMainCard(List<AudioSession> selectedSessions) {
    final isToday = selectedDate.day == DateTime.now().day &&
        selectedDate.month == DateTime.now().month &&
        selectedDate.year == DateTime.now().year;

    // Always show empty content if no sessions for the selected date OR if all sessions are empty
    final shouldShowEmptyContent = selectedSessions.isEmpty || sessions.isEmpty;

    final totalSessions = selectedSessions.length;
    final completedSessions = selectedSessions.where((s) => s.isCompleted).length;
    final totalListenTime = selectedSessions.fold<int>(0, (sum, s) => sum + s.listenedDuration);
    final avgCompletion = selectedSessions.isEmpty ? 0.0 :
    selectedSessions.map((s) => s.completionPercentage).reduce((a, b) => a + b) / selectedSessions.length;

    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: GopalCode.cardBackgroundGradient,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: GopalCode.cardBorderColor, width: 2),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: GopalCode.accentColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  Icons.headphones,
                  color: GopalCode.accentColor,
                  size: 24,
                ),
              ),
              SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Water Charging Report',
                      style: GoogleFonts.poppins(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: GopalCode.headingTextColor,
                      ),
                    ),
                    Text(
                      'Last 30 Days • Selected: ${DateFormat('EEEE, MMM dd, yyyy').format(selectedDate)}',
                      style: GoogleFonts.poppins(
                        fontSize: 12,
                        color: GopalCode.descriptionTextColor,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          SizedBox(height: 20),
          _buildDateNavigation(),
          SizedBox(height: 20),
          // Always show empty content when no data
          shouldShowEmptyContent
              ? _buildEmptyContent()
              : _buildSessionContent(selectedSessions, totalSessions, completedSessions, totalListenTime, avgCompletion),
        ],
      ),
    );
  }

  Widget _buildDateNavigation() {
    final dates = availableDates;

    return Container(
      height: 90,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: dates.length,
        itemBuilder: (context, index) {
          final date = dates[index];
          final isSelected = date.day == selectedDate.day &&
              date.month == selectedDate.month &&
              date.year == selectedDate.year;

          final sessionsCount = getSessionsForDate(date).length;
          final hasData = hasSessionsForDate(date);

          return GestureDetector(
            onTap: () {
              setState(() {
                selectedDate = DateTime(date.year, date.month, date.day);
              });
              _statsController.reset();
              _statsController.forward();
            },
            child: Container(
              width: 70,
              margin: EdgeInsets.only(right: 12),
              decoration: BoxDecoration(
                gradient: isSelected
                    ? GopalCode.buttonGradient
                    : null,
                color: isSelected ? null : GopalCode.cardBackgroundColor,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                    color: isSelected ? Colors.transparent :
                    hasData ? GopalCode.accentColor.withOpacity(0.3) : GopalCode.cardBorderColor,
                    width: 2
                ),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    '${date.day}',
                    style: GoogleFonts.poppins(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: isSelected ? Colors.white :
                      hasData ? GopalCode.accentColor : GopalCode.disabledColor,
                    ),
                  ),
                  SizedBox(height: 4),
                  Text(
                    ['Sun', 'Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat'][date.weekday % 7],
                    style: GoogleFonts.poppins(
                      fontSize: 12,
                      color: isSelected ? Colors.white.withOpacity(0.8) :
                      hasData ? GopalCode.accentColor.withOpacity(0.7) : GopalCode.descriptionTextColor,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  SizedBox(height: 2),
                  Text(
                    ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'][date.month - 1],
                    style: GoogleFonts.poppins(
                      fontSize: 10,
                      color: isSelected ? Colors.white.withOpacity(0.7) :
                      hasData ? GopalCode.accentColor.withOpacity(0.6) : GopalCode.disabledColor,
                      fontWeight: FontWeight.w400,
                    ),
                  ),
                  if (hasData)
                    Container(
                      margin: EdgeInsets.only(top: 2),
                      width: 6,
                      height: 6,
                      decoration: BoxDecoration(
                        color: isSelected ? Colors.white : GopalCode.accentColor,
                        shape: BoxShape.circle,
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

  // Method to show one row per category with all play times
  Widget _buildSessionContent(List<AudioSession> sessions, int totalSessions, int completedSessions, int totalListenTime, double avgCompletion) {
    final groupedSessions = _groupSessionsByCategory(sessions);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          height: 8,
          decoration: BoxDecoration(
            color: GopalCode.cardBorderColor,
            borderRadius: BorderRadius.circular(4),
          ),
          child: FractionallySizedBox(
            alignment: Alignment.centerLeft,
            widthFactor: avgCompletion / 100,
            child: Container(
              decoration: BoxDecoration(
                gradient: GopalCode.buttonGradient,
                borderRadius: BorderRadius.circular(4),
              ),
            ),
          ),
        ),
        SizedBox(height: 16),
        Text(
          'Sessions Details:',
          style: GoogleFonts.poppins(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: GopalCode.headingTextColor,
          ),
        ),
        SizedBox(height: 12),
        ...groupedSessions.entries.map((entry) => _buildCategoryWithAllTimes(entry.key, entry.value)).toList(),
      ],
    );
  }

  // Method to build category card with all play times
  Widget _buildCategoryWithAllTimes(String category, List<AudioSession> sessions) {
    final categoryColor = getCategoryColor(category);
    final playCount = sessions.length;

    return Container(
      margin: EdgeInsets.only(bottom: 12),
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: GopalCode.cardBackgroundColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: GopalCode.cardBorderColor, width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header row with category name and count
          Row(
            children: [
              Container(
                padding: EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: categoryColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(
                  getCategoryIcon(category),
                  color: categoryColor,
                  size: 16,
                ),
              ),
              SizedBox(width: 12),
              Expanded(
                child: Text(
                  category,
                  style: GoogleFonts.poppins(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: GopalCode.headingTextColor,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              Container(
                padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: categoryColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: categoryColor.withOpacity(0.3)),
                ),
                child: Text(
                  '${playCount} times',
                  style: GoogleFonts.poppins(
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                    color: categoryColor,
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: 12),
          // All play times
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: sessions.asMap().entries.map((entry) {
              int index = entry.key;
              AudioSession session = entry.value;

              return Container(
                padding: EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: categoryColor.withOpacity(0.05),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: categoryColor.withOpacity(0.2)),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      '${index + 1}.',
                      style: GoogleFonts.poppins(
                        fontSize: 8,
                        fontWeight: FontWeight.w600,
                        color: categoryColor,
                      ),
                    ),
                    SizedBox(width: 4),
                    Icon(
                      Icons.access_time,
                      size: 10,
                      color: GopalCode.descriptionTextColor,
                    ),
                    SizedBox(width: 4),
                    Text(
                      session.formattedTime,
                      style: GoogleFonts.poppins(
                        fontSize: 11,
                        color: GopalCode.descriptionTextColor,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              );
            }).toList(),
          ),
          SizedBox(height: 8),
          // Date and completion info
          Row(
            children: [
              Text(
                sessions.first.formattedDate,
                style: GoogleFonts.poppins(
                  fontSize: 11,
                  color: GopalCode.descriptionTextColor,
                  fontStyle: FontStyle.italic,
                ),
              ),
              Spacer(),
              Icon(
                Icons.check_circle,
                color: GopalCode.successColor,
                size: 16,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyContent() {
    final isToday = selectedDate.day == DateTime.now().day &&
        selectedDate.month == DateTime.now().month &&
        selectedDate.year == DateTime.now().year;

    return Column(
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(
              '0',
              style: GoogleFonts.poppins(
                fontSize: 48,
                fontWeight: FontWeight.bold,
                color: Colors.black,
                height: 0.9,
              ),
            ),
            SizedBox(width: 8),
            Padding(
              padding: EdgeInsets.only(bottom: 8),
              child: Text(
                'sessions',
                style: GoogleFonts.poppins(
                  fontSize: 14,
                  color: Colors.grey.shade600,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
            Spacer(),
            Container(
              padding: EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.grey.shade200,
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.water_drop_outlined,
                color: Colors.grey.shade400,
                size: 28,
              ),
            ),
          ],
        ),
        SizedBox(height: 12),
        Text(
          isToday
              ? 'You haven\'t charged water today'
              : 'You didn\'t charge water on ${DateFormat('MMM dd, yyyy').format(selectedDate)}',
          style: GoogleFonts.poppins(
            fontSize: 14,
            color: GopalCode.headingTextColor,
            fontWeight: FontWeight.w600,
          ),
        ),
        SizedBox(height: 8),
        Text(
          isToday
              ? 'Start your water charging session now!'
              : 'Select another date to view your water charging history',
          style: GoogleFonts.poppins(
            fontSize: 13,
            color: GopalCode.descriptionTextColor,
          ),
        ),
        SizedBox(height: 16),
        Container(
          height: 8,
          decoration: BoxDecoration(
            color: GopalCode.cardBorderColor,
            borderRadius: BorderRadius.circular(4),
          ),
        ),
        SizedBox(height: 16),
        Container(
          padding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            color: GopalCode.accentColor.withOpacity(0.1),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
                color: GopalCode.accentColor.withOpacity(0.3),
                width: 1
            ),
          ),
          child: Row(
            children: [
              Icon(
                Icons.lightbulb_outline,
                color: GopalCode.accentColor,
                size: 20,
              ),
              SizedBox(width: 8),
              Expanded(
                child: Text(
                  isToday
                      ? 'Tip: Regular water charging helps improve your wellness journey'
                      : 'Browse through the last 30 days to see your charging patterns',
                  style: GoogleFonts.poppins(
                    fontSize: 12,
                    color: GopalCode.iconColor,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}