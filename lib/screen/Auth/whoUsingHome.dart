import 'dart:convert';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:http/http.dart' as http;
import 'package:mighty_meditation/utils/Extensions/Widget_extensions.dart';
import '../../utils/Extensions/shared_pref.dart';
import '../ChooseInterest.dart';
import '../DashboardScreen.dart';
import '../SettingScreen.dart';
import 'Profile/profilee.dart';
import 'color_codee.dart';
class ApiResponse {
  final bool success;
  final UserAccount user;
  final List<FamilyMember> familyMembers;

  ApiResponse({
    required this.success,
    required this.user,
    required this.familyMembers,
  });

  factory ApiResponse.fromJson(Map<String, dynamic> json) {
    return ApiResponse(
      success: json['success'] ?? false,
      user: UserAccount.fromJson(json['user']),
      familyMembers: (json['family_members'] as List)
          .map((member) => FamilyMember.fromJson(member))
          .toList(),
    );
  }
}
// First, update the UserAccount class to include userId
class UserAccount {
  final int id;
  final int userId; // Add this field
  final String name;
  final String emailId;
  final int age;
  final String serialNo;
  final String token;
  final String? deviceId;

  UserAccount({
    required this.id,
    required this.userId, // Add this parameter
    required this.name,
    required this.emailId,
    required this.age,
    required this.serialNo,
    required this.token,
    this.deviceId,
  });

  factory UserAccount.fromJson(Map<String, dynamic> json) {
    return UserAccount(
      id: json['id'] ?? 0,
      userId: json['user_id'] ?? 0, // Parse user_id from JSON
      name: json['name'] ?? '',
      emailId: json['email_id'] ?? '',
      age: json['age'] ?? 0,
      serialNo: json['serial_no'] ?? '',
      token: json['token'] ?? '',
      deviceId: json['device_id'],
    );
  }
}
class FamilyMember {
  final int id;
  final int userId;
  final int faimlyMemberId;
  final String name;
  final int age;

  FamilyMember({
    required this.id,
    required this.userId,
    required this.faimlyMemberId,
    required this.name,
    required this.age,
  });

  factory FamilyMember.fromJson(Map<String, dynamic> json) {
    return FamilyMember(
      id: json['id'] ?? 0,
      userId: json['user_id'] ?? 0,
      faimlyMemberId: json['family_member_id'] ?? 0,
      name: json['name'] ?? '',
      age: json['age'] ?? 0,
    );
  }
}
class WhoUsing extends StatefulWidget {
  const WhoUsing({Key? key}) : super(key: key);

  @override
  State<WhoUsing> createState() => _UserInformationScreenState();
}
class _UserInformationScreenState extends State<WhoUsing> with SingleTickerProviderStateMixin {
  bool isLoading = true;
  ApiResponse? apiResponse;
  String? error;
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    );
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _animationController,
        curve: Curves.easeOut,
      ),
    );
    fetchUserInformation();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  Future<void> fetchUserInformation() async {
    try {
      String userId = await getStringAsync('USER_ID', defaultValue: '');
      final response = await http.post(
        Uri.parse('https://squaretech.info/alkylifeapp/api/user_information.php'),
        headers: {
          'Content-Type': 'application/json',
        },
        body: json.encode({'user_id': userId.toString()}),
      );
      print('-----------------11111111111111111111-----------------------');
      print(userId);
      print('Response body: ${response.body}');
      print('-----------------11111111111111111111-----------------------');
      if (response.statusCode == 200) {
        print('-----------------000000000000000-----------------------');
        print('Response body: ${response.body}');
        print('-----------------000000000000000-----------------------');

        final Map<String, dynamic> data = json.decode(response.body);
        setState(() {
          apiResponse = ApiResponse.fromJson(data);
          isLoading = false;
        });
        _animationController.forward();
      } else {
        print('Error status code: ${response.statusCode}');
        setState(() {
          error = 'Failed to load data: ${response.statusCode}';
          isLoading = false;
        });
      }
    } catch (e) {
      print('Exception: $e');
      setState(() {
        error = 'Error: $e';
        isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // backgroundColor: GopalCode.backgroundColor,
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              GopalCode.headingTextColor,
              GopalCode.headingTextColor.withOpacity(0.9),
              GopalCode.headingTextColor.withOpacity(0.8),
            ],
          ),
        ),
        child: SafeArea(
          child: isLoading
              ? Center(
            child: LoadingAnimation(),
          )
              : error != null
              ? Center(
            child: ErrorView(message: error!),
          )
              : ProfileSelectionView(
            apiResponse: apiResponse,
            animationController: _animationController,
          ),
        ),
      ),
    );
  }
}
class ProfileSelectionView extends StatelessWidget {
  final ApiResponse? apiResponse;
  final AnimationController animationController;

