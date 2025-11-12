import 'package:flutter/material.dart';
import 'package:mighty_meditation/utils/Extensions/string_extensions.dart';
import 'package:mighty_meditation/utils/Extensions/Widget_extensions.dart';
import 'package:mighty_meditation/utils/Extensions/int_extensions.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:google_fonts/google_fonts.dart';
import '../main.dart';
import '../utils/Extensions/Commons.dart';
import '../utils/Extensions/shared_pref.dart';
import '../utils/Extensions/text_styles.dart';
import '../utils/images.dart';
import 'Auth/color_codee.dart';
import 'WebViewScreen.dart';

class AboutUsScreen extends StatefulWidget {
  @override
  _AboutUsScreenState createState() => _AboutUsScreenState();
}

class _AboutUsScreenState extends State<AboutUsScreen> {
  final String appName = "AlkySoul";
  final String companyName = "AlkyLife";
  final String aboutUsText =
      "At AlkyLife, we believe water is more than just a thirst quencher — it's a medium of transformation. In a world full of toxins, noise, and imbalance, we're on a mission to revive water's forgotten power — the power to heal, energize, and evolve human life.\n\n"
      "We design advanced yet affordable water devices that alkalize your drinking water, structure water using magnetic wave technology, and infuse intention using sound frequencies (cymatics).\n\n"
      "Our devices are plug & play, smart-app enabled, and backed by science, stories, and soul.";
  final String copyrightText = "© 2025 AlkyLife. All rights reserved.";

  // Social media links - these would normally be retrieved from your backend
  final String whatsapp = "+919549195499";
  final String instagram = "https://www.instagram.com/alkylifewellness?igsh=MXh6NXB1anFrZ3RwNw==";
  final String facebook = "https://www.facebook.com/share/1Bob8nAuZF/";
  final String youtube = "https://youtube.com/@alkylifewellness?si=1a0bv-IBs4ZwUpSq";
  final String blogUrl = "https://alkylife.com/blog";

  @override
  void initState() {
    super.initState();
    init();
  }

  void init() async {
    // Initialization code
  }

  @override
  void setState(fn) {
    if (mounted) super.setState(fn);
  }

  AppBar _buildAppBar() {
    return AppBar(
      backgroundColor: Colors.transparent,
      elevation: 0,
      leading: IconButton(
        icon: Icon(Icons.arrow_back_ios, color: GopalCode.iconColor),
        onPressed: () => Navigator.of(context).pop(),
      ),
      title: Text(
        'About Us',
        style: GoogleFonts.poppins(
          color: GopalCode.headingTextColor,
          fontWeight: FontWeight.w600,
        ),
      ),
      centerTitle: true,
    );
  }

