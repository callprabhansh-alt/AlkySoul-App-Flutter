import 'package:flutter/cupertino.dart';
import 'package:flutter_mobx/flutter_mobx.dart';
import 'package:flutter_vector_icons/flutter_vector_icons.dart';
import 'package:mighty_meditation/utils/Extensions/Widget_extensions.dart';
import 'package:mighty_meditation/utils/Extensions/context_extensions.dart';
import 'package:mighty_meditation/utils/Extensions/string_extensions.dart';
import 'package:mighty_meditation/utils/constant.dart';
import 'package:flutter/material.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:share_plus/share_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import '../component/SettingItemWidget.dart';
import '../features/auth/login/presentation/login_screen.dart';
// ⭐ ADD THIS NEW IMPORT
import '../features/splash/presentation/splash_screen.dart';
import '../main.dart';
import '../utils/Extensions/Commons.dart';
import '../utils/Extensions/decorations.dart';
import '../utils/Extensions/device_extensions.dart';
import '../utils/Extensions/shared_pref.dart';
import '../utils/loderr.dart';
import 'AboutUsScreen.dart';
import 'Auth/Profile/Leaderboard.dart';
import 'Auth/Profile/profilee.dart';
import 'Auth/UserDataUtils.dart';
import 'Auth/color_codee.dart';
import 'Auth/whoUsingHome.dart';
import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/services.dart';
import 'package:path_provider/path_provider.dart';

class SettingScreen extends StatefulWidget {
  static String tag = '/SettingScreen';

  @override
  SettingScreenState createState() => SettingScreenState();
}

class SettingScreenState extends State<SettingScreen> {
  String displayName = '';
  String photoURL = '';
  bool isLoading = true;
  String userNameNew = '';

  @override
  void initState() {
    super.initState();
    init();
  }

  init() async {
    await loadUsernameFromCache();
    await fetchAndSaveUsername();
    if (mounted) {
      setState(() {
        isLoading = false;
      });
    }
  }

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
      String userId = await getStringAsync('USER_ID', defaultValue: '');
      if (userId.isEmpty) {
        print('User ID not found in SharedPreferences');
        return null;
      }