  const ProfileSelectionView({
    Key? key,
    required this.apiResponse,
    required this.animationController,
  }) : super(key: key);

  void _showAddFamilyMemberDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return Dialog(
          backgroundColor: Colors.transparent,
          elevation: 0,
          child: Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: GopalCode.cardBackgroundColor,
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.5),
                  blurRadius: 20,
                  spreadRadius: 2,
                ),
              ],
              border: Border.all(
                color: GopalCode.cardBorderColor,
                width: 1.5,
              ),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: GopalCode.accentColor.withOpacity(0.1),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.person_add_alt_1,
                    color: GopalCode.iconColor,
                    size: 32,
                  ),
                ),
                const SizedBox(height: 20),
                Text(
                  "No Family Member",
                  style: TextStyle(
                    fontFamily: GoogleFonts.montserrat().fontFamily,
                    fontWeight: FontWeight.w600,
                    fontSize: 22,
                    color: GopalCode.headingTextColor,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  "Go to your profile to add family members",
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontFamily: GoogleFonts.montserrat().fontFamily,
                    fontWeight: FontWeight.w400,
                    fontSize: 14,
                    color: GopalCode.descriptionTextColor,
                  ),
                ),
                const SizedBox(height: 24),
                TextButton(
                  onPressed: () {
                    Navigator.of(context).pop(); // Close dialog first
                    // Navigate to UserProfileScreen
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => SettingScreen(),
                      ),
                    );
                  },
                  style: TextButton.styleFrom(
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(30),
                    ),
                    backgroundColor: GopalCode.accentColor,
                    padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 12),
                  ),
                  child: Text(
                    "Add Member >>",
                    style: TextStyle(
                      fontFamily: GoogleFonts.montserrat().fontFamily,
                      fontWeight: FontWeight.w600,
                      fontSize: 14,
                      color: Colors.white,
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  bool _familyMemberExists(int index) {
    if (apiResponse == null) return false;
    return index < apiResponse!.familyMembers.length;
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;

    // Get names from API response
    String ownerName = "Account Owner";
    List<String> memberNames = [];

    if (apiResponse != null) {
      if (apiResponse!.user.name.isNotEmpty) {
        ownerName = apiResponse!.user.name;
      }

      for (var member in apiResponse!.familyMembers) {
        memberNames.add(member.name);
      }
    }

    // Add placeholder names if there are fewer than 3 family members
    while (memberNames.length < 3) {
      memberNames.add("Family Member ${memberNames.length + 1}");
    }

    // Create animations
    final fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: animationController,
        curve: Curves.easeOut,
      ),
    );

    return Column(
      children: [

        Expanded(
          child: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  const SizedBox(height: 20),

                  // Welcome Header with animation
                  FadeTransition(
                    opacity: fadeAnimation,
                    child: Text(
                      "Switch Profile",
                      style: TextStyle(
                        fontSize: 32,
                        fontWeight: FontWeight.w600,
                        color: GopalCode.textFieldBackgroundColor, // Updated color
                        fontFamily: GoogleFonts.montserrat().fontFamily,
                        letterSpacing: 0.5,
                      ),
                    ),
                  ),

                  const SizedBox(height: 2),

                  // Subtitle
                  FadeTransition(
                    opacity: fadeAnimation,
                    child: Text(
                      "Select profile to continue your journey",
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w400,
                        color: GopalCode.textFieldBorderColor, // Updated color
                        fontFamily: GoogleFonts.montserrat().fontFamily,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),

                  const SizedBox(height: 40),

                  // Owner profile (full width with animation)
                  SlideTransition(
                    position: Tween<Offset>(
                      begin: const Offset(0, 0.1),
                      end: Offset.zero,
                    ).animate(CurvedAnimation(
                      parent: animationController,
                      curve: Interval(0.2, 0.6, curve: Curves.easeOut),
                    )),
                    child: FadeTransition(
                      opacity: CurvedAnimation(
                        parent: animationController,
                        curve: Interval(0.2, 0.6, curve: Curves.easeOut),
                      ),
                      child: PremiumProfileCard(
                        gradient: GopalCode.buttonGradient, // Updated gradient
                        name: ownerName,
                        isOwner: true,
                        width: screenWidth - 48,
                        height: 160,
                        avatarColor: GopalCode.accentColor, // Updated color
                        onTap: () async {
                          await removeKey('USER_ID');
                          await setValue('USER_ID', apiResponse!.user.userId.toString());
                          print('Main User ID: ${apiResponse!.user.userId}');
                          DashboardScreen().launch(context);
                        },
                      ),
                    ),
                  ),

                  const SizedBox(height: 20),

                  // Family members grid
                  GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 3,
                      crossAxisSpacing: 6,
                      mainAxisSpacing: 8,
                      childAspectRatio: 0.8,
                    ),
                    itemCount: 3,
                    itemBuilder: (context, index) {
                      // Custom gradients for each family member card
                      List<LinearGradient> gradients = [
                        // First card - Blue to Purple gradient
                        LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [Color(0xFF3498DB), Color(0xFF9B59B6)],
                        ),
                        // Second card - Green to Teal gradient
                        LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [Color(0xFF2ECC71), Color(0xFF1ABC9C)],
                        ),
                        // Third card - Orange to Red gradient
                        LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [Color(0xFFE67E22), Color(0xFFE74C3C)],
                        ),
                      ];

                      // Colors for avatars
                      List<Color> avatarColors = [
                        Color(0xFF9B59B6),  // Purple
                        Color(0xFF2ECC71),  // Green
                        Color(0xFFE67E22),  // Orange
                      ];

                      // Check if family member exists
                      bool memberExists = _familyMemberExists(index);
                      String memberName = memberExists ? memberNames[index] : "Add Member";

                      // Delayed animations for each card
                      return SlideTransition(
                        position: Tween(
                          begin: const Offset(0, 0.2),
                          end: Offset.zero,
                        ).animate(CurvedAnimation(
                          parent: animationController,
                          curve: Interval(0.5 + (index * 0.1), 0.9 + (index * 0.1), curve: Curves.easeOut),
                        )),
                        child: FadeTransition(
                          opacity: CurvedAnimation(
                            parent: animationController,
                            curve: Interval(0.5 + (index * 0.1), 0.9 + (index * 0.1), curve: Curves.easeOut),
                          ),
                          child: PremiumProfileCard(
                            gradient: gradients[index],
                            name: memberName,
                            isOwner: false,
                            width: (screenWidth - 80) / 3,
                            height: (screenWidth - 80) / 3,
                            avatarColor: avatarColors[index],
                            memberExists: memberExists,  // Pass this new parameter
                            onTap: () async {
                              if (memberExists) {
                                // Remove existing user ID
                                await removeKey('USER_ID');

                                // Get the selected family member's ID
                                //  int familyMemberId = apiResponse!.familyMembers[index].id;
                                int familyMemberId = apiResponse!.familyMembers[index].faimlyMemberId;

                                // Set the family member ID as the new user ID
                                await setValue('USER_ID', familyMemberId.toString());

                                print('Family Member ID: $familyMemberId');
                                //print('Family Member ID: $familyMemberIdd');

                                DashboardScreen().launch(context);
                              } else {
                               // _showAddFamilyMemberDialog(context);
                                //Navigator.push(context, MaterialPageRoute(builder: (context) => SettingScreen(),));
                                Navigator.push(context, MaterialPageRoute(builder: (context) => UserProfileScreen(),));
                              }

                            },
                          ),
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 40),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}
class PremiumProfileCard extends StatefulWidget {
  final LinearGradient gradient;
  final String name;
  final bool isOwner;
  final double width;
  final double height;
  final Color avatarColor;
  final VoidCallback onTap;
  final bool memberExists;  // New parameter

  const PremiumProfileCard({
    Key? key,
    required this.gradient,
    required this.name,
    required this.isOwner,
    required this.width,
    required this.height,
    required this.avatarColor,
    required this.onTap,
    this.memberExists = true,  // Default to true
  }) : super(key: key);


  @override
  State<PremiumProfileCard> createState() => _PremiumProfileCardState();
}
class _PremiumProfileCardState extends State<PremiumProfileCard> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;
  bool _isPressed = false;
  String photoURL = '';
  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 200),
      vsync: this,
    );
    _scaleAnimation = Tween<double>(begin: 1.0, end: 0.97).animate(
      CurvedAnimation(
        parent: _controller,
        curve: Curves.easeOutCubic,
      ),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) {
        setState(() {
          _isPressed = true;
        });
        _controller.forward();
      },
      onTapUp: (_) {
        setState(() {
          _isPressed = false;
        });
        _controller.reverse().then((_) {
          widget.onTap();
        });
      },
      onTapCancel: () {
        setState(() {
          _isPressed = false;
        });
        _controller.reverse();
      },
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, child) {
          return Transform.scale(
            scale: _scaleAnimation.value,
            child: Container(
              width: widget.width,
              height: widget.height,
              decoration: BoxDecoration(
                gradient: widget.gradient,
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  BoxShadow(
                    color: widget.avatarColor.withOpacity(_isPressed ? 0.5 : 0.3),
                    blurRadius: _isPressed ? 12 : 20,
                    spreadRadius: _isPressed ? -4 : -2,
                    offset: Offset(0, _isPressed ? 4 : 6),
                  ),
                ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: BackdropFilter(
                  filter: ImageFilter.blur(sigmaX: 0, sigmaY: 0),
                  child: Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [
                          Colors.white.withOpacity(0.15),
                          Colors.white.withOpacity(0.05),
                        ],
                      ),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: GopalCode.cardBorderColor.withOpacity(0.5),
                        width: 1.5,
                      ),
                    ),
                    child: Stack(
                      children: [
                        // Background patterns
                        Positioned(
                          top: -20,
                          right: -20,
                          child: Container(
                            width: 100,
                            height: 100,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: Colors.white.withOpacity(0.08),
                            ),
                          ),
                        ),
                        Positioned(
                          bottom: -10,
                          left: -10,
                          child: Container(
                            width: 60,
                            height: 60,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: Colors.white.withOpacity(0.08),
                            ),
                          ),
                        ),

                        // Content
                        Center(
                          child: widget.isOwner
                              ? Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Center(
                                child: Column(
                                  children: [
                                    Container(
                                        margin: EdgeInsets.only(top: 14),
                                        height: 90,
                                        width: 90,
                                        decoration: BoxDecoration(
                                          shape: BoxShape.circle,
                                          border: Border.all(color: GopalCode.accentColor, width: 2),
                                          color: GopalCode.textFieldBackgroundColor,
                                        ),
                                        child: photoURL.isNotEmpty
                                            ? ClipOval(
                                          child: Image.network(
                                            photoURL,
                                            fit: BoxFit.cover,
                                            width: 90,
                                            height: 90,
                                            errorBuilder: (context, error, stackTrace) => Icon(
                                              Icons.person,
                                              color: GopalCode.iconColor,
                                              size: 50,
                                            ),
                                          ),
                                        )
                                            : ClipOval(
                                          child: Image.asset(
                                            "asset/mainProfile.png",
                                            fit: BoxFit.cover,
                                            width: 90,
                                            height: 90,
                                            errorBuilder: (context, error, stackTrace) => Icon(
                                              Icons.person,
                                              color: GopalCode.iconColor,
                                              size: 50,
                                            ),
                                          ),
                                        )
                                    ),

                                  ],
                                ),
                              ),
                              const SizedBox(width: 24),
                              Expanded(
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      widget.name,
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontSize: 22,
                                        fontWeight: FontWeight.bold,
                                        fontFamily: GoogleFonts.montserrat().fontFamily,
                                        letterSpacing: 0.3,

                                      ),
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                    const SizedBox(height: 8),
                                    Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                                      decoration: BoxDecoration(
                                        color: Colors.white.withOpacity(0.15),
                                        borderRadius: BorderRadius.circular(30),
                                      ),
                                      child: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Icon(
                                            Icons.verified,
                                            color: Colors.white,
                                            size: 14,
                                          ),
                                          const SizedBox(width: 6),
                                          Text(
                                            "Primary",
                                            style: TextStyle(
                                              color: Colors.white,
                                              fontSize: 12,
                                              fontWeight: FontWeight.w500,
                                              fontFamily: GoogleFonts.montserrat().fontFamily,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 16),
                            ],
                          )
                              : Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              ModernAvatarWidget(
                                size: 56,
                                color: widget.avatarColor,
                                memberExists: widget.memberExists,  // Pass the parameter
                              ),
                              const SizedBox(height: 12),
                              Padding(
                                padding: const EdgeInsets.symmetric(horizontal: 8),
                                child: Text(
                                  widget.name,
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                    fontFamily: GoogleFonts.montserrat().fontFamily,
                                  ),
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  textAlign: TextAlign.center,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
class ModernAvatarWidget extends StatelessWidget {
  final double size;
  final Color color;
  final bool memberExists;  // New parameter

  const ModernAvatarWidget({
    Key? key,
    required this.size,
    required this.color,
    this.memberExists = true,  // Default to true
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Colors.white.withOpacity(0.15),
            Colors.white.withOpacity(0.05),
          ],
        ),
        boxShadow: [
          BoxShadow(
            color: color.withOpacity(0.5),
            blurRadius: 12,
            spreadRadius: 4,
            offset: const Offset(0, 4),
          ),
        ],
        border: Border.all(
          color: Colors.white.withOpacity(0.25),
          width: 2,
        ),
      ),
      child: memberExists
          ? Image.asset("asset/faomlyMember.png")
          : Icon(
        Icons.add,
        color: Colors.white,
        size: size * 0.6,
      ),
    );
  }
}
class LoadingAnimation extends StatefulWidget {
  const LoadingAnimation({Key? key}) : super(key: key);

