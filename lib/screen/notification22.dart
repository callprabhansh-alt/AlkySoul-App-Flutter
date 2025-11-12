import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'Auth/color_codee.dart';



class NotificationScreen22 extends StatelessWidget {
  const NotificationScreen22({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: GopalCode.backgroundColor,
      appBar: AppBar(
        backgroundColor: GopalCode.accentColor,
        title: Text(
          'Notifications',
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: Colors.white,
            fontFamily: GoogleFonts.poppins().fontFamily,
            height: 1.2,
            shadows: [
              Shadow(
                offset: Offset(0, 2),
                blurRadius: 4,
                color: Colors.black.withOpacity(0.5),
              ),
            ],
          ),
        ),
        elevation: 4,
        iconTheme: IconThemeData(color: Colors.white),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16.0),
        children: [
          _buildNotificationItem(
            title: 'New Message',
            message: 'You have received a new message from Alex',
            time: '5 min ago',
            icon: Icons.message,
            context: context,
          ),
          _buildNotificationItem(
            title: 'Reminder',
            message: 'Meeting with design team at 3:00 PM',
            time: '20 min ago',
            icon: Icons.calendar_today,
            context: context,
          ),
          _buildNotificationItem(
            title: 'Order Confirmed',
            message: 'Your order #2587 has been confirmed',
            time: '1 hour ago',
            icon: Icons.shopping_bag,
            context: context,
          ),
          _buildNotificationItem(
            title: 'Payment Successful',
            message: 'Payment of 250 has been processed successfully',
            time: '3 hours ago',
            icon: Icons.payment,
            context: context,
          ),
          _buildNotificationItem(
            title: 'New Update Available',
            message: 'A new app update is available. Update now?',
            time: '1 day ago',
            icon: Icons.system_update,
            context: context,
          ),
        ],
      ),
    );
  }

  Widget _buildNotificationItem({
    required String title,
    required String message,
    required String time,
    required IconData icon,
    required BuildContext context,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        gradient: GopalCode.cardBackgroundGradient,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: () {},
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    gradient: GopalCode.buttonGradient,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    icon,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          fontFamily: GoogleFonts.poppins().fontFamily,
                          color: GopalCode.headingTextColor,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        message,
                        style: TextStyle(
                          fontSize: 14,
                          fontFamily: GoogleFonts.poppins().fontFamily,
                          color: GopalCode.descriptionTextColor,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        time,
                        style: TextStyle(
                          fontSize: 12,
                          fontFamily: GoogleFonts.poppins().fontFamily,
                          color: Colors.grey[600],
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  icon: Icon(Icons.more_vert, color: GopalCode.iconColor),
                  onPressed: () {},
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}