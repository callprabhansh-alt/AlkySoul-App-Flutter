import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter_staggered_animations/flutter_staggered_animations.dart';
import 'package:mighty_meditation/screen/selected_allsong.dart';
import '../component/ItemWidget.dart';
import '../main.dart';
import '../model/CourseUpdateWarningPopup.dart';
import '../model/DashboardResponse.dart';
import '../testing.dart';
import '../try.dart';
import '../utils/Extensions/Constants.dart';
import '../utils/Extensions/shared_pref.dart';
import '../utils/Extensions/text_styles.dart';
import '../utils/Extensions/Widget_extensions.dart';
import '../utils/Extensions/decorations.dart';
import '../utils/Extensions/int_extensions.dart';
import '../utils/appWidget.dart';
import '../utils/constant.dart';
import '../utils/colors.dart';
import '../screen/Auth/color_codee.dart';
import 'AudioDetailScreen.dart';
import 'ChooseInterest.dart';
import 'HomeTabAbout.dart';
import 'WaterCheakIn.dart';
import 'Water_Cheack/progressTab.dart';

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter_staggered_animations/flutter_staggered_animations.dart';

// Course Details Model
class CourseDetails {
  final String id;
  final String categoryId;
  final String duration;
  final String water;
  final String title;
  final String description;
  final String aboutHeading;
  final String aboutDescription;
  final String programTitle;
  final Map<String, String>? programs;

  CourseDetails({
    required this.id,
    required this.categoryId,
    required this.duration,
    required this.water,
    required this.title,
    required this.description,
    required this.aboutHeading,
    required this.aboutDescription,
    required this.programTitle,
    this.programs,
  });

  factory CourseDetails.fromJson(Map<String, dynamic> json) {
    Map<String, String> programsMap = {};
    if (json['programs'] != null && json['programs'] is Map) {
      json['programs'].forEach((key, value) {
        programsMap[key.toString()] = value.toString();
      });
    }

    return CourseDetails(
      id: json['id']?.toString() ?? '',
      categoryId: json['category_id']?.toString() ?? '',
      duration: json['duration']?.toString() ?? '',
      water: json['water']?.toString() ?? '',
      title: json['tittle']?.toString() ?? '',
      description: json['description']?.toString() ?? '',
      aboutHeading: json['about_heading']?.toString() ?? '',
      aboutDescription: json['about_discription']?.toString() ?? '',
      programTitle: json['program_tittle']?.toString() ?? '',
      programs: programsMap,
    );
  }
}

class SongListRow extends StatefulWidget {
  const SongListRow({Key? key}) : super(key: key);

  @override
  State<SongListRow> createState() => _SongListRowState();
}

class _SongListRowState extends State<SongListRow> {
  List<Map<String, dynamic>> previousSongs = [];
  List<Map<String, dynamic>> songs = [];
  List<Category> categoryList = [];
  Map<String, CourseDetails> courseDetailsMap = {};
  bool isLoading = true;
  String error = '';
  String? deviceId;
  int currentIndex = 0;
  PageController pageController = PageController();

  final int maxItemsInRow = 3;

  @override
  void initState() {
    super.initState();
    _initializeDeviceId();
  }

  @override
  void dispose() {
    pageController.dispose();
    super.dispose();
  }

  Future<void> _initializeDeviceId() async {
    try {
      deviceId = await getStringAsync('DEVICE_ID', defaultValue: 'oppof15');
      fetchSongs();
    } catch (e) {
      deviceId = 'oppof15';
      fetchSongs();
    }
  }