  Widget _buildSocialButton({
    required String imagePath,
    required Function() onTap,
    double size = 24.0,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(30),
      child: Container(
        padding: EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(30),
          boxShadow: [
            BoxShadow(
              color: GopalCode.accentColor.withOpacity(0.2),
              blurRadius: 8,
              offset: Offset(0, 3),
            ),
          ],
        ),
        child: Image.asset(
          imagePath,
          width: size,
          height: size,
          fit: BoxFit.contain,
          errorBuilder: (context, error, stackTrace) {
            // Fallback widget if image fails to load
            return Icon(
              Icons.error,
              size: size,
              color: Colors.grey,
            );
          },
        ),
      ),
    );
  }

  Widget _buildSocialMediaRow() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [


        // Instagram
        _buildSocialButton(
          imagePath: 'asset/ic_insta.png',
          onTap: () {
            if (instagram.isNotEmpty) {
              launchUrl(Uri.parse(instagram));
            } else {
              toast(languages.lblUrlEmpty);
            }
          },
        ),

        // Facebook
        _buildSocialButton(
          imagePath: 'asset/ic_facebook.png',
          onTap: () {
            if (facebook.isNotEmpty) {
              launchUrl(Uri.parse(facebook));
            } else {
              toast(languages.lblUrlEmpty);
            }
          },
        ),

        // YouTube
        _buildSocialButton(
          imagePath: 'asset/youtube.png',
          onTap: () {
            if (youtube.isNotEmpty) {
              launchUrl(Uri.parse(youtube));
            } else {
              toast(languages.lblUrlEmpty);
            }
          },
        ),

        // Blog
        _buildSocialButton(
          imagePath: 'asset/blog.png',
          onTap: () {
            if (blogUrl.isNotEmpty) {
              launchUrl(Uri.parse(blogUrl));
            } else {
              toast(languages.lblUrlEmpty);
            }
          },
        ),

        // WhatsApp
        _buildSocialButton(
          imagePath: 'asset/ic_whatsapp.png',
          onTap: () {
            var whatsappUrl = "whatsapp://send?phone=$whatsapp";
            launchUrl(Uri.parse(whatsappUrl));
          },
        ),
      ],
    );
  }

  Widget _buildAppLogo() {
    return Container(
      width: 100,
      height: 100,
      decoration: BoxDecoration(
        color: Colors.white,
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: GopalCode.accentColor.withOpacity(0.2),
            blurRadius: 15,
            spreadRadius: 5,
          ),
        ],
      ),
      child: Center(
        child: Text(
          "AL",
          style: GoogleFonts.poppins(
            fontSize: 40,
            fontWeight: FontWeight.bold,
            color: GopalCode.accentColor,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: GopalCode.backgroundColor,
      appBar: _buildAppBar(),
      body: FutureBuilder<PackageInfo>(
        future: PackageInfo.fromPlatform(),
        builder: (_, snap) {
          return SingleChildScrollView(
            child: Column(
              children: [
                Container(
                  width: double.infinity,
                  decoration: BoxDecoration(
                    gradient: GopalCode.cardBackgroundGradient,
                    borderRadius: BorderRadius.only(
                      bottomLeft: Radius.circular(30),
                      bottomRight: Radius.circular(30),
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.05),
                        blurRadius: 10,
                        offset: Offset(0, 5),
                      ),
                    ],
                  ),
                  child: Column(
                    children: [
                      30.height,
                      _buildAppLogo(),
                      20.height,
                      Text(
                        appName,
                        style: GoogleFonts.poppins(
                          fontSize: 28,
                          fontWeight: FontWeight.bold,
                          color: GopalCode.headingTextColor,
                        ),
                      ),
                      Text(
                        "by $companyName",
                        style: GoogleFonts.poppins(
                          fontSize: 16,
                          color: GopalCode.descriptionTextColor,
                        ),
                      ),
                      if (snap.hasData)
                        Padding(
                          padding: const EdgeInsets.only(top: 8.0),
                          child: Container(
                            padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                            decoration: BoxDecoration(
                              color: GopalCode.accentColor.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(
                              "v${snap.data!.version}",
                              style: GoogleFonts.poppins(
                                fontSize: 14,
                                color: GopalCode.accentColor,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                        ),
                      30.height,
                    ],
                  ),
                ),
                25.height,
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "Our Story",
                        style: GoogleFonts.poppins(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                          color: GopalCode.headingTextColor,
                        ),
                      ),
                      Divider(
                        color: GopalCode.accentColor,
                        thickness: 3,
                        endIndent: MediaQuery.of(context).size.width * 0.7,
                      ),
                      15.height,
                      Text(
                        aboutUsText,
                        style: GoogleFonts.poppins(
                          fontSize: 15,
                          height: 1.6,
                          color: GopalCode.descriptionTextColor,
                        ),
                      ),
                      30.height,
                      Text(
                        "Connect With Us",
                        style: GoogleFonts.poppins(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                          color: GopalCode.headingTextColor,
                        ),
                      ),
                      Divider(
                        color: GopalCode.accentColor,
                        thickness: 3,
                        endIndent: MediaQuery.of(context).size.width * 0.65,
                      ),
                      20.height,
                      _buildSocialMediaRow(),
                      30.height,
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
      bottomNavigationBar: Container(
        padding: EdgeInsets.symmetric(vertical: 15),
        decoration: BoxDecoration(
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 10,
              offset: Offset(0, -5),
            ),
          ],
        ),
        child: Text(
          copyrightText,
          style: GoogleFonts.poppins(
            fontSize: 12,
            color: GopalCode.descriptionTextColor.withOpacity(0.7),
          ),
          textAlign: TextAlign.center,
        ),
      ),
    );
  }
}