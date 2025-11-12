import 'dart:async';
import 'dart:convert';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_staggered_animations/flutter_staggered_animations.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:ionicons/ionicons.dart';
import 'package:mighty_meditation/component/SliderWidget.dart';
import 'package:mighty_meditation/screen/AudioDetailScreen.dart';
import 'package:mighty_meditation/screen/ViewAllScreen.dart';
import 'package:mighty_meditation/utils/Extensions/Widget_extensions.dart';
import 'package:mighty_meditation/utils/Extensions/context_extensions.dart';
import 'package:mighty_meditation/utils/Extensions/decorations.dart';
import 'package:mighty_meditation/utils/Extensions/string_extensions.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';
import '../component/CategoryItemWidget.dart';
import '../component/ItemWidget.dart';
import '../component/popularwidget.dart';
import '../component/popup_action_button.dart';
import '../main.dart';
import '../model/DashboardResponse.dart';
import '../network/RestApis.dart';
import '../testing.dart';
import '../utils/Extensions/Colors.dart';
import '../utils/Extensions/Commons.dart';
import '../utils/Extensions/Constants.dart';
import '../utils/Extensions/HorizontalList.dart';
import '../utils/Extensions/shared_pref.dart';
import '../utils/Extensions/text_styles.dart';
import '../utils/appWidget.dart';
import '../utils/constant.dart';
import 'Auth/UserDataUtils.dart';
import 'Auth/color_codee.dart';
import 'Auth/whoUsingHome.dart';
import 'CategoryScreen.dart';
import 'FavouriteScreen.dart';
import 'HomePageBox1.dart';
import 'SearchScreen.dart';
import 'Selected_Song.dart';
import 'SettingScreen.dart';
import 'TodaysWaterConsumption.dart';
import 'WaterCharegRecord.dart';
import 'WaterCheakIn.dart';
import 'chooseInstrestHome.dart';
import 'notification22.dart';
import 'package:http/http.dart' as http;
class HomeScreen extends StatefulWidget {
  static String tag = '/HomeScreen';

  @override
  HomeScreenState createState() => HomeScreenState();
}

class HomeScreenState extends State<HomeScreen> with AutomaticKeepAliveClientMixin {
  List<Category> mCategoryList = [];
  List<Category> mPopularList = [];
  List<Category> mLatestList = [];
  List<Category> mSuggestedList = [];
  List<String> mCategoryId = [];
  List<SliderResponse> mSliderList = [];
  int currentIndex = 0;
  String mErrorMsg = "";
  bool isLoading = false;
  bool isDataInitialized = false;
  Timer? _popupTimer;
  PageController? pageController;

  final GlobalKey _analyticsKey = GlobalKey();
  @override
  bool get wantKeepAlive => true; // Keep the state alive when switching tabs
  @override
  void initState() {
    super.initState();
     loadUsernameFromCache();
    fetchAndSaveUsername();
    pageController = PageController(initialPage: currentIndex);

    SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersive);


    // Check user's status from API
    _checkUserStatus().then((checkInStatus) async {
      if (checkInStatus.isFirstDay) {
        // Check if we've already shown the welcome popup today
        bool hasShownToday = await _hasShownWelcomePopupToday();

        if (!hasShownToday) {
          // Show welcome popup for first-time users, but only once per day
          showWelcomePopup(context);
          // Mark that we've shown it today
          await _markWelcomePopupShownToday();
        }
      } else {
        // Set the regular popup timer if not first day
        // _popupTimer = Timer(const Duration(seconds: 20), () {
        //   showWaterCheckInDialog(context);
        // });
      }
    });


