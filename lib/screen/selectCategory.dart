import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:mighty_meditation/utils/Extensions/Widget_extensions.dart';
import 'package:mighty_meditation/utils/Extensions/int_extensions.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../utils/Extensions/decorations.dart';
import '../utils/Extensions/shared_pref.dart';
import '../utils/Extensions/Commons.dart';
import 'dart:convert';
import '../utils/colors.dart';
import '../screen/Auth/color_codee.dart';
import '../utils/loderr.dart';
import 'CourseDetails/CourseDetails.dart';
import 'DashboardScreen.dart';
import 'package:google_fonts/google_fonts.dart';

// Define a constant for storing the last selected songs
const String LAST_SELECTED_SONGS = "last_selected_songs";
const String SELECTED_SONG_ID = "selected_song_id";

class AudioItem {
  final String id;
  final String name;
  final String categoryId;
  final String type;
  final String file;
  final String image;
  final String description;
  final String url;
  final String isPopular;
  final String createdAt;
  final int chapterCount;
  final String categoryName;

  AudioItem({
    required this.id,
    required this.name,
    required this.categoryId,
    required this.type,
    required this.file,
    required this.image,
    required this.description,
    required this.url,
    required this.isPopular,
    required this.createdAt,
    required this.chapterCount,
    required this.categoryName,
  });

  factory AudioItem.fromJson(Map<String, dynamic> json) {
    return AudioItem(
      id: json['id'],
      name: json['name'],
      categoryId: json['category_id'],
      type: json['type'],
      file: json['file'],
      image: json['image'],
      description: json['description'],
      url: json['url'],
      isPopular: json['is_popular'],
      createdAt: json['created_at'],
      chapterCount: json['chapter_count'],
      categoryName: json['category_name'],
    );
  }
}

class Categoryy {
  final String id;
  final String name;
  bool isSelected;

  Categoryy({
    required this.id,
    required this.name,
    this.isSelected = false,
  });
}

class ParamjalAudioApp extends StatefulWidget {
  final String? selectedCategoryId;
  final String? selectedCategoryName;

  const ParamjalAudioApp({
    Key? key,
    this.selectedCategoryId,
    this.selectedCategoryName,
  }) : super(key: key);

  @override
  _ParamjalAudioAppState createState() => _ParamjalAudioAppState();
}

class _ParamjalAudioAppState extends State<ParamjalAudioApp> {
  List<AudioItem> audioItems = [];
  List<AudioItem> filteredAudioItems = [];
  List<Categoryy> categories = [];
  bool isLoading = true;
  String errorMessage = '';
  bool isSubmitting = false;
  String userId = '';
  AudioItem? firstSong;
  List<int> selectedProgramIndices = []; // This will store the selected indices
  bool isProgramSelected = false;
  bool hasUserSongs = false;

  @override
  void initState() {
    super.initState();
    fetchSongsss();
    _loadDeviceId();
  }

