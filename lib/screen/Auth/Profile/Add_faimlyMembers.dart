import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:http/http.dart' as http;
import 'package:mighty_meditation/utils/Extensions/Widget_extensions.dart';

import '../../../utils/Extensions/shared_pref.dart';
import '../../../utils/loderr.dart';
import '../../DashboardScreen.dart';
import '../color_codee.dart';

class AddFamilyMembersScreen extends StatefulWidget {
  final List<dynamic> existingFamilyMembers;
  final Function onFamilyMembersAdded;

  const AddFamilyMembersScreen({
    Key? key,
    required this.existingFamilyMembers,
    required this.onFamilyMembersAdded,
  }) : super(key: key);

  @override
  State<AddFamilyMembersScreen> createState() => _AddFamilyMembersScreenState();
}

class _AddFamilyMembersScreenState extends State<AddFamilyMembersScreen> {
  final _formKey = GlobalKey<FormState>();
  List<FamilyMemberField> _familyMemberFields = [];
  bool _isLoading = false;
  String? _errorMessage;

  // Maximum allowed family members per user
  final int _maxFamilyMembers = 3;
  late int _remainingSlots;

  @override
  void initState() {
    super.initState();

    // Calculate how many more family members can be added
    _remainingSlots = _maxFamilyMembers - widget.existingFamilyMembers.length;

    // Add empty field if there's room for more family members
    if (_remainingSlots > 0) {
      _addFamilyMemberField();
    }
  }

  void _addFamilyMemberField() {
    // Only add if we haven't exceeded the limit for new fields
    if (_familyMemberFields.length < _remainingSlots) {
      setState(() {
        _familyMemberFields.add(
          FamilyMemberField(
            nameController: TextEditingController(),
            ageController: TextEditingController(),
          ),
        );
      });
    }
  }

  void _removeFamilyMemberField(int index) {
    setState(() {
      _familyMemberFields.removeAt(index);
    });
  }

  Future<void> _addFamilyMembers() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    String userId = await getStringAsync('USER_ID', defaultValue: '');

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      // Prepare family members data
      List<Map<String, dynamic>> familyMembersData = [];
      for (var field in _familyMemberFields) {
        // Only include non-empty fields
        if (field.nameController.text.isNotEmpty && field.ageController.text.isNotEmpty) {
          familyMembersData.add({
            'name': field.nameController.text,
            'age': int.parse(field.ageController.text),
          });
        }
      }

      // Skip API call if no family members to add
      if (familyMembersData.isEmpty) {
        setState(() {
          _isLoading = false;
          _errorMessage = 'Please add at least one family member';
        });
        return;
      }

      // Prepare request payload
      final payload = {
        'user_id': userId.toString(),
        'family_members': familyMembersData,
      };

