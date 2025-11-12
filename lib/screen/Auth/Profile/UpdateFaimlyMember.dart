import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:http/http.dart' as http;
import 'package:flutter/services.dart';
import '../../../utils/Extensions/shared_pref.dart';
import '../../../utils/loderr.dart';
import '../color_codee.dart';

class UpdateProfileScreen extends StatefulWidget {
  final Map<String, dynamic> userData;
  final List<dynamic> familyMembers;
  final Function onProfileUpdated;

  const UpdateProfileScreen({
    Key? key,
    required this.userData,
    required this.familyMembers,
    required this.onProfileUpdated,
  }) : super(key: key);

  @override
  State<UpdateProfileScreen> createState() => _UpdateProfileScreenState();
}

class _UpdateProfileScreenState extends State<UpdateProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameController;
  late TextEditingController _ageController;
  late TextEditingController _mobileController;
  List<FamilyMemberField> _familyMemberFields = [];
  bool _isLoading = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.userData['name'] ?? '');
    _ageController = TextEditingController(text: widget.userData['age']?.toString() ?? '');
    _mobileController = TextEditingController(text: widget.userData['mobile'] ?? '');
    // Create controllers for existing family members - now with ID
    for (var member in widget.familyMembers) {
      _familyMemberFields.add(
        FamilyMemberField(
          nameController: TextEditingController(text: member['name'] ?? ''),
          ageController: TextEditingController(text: member['age']?.toString() ?? ''),
          familyMemberId: member['id'] ?? member['family_member_id'], // Store the ID from API
        ),
      );
    }

    // If no family members, add an empty field
    if (_familyMemberFields.isEmpty) {
      _addFamilyMemberField();
    }
  }

  void _addFamilyMemberField() {
    setState(() {
      _familyMemberFields.add(
        FamilyMemberField(
          nameController: TextEditingController(),
          ageController: TextEditingController(),
        ),
      );
    });
  }

  void _removeFamilyMemberField(int index) {
    if (_familyMemberFields.length > 1) {
      setState(() {
        _familyMemberFields.removeAt(index);
      });
    }
  }

  Future<void> _updateProfile() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    String userId = await getStringAsync('USER_ID', defaultValue: '');
    print(userId);
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      // Prepare family members data
      List<Map<String, dynamic>> familyMembersData = [];

      // Loop through the current family member fields and add their data
      for (var field in _familyMemberFields) {
        // Only add family members where at least name is provided
        if (field.nameController.text.isNotEmpty) {
          familyMembersData.add({
            'name': field.nameController.text,
            'age': int.tryParse(field.ageController.text) ?? 0,
            // Include ID if it exists (for existing family members)
            if (field.familyMemberId != null) 'family_member_id': field.familyMemberId,
          });
        }
      }

      // Prepare request payload
      final payload = {
        'user_id': userId.toString(),
        'name': _nameController.text,
        'age': int.parse(_ageController.text),
        'mobile': _mobileController.text, // ADD THIS LINE
        'family_members': familyMembersData,
      };

      // Make API call
      print("--------------------");
      print(payload);
      print("--------------------");
      print(familyMembersData);

      final response = await http.post(
        Uri.parse('https://squaretech.info/alkylifeapp/api/update_user_information.php'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode(payload),
      );

      if (response.statusCode == 200) {
        print("0000000000000000000000000000000000000000000");
        print(response.body);
        final data = json.decode(response.body);
        if (data['success'] == true) {
          // Update was successful
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Profile updated successfully'),
              backgroundColor: GopalCode.accentColor,
            ),
          );
          widget.onProfileUpdated();
          Navigator.pop(context);
        } else {
          setState(() {
            _errorMessage = data['message'] ?? 'Failed to update profile';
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
        _errorMessage = 'Error: ${e.toString()}';
        _isLoading = false;
      });
    }
  }
  @override
  void dispose() {
    _nameController.dispose();
    _ageController.dispose();
    _mobileController.dispose(); // ADD THIS LINE
    for (var field in _familyMemberFields) {
      field.nameController.dispose();
      field.ageController.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: GopalCode.backgroundColor,
      appBar: AppBar(
        backgroundColor: GopalCode.accentColor,
        elevation: 0,
        title: Text(
          'Update Profile',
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
          : Form(
        key: _formKey,
        child: SingleChildScrollView(
          physics: BouncingScrollPhysics(),
          padding: EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (_errorMessage != null) _buildErrorMessage(),
              _buildPersonalInfoSection(),
              SizedBox(height: 30),
              _buildFamilyMembersSection(),
              SizedBox(height: 40),
              _buildUpdateButton(),
              SizedBox(height: 30),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLoading() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          GopalLoader.newtonLoader(),
          SizedBox(height: 20),
          Text(
            'Updating profile...',
            style: GoogleFonts.poppins(
              color: GopalCode.accentColor,
              fontWeight: FontWeight.w500,
              fontSize: 16,
            ),
          )
        ],
      ),
    );
  }

  Widget _buildErrorMessage() {
    return Container(
      margin: EdgeInsets.only(bottom: 20),
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: GopalCode.errorColor.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: GopalCode.errorColor.withOpacity(0.3)),
      ),
      child: Row(
        children: [
          Icon(Icons.error_outline, color: GopalCode.errorColor),
          SizedBox(width: 12),
          Expanded(
            child: Text(
              _errorMessage!,
              style: GoogleFonts.poppins(
                fontSize: 14,
                color: GopalCode.errorColor,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPersonalInfoSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: EdgeInsets.symmetric(vertical: 10, horizontal: 15),
          decoration: BoxDecoration(
            color: GopalCode.accentColor.withOpacity(0.1),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.person,
                color: GopalCode.iconColor,
                size: 20,
              ),
              SizedBox(width: 8),
              Text(
                'Personal Information',
                style: GoogleFonts.poppins(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: GopalCode.headingTextColor,
                ),
              ),
            ],
          ),
        ),
        SizedBox(height: 20),
        _buildTextField(
          controller: _nameController,
          label: 'Full Name',
          hint: 'Enter your full name',
          prefixIcon: Icons.person_outline,
          validator: (value) {
            if (value == null || value.trim().isEmpty) {
              return 'Please enter your name';
            }
            return null;
          },
        ),
        SizedBox(height: 16),
        _buildTextField(
          controller: _ageController,
          label: 'Age',
          hint: 'Enter your age',
          prefixIcon: Icons.cake_outlined,
          keyboardType: TextInputType.number,
          validator: (value) {
            if (value == null || value.trim().isEmpty) {
              return 'Please enter your age';
            }
            if (int.tryParse(value) == null) {
              return 'Please enter a valid age';
            }
            return null;
          },
        ),
        SizedBox(height: 16),
        _buildTextField(
          controller: _mobileController,
          label: 'Mobile Number',
          hint: 'Update your mobile number',
          prefixIcon: Icons.phone_outlined,
          keyboardType: TextInputType.number,
          maxLength: 10, // Add this parameter
          inputFormatters: [ // Add this parameter
            FilteringTextInputFormatter.digitsOnly,
            LengthLimitingTextInputFormatter(10),
          ],
          validator: (value) {
            if (value == null || value.trim().isEmpty) {
              return 'Please enter your mobile number';
            }
            if (value.length != 10) {
              return 'Mobile number must be exactly 10 digits';
            }
            return null;
          },
        ),

      ],
    );
  }

  Widget _buildFamilyMembersSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Container(
              padding: EdgeInsets.symmetric(vertical: 10, horizontal: 15),
              decoration: BoxDecoration(
                color: GopalCode.accentColor.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.family_restroom,
                    color: GopalCode.iconColor,
                    size: 20,
                  ),
                  SizedBox(width: 8),
                  Text(
                    'Family Members',
                    style: GoogleFonts.poppins(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: GopalCode.headingTextColor,
                    ),
                  ),
                ],
              ),
            ),
            IconButton(
              onPressed: _addFamilyMemberField,
              icon: Icon(
                Icons.add_circle,
                color: GopalCode.accentColor,
                size: 30,
              ),
              tooltip: 'Add Family Member',
            ),
          ],
        ),
        SizedBox(height: 20),
        ListView.separated(
          shrinkWrap: true,
          physics: NeverScrollableScrollPhysics(),
          itemCount: _familyMemberFields.length,
          separatorBuilder: (context, index) => SizedBox(height: 20),
          itemBuilder: (context, index) {
            return _buildFamilyMemberField(index);
          },
        ),
      ],
    );
  }

  Widget _buildFamilyMemberField(int index) {
    final field = _familyMemberFields[index];

    return Container(
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: GopalCode.cardBackgroundColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: GopalCode.cardBorderColor),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Member ${index + 1}',
                style: GoogleFonts.poppins(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: GopalCode.headingTextColor,
                ),
              ),
              if (_familyMemberFields.length > 1)
                IconButton(
                  onPressed: () => _removeFamilyMemberField(index),
                  icon: Icon(
                    Icons.remove_circle,
                    color: GopalCode.errorColor,
                    size: 24,
                  ),
                  padding: EdgeInsets.zero,
                  constraints: BoxConstraints(),
                ),
            ],
          ),
          SizedBox(height: 16),
          _buildTextField(
            controller: field.nameController,
            label: 'Name',
            hint: 'Enter family member name',
            prefixIcon: Icons.person_outline,
            validator: (value) {
              // Only validate if either field has content
              if (field.nameController.text.isNotEmpty ||
                  field.ageController.text.isNotEmpty) {
                if (value == null || value.trim().isEmpty) {
                  return 'Please enter name';
                }
              }
              return null;
            },
          ),
          SizedBox(height: 12),
          _buildTextField(
            controller: field.ageController,
            label: 'Age',
            hint: 'Enter family member age',
            prefixIcon: Icons.cake_outlined,
            keyboardType: TextInputType.number,
            validator: (value) {
              // Only validate if either field has content
              if (field.nameController.text.isNotEmpty ||
                  field.ageController.text.isNotEmpty) {
                if (value == null || value.trim().isEmpty) {
                  return 'Please enter age';
                }
                if (int.tryParse(value) == null) {
                  return 'Please enter a valid age';
                }
              }
              return null;
            },
          ),
        ],
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required String hint,
    required IconData prefixIcon,
    TextInputType keyboardType = TextInputType.text,
    String? Function(String?)? validator,
    int? maxLength, // Add this parameter
    List<TextInputFormatter>? inputFormatters, // Add this parameter
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: GoogleFonts.poppins(
            fontSize: 14,
            fontWeight: FontWeight.w500,
            color: GopalCode.headingTextColor,
          ),
        ),
        SizedBox(height: 8),
        TextFormField(
          controller: controller,
          validator: validator,
          keyboardType: keyboardType,
          maxLength: maxLength, // Add this line
          inputFormatters: inputFormatters, // Add this line
          style: GoogleFonts.poppins(
            fontSize: 15,
            color: GopalCode.headingTextColor,
          ),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: GoogleFonts.poppins(
              fontSize: 15,
              color: GopalCode.descriptionTextColor.withOpacity(0.5),
            ),
            prefixIcon: Icon(
              prefixIcon,
              color: GopalCode.iconColor,
              size: 22,
            ),
            filled: true,
            fillColor: GopalCode.textFieldBackgroundColor,
            contentPadding: EdgeInsets.symmetric(vertical: 16, horizontal: 16),
            counterText: maxLength != null ? '' : null, // Hide counter text
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: GopalCode.textFieldBorderColor),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: GopalCode.textFieldBorderColor),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: GopalCode.accentColor, width: 1.5),
            ),
            errorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: GopalCode.errorColor, width: 1.5),
            ),
            focusedErrorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: GopalCode.errorColor, width: 1.5),
            ),
            errorStyle: GoogleFonts.poppins(
              fontSize: 12,
              color: GopalCode.errorColor,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildUpdateButton() {
    return SizedBox(
      width: double.infinity,
      height: 54,
      child: ElevatedButton(
        onPressed: _updateProfile,
        style: ElevatedButton.styleFrom(
          backgroundColor: GopalCode.accentColor,
          foregroundColor: Colors.white,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(15),
          ),
        ),
        child: Text(
          'Update Profile',
          style: GoogleFonts.poppins(
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}

class FamilyMemberField {
  final TextEditingController nameController;
  final TextEditingController ageController;
  final int? familyMemberId; // Add this property to store the ID

  FamilyMemberField({
    required this.nameController,
    required this.ageController,
    this.familyMemberId, // Make it optional so we can create new fields without ID
  });
}