    init();
    //inithomedata();
  }

  void _refreshAnalytics() {
    final analyticsState = _analyticsKey.currentState;
    if (analyticsState != null && analyticsState is State) {
      // Use dynamic to call the method
      (analyticsState as dynamic).refreshData?.call();
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Refresh analytics when screen becomes visible
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        _refreshAnalytics();
      }
    });
  }

  String userNameNew = '';
  // Load username from SharedPreferences first
  Future<void> loadUsernameFromCache() async {
    try {
      String cachedUsername = await getStringAsync('USER_NAME', defaultValue: '');

      if (cachedUsername.isNotEmpty && mounted) {
        setState(() {
          userNameNew = cachedUsername;
        });
        print('Username loaded from cache: $cachedUsername');
      }
    } catch (e) {
      print('Error loading cached username: $e');
    }
  }

  Future<String?> fetchAndSaveUsername() async {
    try {
      // Get user ID from SharedPreferences
      String userId = await getStringAsync('USER_ID', defaultValue: '');

      if (userId.isEmpty) {
        print('User ID not found in SharedPreferences');
        return null;
      }

      // Prepare request body
      Map<String, String> requestBody = {
        'user_id': userId,
      };

      // Make API call
      final response = await http.post(
        Uri.parse('https://squaretech.info/alkylifeapp/api/user_name.php'),
        headers: {
          'Content-Type': 'application/json',
        },
        body: jsonEncode(requestBody),
      );

      if (response.statusCode == 200) {
        print(response.body);
        print(userId);
        // Parse response
        Map<String, dynamic> responseData = jsonDecode(response.body);

        if (responseData['success'] == true) {
          String fetchedUserName = responseData['user_name'] ?? '';

          // Save to SharedPreferences for future use
          await setStringAsync('USER_NAME', fetchedUserName);

          // Update state only if widget is still mounted
          if (mounted) {
            setState(() {
              userNameNew = fetchedUserName;
            });
          }

          print('Username fetched and saved successfully: $userNameNew');
          return userNameNew;
        } else {
          print('API returned success: false');
          return null;
        }
      } else {
        print('API request failed with status code: ${response.statusCode}');
        return null;
      }
    } catch (e) {
      print('Error fetching username: $e');
      return null;
    }
  }
  String photoURL = '';
  Future<CheckInResponse> _checkUserStatus() async {
    CheckInService checkInService = CheckInService();
    try {
      return await checkInService.getUserCheckInStatus();
    } catch (e) {
      print('Error checking user status: $e');
      // Return default values if API fails
      return CheckInResponse(isCheckedIn: false, isFirstDay: false,userSelectCategory:false);
    }
  }

  Future<bool> _hasShownWelcomePopupToday() async {
    final prefs = await SharedPreferences.getInstance();
    final lastShownDate = prefs.getString('last_welcome_popup_date');
    final today = DateTime.now().toIso8601String().split('T')[0]; // Just get YYYY-MM-DD

    return lastShownDate == today;
  }