  Future<void> fetchSongs() async {
    try {
      String deviceIdToUse = deviceId ?? 'oppof15';
      String userId = await getStringAsync('USER_ID', defaultValue: '');
      final response = await http.post(
        Uri.parse('https://squaretech.info/alkylifeapp/api/selectedsong.php'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'user_id': userId.toString(),
        }),
      );

      if (response.statusCode == 200) {
        print("ccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccc");
        print(userId);
        print(response.body);
        print("ccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccc");
        try {
          final Map<String, dynamic> responseData = json.decode(response.body);

          if (responseData.containsKey('user_songm')) {
            List<Map<String, dynamic>> songData = List<Map<String, dynamic>>.from(responseData['user_songm']);

            // Sort to show active courses first
            songData.sort((a, b) {
              String statusA = a['status']?.toString().toLowerCase() ?? 'active';
              String statusB = b['status']?.toString().toLowerCase() ?? 'active';

              // Active courses (not 'inactive') come first
              if (statusA == 'inactive' && statusB != 'inactive') return 1;
              if (statusA != 'inactive' && statusB == 'inactive') return -1;
              return 0; // Keep original order for same status
            });

            // Then reverse if needed (uncomment if you want reverse order within same status)
            // songData = songData.reversed.toList();

            bool dataChanged = !_areListsEqual(songData, previousSongs);

            if (dataChanged) {
              List<Category> convertedSongs = [];
              Set<String> categoryIds = {};

              for (var song in songData) {
                convertedSongs.add(_songToCategory(song));
                categoryIds.add(song['category_id']?.toString() ?? '');
              }

              setState(() {
                songs = songData;
                categoryList = convertedSongs;
                previousSongs = List.from(songData);
                isLoading = false;
              });

              // Fetch course details for each unique category
              for (String categoryId in categoryIds) {
                if (categoryId.isNotEmpty) {
                  await fetchCourseDetails(categoryId);
                }
              }
            } else {
              setState(() {
                isLoading = false;
              });
            }
          } else {
            setState(() {
              error = '';
              isLoading = false;
              songs = [];
              categoryList = [];
              previousSongs = [];
            });
          }
        } catch (jsonError) {
          setState(() {
            error = 'Failed to parse response';
            isLoading = false;
          });
        }
      } else {
        setState(() {
          error = 'Failed to load songs';
          isLoading = false;
        });
      }
    } catch (e) {
      setState(() {
        error = 'Error: $e';
        isLoading = false;
      });
    }
  }

  Future<void> fetchCourseDetails(String categoryId) async {
    try {
      final response = await http.post(
        Uri.parse('https://squaretech.info/alkylifeapp/api/course_details.php'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({
          'category_id': categoryId,
        }),
      );

      if (response.statusCode == 200) {
        print(""
            "");
        print(response.body);

        final data = json.decode(response.body);

        if (data['success'] == true && data['courses'] != null && data['courses'].length > 0) {
          CourseDetails courseDetails = CourseDetails.fromJson(data['courses'][0]);
          setState(() {
            courseDetailsMap[categoryId] = courseDetails;
          });
        }
      }
    } catch (e) {
      print('Error fetching course details for category $categoryId: $e');
    }
  }

  bool _areListsEqual(List<Map<String, dynamic>> list1, List<Map<String, dynamic>> list2) {
    if (list1.length != list2.length) return false;

    for (int i = 0; i < list1.length; i++) {
      var item1 = list1[i];
      var item2 = list2[i];

      if (item1['id'] != item2['id'] ||
          item1['song_details']?['name'] != item2['song_details']?['name'] ||
          item1['song_details']?['image'] != item2['song_details']?['image']) {
        return false;
      }
    }
    return true;
  }

  Category _songToCategory(Map<String, dynamic> song) {
    final songDetails = song['song_details'];

    String imageUrl = '';
    if (songDetails['image'] != null && songDetails['image'].isNotEmpty) {
      imageUrl = songDetails['image'].startsWith('http')
          ? songDetails['image']
          : 'https://api.cymaticwater.in/upload/audio/${songDetails['image']}';
    }

    return Category(
      id: (int.tryParse(song['id']?.toString() ?? '0') ?? 0).toString(),
      name: songDetails['name'] ?? 'Unknown',
      image: imageUrl,
      description: songDetails['description'] ?? 'No description',
      type: songDetails['type'] ?? '',
      categoryName: songDetails['category'] ?? 'Music',
      url: songDetails['url'] ?? '',
      file: songDetails['url'] ?? '',
      categoryId: song['category_id']?.toString() ?? '', // Add category_id to Category model
    );
  }

  Widget _buildSectionHeading(String title) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // Your section heading content here
        ],
      ),
    );
  }

  void _handleItemTap(Category item) async {
    try {
      // Find the corresponding song data for this category
      Map<String, dynamic>? currentSongData;
      try {
        currentSongData = songs.firstWhere(
              (song) => song['category_id']?.toString() == item.categoryId,
          orElse: () => <String, dynamic>{},
        );
      } catch (e) {
        currentSongData = <String, dynamic>{};
      }

      // Check if course is inactive
      bool isInactive = _isCourseInactive(currentSongData);

      if (isInactive) {
        // Show inactive course message
        ScaffoldMessenger.of(context).hideCurrentSnackBar();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Container(
              padding: EdgeInsets.symmetric(vertical: 8.0),
              child: Row(
                children: [
                  Icon(Icons.lock_outline, color: Colors.white, size: 24),
                  SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Course Closed',
                          style: GoogleFonts.poppins(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: Colors.white,
                          ),
                        ),
                        Text(
                          'This course is currently not available.',
                          style: GoogleFonts.poppins(
                            fontSize: 12,
                            color: Colors.white.withOpacity(0.9),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            backgroundColor: Colors.red.shade600,
            duration: Duration(seconds: 3),
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            margin: EdgeInsets.all(12),
            elevation: 6,
            action: SnackBarAction(
              label: 'OK',
              textColor: Colors.white,
              onPressed: () => ScaffoldMessenger.of(context).hideCurrentSnackBar(),
            ),
          ),
        );
        return; // Don't proceed with navigation
      }

      // Existing check-in logic
      CheckInService checkInService = CheckInService();
      bool isCheckedIn = await checkInService.isUserCheckedIn();

      if (isCheckedIn) {
        appStore.clearPlayListForNavigation();
        categoryList.forEach((e) {
          if (e.type != 'series') {
            appStore.playListForNavigation.add(e);
          }
        });

        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => AudioDetailScreen(
              data: item,
              isFromSlidingPanel: false,
            ),
          ),
        );
      } else {
        // Existing check-in required message
        ScaffoldMessenger.of(context).hideCurrentSnackBar();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Container(
              padding: EdgeInsets.symmetric(vertical: 8.0),
              child: Row(
                children: [
                  Icon(Icons.info_outline, color: Colors.white, size: 24),
                  SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Check-In Required',
                          style: GoogleFonts.poppins(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: Colors.white,
                          ),
                        ),
                        Text(
                          'to check in first.',
                          style: GoogleFonts.poppins(
                            fontSize: 12,
                            color: Colors.white.withOpacity(0.9),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            backgroundColor: Colors.orange.shade600,
            duration: Duration(seconds: 3),
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            margin: EdgeInsets.all(12),
            elevation: 6,
            action: SnackBarAction(
              label: 'OK',
              textColor: Colors.white,
              onPressed: () => ScaffoldMessenger.of(context).hideCurrentSnackBar(),
            ),
          ),
        );
      }
    } catch (e) {
      print('Error in onTap handler: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Something went wrong. Please try again.'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  Widget _buildSongCard(Category item, double cardWidth, double cardHeight) {
    // Find the corresponding song data for this category
    Map<String, dynamic>? currentSongData;
    try {
      currentSongData = songs.firstWhere(
            (song) => song['category_id']?.toString() == item.categoryId,
        orElse: () => <String, dynamic>{},
      );
    } catch (e) {
      currentSongData = <String, dynamic>{};
    }

    // Determine if the course is inactive based on status field
    bool isInactive = _isCourseInactive(currentSongData);

    return AnimationConfiguration.staggeredGrid(
      position: categoryList.indexOf(item),
      columnCount: 1,
      duration: Duration(milliseconds: 600),
      child: FlipAnimation(
        duration: Duration(milliseconds: 600),
        flipAxis: FlipAxis.y,
        child: SongCardWithTabs(
          item: item,
          cardWidth: cardWidth,
          cardHeight: cardHeight,
          onTap: () => _handleItemTap(item),
          courseDetails: courseDetailsMap[item.categoryId],
          songs: songs,
          isInactive: isInactive, // Now properly calculated
        ),
      ),
    );
  }
  bool _isCourseInactive(Map<String, dynamic>? songData) {
    if (songData == null || songData.isEmpty) return false;

    try {
      String status = songData['status']?.toString().toLowerCase() ?? 'active';
      return status == 'inactive';
    } catch (e) {
      print('Error checking course status: $e');
      return false; // Default to active if there's an error
    }
  }

  Widget _buildDotIndicator() {
    if (categoryList.isEmpty) return SizedBox.shrink();

    return Container(
      padding: EdgeInsets.symmetric(vertical: 16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: List.generate(
          categoryList.length,
              (index) => AnimatedContainer(
            duration: Duration(milliseconds: 300),
            margin: EdgeInsets.symmetric(horizontal: 4),
            height: 8,
            width: currentIndex == index ? 17 : 9,
            decoration: BoxDecoration(
              color: currentIndex == index ? Colors.green[400] : Colors.grey[400],
              borderRadius: BorderRadius.circular(4),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Container(
      height: 300,
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.music_note, size: 64, color: Colors.grey[400]),
            SizedBox(height: 16),
            Text(
              "No courses available",
              style: GoogleFonts.poppins(
                fontSize: 18,
                fontWeight: FontWeight.w500,
                color: Colors.grey[600],
              ),
            ),
            SizedBox(height: 8),
            Text(
              "Check back later for new content",
              style: GoogleFonts.poppins(fontSize: 14, color: Colors.grey[500]),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return Center(child: CircularProgressIndicator());
    }

    double screenWidth = MediaQuery.of(context).size.width;
    double cardWidth = screenWidth - 32;
    double cardHeight = 500;

    return Padding(
      padding: const EdgeInsets.only(bottom: 20.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          _buildSectionHeading("Selected Course"),
          SizedBox(height: 8),
          if (categoryList.isEmpty)
            _buildEmptyState()
          else
            Column(
              children: [
                Container(
                  height: cardHeight,
                  child: PageView.builder(
                    controller: pageController,
                    onPageChanged: (index) {
                      setState(() {
                        currentIndex = index;
                      });
                    },
                    itemCount: categoryList.length,
                    itemBuilder: (context, index) {
                      return Padding(
                        padding: EdgeInsets.symmetric(horizontal: 16),
                        child: _buildSongCard(categoryList[index], cardWidth, cardHeight),
                      );
                    },
                  ),
                ),
                _buildDotIndicator(),
              ],
            ),
        ],
      ),
    );
  }
}

// Enhanced SongCardWithTabs widget
class SongCardWithTabs extends StatefulWidget {
  final Category item;
  final double cardWidth;
  final double cardHeight;
  final VoidCallback onTap;
  final CourseDetails? courseDetails;
  final List<Map<String, dynamic>> songs;
  final bool isInactive; // Add this parameter

  const SongCardWithTabs({
    Key? key,
    required this.item,
    required this.cardWidth,
    required this.cardHeight,
    required this.onTap,
    this.courseDetails,
    required this.songs,
    this.isInactive = false, // Add this with default value
  }) : super(key: key);

  @override
  State<SongCardWithTabs> createState() => _SongCardWithTabsState();
}

class _SongCardWithTabsState extends State<SongCardWithTabs>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: widget.cardWidth,
      height: widget.cardHeight,
      decoration: BoxDecoration(
        color: Color(0xFF1E1E1E),
        borderRadius: BorderRadius.circular(defaultRadius),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.3),
            blurRadius: 10,
            offset: Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        children: [

          Expanded(
            flex: 4,
            child: Stack(
              children: [
                // Base image
                widget.item.image != null && widget.item.image!.isNotEmpty
                    ? cachedImage(
                    widget.item.image.toString(),
                    height: double.infinity,
                    width: double.infinity,
                    fit: BoxFit.cover
                ).cornerRadiusWithClipRRect(defaultRadius)
                    : Container(
                  height: double.infinity,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.only(
                      topLeft: Radius.circular(defaultRadius),
                      topRight: Radius.circular(defaultRadius),
                    ),
                    color: Colors.grey[300],
                  ),
                ),

                // Dark overlay (make it darker for inactive)
                Container(
                  width: double.infinity,
                  height: double.infinity,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.only(
                      topLeft: Radius.circular(defaultRadius),
                      topRight: Radius.circular(defaultRadius),
                    ),
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: widget.isInactive
                          ? [Colors.black54, Colors.black38, Colors.black38] // Darker for inactive
                          : [Colors.black12, Colors.black26, Colors.black38],
                    ),
                  ),
                ),

                if (widget.isInactive)
                  Positioned(
                    top: 0,
                    left: 2,
                    child: Image.asset(
                      'asset/closed.png',
                      width: 100,
                      height: 114,
                    ),
                  ),

                // Play button in center (greyed out for inactive)
                Center(
                  child: GestureDetector(
                    onTap: widget.onTap,
                    child: Container(
                      padding: EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: widget.isInactive
                            ? Colors.grey.withOpacity(0.3)
                            : Colors.white.withOpacity(0.3),
                        shape: BoxShape.circle,
                      ),
                      child: Image.asset(
                        'asset/play.png',
                        width: 34,
                        height: 34,
                        color: widget.isInactive ? Colors.grey[600] : null,
                      ),
                    ),
                  ),
                ),

                // Title overlay at bottom of image
                Positioned(
                  bottom: 0,
                  left: 0,
                  right: 0,
                  child: Container(
                    padding: EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [Colors.transparent, Colors.black.withOpacity(0.7)],
                      ),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            widget.item.name?.toString().trim() ?? 'Unknown',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: widget.isInactive ? Colors.grey[400] : Colors.white,
                              fontSize: 17,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        SizedBox(width: 8), // Space between text and button

                        // Pill-shaped START button with GopalCode theme
                        Container(
                          decoration: BoxDecoration(
                            gradient: GopalCode.buttonGradient,
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(
                              color: Colors.white.withOpacity(0.3),
                              width: 2,
                            ),
                          ),
                          child: Material(
                            color: Colors.transparent,
                            child: InkWell(
                              borderRadius: BorderRadius.circular(8),
                              onTap: () {
                                widget.onTap(); // Changed from print statement
                                print('START button pressed');
                              },
                              child: Container(
                                padding: EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                                child: Text(
                                  'Start >',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 12,
                                    fontWeight: FontWeight.bold,
                                   // letterSpacing: 1.2,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Tab Bar Section
          Container(
            decoration: BoxDecoration(
              color: Colors.grey[800],
              borderRadius: BorderRadius.circular(0),
            ),
            child: TabBar(
              controller: _tabController,
              indicator: UnderlineTabIndicator(
                borderSide: BorderSide(color: GopalCode.accentColor, width: 3.0),
                insets: EdgeInsets.symmetric(horizontal: 4.0),
              ),
              indicatorPadding: EdgeInsets.zero,
              dividerColor: Colors.transparent,
              labelColor: GopalCode.accentColor,
              unselectedLabelColor: Colors.grey[500],
              labelStyle: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.w600),
              unselectedLabelStyle: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.w400),
              tabs: [Tab(text: "Progress"), Tab(text: "About")],
            ),
          ),

          // Content Section
          Expanded(
            flex: 5,
            child: TabBarView(
              controller: _tabController,
              physics: NeverScrollableScrollPhysics(),
              children: [
                _buildProgressTab(),
                _buildAboutTab(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProgressTab() {
    // Get current song data from the songs list passed from parent
    Map<String, dynamic>? currentSongData;
    try {
      currentSongData = widget.songs.firstWhere(
            (song) => song['category_id']?.toString() == widget.item.categoryId,
        orElse: () => <String, dynamic>{},
      );
    } catch (e) {
      currentSongData = <String, dynamic>{};
    }

    // Extract data with null handling
    String selectedDate = currentSongData?['selected_date'] ?? '';
    String deactivatedDate = currentSongData?['deactivated_date'] ?? '';
    String totalDays = currentSongData?['total_days']?.toString() ?? '0';

    // Format dates for display
    String formatDateToMonthDay(String? dateStr) {
      if (dateStr == null || dateStr.isEmpty || dateStr == 'null') {
        return '';
      }
      try {
        DateTime date = DateTime.parse(dateStr);
        List<String> months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'June', 'July', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
        return '${months[date.month - 1]} ${date.day}';
      } catch (e) {
        return 'June 00';
      }
    }

    return Container(
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Color(0xFF1A1A1A),
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(defaultRadius),
          bottomRight: Radius.circular(defaultRadius),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                "${formatDateToMonthDay(selectedDate)} - ${formatDateToMonthDay(deactivatedDate)}",
                style: GoogleFonts.poppins(
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                  color: Colors.white,
                ),
              ),
              Container(
                padding: EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.grey[800],
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(Icons.calendar_month, color: Colors.white, size: 20),
              ),
            ],
          ),
          SizedBox(height: 20),
          Container(
            padding: EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Color(0xFF2A2A2A),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.grey[700]!, width: 1),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            "Total Goal",
                            style: GoogleFonts.poppins(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                              color: Colors.white,
                            ),
                          ),
                          SizedBox(height: 4),
                          Text(
                            widget.courseDetails?.duration != null
                                ? "Complete ${widget.courseDetails!.duration} program"  // Changed from hardcoded text
                                : "Make meditations for ${widget.courseDetails?.duration ?? '90'} days in a row",  // Made dynamic
                            style: GoogleFonts.poppins(
                              fontSize: 13,
                              color: Colors.grey[400],
                              height: 1.3,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Image.asset(
                      'asset/quality.png',
                      height: 50,
                    ),
                  ],
                ),
                SizedBox(height: 20),
                Text(
                  "$totalDays/${widget.courseDetails?.duration ?? '90'} completed",
                  style: GoogleFonts.poppins(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: Colors.white,
                  ),
                ),
                SizedBox(height: 12),
                Container(
                  height: 8,
                  decoration: BoxDecoration(
                    color: Colors.grey[700],
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Row(
                    children: [
                      Container(
                        height: 8,
                        width: totalDays != '0' && totalDays.isNotEmpty ?
                        (MediaQuery.of(context).size.width - 100) *
                            (double.parse(totalDays) / (double.tryParse(widget.courseDetails?.duration ?? '90') ?? 90)) : 0,
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [Colors.green[400]!, Colors.green[600]!],
                          ),
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAboutTab() {
    final courseDetails = widget.courseDetails;
    final aboutText = courseDetails?.aboutDescription ?? widget.item.description ?? 'No description available';

    // Calculate if text needs truncation (roughly 3-4 lines = ~150-200 characters)
    final shouldTruncate = aboutText.length > 150;
    final displayText = shouldTruncate ? aboutText.substring(0, 150) + '...' : aboutText;

    return Container(
      padding: EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Color(0xFF1A1A1A),
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(defaultRadius),
          bottomRight: Radius.circular(defaultRadius),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            courseDetails?.aboutHeading ?? "About Course",
            style: GoogleFonts.poppins(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: Colors.white,
            ),
          ),
          SizedBox(height: 8),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  displayText,
                  style: GoogleFonts.poppins(
                    fontSize: 13,
                    color: Colors.grey[300],
                    height: 1.4,
                  ),
                  maxLines: shouldTruncate ? 6 : null,
                  overflow: shouldTruncate ? TextOverflow.ellipsis : null,
                ),

                if (shouldTruncate) ...[
                  SizedBox(height: 18),
                  GestureDetector(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => CourseDetailsPageeee(
                            categoryId: widget.item.categoryId ?? '',
                          ),
                        ),
                      );
                    },
                    child: Container(
                      padding: EdgeInsets.symmetric(horizontal: 16, vertical: 9),
                      decoration: BoxDecoration(
                        color: GopalCode.accentColor,
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        "See More",
                        style: GoogleFonts.poppins(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                ],

                Spacer(),

                Row(
                  children: [
                    Icon(Icons.access_time, color: Colors.green[400], size: 20),
                    SizedBox(width: 4),
                    Text(
                      courseDetails?.duration ?? "90 days program",
                      style: GoogleFonts.poppins(fontSize: 12, color: Colors.grey[300]),
                    ),
                    if (courseDetails?.water != null) ...[
                      SizedBox(width: 16),
                      Icon(Icons.water_drop, color: Colors.blue[400], size: 20),
                      SizedBox(width: 4),
                      Text(
                        "${courseDetails!.water}L daily",
                        style: GoogleFonts.poppins(fontSize: 12, color: Colors.grey[300]),
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