      Map<String, String> requestBody = {'user_id': userId};
      final response = await http.post(
        Uri.parse('https://squaretech.info/alkylifeapp/api/user_name.php'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(requestBody),
      );

      if (response.statusCode == 200) {
        print(response.body);
        print(userId);
        Map<String, dynamic> responseData = jsonDecode(response.body);
        if (responseData['success'] == true) {
          String fetchedUserName = responseData['user_name'] ?? '';
          await setStringAsync('USER_NAME', fetchedUserName);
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

  @override
  void setState(VoidCallback fn) {
    if (mounted) {
      super.setState(fn);
    }
  }

  @override
  void dispose() {
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Observer(builder: (context) {
      return Scaffold(
        backgroundColor: GopalCode.backgroundColor,
        body: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(height: 20),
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
                          : Icon(
                        Icons.person,
                        color: GopalCode.iconColor,
                        size: 50,
                      ),
                    ),
                    SizedBox(height: 12),
                    Text(userNameNew),
                    SizedBox(height: 10),
                    GestureDetector(
                      onTap: () {
                        UserProfileScreen().launch(context);
                      },
                      child: Container(
                        width: 99,
                        padding: EdgeInsets.symmetric(horizontal: 7, vertical: 8),
                        decoration: BoxDecoration(
                          border: Border.all(color: GopalCode.accentColor, width: 1),
                          borderRadius: BorderRadius.circular(6),
                          boxShadow: [
                            BoxShadow(
                              color: GopalCode.accentColor.withOpacity(0.2),
                              blurRadius: 4,
                              offset: Offset(0, 2),
                            )
                          ],
                        ),
                        child: Row(
                          children: [
                            Text(
                              'Edit profile',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w500,
                                color: GopalCode.headingTextColor,
                                letterSpacing: 0.3,
                              ),
                            ),
                            SizedBox(width: 3),
                            Icon(
                              Icons.arrow_forward_ios_rounded,
                              color: GopalCode.headingTextColor,
                              size: 12,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              GestureDetector(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => LeaderboardScreen()),
                  );
                },
                child: Container(
                  margin: EdgeInsets.all(16),
                  padding: EdgeInsets.all(12),
                  decoration: boxDecorationWithShadowWidget(
                    spreadRadius: 0,
                    borderRadius: radius(12),
                    backgroundColor: GopalCode.cardBackgroundColor,
                    border: Border.all(color: GopalCode.cardBorderColor),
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
                              gradient: GopalCode.buttonGradient,
                              shape: BoxShape.circle,
                              boxShadow: [
                                BoxShadow(
                                  color: GopalCode.buttonGradientEnd.withOpacity(0.25),
                                  blurRadius: 10,
                                  offset: Offset(0, 3),
                                )
                              ],
                            ),
                            child: Center(
                              child: Icon(Icons.water_drop_rounded, color: Colors.white, size: 26),
                            ),
                          ),
                          SizedBox(width: 14),
                          Expanded(
                            child: Text(
                              'Water Check-in Report',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: GopalCode.headingTextColor,
                                letterSpacing: 0.2,
                              ),
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: 18),
                      Container(
                        padding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                        decoration: BoxDecoration(
                          color: GopalCode.textFieldBackgroundColor,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: GopalCode.textFieldBorderColor, width: 1),
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: Text(
                                'Leaderboard',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                  color: GopalCode.headingTextColor,
                                ),
                              ),
                            ),
                            Container(
                              padding: EdgeInsets.symmetric(horizontal: 7, vertical: 8),
                              decoration: BoxDecoration(
                                border: Border.all(color: GopalCode.headingTextColor, width: 1),
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Row(
                                children: [
                                  Text(
                                    'View Now',
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w500,
                                      color: GopalCode.headingTextColor,
                                      letterSpacing: 0.3,
                                    ),
                                  ),
                                  SizedBox(width: 3),
                                  Icon(
                                    Icons.arrow_forward_ios_rounded,
                                    color: GopalCode.headingTextColor,
                                    size: 12,
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              Container(
                margin: EdgeInsets.all(16),
                padding: EdgeInsets.all(8),
                decoration: boxDecorationWithShadowWidget(
                  spreadRadius: 0,
                  borderRadius: radius(12),
                  backgroundColor: GopalCode.cardBackgroundColor,
                  border: Border.all(color: GopalCode.cardBorderColor),
                ),
                child: Column(
                  children: [
                    SettingItemWidget(
                      titleTextStyle: TextStyle(
                        color: GopalCode.headingTextColor,
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                      ),
                      padding: EdgeInsets.all(8),
                      title: "Switch Account",
                      width: context.width(),
                      leading: Icon(MaterialCommunityIcons.account_box_outline, color: GopalCode.iconColor),
                      onTap: () {
                        Navigator.push(context, MaterialPageRoute(builder: (context) => WhoUsing()));
                      },
                    ),
                    Divider(color: GopalCode.disabledColor),
                    SettingItemWidget(
                      titleTextStyle: TextStyle(
                        color: GopalCode.headingTextColor,
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                      ),
                      padding: EdgeInsets.all(8),
                      title: languages.lblPushNotification,
                      width: context.width(),
                      trailing: Transform.scale(
                        scale: 0.8,
                        child: CupertinoSwitch(
                          activeColor: GopalCode.accentColor,
                          value: true,
                          onChanged: (v) {
                            appStore.setNotification(v);
                            setState(() {});
                          },
                        ).withHeight(10),
                      ),
                      leading: Icon(MaterialIcons.notifications_none, color: GopalCode.iconColor),
                    ),
                    Divider(color: GopalCode.disabledColor),
                  ],
                ),
              ),

              Container(
                margin: EdgeInsets.only(left: 16, right: 16, bottom: 16),
                padding: EdgeInsets.all(8),
                decoration: boxDecorationWithShadowWidget(
                  spreadRadius: 0,
                  borderRadius: radius(12),
                  backgroundColor: GopalCode.cardBackgroundColor,
                  border: Border.all(color: GopalCode.cardBorderColor),
                ),
                child: Column(
                  children: [
                    SettingItemWidget(
                      title: languages.lblRateUs,
                      titleTextStyle: TextStyle(
                        color: GopalCode.headingTextColor,
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                      ),
                      padding: EdgeInsets.all(8),
                      leading: Icon(FontAwesome.star_o, color: GopalCode.iconColor),
                      onTap: () {
                        PackageInfo.fromPlatform().then((value) {
                          String package = '';
                          if (isAndroid) package = value.packageName;
                          launchUrl(Uri.parse('${storeBaseURL()}$package'));
                        });
                      },
                    ),
                    Divider(color: GopalCode.disabledColor).visible(getStringAsync(PRIVACY_POLICY_PREF).isNotEmpty),
                    SettingItemWidget(
                      title: languages.lblPrivacyPolicy,
                      titleTextStyle: TextStyle(
                        color: GopalCode.headingTextColor,
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                      ),
                      padding: EdgeInsets.all(8),
                      leading: Icon(Ionicons.md_document_text_outline, color: GopalCode.iconColor),
                      onTap: () {
                        if (getStringAsync(PRIVACY_POLICY_PREF).isNotEmpty)
                          launchUrl(Uri.parse(getStringAsync(PRIVACY_POLICY_PREF)));
                        else
                          toast(languages.lblUrlEmpty);
                      },
                    ).visible(!getStringAsync(PRIVACY_POLICY_PREF).isEmptyOrNull),
                    Divider(color: GopalCode.disabledColor).visible(getStringAsync(TERMS_AND_CONDITION_PREF).isNotEmpty),
                    SettingItemWidget(
                      title: languages.lblTermsCondition,
                      titleTextStyle: TextStyle(
                        color: GopalCode.headingTextColor,
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                      ),
                      padding: EdgeInsets.all(8),
                      leading: Icon(MaterialCommunityIcons.shield_check_outline, color: GopalCode.iconColor),
                      onTap: () async {
                        if (getStringAsync(TERMS_AND_CONDITION_PREF).isNotEmpty)
                          launchUrl(Uri.parse(getStringAsync(TERMS_AND_CONDITION_PREF)));
                        else
                          toast(languages.lblUrlEmpty);
                      },
                    ).visible(!getStringAsync(TERMS_AND_CONDITION_PREF).isEmptyOrNull),
                    Divider(color: GopalCode.disabledColor),
                    SettingItemWidget(
                      title: languages.lblAboutUs,
                      titleTextStyle: TextStyle(
                        color: GopalCode.headingTextColor,
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                      ),
                      padding: EdgeInsets.all(8),
                      leading: Icon(MaterialIcons.info_outline, color: GopalCode.iconColor),
                      onTap: () {
                        hideKeyboard(context);
                        AboutUsScreen().launch(context, pageRouteAnimation: PageRouteAnimation.SlideBottomTop);
                      },
                    ),
                    Divider(color: GopalCode.disabledColor),
                    SettingItemWidget(
                      title: "Share App",
                      titleTextStyle: TextStyle(
                        color: GopalCode.headingTextColor,
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                      ),
                      padding: EdgeInsets.all(8),
                      leading: Icon(Icons.share, color: GopalCode.iconColor),
                      onTap: () async {
                        try {
                          final ByteData bytes = await rootBundle.load('asset/WhatsApp Image 2025-08-23 at 13.14.46_cb6e6478.jpg');
                          final Uint8List list = bytes.buffer.asUint8List();
                          final Directory tempDir = await getTemporaryDirectory();
                          final String tempPath = '${tempDir.path}/WhatsApp Image 2025-08-23 at 13.14.46_cb6e6478.jpg';
                          final File tempFile = File(tempPath);
                          await tempFile.writeAsBytes(list);
                          await Share.shareXFiles(
                            [XFile(tempPath)],
                            text: 'Alkysoul App offers 100+ healing frequencies that turn ordinary water into structured, high-vibration water. Inspired by nature, it boosts hydration, clarity, sleep, stress relief, and vitality—plus personalized reports and courses for your wellness journey."\n\nDownload now: https://play.google.com/store/apps/details?id=com.paramjal&hl=en_IN',
                            subject: 'AlkyLife - Transform Your Water',
                          );
                        } catch (e) {
                          print('Error sharing image: $e');
                          Share.share(
                            'Alkysoul App offers 100+ healing frequencies that turn ordinary water into structured, high-vibration water. Inspired by nature, it boosts hydration, clarity, sleep, stress relief, and vitality—plus personalized reports and courses for your wellness journey ".\n\nDownload now: https://play.google.com/store/apps/details?id=com.paramjal&hl=en_IN',
                            subject: 'AlkyLife - Transform Your Water',
                          );
                        }
                      },
                    ),
                    Divider(color: GopalCode.disabledColor),
                    SettingItemWidget(
                      title: "Logout",
                      titleTextStyle: TextStyle(
                        color: GopalCode.errorColor,
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                      ),
                      padding: EdgeInsets.all(8),
                      leading: Icon(Icons.logout, color: GopalCode.errorColor),
                      onTap: _handleLogout,
                    ),
                    Divider(color: GopalCode.disabledColor),
                    SettingItemWidget(
                      title: "Delete Account",
                      titleTextStyle: TextStyle(
                        color: GopalCode.errorColor,
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                      ),
                      padding: EdgeInsets.all(8),
                      leading: Icon(Icons.delete_forever, color: GopalCode.errorColor),
                      onTap: _handleDeleteAccount,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      );
    });
  }

  // ⭐ UPDATED LOGOUT FUNCTIONS
  Future<void> _handleLogout() async {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          backgroundColor: context.cardColor,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          title: Text(
            'Logout',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: Colors.black,
              fontFamily: GoogleFonts.poppins().fontFamily,
              height: 1.2,
            ),
          ),
          content: Text(
            'Are you sure you want to logout?',
            style: TextStyle(
              color: Colors.black,
              fontFamily: GoogleFonts.poppins().fontFamily,
            ),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
              },
              child: Text(
                'Cancel',
                style: TextStyle(
                  color: Colors.grey,
                  fontFamily: GoogleFonts.poppins().fontFamily,
                ),
              ),
            ),
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
                _performLogout();
              },
              child: Text(
                'Logout',
                style: TextStyle(
                  color: Colors.red,
                  fontWeight: FontWeight.bold,
                  fontFamily: GoogleFonts.poppins().fontFamily,
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  Future<void> _performLogout() async {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return Center(child: GopalLoader.newtonLoader());
      },
    );

    try {
      String userId = await getStringAsync('USER_ID', defaultValue: '');
      String authToken = await getStringAsync('AUTH_TOKEN', defaultValue: '');

      print("[DEBUG] Logging out user ID: $userId");

      final response = await http.post(
        Uri.parse('https://squaretech.info/alkylifeapp/api/app_user_logout.php'),
        body: json.encode({"user_id": userId.toString()}),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $authToken',
        },
      );

      print("[DEBUG] API response: ${response.body}");

      SharedPreferences prefs = await SharedPreferences.getInstance();
      await prefs.setBool('IS_LOGGED_IN', false);
      await prefs.remove('USER_ID');
      await prefs.remove('AUTH_TOKEN');
      await prefs.remove('PHONE_NUMBER');
      await prefs.remove('COUNTRY_CODE');
      await prefs.remove('LOGIN_TIME');
      await prefs.remove('USER_NAME');
      await prefs.remove('HAS_COMPLETED_SETUP');
      await prefs.remove(chooseTopicList);
      await prefs.remove('displayName');
      await prefs.remove('photoURL');
      await prefs.remove('uid');
      await prefs.remove('email');
      await prefs.remove('lastLogin');
      await prefs.remove('TODAY_CHECK_IN_DONE');
      await prefs.remove('profile_completed');

      String? uid = prefs.getString('uid');
      if (uid != null) {
        await prefs.remove('createdAt_$uid');
      }

      print("[DEBUG] User session cleared successfully");

      if (context.mounted && Navigator.canPop(context)) {
        Navigator.of(context).pop();
      }

      if (context.mounted) {
        Navigator.of(context).pushAndRemoveUntil(
          MaterialPageRoute(builder: (context) => SplashScreen()),
              (Route<dynamic> route) => false,
        );
      }
    } catch (e) {
      if (context.mounted && Navigator.canPop(context)) {
        Navigator.of(context, rootNavigator: true).pop();
      }
      print("[ERROR] Logout failed: $e");
      if (context.mounted) {
        showCustomToast(context, 'Error: ${e.toString()}');
      }
    }
  }

  // ⭐ UPDATED DELETE ACCOUNT FUNCTIONS
  Future<void> _handleDeleteAccount() async {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          backgroundColor: context.cardColor,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          title: Text(
            'Delete Account',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: Colors.black,
              fontFamily: GoogleFonts.poppins().fontFamily,
              height: 1.2,
            ),
          ),
          content: Text(
            'Your account will be permanently deleted. Are you sure?',
            style: TextStyle(
              color: Colors.black,
              fontFamily: GoogleFonts.poppins().fontFamily,
            ),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
              },
              child: Text(
                'No',
                style: TextStyle(
                  color: Colors.grey,
                  fontFamily: GoogleFonts.poppins().fontFamily,
                ),
              ),
            ),
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
                _performDeleteAccount();
              },
              child: Text(
                'Yes',
                style: TextStyle(
                  color: Colors.red,
                  fontWeight: FontWeight.bold,
                  fontFamily: GoogleFonts.poppins().fontFamily,
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  Future<void> _performDeleteAccount() async {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return Center(child: GopalLoader.newtonLoader());
      },
    );

    try {
      String userId = await getStringAsync('USER_ID', defaultValue: '');
      String authToken = await getStringAsync('AUTH_TOKEN', defaultValue: '');

      print("[DEBUG] Deleting account for user ID: $userId");

      final response = await http.post(
        Uri.parse('https://squaretech.info/alkylifeapp/api/delete_user.php'),
        body: json.encode({"user_id": userId, "confirm": "yes"}),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $authToken',
        },
      );

      Navigator.of(context).pop();

      print("[DEBUG] Delete API response: ${response.body}");

      if (response.statusCode == 200) {
        var responseData = json.decode(response.body);

        if (responseData['success'] == true) {
          SharedPreferences prefs = await SharedPreferences.getInstance();
          await prefs.setBool('IS_LOGGED_IN', false);
          await prefs.remove('USER_ID');
          await prefs.remove('AUTH_TOKEN');
          await prefs.remove('PHONE_NUMBER');
          await prefs.remove('COUNTRY_CODE');
          await prefs.remove('LOGIN_TIME');
          await prefs.remove('USER_NAME');
          await prefs.remove('HAS_COMPLETED_SETUP');
          await prefs.remove(chooseTopicList);
          await prefs.remove('displayName');
          await prefs.remove('photoURL');
          await prefs.remove('uid');
          await prefs.remove('email');
          await prefs.remove('lastLogin');
          await prefs.remove('TODAY_CHECK_IN_DONE');
          await prefs.remove('profile_completed');

          String? uid = prefs.getString('uid');
          if (uid != null) {
            await prefs.remove('createdAt_$uid');
          }

          print("[DEBUG] Account deleted and session cleared");

          Navigator.of(context).pushAndRemoveUntil(
            MaterialPageRoute(builder: (context) => SplashScreen()),
                (Route<dynamic> route) => false,
          );
        } else {
          showCustomToast(context, responseData['message'] ?? 'Account deletion failed');
        }
      } else {
        showCustomToast(context, 'Sorry, you do not have permission to delete the account.');
      }
    } catch (e) {
      Navigator.of(context, rootNavigator: true).pop();
      print("[ERROR] Delete account failed: $e");
      showCustomToast(context, 'Error: ${e.toString()}');
    }
  }

  void showCustomToast(BuildContext context, String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        duration: Duration(seconds: 2),
        behavior: SnackBarBehavior.floating,
        margin: EdgeInsets.all(20),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
  }
}