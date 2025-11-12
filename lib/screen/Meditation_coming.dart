import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'Auth/color_codee.dart';

class MeditationComingSoonPage extends StatelessWidget {
  const MeditationComingSoonPage({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final screenSize = MediaQuery.of(context).size;

    return Scaffold(
      backgroundColor: Colors.white,
      body: Stack(
        children: [
          // Full screen background image
          Positioned.fill(
            child: Image.network(
              'https://img.freepik.com/free-vector/silhouette-female-yoga-pose-against-mandala-design_1048-13082.jpg?t=st=1746714758~exp=1746718358~hmac=39a3b312f895d4cbadc858d9a92eda591d4eb3c83d23ffe5c28ff88662b7e04b&w=740',
              fit: BoxFit.cover,
              color: Colors.black.withOpacity(0.1),
              colorBlendMode: BlendMode.darken,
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
                    Colors.white.withOpacity(0.9),
                    Colors.white.withOpacity(0.7),
                    Colors.white.withOpacity(0.8),
                  ],
                ),
              ),
            ),
          ),
          // Content
          SafeArea(
            child: Column(
              children: [
                Expanded(
                  child: SingleChildScrollView(
                    physics: BouncingScrollPhysics(),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 24.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          SizedBox(height: 20),
                          _buildHeaderSection(),
                          SizedBox(height: 40),
                          _buildComingSoonSection(),
                          SizedBox(height: 30),
                          _buildFeaturesList(),
                          SizedBox(height: 40),
                          _buildNotifyMeButton(context),
                          SizedBox(height: 40),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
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
              "New Experience",
              style: GoogleFonts.poppins(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: GopalCode.accentColor,
                letterSpacing: 0.5,
              ),
            ),
          ),
          SizedBox(height: 16),
          Text(
            "Meditation Journey",
            style: GoogleFonts.poppins(
              fontSize: 32,
              fontWeight: FontWeight.bold,
              color: GopalCode.headingTextColor,
              height: 1.2,
              letterSpacing: -0.5,
            ),
          ),
          SizedBox(height: 16),
          Text(
            "Find your inner peace with guided meditations designed for modern life.",
            style: GoogleFonts.poppins(
              fontSize: 16,
              fontWeight: FontWeight.normal,
              color: GopalCode.descriptionTextColor,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildComingSoonSection() {
    return Container(
      padding: EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.8),
        borderRadius: BorderRadius.circular(20),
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
          Container(
            padding: EdgeInsets.symmetric(horizontal: 14, vertical: 6),
            decoration: BoxDecoration(
              color: GopalCode.accentColor.withOpacity(0.1),
              borderRadius: BorderRadius.circular(30),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.access_time_rounded,
                  color: GopalCode.accentColor,
                  size: 16,
                ),
                SizedBox(width: 6),
                Text(
                  "Coming Soon",
                  style: GoogleFonts.poppins(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: GopalCode.accentColor,
                  ),
                ),
              ],
            ),
          ),
          SizedBox(height: 16),
          Text(
            "Mindfulness Meditation",
            style: GoogleFonts.poppins(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: GopalCode.headingTextColor,
            ),
          ),
          SizedBox(height: 10),
          Text(
            "Our team is putting the finishing touches on a new collection of guided meditations. Be the first to experience it when we launch.",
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

  Widget _buildFeaturesList() {
    final features = [
      {"icon": Icons.headphones, "text": "Guided audio meditations"},
      {"icon": Icons.nightlight_round, "text": "Sleep stories and sounds"},
      {"icon": Icons.self_improvement_rounded, "text": "Breathing exercises"},
      {"icon": Icons.track_changes, "text": "Progress tracking"},
    ];

    return Container(
      padding: EdgeInsets.symmetric(vertical: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "What to expect",
            style: GoogleFonts.poppins(
              fontSize: 20,
              fontWeight: FontWeight.w600,
              color: GopalCode.headingTextColor,
              letterSpacing: -0.3,
            ),
          ),
          SizedBox(height: 24),
          ...features.map((feature) => _buildFeatureItem(feature["icon"] as IconData, feature["text"] as String)),
        ],
      ),
    );
  }

  Widget _buildFeatureItem(IconData icon, String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 18.0),
      child: Row(
        children: [
          Container(
            height: 44,
            width: 44,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(14),
              boxShadow: [
                BoxShadow(
                  color: GopalCode.accentColor.withOpacity(0.1),
                  blurRadius: 10,
                  offset: Offset(0, 4),
                ),
              ],
            ),
            child: Icon(
              icon,
              color: GopalCode.accentColor,
              size: 20,
            ),
          ),
          SizedBox(width: 16),
          Expanded(
            child: Text(
              text,
              style: GoogleFonts.poppins(
                fontSize: 15,
                color: GopalCode.headingTextColor.withOpacity(0.8),
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNotifyMeButton(BuildContext context) {
    return Container(
      width: double.infinity,
      height: 60,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            GopalCode.buttonGradientStart,
            GopalCode.buttonGradientEnd,
          ],
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
        ),
        borderRadius: BorderRadius.circular(30),
        boxShadow: [
          BoxShadow(
            color: GopalCode.buttonGradientStart.withOpacity(0.3),
            blurRadius: 20,
            offset: Offset(0, 10),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(30),
          onTap: () {
            _showNotificationPopup(context);
          },
          child: Center(
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  "Notify Me When Available",
                  style: GoogleFonts.poppins(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 0.5,
                  ),
                ),
                SizedBox(width: 12),
                Icon(
                  Icons.notifications_active_outlined,
                  color: Colors.white,
                  size: 20,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _showNotificationPopup(BuildContext context) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return Dialog(
          backgroundColor: Colors.transparent,
          elevation: 0,
          child: NotificationPopup(),
        );
      },
    );
  }
}

class NotificationPopup extends StatefulWidget {
  @override
  _NotificationPopupState createState() => _NotificationPopupState();
}

class _NotificationPopupState extends State<NotificationPopup> with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _scaleAnimation;
  bool _isSubscribed = false;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: Duration(milliseconds: 400),
    );
    _scaleAnimation = CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeOutBack,
    );
    _animationController.forward();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ScaleTransition(
      scale: _scaleAnimation,
      child: _isSubscribed ? _buildSuccessPopup() : _buildSignupPopup(),
    );
  }

  Widget _buildSignupPopup() {
    return Container(
      width: MediaQuery.of(context).size.width * 0.98, // Increased from 0.95 to 0.98
      margin: EdgeInsets.symmetric(horizontal: 0), // Reduced from 20 to 0
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: GopalCode.accentColor.withOpacity(0.15),
            blurRadius: 30,
            offset: Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Top circular decoration and logo
          _buildTopDecoration(),
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 20, 24, 30),
            child: Column(
              children: [
                Text(
                  "Stay Updated",
                  style: GoogleFonts.poppins(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: GopalCode.headingTextColor,
                  ),
                ),
                SizedBox(height: 12),
                Text(
                  "Be the first to know when our meditation journey becomes available. We'll send you a notification when it launches.",
                  textAlign: TextAlign.center,
                  style: GoogleFonts.poppins(
                    fontSize: 14,
                    color: GopalCode.descriptionTextColor,
                    height: 1.5,
                  ),
                ),
                SizedBox(height: 30),
                // Notify me button
                InkWell(
                  onTap: () {
                    setState(() {
                      _isSubscribed = true;
                    });
                  },
                  child: Container(
                    width: double.infinity,
                    height: 56,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          GopalCode.buttonGradientStart,
                          GopalCode.buttonGradientEnd,
                        ],
                        begin: Alignment.centerLeft,
                        end: Alignment.centerRight,
                      ),
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(
                          color: GopalCode.buttonGradientStart.withOpacity(0.3),
                          blurRadius: 12,
                          offset: Offset(0, 6),
                        ),
                      ],
                    ),
                    child: Center(
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            "Notify Me",
                            style: GoogleFonts.poppins(
                              color: Colors.white,
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          SizedBox(width: 10),
                          Icon(
                            Icons.notifications_active_outlined,
                            color: Colors.white,
                            size: 20,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                SizedBox(height: 16),
                // No thanks button
                TextButton(
                  onPressed: () {
                    Navigator.of(context).pop();
                  },
                  child: Text(
                    "No Thanks",
                    style: GoogleFonts.poppins(
                      color: Colors.grey[600],
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSuccessPopup() {
    return Container(
      width: MediaQuery.of(context).size.width * 0.95,
      margin: EdgeInsets.symmetric(horizontal: 1),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: GopalCode.accentColor.withOpacity(0.15),
            blurRadius: 30,
            offset: Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Top success decoration
          _buildSuccessDecoration(),
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 20, 24, 30),
            child: Column(
              children: [
                Text(
                  "Thank You!",
                  style: GoogleFonts.poppins(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: GopalCode.headingTextColor,
                  ),
                ),
                SizedBox(height: 12),
                Text(
                  "You've successfully subscribed to our notification list. We'll let you know as soon as our meditation journey launches.",
                  textAlign: TextAlign.center,
                  style: GoogleFonts.poppins(
                    fontSize: 14,
                    color: GopalCode.descriptionTextColor,
                    height: 1.5,
                  ),
                ),
                SizedBox(height: 24),
                // Close button
                InkWell(
                  onTap: () {
                    Navigator.of(context).pop();
                  },
                  child: Container(
                    width: double.infinity,
                    height: 56,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          GopalCode.buttonGradientStart,
                          GopalCode.buttonGradientEnd,
                        ],
                        begin: Alignment.centerLeft,
                        end: Alignment.centerRight,
                      ),
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(
                          color: GopalCode.buttonGradientStart.withOpacity(0.3),
                          blurRadius: 12,
                          offset: Offset(0, 6),
                        ),
                      ],
                    ),
                    child: Center(
                      child: Text(
                        "Got It",
                        style: GoogleFonts.poppins(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTopDecoration() {
    return Container(
      height: 140,
      width: double.infinity,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            GopalCode.accentColor.withOpacity(0.6),
            GopalCode.buttonGradientEnd.withOpacity(0.6),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(24),
          topRight: Radius.circular(24),
        ),
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Circular patterns
          Positioned(
            top: -20,
            left: -20,
            child: _buildCircleDecoration(60, 0.1),
          ),
          Positioned(
            bottom: -10,
            right: -10,
            child: _buildCircleDecoration(50, 0.15),
          ),
          Positioned(
            top: 30,
            right: 30,
            child: _buildCircleDecoration(30, 0.2),
          ),
          // Logo/Icon in center
          Container(
            height: 80,
            width: 80,
            decoration: BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: GopalCode.accentColor.withOpacity(0.2),
                  blurRadius: 15,
                  offset: Offset(0, 5),
                ),
              ],
            ),
            child: Icon(
              Icons.notifications_active,
              size: 32,
              color: GopalCode.accentColor,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSuccessDecoration() {
    return Container(
      height: 140,
      width: double.infinity,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            Colors.green[400]!.withOpacity(0.7),
            Colors.green[600]!.withOpacity(0.7),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(24),
          topRight: Radius.circular(24),
        ),
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Circular patterns
          Positioned(
            top: -20,
            left: -20,
            child: _buildCircleDecoration(60, 0.1, color: Colors.white),
          ),
          Positioned(
            bottom: -10,
            right: -10,
            child: _buildCircleDecoration(50, 0.15, color: Colors.white),
          ),
          Positioned(
            top: 30,
            right: 30,
            child: _buildCircleDecoration(30, 0.2, color: Colors.white),
          ),
          // Success icon in center
          Container(
            height: 80,
            width: 80,
            decoration: BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: Colors.green[700]!.withOpacity(0.3),
                  blurRadius: 15,
                  offset: Offset(0, 5),
                ),
              ],
            ),
            child: Icon(
              Icons.check_circle,
              size: 40,
              color: Colors.green[600],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCircleDecoration(double size, double opacity, {Color? color}) {
    return Container(
      height: size,
      width: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(
          color: (color ?? Colors.white).withOpacity(opacity),
          width: 2,
        ),
      ),
    );
  }
}