  Future<void> fetchSongsss() async {
    try {
      String userId = await getStringAsync('USER_ID', defaultValue: '');
      final response = await http.post(
        Uri.parse('https://squaretech.info/alkylifeapp/api/selectedsong.php'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'user_id': userId.toString(),
        }),
      );

      if (response.statusCode == 200) {
        print("dddddddddddddddddddddddddd11111111111111111111111111111111111111111111111111111111");
        print(response.body);
        print("dddddddddddddddddddddddddd11111111111111111111111111111111111111111111111111111111");

        // Parse the response and check user_songm
        final responseData = json.decode(response.body);
        final userSongm = responseData['user_songm'] as List?;

        setState(() {
          hasUserSongs = userSongm != null && userSongm.isNotEmpty;
        });

        print("Has user songs: $hasUserSongs");
      }
    } catch (e) {
      print('Error: $e');
      setState(() {
        hasUserSongs = false;
      });
    }
  }

  // This method will be called when program indices change
  void _onProgramIndicesChanged(List<int> indices) {
    setState(() {
      selectedProgramIndices = indices;
    });
    print("Selected program indices updated: $selectedProgramIndices");
  }

  // This method will be called when program selection status changes
  void _onProgramSelectionChanged(bool hasSelection) {
    setState(() {
      isProgramSelected = hasSelection;
    });
  }

  Future<void> _loadDeviceId() async {
    String deviceId = getStringAsync('DEVICE_ID', defaultValue: 'unknown_device');
    setState(() {
      userId = deviceId;
    });
    print("Using device ID: $userId");
    fetchAudioData();
  }

  Future<void> fetchAudioData() async {
    print("Selected Category ID: ${widget.selectedCategoryId}");
    print("Selected Category Name: ${widget.selectedCategoryName}");
    setState(() {
      isLoading = true;
      errorMessage = '';
    });

    try {
      final response = await http.get(
        Uri.parse('https://squaretech.info/alkylifeapp/api/audio.php'),
      );

      if (response.statusCode == 200) {
        print("111111111111111111111111111111111111111111");
        print(response.body);
        print("111111111111111111111111111111111111111111");
        final List<dynamic> decodedData = json.decode(response.body);
        final List<AudioItem> items = decodedData
            .map((item) => AudioItem.fromJson(item))
            .toList();

        final Set<String> categoryIds = {};
        final List<Categoryy> uniqueCategories = [];

        for (var item in items) {
          if (!categoryIds.contains(item.categoryId)) {
            categoryIds.add(item.categoryId);
            uniqueCategories.add(Categoryy(
              id: item.categoryId,
              name: item.categoryName,
            ));
          }
        }

        List<AudioItem> filtered = items;
        if (widget.selectedCategoryName != null) {
          filtered = items.where((item) =>
          item.categoryName == widget.selectedCategoryName).toList();
        }

        setState(() {
          audioItems = items;
          filteredAudioItems = filtered;
          categories = uniqueCategories;

          if (filtered.isNotEmpty) {
            firstSong = filtered.first;
            print("First song selected from category: ID=${firstSong!.id}, Name=${firstSong!.name}");
            _saveSongId(firstSong!.id);
          }

          isLoading = false;
        });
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

  Future<void> _saveSongId(String songId) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('song_id', songId);
      print("Song ID saved to SharedPreferences: $songId");
    } catch (e) {
      print("Error saving song ID: $e");
    }
  }

  void _showCloseCourseBottomSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => _buildCloseCourseBottomSheet(),
    );
  }

  Future<void> submitUserSelections() async {
    if (firstSong == null) {
      toast("No song available from API");
      return;
    }

    // Debug print to check the current state
    print("=== SUBMITTING USER SELECTIONS ===");
    print("Selected program indices: $selectedProgramIndices");
    print("Song ID: ${firstSong!.id}");
    print("Category ID: ${widget.selectedCategoryId}");
    print("===================================");

    setState(() {
      isSubmitting = true;
    });

    try {
      String songId = firstSong!.id;
      print("User clicked Continue button with song ID: ${firstSong!.id}, Song Name: ${firstSong!.name}");
      print("Category ID: ${firstSong!.categoryId}, Category Name: ${firstSong!.categoryName}");

      await submitToApi(userId, widget.selectedCategoryId.toString(), [songId], selectedProgramIndices);
      toast("Your selection has been saved successfully");
    } catch (e) {
      toast('Error submitting selection: ${e.toString()}');
    } finally {
      setState(() {
        isSubmitting = false;
      });
    }
  }

  Future<void> submitToApi(String deviceId, String categoryId, List<String> songIds, List<int> programIndices) async {
    final url = Uri.parse('https://squaretech.info/alkylifeapp/api/user_music.php');
    String userId = await getStringAsync('USER_ID', defaultValue: '');

    final requestBody = json.encode({
      'user_id': userId.toString(),
      "category_id": categoryId,
      "song_id": songIds,
      "course_details": programIndices
    });

    print('qqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqq');
    print('Sending request: $requestBody');
    print('qqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqq');

    final response = await http.post(
      url,
      body: requestBody,
      headers: {
        'Content-Type': 'application/json',
      },
    );

    print('Response status code: ${response.statusCode}');
    print('Response body: ${response.body}');

    if (response.statusCode != 200) {
      throw Exception('Failed to submit selection: ${response.statusCode} - ${response.body}');
    } else {
      DashboardScreen().launch(context, isNewTask: true, pageRouteAnimation: PageRouteAnimation.Slide);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        alignment: Alignment.bottomCenter,
        children: [
          // Main content
          Visibility(
            visible: !isLoading && errorMessage.isEmpty,
            child: Stack(
              alignment: Alignment.bottomCenter,
              children: [
                // Course Details Page with proper callbacks
                CourseDetailsPage(
                  onProgramSelectionChanged: _onProgramSelectionChanged,
                  onProgramIndicesChanged: _onProgramIndicesChanged,
                ),

                // Submit Button - only show if program is selected
                if (isProgramSelected)
                  Positioned(
                    bottom: 20,
                    left: 20,
                    right: 20,
                    child: Container(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: isSubmitting ? null : () async {
                          print("Submit button pressed. Current selected indices: $selectedProgramIndices");

                          // Only show bottom sheet if user has songs
                          if (hasUserSongs) {
                            _showCloseCourseBottomSheet();
                          } else {
                            // Directly submit without showing bottom sheet
                            await submitUserSelections();
                          }
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: GopalCode.accentColor ?? primaryColor,
                          foregroundColor: Colors.white,
                          padding: EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          elevation: 4,
                        ),
                        child: isSubmitting
                            ? SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            color: Colors.white,
                            strokeWidth: 2,
                          ),
                        )
                            : Text(
                          "Submit",
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            fontFamily: GoogleFonts.poppins().fontFamily,
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),

          // Loading indicator
          if (isLoading)
            Container(
              color: Colors.black26,
              child: Center(
                child: GopalLoader.newtonLoader(),
              ),
            ),

          // Error message
          if (errorMessage.isNotEmpty)
            Center(
              child: Container(
                padding: EdgeInsets.all(16),
                margin: EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.1),
                      blurRadius: 10,
                      offset: Offset(0, 5),
                    ),
                  ],
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.error_outline, size: 48, color: Colors.red),
                    16.height,
                    Text(
                      errorMessage,
                      style: TextStyle(color: Colors.red[700]),
                      textAlign: TextAlign.center,
                    ),
                    16.height,
                    TextButton(
                      onPressed: fetchAudioData,
                      child: Text("Try Again"),
                      style: ButtonStyle(
                        backgroundColor: MaterialStateProperty.all(GopalCode.accentColor ?? primaryColor),
                        foregroundColor: MaterialStateProperty.all(Colors.white),
                        padding: MaterialStateProperty.all(EdgeInsets.symmetric(horizontal: 24, vertical: 12)),
                        shape: MaterialStateProperty.all(RoundedRectangleBorder(borderRadius: BorderRadius.circular(8))),
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildCloseCourseBottomSheet() {
    return AnimatedContainer(
      duration: Duration(milliseconds: 300),
      curve: Curves.easeOutCubic,
      child: Container(
        decoration: BoxDecoration(
          color: GopalCode.cardBackgroundColor,
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(24),
            topRight: Radius.circular(24),
          ),
          border: Border.all(
            color: GopalCode.cardBorderColor,
            width: 1,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.1),
              blurRadius: 20,
              offset: const Offset(0, -10),
            ),
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Handle bar for drag indication
              Container(
                width: 40,
                height: 4,
                margin: EdgeInsets.only(bottom: 20),
                decoration: BoxDecoration(
                  color: GopalCode.cardBorderColor,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),

              // Warning icon with animation
              _buildWarningIcon(),

              Text(
                "Close Course",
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
                "Your current course journey will be closed",
                style: TextStyle(
                  fontSize: 16,
                  color: GopalCode.descriptionTextColor,
                  fontFamily: GoogleFonts.poppins().fontFamily,
                ),
                textAlign: TextAlign.center,
              ),

              const SizedBox(height: 8),

              // Highlighted warning line
              _buildWarningMessage(),

              // Divider using theme colors
              _buildDivider(),

              // Description text
              Text(
                "If you close your course, your current AlkySoul course journey will end and you will enter a new course journey. All progress will be reset.",
                style: TextStyle(
                  fontSize: 14,
                  color: GopalCode.descriptionTextColor.withOpacity(0.8),
                  fontFamily: GoogleFonts.poppins().fontFamily,
                  height: 1.4,
                ),
                textAlign: TextAlign.center,
              ),

              const SizedBox(height: 24),

              // Main action button - Continue
              _buildContinueButton(),

              const SizedBox(height: 12),

              // Secondary option - Cancel
              _buildCancelButton(),

              // Add bottom padding for safe area
              SizedBox(height: MediaQuery.of(context).padding.bottom),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildWarningIcon() {
    return Container(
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
              border: Border.all(
                color: GopalCode.cardBorderColor,
                width: 1,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.05),
                  blurRadius: 5,
                  offset: Offset(0, 3),
                ),
              ],
            ),
            child: Center(
              child: Icon(
                Icons.warning_rounded,
                color: GopalCode.accentColor,
                size: 30,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildWarningMessage() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: GopalCode.accentColor.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: GopalCode.accentColor.withOpacity(0.3),
          width: 1,
        ),
      ),
      child: Text(
        "Are you sure you are going to close this course?",
        style: TextStyle(
          fontSize: 15,
          color: GopalCode.accentColor,
          fontFamily: GoogleFonts.poppins().fontFamily,
          fontWeight: FontWeight.w500,
        ),
        textAlign: TextAlign.center,
      ),
    );
  }

  Widget _buildDivider() {
    return Padding(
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
    );
  }

  Widget _buildContinueButton() {
    return GestureDetector(
      onTap: () async {
        // Debug print before submitting
        print("Continue button pressed. Selected indices: $selectedProgramIndices");

        // Close bottom sheet first
        Navigator.of(context).pop();

        // Execute the original next functionality
        await submitUserSelections();
      },
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14),
        width: double.infinity,
        decoration: BoxDecoration(
          gradient: GopalCode.buttonGradient,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: GopalCode.buttonGradientEnd.withOpacity(0.3),
              blurRadius: 8,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Center(
          child: isSubmitting
              ? SizedBox(
            width: 20,
            height: 20,
            child: CircularProgressIndicator(
              color: Colors.white,
              strokeWidth: 2,
            ),
          )
              : Text(
            "Continue & Close Course",
            style: TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w600,
              fontSize: 16,
              fontFamily: GoogleFonts.poppins().fontFamily,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildCancelButton() {
    return GestureDetector(
      onTap: () {
        Navigator.of(context).pop();
      },
      child: Container(
        padding: const EdgeInsets.all(8.0),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: GopalCode.cardBorderColor,
            width: 1,
          ),
        ),
        child: Text(
          "Cancel",
          style: TextStyle(
            color: GopalCode.descriptionTextColor,
            fontSize: 14,
            fontFamily: GoogleFonts.poppins().fontFamily,
          ),
        ),
      ),
    );
  }
}