      // Make API call
      print("--------------------");
      print(payload);
      print("--------------------");
      final response = await http.post(
        Uri.parse('https://squaretech.info/alkylifeapp/api/add_family_member.php'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode(payload),
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data['success'] == true) {
          // Update was successful
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Family members added successfully'),
              backgroundColor: GopalCode.successColor,
            ),
          );
          widget.onFamilyMembersAdded();
          DashboardScreen().launch(context);
        } else {
          setState(() {
            _errorMessage = data['message'] ?? 'Failed to add family members';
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
          'Add Family Members',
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
              _buildExistingMembersInfo(),
              SizedBox(height: 20),
              _buildFamilyMembersSection(),
              SizedBox(height: 40),
              _buildAddButton(),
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
            'Adding family members...',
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
        color: Colors.red[50],
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: GopalCode.errorColor.withOpacity(0.5)),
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

  Widget _buildExistingMembersInfo() {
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
                Icons.info_outline,
                color: GopalCode.iconColor,
                size: 20,
              ),
              SizedBox(width: 8),
              Text(
                'Family Members Status',
                style: GoogleFonts.poppins(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: GopalCode.headingTextColor,
                ),
              ),
            ],
          ),
        ),
        SizedBox(height: 15),
        Container(
          padding: EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: GopalCode.cardBackgroundColor,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: GopalCode.cardBorderColor),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(
                    Icons.people,
                    color: GopalCode.iconColor,
                    size: 18,
                  ),
                  SizedBox(width: 8),
                  Text(
                    'Existing Members: ${widget.existingFamilyMembers.length}',
                    style: GoogleFonts.poppins(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                      color: GopalCode.descriptionTextColor,
                    ),
                  ),
                ],
              ),
              SizedBox(height: 5),
              Row(
                children: [
                  Icon(
                    Icons.add_circle_outline,
                    color: GopalCode.iconColor,
                    size: 18,
                  ),
                  SizedBox(width: 8),
                  Text(
                    'Available Slots: $_remainingSlots',
                    style: GoogleFonts.poppins(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                      color: GopalCode.descriptionTextColor,
                    ),
                  ),
                ],
              ),
              if (_remainingSlots == 0)
                Padding(
                  padding: EdgeInsets.only(top: 10),
                  child: Text(
                    'You have reached the maximum limit of 3 family members.',
                    style: GoogleFonts.poppins(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                      color: GopalCode.errorColor,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildFamilyMembersSection() {
    if (_remainingSlots == 0) {
      return Container();
    }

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
                    'Add Family Members',
                    style: GoogleFonts.poppins(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: GopalCode.headingTextColor,
                    ),
                  ),
                ],
              ),
            ),
            if (_familyMemberFields.length < _remainingSlots)
              ElevatedButton.icon(
                onPressed: _addFamilyMemberField,
                icon: Icon(Icons.add, size: 16, color: Colors.white,),
                label: Text('Add'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: GopalCode.accentColor,
                  foregroundColor: Colors.white,
                  padding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                  textStyle: GoogleFonts.poppins(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
          ],
        ),
        SizedBox(height: 20),
        if (_familyMemberFields.isEmpty)
          Center(
            child: Padding(
              padding: EdgeInsets.all(20),
              child: Text(
                'Press "Add" to add a family member',
                style: GoogleFonts.poppins(
                  fontSize: 14,
                  color: GopalCode.descriptionTextColor,
                  fontStyle: FontStyle.italic,
                ),
              ),
            ),
          )
        else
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
                'New Member ${index + 1}',
                style: GoogleFonts.poppins(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: GopalCode.headingTextColor,
                ),
              ),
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
              if (value == null || value.trim().isEmpty) {
                return 'Please enter name';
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
              if (value == null || value.trim().isEmpty) {
                return 'Please enter age';
              }
              if (int.tryParse(value) == null) {
                return 'Please enter a valid age';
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
          style: GoogleFonts.poppins(
            fontSize: 15,
            color: GopalCode.headingTextColor,
          ),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: GoogleFonts.poppins(
              fontSize: 15,
              color: GopalCode.descriptionTextColor.withOpacity(0.6),
            ),
            prefixIcon: Icon(
              prefixIcon,
              color: GopalCode.iconColor,
              size: 22,
            ),
            filled: true,
            fillColor: GopalCode.textFieldBackgroundColor,
            contentPadding: EdgeInsets.symmetric(vertical: 16, horizontal: 16),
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

  Widget _buildAddButton() {
    return SizedBox(
      width: double.infinity,
      height: 54,
      child: ElevatedButton(
        onPressed: _remainingSlots > 0 ? _addFamilyMembers : null,
        style: ElevatedButton.styleFrom(
          backgroundColor: _remainingSlots > 0
              ? GopalCode.accentColor
              : GopalCode.disabledColor,
          foregroundColor: Colors.white,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(15),
          ),
        ),
        child: Text(
          'Add Family Members',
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

  FamilyMemberField({
    required this.nameController,
    required this.ageController,
  });
}