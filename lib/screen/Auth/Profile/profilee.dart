import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:http/http.dart' as http;

import '../../../utils/Extensions/shared_pref.dart';
import '../../../utils/loderr.dart';
import '../color_codee.dart';
import 'Add_faimlyMembers.dart';
import 'UpdateFaimlyMember.dart';

class UserProfileScreen extends StatefulWidget {
  const UserProfileScreen({Key? key}) : super(key: key);

  @override
  State<UserProfileScreen> createState() => _UserProfileScreenState();
}

class _UserProfileScreenState extends State<UserProfileScreen> {
  bool _isLoading = true;
  Map<String, dynamic> _userData = {};
  List<dynamic> _familyMembers = [];
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _fetchUserData();
  }

  void _onProfileUpdated() {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });
    _fetchUserData();
  }

  Future<void> _fetchUserData() async {
    String userId = await getStringAsync('USER_ID', defaultValue: '');
    try {
      final response = await http.post(
        Uri.parse('https://squaretech.info/alkylifeapp/api/user_information.php'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({'user_id': userId.toString()}),
      );

      if (response.statusCode == 200) {
        print("0000000000000000000000000000000000000000000");
        print(response.body);
        print("0000000000000000000000000000000000000000000");
        final data = json.decode(response.body);
        if (data['success'] == true) {
          setState(() {
            _userData = data['user'];
            _familyMembers = data['family_members'];
            _isLoading = false;
          });
        } else {
          setState(() {
            _errorMessage = data['message'] ?? 'Unknown error';
            _isLoading = false;
          });
        }
      } else {
        setState(() {
          _errorMessage = 'Server error: ${response.statusCode}';
          _isLoading = false;
        });
      }
    } catch (e) {
      setState(() {
        _errorMessage = 'Connection error';
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: GopalCode.backgroundColor,
      appBar: AppBar(
        backgroundColor: GopalCode.accentColor,
        elevation: 0,
        title: Text(
          'Profile',
          style: GoogleFonts.poppins(
            fontSize: 20,
            fontWeight: FontWeight.w600,
            color: Colors.white,
          ),
        ),
        centerTitle: true,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: _isLoading
          ? _buildLoading()
          : _errorMessage != null
          ? _buildError()
          : _buildProfile(),
    );
  }

  Widget _buildLoading() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          GopalLoader.newtonLoader(),
          SizedBox(height: 16),
          Text(
            'Loading profile...',
            style: GoogleFonts.poppins(
              color: GopalCode.descriptionTextColor,
              fontWeight: FontWeight.w500,
            ),
          )
        ],
      ),
    );
  }

  Widget _buildError() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Card(
          elevation: 2,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.error_outline_rounded,
                  size: 48,
                  color: GopalCode.errorColor,
                ),
                SizedBox(height: 16),
                Text(
                  'Something went wrong',
                  style: GoogleFonts.poppins(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    color: GopalCode.headingTextColor,
                  ),
                ),
                SizedBox(height: 8),
                Text(
                  _errorMessage!,
                  textAlign: TextAlign.center,
                  style: GoogleFonts.poppins(
                    fontSize: 14,
                    color: GopalCode.descriptionTextColor,
                  ),
                ),
                SizedBox(height: 24),
                ElevatedButton(
                  onPressed: () {
                    setState(() {
                      _isLoading = true;
                      _errorMessage = null;
                    });
                    _fetchUserData();
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: GopalCode.accentColor,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(30),
                    ),
                    padding: EdgeInsets.symmetric(horizontal: 32, vertical: 12),
                  ),
                  child: Text(
                    'Try Again',
                    style: GoogleFonts.poppins(
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildProfile() {
    return SingleChildScrollView(
      physics: BouncingScrollPhysics(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildProfileHeader(),
          SizedBox(height: 20),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildUserInfoCard(),
                SizedBox(height: 20),
                _buildActionButtons(),
                SizedBox(height: 24),
                if (_familyMembers.isNotEmpty) _buildFamilySection(),
                SizedBox(height: 24),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProfileHeader() {
    return Container(
      padding: EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: GopalCode.cardBackgroundColor,
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(20),
          bottomRight: Radius.circular(20),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 8,
            offset: Offset(0, 2),
          )
        ],
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 30,
            backgroundColor: GopalCode.accentColor,
            child: Text(
              (_userData['name'] ?? 'User')[0].toUpperCase(),
              style: GoogleFonts.poppins(
                fontSize: 32,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
          ),
          SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _userData['name'] ?? 'User',
                  style: GoogleFonts.poppins(
                    fontSize: 22,
                    fontWeight: FontWeight.w600,
                    color: GopalCode.headingTextColor,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                SizedBox(height: 4),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildUserInfoCard() {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      color: GopalCode.cardBackgroundColor,
      child: Padding(
        padding: EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Personal Information',
              style: GoogleFonts.poppins(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: GopalCode.headingTextColor,
              ),
            ),
            SizedBox(height: 16),
            _buildInfoItem(Icons.email_outlined, 'Email', _userData['email_id'] ?? 'Not available'),
            _buildInfoItem(Icons.cake_outlined, 'Age', _userData['age']?.toString() ?? 'Not available'),
            //_buildInfoItem(Icons.smartphone_outlined, 'Device ID', _userData['device_id'] ?? 'Not available'),
            //_buildInfoItem(Icons.calendar_today_outlined, 'Created At', _userData['created_at'] ?? 'Not available', isLast: true),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoItem(IconData icon, String label, String value, {bool isLast = false}) {
    return Padding(
      padding: EdgeInsets.only(bottom: isLast ? 0 : 14),
      child: Row(
        children: [
          Container(
            padding: EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: GopalCode.backgroundColor,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(
              icon,
              color: GopalCode.iconColor,
              size: 20,
            ),
          ),
          SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: GoogleFonts.poppins(
                    fontSize: 12,
                    color: GopalCode.descriptionTextColor,
                  ),
                ),
                Text(
                  value,
                  style: GoogleFonts.poppins(
                    fontSize: 15,
                    fontWeight: FontWeight.w500,
                    color: GopalCode.headingTextColor,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionButtons() {
    return Row(
      children: [
        Expanded(
          child: ElevatedButton.icon(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => AddFamilyMembersScreen(
                    existingFamilyMembers: _familyMembers,
                    onFamilyMembersAdded: _onProfileUpdated,
                  ),
                ),
              );
            },
            icon: Icon(Icons.person_add_alt, color: Colors.white),
            label: Text('Add Member'),
            style: ElevatedButton.styleFrom(
              backgroundColor: GopalCode.accentColor,
              foregroundColor: Colors.white,
              textStyle: GoogleFonts.poppins(
                fontWeight: FontWeight.w500,
              ),
              elevation: 1,
              padding: EdgeInsets.symmetric(vertical: 14),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
        ),
        SizedBox(width: 12),
        Expanded(
          child: OutlinedButton.icon(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => UpdateProfileScreen(
                    userData: _userData,
                    familyMembers: _familyMembers,
                    onProfileUpdated: _onProfileUpdated,
                  ),
                ),
              );
            },
            icon: Icon(Icons.edit,color: GopalCode.iconColor,),
            label: Text('Edit Profile'),
            style: OutlinedButton.styleFrom(
              foregroundColor: GopalCode.accentColor,
              side: BorderSide(color: GopalCode.accentColor),
              textStyle: GoogleFonts.poppins(
                fontWeight: FontWeight.w500,
              ),
              padding: EdgeInsets.symmetric(vertical: 14),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildFamilySection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Family Members',
              style: GoogleFonts.poppins(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: GopalCode.headingTextColor,
              ),
            ),
            Text(
              '${_familyMembers.length} members',
              style: GoogleFonts.poppins(
                fontSize: 12,
                fontWeight: FontWeight.w500,
                color: GopalCode.descriptionTextColor,
              ),
            ),
          ],
        ),
        SizedBox(height: 12),
        ..._familyMembers.map((member) => _buildFamilyMemberCard(member)).toList(),
      ],
    );
  }

  Widget _buildFamilyMemberCard(Map<String, dynamic> member) {
    return Card(
      elevation: 2,
      margin: EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      color: GopalCode.cardBackgroundColor,
      child: ListTile(
        contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        leading: CircleAvatar(
          backgroundColor: GopalCode.backgroundColor,
          child: Text(
            member['name']?[0].toUpperCase() ?? '?',
            style: GoogleFonts.poppins(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: GopalCode.headingTextColor,
            ),
          ),
        ),
        title: Text(
          member['name'] ?? 'Unknown',
          style: GoogleFonts.poppins(
            fontSize: 16,
            fontWeight: FontWeight.w500,
            color: GopalCode.headingTextColor,
          ),
        ),
        subtitle: Text(
          'Age: ${member['age'] ?? 'Not specified'}',
          style: GoogleFonts.poppins(
            fontSize: 13,
            color: GopalCode.descriptionTextColor,
          ),
        ),
        trailing: Icon(
          Icons.chevron_right,
          color: GopalCode.disabledColor,
        ),
      ),
    );
  }
}