  @override
  State<LoadingAnimation> createState() => _LoadingAnimationState();
}
class _LoadingAnimationState extends State<LoadingAnimation> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(seconds: 2),
      vsync: this,
    )..repeat();
    _animation = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeInOut,
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        RotationTransition(
          turns: _animation,
          child: Container(
            width: 60,
            height: 60,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: GopalCode.buttonGradient, // Updated gradient
            ),
            child: Center(
              child: Container(
                width: 45,
                height: 45,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: GopalCode.backgroundColor,
                ),
                child: Center(
                  child: Icon(
                    Icons.self_improvement,
                    color: GopalCode.iconColor, // Updated color
                    size: 24,
                  ),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 20),
        Text(
          "Loading your profiles...",
          style: TextStyle(
            color: Colors.white,
            fontSize: 16,
            fontFamily: GoogleFonts.montserrat().fontFamily,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }
}
class ErrorView extends StatelessWidget {
  final String message;

  const ErrorView({Key? key, required this.message}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: GopalCode.errorColor.withOpacity(0.1), // Updated color
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.error_outline,
              color: GopalCode.errorColor, // Updated color
              size: 40,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            "Something went wrong",
            style: TextStyle(
              color: GopalCode.headingTextColor, // Updated color
              fontSize: 18,
              fontWeight: FontWeight.bold,
              fontFamily: GoogleFonts.montserrat().fontFamily,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            message,
            style: TextStyle(
              color: Colors.white70,
              fontSize: 14,
              fontFamily: GoogleFonts.montserrat().fontFamily,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 24),
          ElevatedButton(
            onPressed: () {
              // Refresh action would go here
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.white,
              foregroundColor: Color(0xFF1E3A5F),
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(30),
              ),
            ),
            child: Text(
              "Try Again",
              style: TextStyle(
                fontWeight: FontWeight.w600,
                fontFamily: GoogleFonts.montserrat().fontFamily,
              ),
            ),
          ),
        ],
      ),
    );
  }
}