// Then create a function to mark that we've shown the popup today
  Future<void> _markWelcomePopupShownToday() async {
    final prefs = await SharedPreferences.getInstance();
    final today = DateTime.now().toIso8601String().split('T')[0]; // Just get YYYY-MM-DD

    await prefs.setString('last_welcome_popup_date', today);
  }

  void showWaterCheckInDialog(BuildContext context) {
    showGeneralDialog(
      context: context,
      barrierDismissible: false,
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
                  // Water icon with animation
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
                            color: GopalCode.accentColor.withOpacity(0.2),
                          ),
                        ),

                        // Middle circle
                        Container(
                          width: 80,
                          height: 80,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: GopalCode.accentColor.withOpacity(0.4),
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
                              "💧",
                              style: TextStyle(fontSize: 26),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  Text(
                    "Treated Water Progress Tracker",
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
                    "Hi Prabhansh, ready to check in today?",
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
                            GopalCode.accentColor.withOpacity(0.3),
                            GopalCode.accentColor,
                            GopalCode.accentColor.withOpacity(0.3),
                          ],
                          stops: [0.0, 0.5, 1.0],
                        ),
                      ),
                    ),
                  ),

                  // Subtle reminder text
                  Text(
                    "Tracking your water intake helps maintain a healthy lifestyle",
                    style: TextStyle(
                      fontSize: 14,
                      color: GopalCode.descriptionTextColor.withOpacity(0.7),
                      fontFamily: GoogleFonts.poppins().fontFamily,
                      height: 1.4,
                    ),
                    textAlign: TextAlign.center,
                  ),

                  const SizedBox(height: 24),

                  PopupActionButton(
                    onPressed: () {
                      Navigator.of(context).pop(); // Close popup
                      showWaterCheckInBottomSheet(context); // Open bottom sheet
                    },
                  ),

                  const SizedBox(height: 12),

                  // Skip option
                  GestureDetector(
                    onTap: () {
                      Navigator.of(context).pop();
                    },
                    child: Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: Text(
                        "Skip for now",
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
  void showWelcomePopup(BuildContext context) {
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
                  // Welcome icon with animation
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
                            color: GopalCode.accentColor.withOpacity(0.2),
                          ),
                        ),

                        // Middle circle
                        Container(
                          width: 80,
                          height: 80,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: GopalCode.accentColor.withOpacity(0.4),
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
                              "🎉",
                              style: TextStyle(fontSize: 26),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  Text(
                    "Welcome!",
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
                    "We hope you enjoy using it!",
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
                            GopalCode.accentColor.withOpacity(0.3),
                            GopalCode.accentColor,
                            GopalCode.accentColor.withOpacity(0.3),
                          ],
                          stops: [0.0, 0.5, 1.0],
                        ),
                      ),
                    ),
                  ),

                  // Description text
                  Text(
                    "Get started by exploring the features available to you.",
                    style: TextStyle(
                      fontSize: 14,
                      color: GopalCode.descriptionTextColor.withOpacity(0.7),
                      fontFamily: GoogleFonts.poppins().fontFamily,
                      height: 1.4,
                    ),
                    textAlign: TextAlign.center,
                  ),

                  const SizedBox(height: 24),

                  // Get Started button
                  GestureDetector(
                    onTap: () {
                      Navigator.of(context).pop();
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      width: double.infinity,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            GopalCode.accentColor,
                            GopalCode.accentColor.withOpacity(0.8),
                          ],
                          begin: Alignment.centerLeft,
                          end: Alignment.centerRight,
                        ),
                        borderRadius: BorderRadius.circular(12),
                        boxShadow: [
                          BoxShadow(
                            color: GopalCode.accentColor.withOpacity(0.3),
                            blurRadius: 8,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Center(
                        child: Text(
                          "Get Started",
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

                  // Not now option
                  GestureDetector(
                    onTap: () {
                      Navigator.of(context).pop();
                    },
                    child: Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: Text(
                        "Not now",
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

// I'm assuming PopupActionButton is a custom widget in your project
// Here's how it might look with the GopalCode colors:


  Future<void> init() async {
    // Already loading or initialized, skip
    if (isLoading || isDataInitialized) return;

    setState(() => isLoading = true);

    List<String>? mIdList = getStringListAsync(chooseTopicList);
    if (mIdList != null && mIdList.isNotEmpty) {
      mCategoryId = [...mIdList];

      try {
        mSuggestedList = await getMeditationData(list: mCategoryId);
      } catch (e) {
        mErrorMsg = "Failed to load suggested content: ${e.toString()}";
        print(mErrorMsg);
      }
    }

    try {
      final dashboardData = await getDashboard();

      if (mounted) {
        setState(() {
          mSliderList = dashboardData.slider ?? [];
          mPopularList = dashboardData.popularAudio ?? [];
          mLatestList = dashboardData.latestAudio ?? [];
          mCategoryList = dashboardData.category ?? [];
          isDataInitialized = true; // Mark data as initialized
          isLoading = false;

          // Force immediate slider image loading
          if (mSliderList.isNotEmpty) {
            WidgetsBinding.instance.addPostFrameCallback((_) {
              if (mounted && pageController != null && pageController!.hasClients) {
                pageController!.jumpToPage(currentIndex);
              }
            });
          }
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          mErrorMsg = e.toString();
          isLoading = false;
        });
      }
    }
  }

  @override
  void dispose() {
    pageController?.dispose();
    super.dispose();
  }




  @override
  Widget build(BuildContext context) {
    super.build(context); // Required for AutomaticKeepAliveClientMixin

    final bool hasNoContent =
        mSliderList.isEmpty &&
            mLatestList.isEmpty &&
            mCategoryList.isEmpty &&
            mSuggestedList.isEmpty &&
            mPopularList.isEmpty;

    final sliderMaxHeight = MediaQuery.of(context).size.height * 0.52;

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        backgroundColor: isLoading && hasNoContent ? Colors.white : Colors.black,
        body: RefreshIndicator(
          onRefresh: () async {
            setState(() {
              isDataInitialized = false; // Reset initialization flag to force reload
            });
            await init();
            _refreshAnalytics();
          },
          child: Stack(
            children: [
              // Add this invisible placeholder to force image preloading
              if (mSliderList.isNotEmpty)
                Opacity(
                  opacity: 0.0,
                  child: SizedBox(
                    height: 1, // Minimal size but forces image preloading
                    child: ListView.builder(
                      scrollDirection: Axis.horizontal,
                      itemCount: mSliderList.length,
                      physics: NeverScrollableScrollPhysics(),
                      itemBuilder: (context, i) => SliderWidget(data: mSliderList[i]),
                    ),
                  ),
                ),

              // Use NestedScrollView instead of CustomScrollView for better tab handling
          NestedScrollView(
            physics: BouncingScrollPhysics(),
            headerSliverBuilder: (BuildContext context, bool innerBoxIsScrolled) {
              return <Widget>[
                // Parallax Header
                SliverPersistentHeader(
                  delegate: ParallaxHeaderDelegate(
                    minHeight: sliderMaxHeight * 0.4,
                    maxHeight: sliderMaxHeight,
                    sliderList: mSliderList,
                    pageController: pageController,
                    currentIndex: currentIndex,
                    onPageChanged: (int i) => setState(() => currentIndex = i),
                    userName: userNameNew,
                  ),
                  pinned: true,
                ),

                // TabBar Section as a Sliver
                SliverToBoxAdapter(
                  child: Transform.translate(
                    offset: Offset(0, 30),
                    child: Container(
                      width: context.width(),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.only(
                          topLeft: Radius.circular(30),
                          topRight: Radius.circular(30),
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.05),
                            blurRadius: 5,
                            offset: Offset(0, -2),
                          ),
                        ],
                      ),
                      child: Column(
                        children: [
                          SizedBox(height: 16),

                          // TabBar
                          TabBar(
                            indicator: UnderlineTabIndicator(
                              borderSide: BorderSide(
                                color: GopalCode.accentColor,
                                width: 3,
                              ),
                            ),
                            indicatorPadding: EdgeInsets.zero,
                            dividerColor: Colors.transparent,
                            labelColor: GopalCode.accentColor,
                            unselectedLabelColor: Colors.grey[600],
                            labelStyle: GoogleFonts.poppins(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                            ),
                            unselectedLabelStyle: GoogleFonts.poppins(
                              fontSize: 16,
                              fontWeight: FontWeight.w400,
                            ),
                            tabs: [
                              Tab(text: "My Course"),
                              Tab(text: "All Course"),
                            ],
                          ),

                          SizedBox(height: 16),
                        ],
                      ),
                    ),
                  ),
                ),

                // Remove AudioAnalyticsDashboard() from here - it should be in TabBarView
              ];
            },

            // TabBarView as the body
            body: Container(
              color: Colors.white,
              child: TabBarView(
                children: [
                  // My Course Tab - Contains all existing content + Analytics at bottom
                  SingleChildScrollView(
                    padding: EdgeInsets.zero,
                    physics: BouncingScrollPhysics(),
                    child: Column(
                      children: [
                        SliverAnimatedOpacity(
                          child: SongListRow(),
                          duration: Duration(milliseconds: 400),
                          initialDelay: Duration(milliseconds: 100),
                        ),



                        WaterTrackerWidget(
                          userName: userNameNew,
                          showWaterCheckInBottomSheet: (BuildContext context) {
                            showWaterCheckInBottomSheet(context);
                          },
                        ),

                        SizedBox(height: 11),
                        SizedBox(height: appStore.playList.isNotEmpty ? 90 : 16),

                        // Add AudioAnalyticsDashboard at the bottom

                      ],
                    ),
                  ),

                  // All Course Tab
                  ChooseInterestHome(),
                ],
              ),
            ),
          ),

              if (isLoading && hasNoContent)
                Center(child: mProgress()),
              if (!isLoading && hasNoContent && mErrorMsg.isNotEmpty)
                Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.error_outline, size: 48, color: Colors.grey),
                      SizedBox(height: 12),
                      Text(
                        "Couldn't load content",
                        style: boldTextStyle(size: 18),
                      ),
                      SizedBox(height: 4),
                      Text(
                        "Pull down to refresh",
                        style: secondaryTextStyle(),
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

}
class ParallaxHeaderDelegate extends SliverPersistentHeaderDelegate {
  final double minHeight;
  final double maxHeight;
  final List<SliderResponse> sliderList;
  final PageController? pageController;
  final int currentIndex;
  final Function(int) onPageChanged;
  final String userName; // Add this line to store the username

  ParallaxHeaderDelegate({
    required this.minHeight,
    required this.maxHeight,
    required this.sliderList,
    required this.pageController,
    required this.currentIndex,
    required this.onPageChanged,
    required this.userName,
  });

  @override
  double get minExtent => minHeight;

  @override
  double get maxExtent => maxHeight;

  @override
  Widget build(BuildContext context, double shrinkOffset, bool overlapsContent) {
    // Calculate how much we've scrolled as a percentage (0.0 to 1.0)
    final double shrinkPercentage = shrinkOffset / (maxExtent - minExtent);

    // Calculate opacity for elements that should fade out during scroll
    final double opacity = 1.0 - (shrinkPercentage * 1.3).clamp(0.0, 1.0);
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

    return Container(
      height: maxExtent - shrinkOffset,
      decoration: BoxDecoration(
        color: Colors.black,
        borderRadius: shrinkPercentage > 0.7 ? null : BorderRadius.only(
          bottomLeft: Radius.circular(30),
          bottomRight: Radius.circular(30),
        ),
      ),
      child: Stack(
        fit: StackFit.expand,
        children: [
          // Image slider with no parallax effect and preloaded images
          if (sliderList.isNotEmpty)
            Container(
              width: double.infinity,
              height: double.infinity,
              child: PageView.builder(
                itemCount: sliderList.length,
                controller: pageController,
                itemBuilder: (context, i) {
                  return GestureDetector(
                    onTap: () {
                      if (!sliderList[i].url.isEmptyOrNull)
                        launchUrl(Uri.parse(sliderList[i].url.validate()));
                      else
                        toast('Invalid url');
                    },
                    // Wrap SliderWidget with cacheImage to ensure instant loading
                    child: SliderWidget(data: sliderList[i]),
                  );
                },
                onPageChanged: onPageChanged,
              ),
            ),

          // Mood check UI that fades out when scrolling
          Positioned(
            top: 36,
            left: 16,
            right: 16,
            child: Opacity(
              opacity: opacity,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  // Left side - Profile section
                  InkWell(
                    onTap: () {
                      Navigator.push(context, MaterialPageRoute(builder: (context) => WhoUsing(),));
                    },
                    child: Row(
                      children: [
                        Container(
                          height: 40,
                          width: 40,
                          decoration: BoxDecoration(
                            color: Colors.grey.withOpacity(0.5),
                            shape: BoxShape.circle,
                          ),
                          child: Icon(Ionicons.person_outline, color: Colors.white70),
                        ),
                        SizedBox(width: 12),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              userName,
                              style: TextStyle(color: Colors.white, fontWeight: FontWeight.w500),
                            ),
                            // Water check-in row
                            InkWell(
                              onTap: () async {
                                print("----------------");
                                CheckInService checkInService = CheckInService();

                                bool isCheckedIn = await checkInService.isUserCheckedIn();

                                if (isCheckedIn) {
                                  showWaterCheckInPopup(context, isCheckedIn);
                                } else {
                                  showWaterCheckInBottomSheet(context);
                                }
                              },


                              child: Row(
                                children: [
                                  Text(
                                    'Water check-in',
                                    style: TextStyle(color: Colors.white),
                                  ),
                                 // Icon(Ionicons.arrow_down_outline, color: Colors.white, size: 16),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  // Right side - Notification and Search icons
                  Row(
                    children: [
                      InkWell(
                        onTap: () {
                          // Navigate to NotificationScreen when notification icon is tapped
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => FavouriteScreen(),
                            ),
                          );
                        },
                        child: Padding(
                          padding: EdgeInsets.all(8.0), // Added padding for better tap target
                          child: Icon(Ionicons.heart_outline, color: Colors.white),
                        ),
                      ),
                      SizedBox(width: 4), // Reduced spacing for better alignment

                      InkWell(
                        onTap: () {
                          // Navigate to SearchScreen when search icon is tapped
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => SearchScreen(),
                            ),
                          );
                        },
                        child: Padding(
                          padding: EdgeInsets.all(8.0), // Added padding for better tap target
                          child: Icon(Ionicons.search_outline, color: Colors.white),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),

          // Dot indicator that fades out when scrolling
          if (sliderList.isNotEmpty)
            Positioned(
              bottom: 16,
              left: 0,
              right: 0,
              child: Opacity(
                opacity: opacity,
                child: dotIndicator(sliderList, currentIndex),
              ),
            ),
        ],
      ),
    );
  }

  @override
  bool shouldRebuild(ParallaxHeaderDelegate oldDelegate) {
    return maxHeight != oldDelegate.maxHeight ||
        minHeight != oldDelegate.minHeight ||
        currentIndex != oldDelegate.currentIndex;
  }
}

class SliverAnimatedOpacity extends StatefulWidget {
  final Widget child;
  final Duration duration;
  final Duration initialDelay;

  const SliverAnimatedOpacity({
    required this.child,
    this.duration = const Duration(milliseconds: 300),
    this.initialDelay = Duration.zero,
  });

  @override
  _SliverAnimatedOpacityState createState() => _SliverAnimatedOpacityState();
}

class _SliverAnimatedOpacityState extends State<SliverAnimatedOpacity> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: widget.duration,
    );
    _animation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOut),
    );

    Future.delayed(widget.initialDelay, () {
      if (mounted) _controller.forward();
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _animation,
      child: SlideTransition(
        position: Tween<Offset>(
          begin: Offset(0, 0.1),
          end: Offset.zero,
        ).animate(_animation),
        child: widget.child,
      ),
    );
  }
}