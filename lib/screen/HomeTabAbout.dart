import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:mighty_meditation/screen/Auth/color_codee.dart';
import '../../utils/Extensions/shared_pref.dart';
import 'package:shared_preferences/shared_preferences.dart';
class CourseDetailsPageeee extends StatefulWidget {
  final String categoryId;

  const CourseDetailsPageeee({Key? key, required this.categoryId}) : super(key: key);

  @override
  State<CourseDetailsPageeee> createState() => _CourseDetailsPageState();
}

class _CourseDetailsPageState extends State<CourseDetailsPageeee> {
  bool isLoading = true;
  Map<String, dynamic>? courseData;
  String? errorMessage;
  List<String> selectedCourseIds = []; // Store selected course IDs

  @override
  void initState() {
    super.initState();
    fetchCourseDetails();
    fetchSelectedSongs(); // Fetch selected songs to get course_details
  }

  Future<void> fetchSelectedSongs() async {
    try {
      // Get user_id from SharedPreferences or wherever you store it
      String userId = await getStringAsync('USER_ID', defaultValue: '');

      if (userId == null || userId.isEmpty) {
        print('User ID not found');
        return;
      }

      final response = await http.post(
        Uri.parse('https://squaretech.info/alkylifeapp/api/selectedsong.php'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({
          'user_id': userId,
        }),
      );

      if (response.statusCode == 200) {
        print('Selected songs response: ${response.body}');
        final data = json.decode(response.body);
        if (data['user_songm'] != null && data['user_songm'].isNotEmpty) {
          // Find the active course instead of taking index 0
          var activeCourse = data['user_songm'].firstWhere(
                (course) => course['status'] == 'active',
            orElse: () => null,
          );

          if (activeCourse != null) {
            String courseDetails = activeCourse['course_details'] ?? '';
            setState(() {
              selectedCourseIds = courseDetails.split(',').map((id) => id.trim()).toList();
            });
            print("Active course details: $courseDetails");
            print("Selected course IDs: $selectedCourseIds");
          } else {
            print('No active course found');
            setState(() {
              selectedCourseIds = [];
            });
          }
        }
      }
    } catch (e) {
      print('Error fetching selected songs: $e');
    }
  }

  Future<void> fetchCourseDetails() async {
    print(widget.categoryId);
    setState(() {
      isLoading = true;
      errorMessage = null;
    });

    try {
      final response = await http.post(
        Uri.parse('https://squaretech.info/alkylifeapp/api/course_details.php'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({
          'category_id': widget.categoryId.toString(),
        }),
      );

      if (response.statusCode == 200) {
        print('Response: ${response.body}');
        final data = json.decode(response.body);

        if (data['success'] == true && data['courses'] != null && data['courses'].length > 0) {
          setState(() {
            courseData = data['courses'][0];
            isLoading = false;
          });
        } else {
          setState(() {
            errorMessage = 'No course details found';
            isLoading = false;
          });
        }
      } else {
        setState(() {
          errorMessage = 'Failed to load course details: ${response.statusCode}';
          isLoading = false;
        });
      }
    } catch (e) {
      print('Exception caught: $e');
      setState(() {
        errorMessage = 'Error: $e';
        isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Stack(
        children: [
          // Full screen background image
          Positioned.fill(
            child: Image.network(
              'https://cdn.pixabay.com/photo/2017/07/31/17/12/water-2559064_1280.jpg',
              fit: BoxFit.cover,
              color: Colors.black.withOpacity(0.1),
              colorBlendMode: BlendMode.darken,
              errorBuilder: (context, error, stackTrace) {
                return Container(color: Colors.grey[100]);
              },
            ),
          ),
          // Gradient overlay
          Positioned.fill(
            child: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.white.withOpacity(0.5),
                    Colors.white.withOpacity(0.4),
                    Colors.white.withOpacity(0.3),
                  ],
                ),
              ),
            ),
          ),
          // Content
          SafeArea(
            child: Column(
              children: [
                // Back button and header
                Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Row(
                    children: [
                      InkWell(
                        onTap: () {
                          Navigator.of(context).pop();
                        },
                        child: Container(
                          padding: EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(12),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black12,
                                blurRadius: 8,
                                offset: Offset(0, 2),
                              ),
                            ],
                          ),
                          child: Icon(
                            Icons.arrow_back_ios_new_rounded,
                            size: 20,
                            color: GopalCode.headingTextColor,
                          ),
                        ),
                      ),
                      SizedBox(width: 16),
                      Text(
                        "Course Details",
                        style: GoogleFonts.poppins(
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                          color: GopalCode.headingTextColor,
                        ),
                      ),
                    ],
                  ),
                ),
                // Loading, error, or content
                Expanded(
                  child: isLoading
                      ? _buildLoadingView()
                      : errorMessage != null
                      ? _buildErrorView()
                      : _buildCourseDetailsView(),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLoadingView() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          CircularProgressIndicator(
            color: GopalCode.accentColor,
          ),
          SizedBox(height: 16),
          Text(
            "Loading course details...",
            style: GoogleFonts.poppins(
              fontSize: 16,
              color: GopalCode.descriptionTextColor,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorView() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(18.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.error_outline_rounded,
              size: 60,
              color: Colors.red[400],
            ),
            SizedBox(height: 16),
            Text(
              errorMessage ?? 'Something went wrong',
              textAlign: TextAlign.center,
              style: GoogleFonts.poppins(
                fontSize: 16,
                color: GopalCode.descriptionTextColor,
              ),
            ),
            SizedBox(height: 24),
            ElevatedButton(
              onPressed: () {
                fetchCourseDetails();
                fetchSelectedSongs();
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: GopalCode.accentColor,
                foregroundColor: Colors.white,
                padding: EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
              child: Text(
                'Try Again',
                style: GoogleFonts.poppins(
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCourseDetailsView() {
    return SingleChildScrollView(
      physics: BouncingScrollPhysics(),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(height: 20),
            _buildHeaderSection(),
            SizedBox(height: 30),
            _buildCourseInfoCard(),
            SizedBox(height: 30),
            _buildProgramsList(),
            SizedBox(height: 30),
            _buildHowToUseSection(),
            SizedBox(height: 100),
          ],
        ),
      ),
    );
  }

  Widget _buildHeaderSection() {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 5, vertical: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: GopalCode.accentColor.withOpacity(0.1),
              borderRadius: BorderRadius.circular(30),
            ),
            child: Text(
              "${courseData?['duration'] ?? ''} Program",
              style: GoogleFonts.poppins(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: GopalCode.headingTextColor,
                letterSpacing: 0.5,
              ),
            ),
          ),
          SizedBox(height: 16),
          Text(
            courseData?['tittle'] ?? 'Course Title',
            style: GoogleFonts.poppins(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: GopalCode.headingTextColor,
              height: 1.2,
              letterSpacing: -0.5,
            ),
          ),
          SizedBox(height: 16),
          Text(
            courseData?['description'] ?? 'No description available',
            style: GoogleFonts.poppins(
              fontSize: 16,
              fontWeight: FontWeight.normal,
              color: GopalCode.headingTextColor,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCourseInfoCard() {
    return Container(
      padding: EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.8),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: Colors.white.withOpacity(0.9),
          width: 1.5,
        ),
        boxShadow: [
          BoxShadow(
            color: GopalCode.accentColor.withOpacity(0.08),
            blurRadius: 20,
            offset: Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(height: 10),
          Row(
            children: [
              Expanded(child: _buildInfoItem(Icons.timer, '${courseData?['duration'] ?? 'N/A'}')),
              SizedBox(width: 5),
              Expanded(child: _buildInfoItem(Icons.water_drop_outlined, '${courseData?['water'] ?? 'N/A'} L/Day')),
            ],
          ),
          SizedBox(height: 20),
          Divider(
            color: Colors.grey[400],
            thickness: 1,
          ),
          SizedBox(height: 12),
          Text(
            courseData?['about_heading'] ?? '',
            style: GoogleFonts.poppins(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: GopalCode.headingTextColor,
            ),
          ),
          SizedBox(height: 12),
          Text(
            courseData?['about_discription'] ?? 'No description available',
            style: GoogleFonts.poppins(
              fontSize: 14,
              color: GopalCode.descriptionTextColor,
              height: 1.6,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoItem(IconData icon, String text) {
    final double itemSize = MediaQuery.of(context).size.width / 2 - 75;

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 1, vertical: 1),
      padding: const EdgeInsets.all(11),
      width: itemSize,
      height: itemSize,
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
        mainAxisAlignment: MainAxisAlignment.center,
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
                icon,
                color: GopalCode.accentColor,
                size: 24,
              ),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            text,
            style: GoogleFonts.poppins(
              fontSize: 14,
              fontWeight: FontWeight.w500,
              color: GopalCode.headingTextColor,
            ),
            textAlign: TextAlign.center,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }

  Widget _buildProgramsList() {
    if (courseData == null || courseData!['programs'] == null) {
      return SizedBox.shrink();
    }

    final programsData = courseData!['programs'];

    return Container(
      padding: EdgeInsets.symmetric(vertical: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            courseData?['program_tittle'] ?? "Included Programs",
            style: GoogleFonts.poppins(
              fontSize: 20,
              fontWeight: FontWeight.w600,
              color: GopalCode.headingTextColor,
              letterSpacing: -0.3,
            ),
          ),
          SizedBox(height: 20),
          ...buildProgramsList(programsData),
        ],
      ),
    );
  }

  Widget _buildHowToUseSection() {
    if (courseData == null || courseData!['how_to_use'] == null) {
      return SizedBox.shrink();
    }

    final howToUse = courseData!['how_to_use'] as Map<String, dynamic>;
    final steps = Map.of(howToUse)..remove('tittle');

    return Container(
      padding: EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.8),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: Colors.white.withOpacity(0.9),
          width: 1.5,
        ),
        boxShadow: [
          BoxShadow(
            color: GopalCode.accentColor.withOpacity(0.08),
            blurRadius: 20,
            offset: Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            howToUse['tittle'] ?? "How to Use",
            style: GoogleFonts.poppins(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: GopalCode.headingTextColor,
            ),
          ),
          SizedBox(height: 20),
          ...steps.entries.map((entry) => _buildHowToUseStep(entry.key, entry.value as String)),
        ],
      ),
    );
  }

  Widget _buildHowToUseStep(String stepTitle, String description) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            height: 24,
            width: 24,
            decoration: BoxDecoration(
              color: GopalCode.accentColor.withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: Center(
              child: Icon(
                Icons.check,
                color: GopalCode.accentColor,
                size: 16,
              ),
            ),
          ),
          SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  stepTitle,
                  style: GoogleFonts.poppins(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: GopalCode.headingTextColor,
                  ),
                ),
                SizedBox(height: 4),
                Text(
                  description,
                  style: GoogleFonts.poppins(
                    fontSize: 14,
                    color: GopalCode.descriptionTextColor,
                    height: 1.5,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // Updated method to handle new API structure with images and selection status
  // Replace the existing _buildProgramItem method with this updated version
  Widget _buildProgramItem(String title, String description, String? imageUrl, String? programId) {
    // Check if this program is selected
    bool isSelected = programId != null && selectedCourseIds.contains(programId);

    return Container(
      margin: const EdgeInsets.only(bottom: 16.0),
      height: 300, // Increased height for the card
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isSelected ? GopalCode.accentColor : Colors.grey[300]!,
          width: isSelected ? 2 : 1,
        ),
        boxShadow: [
          BoxShadow(
            color: isSelected
                ? GopalCode.accentColor.withOpacity(0.1)
                : Colors.black.withOpacity(0.06),
            blurRadius: 12,
            spreadRadius: 1,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Stack(
        children: [
          Column(
            children: [
              // Image section (50% of card height)
              Expanded(
                flex: 2,
                child: Container(
                  height: 100, // 50% of the 200px card height
                  margin: const EdgeInsets.all(16.0),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(8),
                    image: DecorationImage(
                      image: NetworkImage(
                          imageUrl != null && imageUrl.isNotEmpty
                              ? imageUrl
                              : 'https://cdn.pixabay.com/photo/2018/02/27/20/30/fantasy-3186483_1280.jpg'
                      ), // Use API image or fallback
                      fit: BoxFit.cover,
                    ),
                  ),
                ),
              ),
              // Content section (remaining space)
              Expanded(
                flex: 1,
                child: Padding(
                  padding: const EdgeInsets.only(top: 2, right: 18, left: 18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Title row
                      Text(
                        title,
                        style: GoogleFonts.poppins(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                          color: isSelected
                              ? GopalCode.accentColor
                              : GopalCode.headingTextColor,
                        ),
                      ),
                      const SizedBox(height: 8.0),
                      // Description
                      Expanded(
                        child: Text(
                          description,
                          style: GoogleFonts.poppins(
                            fontSize: 14,
                            color: GopalCode.descriptionTextColor,
                            fontWeight: FontWeight.w400,
                            height: 1.5,
                          ),
                          maxLines: 4,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          // "Selected" text indicator at top-left - only show if selected
          if (isSelected && programId != null)
            Positioned(
              top: 22,
              left: 22,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: GopalCode.accentColor,
                  borderRadius: BorderRadius.circular(8),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.1),
                      blurRadius: 4,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Text(
                  'Selected',
                  style: GoogleFonts.poppins(
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          // Checkbox positioned at top-right - only show if programId is not null
          if (programId != null)
            Positioned(
              top: 22,
              right: 22,
              child: Container(
                height: 24,
                width: 24,
                decoration: BoxDecoration(
                  color: isSelected ? GopalCode.accentColor : Colors.white,
                  border: Border.all(
                    color: isSelected ? GopalCode.accentColor : Colors.grey[400]!,
                    width: 2,
                  ),
                  borderRadius: BorderRadius.circular(4),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.1),
                      blurRadius: 4,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: isSelected
                    ? Icon(
                  Icons.check,
                  color: Colors.white,
                  size: 16,
                )
                    : null,
              ),
            ),
        ],
      ),
    );
  }

  List<Widget> buildProgramsList(dynamic programsData) {
    final List<Widget> programWidgets = [];

    if (programsData is List<dynamic>) {
      // Handle the new API structure with list of objects
      for (int index = 0; index < programsData.length; index++) {
        var program = programsData[index];
        if (program is Map<String, dynamic>) {
          final title = program['title'] ?? '';
          final description = program['description'] ?? '';
          final imageUrl = program['image'] ?? '';
          final programId = program['id']?.toString() ?? index.toString(); // Changed from (index + 1) to index

          // Only add the program if its ID is in selectedCourseIds
          if (selectedCourseIds.contains(programId)) {
            programWidgets.add(_buildProgramItem(title, description, imageUrl, programId));
          }
        }
      }
    } else if (programsData is Map<String, dynamic>) {
      // Handle old map structure as fallback
      int index = 0;
      programsData.forEach((key, value) {
        if (value is String) {
          final programId = index.toString(); // Changed from (index + 1) to index
          // Only add the program if its ID is in selectedCourseIds
          if (selectedCourseIds.contains(programId)) {
            programWidgets.add(_buildProgramItem(key, value, null, programId));
          }
          index++;
        }
      });
    }

    return programWidgets;
  }
}