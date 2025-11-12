import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:mighty_meditation/screen/Auth/color_codee.dart';
import 'package:flutter/services.dart';
import '../../utils/Extensions/shared_pref.dart';
import '../../utils/loderr.dart';
import 'WhoAccount.dart';

class AddMember extends StatefulWidget {
  final String? userEmail;
  final String? userName;
  final String? photoURL;
  final String? userId;
  final Map<String, String?>? userData;
  final bool isGoogleUser;

  const AddMember({
    Key? key,
    this.userEmail,
    this.userName,
    this.photoURL,
    this.userId,
    this.userData,
    this.isGoogleUser = false,
  }) : super(key: key);

  @override
  State<AddMember> createState() => _AddMemberState();
}

class _AddMemberState extends State<AddMember> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _ageController = TextEditingController();
  final _passwordController = TextEditingController();
  final _machineSerialController = TextEditingController();
  final _mobileController = TextEditingController();

  // Controllers for family members
  final List<TextEditingController> _familyNameControllers = [];
  final List<TextEditingController> _familyAgeControllers = [];

  bool _isLoading = false;
  bool _obscurePassword = true;
  int _familyMembersCount = 0;
  static const int _maxFamilyMembers = 3;

  // API endpoint
  final String _apiUrl = 'https://squaretech.info/alkylifeapp/api/app_user.php';

  //final String _apiUrl = 'https://squaretech.info/alkylifeapp/api/api/app_user.php';
  //final String _apiUrl = 'https://squaretech.info/alkylifeapp/api/get_category_log.php';

  // Status message for SnackBar
  String _statusMessage = '';
  int? _statusCode;

  @override
  void initState() {
    super.initState();
    // Initialize controllers for family members
    for (int i = 0; i < _maxFamilyMembers; i++) {
      _familyNameControllers.add(TextEditingController());
      _familyAgeControllers.add(TextEditingController());
    }

    _printUserData();
  }

  void _printUserData() {
    print('[DEBUG] AddMember received user data:');
    print('[DEBUG] Email: ${widget.userEmail}');
    print('[DEBUG] Name: ${widget.userName}');
    print('[DEBUG] User ID: ${widget.userId}');
    print('[DEBUG] Is Google User: ${widget.isGoogleUser}');
    if (widget.userData != null) {
      widget.userData!.forEach((key, value) {
        print('[DEBUG] $key: $value');
      });
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _ageController.dispose();
    _passwordController.dispose();
    _machineSerialController.dispose();
    _mobileController.dispose();
    // Dispose all family member controllers
    for (var controller in _familyNameControllers) {
      controller.dispose();
    }
    for (var controller in _familyAgeControllers) {
      controller.dispose();
    }

    super.dispose();
  }

  void _addFamilyMember() {
    if (_familyMembersCount < _maxFamilyMembers) {
      setState(() {
        _familyMembersCount++;
      });
    } else {
      _showSnackBar('Maximum 3 family members allowed', isError: true);
    }
  }

  void _showSnackBar(String message, {bool isError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? GopalCode.errorColor : GopalCode.accentColor,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        margin: const EdgeInsets.all(10),
        duration: const Duration(seconds: 3),
      ),
    );
  }

  // Function to show dynamic status during API calls
  void _updateStatus(String message,
      {int? statusCode, bool showSnackBar = true}) {
    setState(() {
      _statusMessage = message;
      _statusCode = statusCode;
    });

    if (showSnackBar) {
      bool isError =
          statusCode != null && (statusCode < 200 || statusCode >= 300);
      _showSnackBar(
          "$message${statusCode != null ? ' (Status: $statusCode)' : ''}",
          isError: isError);
    }
  }

  Future<void> _submit({String? deviceId}) async {
    String deviceIdToUse =
        deviceId ?? await getStringAsync('DEVICE_ID', defaultValue: 'unknown');
    print("Using device ID: $deviceIdToUse");
    if (_formKey.currentState!.validate()) {
      setState(() {
        _isLoading = true;
      });

      try {
        // Create the payload with the required JSON structure
        final List<Map<String, dynamic>> familyMembers = [];

        for (int i = 0; i < _familyMembersCount; i++) {
          familyMembers.add({
            "name": _familyNameControllers[i].text,
            "age": int.parse(_familyAgeControllers[i].text),
          });
        }

        final Map<String, dynamic> payload = {
          "device_id": deviceIdToUse,
          "name": _nameController.text,
          "email_id": widget.userEmail ?? "",
          "age": int.parse(_ageController.text),
          "mobile": _mobileController.text.replaceAll(RegExp(r'[^\d]'), ''),
          // Clean mobile number
          "serial_no": _machineSerialController.text,
          "password": _passwordController.text,
          "family_members": familyMembers,
        };

        _updateStatus('Submitting your information...', showSnackBar: true);

        // Send the POST request to the API
        final response = await http.post(
          Uri.parse(_apiUrl),
          headers: {
            'Content-Type': 'application/json',
          },
          body: jsonEncode(payload),
        );

        _updateStatus('Processing response...', showSnackBar: true);

        // Parse the response
        final responseData = jsonDecode(response.body);

        if (response.statusCode >= 200 && response.statusCode < 300) {
          String message = 'Registration successful';
          if (responseData is Map && responseData.containsKey('message')) {
            message = responseData['message'];
          }
          _updateStatus(message);
          // Save user ID to shared preferences
          if (responseData is Map && responseData.containsKey('user_id')) {
            await setValue('USER_ID', responseData['user_id'].toString());
            print("User ID saved: ${responseData['user_id']}");
          }

          // Save auth token if needed
          if (responseData is Map && responseData.containsKey('token')) {
            await setValue('AUTH_TOKEN', responseData['token']);
            print("Auth token saved");
          }

          await Future.delayed(const Duration(seconds: 1));
          // Navigate to UserInformationScreen and prevent going back
          // Navigator.of(context).pushAndRemoveUntil(
          //   MaterialPageRoute(builder: (context) => UserInformationScreen()),
          //   (Route<dynamic> route) => false, // This prevents going back
          // );
        } else {
          String errorMessage = 'Failed to register';
          if (responseData is Map && responseData.containsKey('message')) {
            errorMessage = responseData['message'];
          } else if (responseData is Map && responseData.containsKey('error')) {
            errorMessage = responseData['error'];
          }
          _updateStatus(errorMessage);
        }
      } catch (e) {
        _updateStatus('Error: ${e.toString()}', showSnackBar: true);
        print('[ERROR] API request failed: $e');
      } finally {
        if (mounted) {
          setState(() {
            _isLoading = false;
          });
        }
      }
    }
  }

  // Widget _buildTextFormField({
  //   required TextEditingController controller,
  //   required String label,
  //   required String hint,
  //   required IconData icon,
  //   TextInputType keyboardType = TextInputType.text,
  //   bool obscureText = false,
  //   String? Function(String?)? validator,
  //   Widget? suffixIcon,
  // }) {
  //   return Container(
  //     margin: const EdgeInsets.only(bottom: 20),
  //     child: TextFormField(
  //       controller: controller,
  //       keyboardType: keyboardType,
  //       obscureText: obscureText,
  //       style: TextStyle(color: GopalCode.headingTextColor, fontSize: 16),
  //       decoration: InputDecoration(
  //         labelText: label,
  //         hintText: hint,
  //         labelStyle:
  //             TextStyle(color: GopalCode.descriptionTextColor.withOpacity(0.7)),
  //         hintStyle:
  //             TextStyle(color: GopalCode.descriptionTextColor.withOpacity(0.5)),
  //         prefixIcon: Icon(icon, color: GopalCode.iconColor),
  //         suffixIcon: suffixIcon,
  //         border: OutlineInputBorder(
  //           borderRadius: BorderRadius.circular(16),
  //           borderSide: BorderSide(color: GopalCode.textFieldBorderColor),
  //         ),
  //         enabledBorder: OutlineInputBorder(
  //           borderRadius: BorderRadius.circular(16),
  //           borderSide: BorderSide(color: GopalCode.textFieldBorderColor),
  //         ),
  //         focusedBorder: OutlineInputBorder(
  //           borderRadius: BorderRadius.circular(16),
  //           borderSide: BorderSide(color: GopalCode.accentColor, width: 2),
  //         ),
  //         errorBorder: OutlineInputBorder(
  //           borderRadius: BorderRadius.circular(16),
  //           borderSide: BorderSide(color: GopalCode.errorColor, width: 1),
  //         ),
  //         filled: true,
  //         fillColor: GopalCode.textFieldBackgroundColor,
  //         contentPadding:
  //             const EdgeInsets.symmetric(vertical: 16, horizontal: 20),
  //       ),
  //       validator: validator,
  //     ),
  //   );
  // }
  Widget _buildTextFormField({
    required TextEditingController controller,
    required String label,
    required String hint,
    required IconData icon,
    TextInputType keyboardType = TextInputType.text,
    bool obscureText = false,
    String? Function(String?)? validator,
    Widget? suffixIcon,
    List<TextInputFormatter>? inputFormatters, // Add this line
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 20),
      child: TextFormField(
        controller: controller,
        keyboardType: keyboardType,
        obscureText: obscureText,
        inputFormatters: inputFormatters, // Add this line
        style: TextStyle(color: GopalCode.headingTextColor, fontSize: 16),
        decoration: InputDecoration(
          labelText: label,
          hintText: hint,
          labelStyle:
          TextStyle(color: GopalCode.descriptionTextColor.withOpacity(0.7)),
          hintStyle:
          TextStyle(color: GopalCode.descriptionTextColor.withOpacity(0.5)),
          prefixIcon: Icon(icon, color: GopalCode.iconColor),
          suffixIcon: suffixIcon,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: BorderSide(color: GopalCode.textFieldBorderColor),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: BorderSide(color: GopalCode.textFieldBorderColor),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: BorderSide(color: GopalCode.accentColor, width: 2),
          ),
          errorBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: BorderSide(color: GopalCode.errorColor, width: 1),
          ),
          filled: true,
          fillColor: GopalCode.textFieldBackgroundColor,
          contentPadding:
          const EdgeInsets.symmetric(vertical: 16, horizontal: 20),
        ),
        validator: validator,
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Container(
      margin: const EdgeInsets.only(top: 16, bottom: 24),
      child: Row(
        children: [
          Container(
            width: 4,
            height: 24,
            decoration: BoxDecoration(
              color: GopalCode.accentColor,
              borderRadius: BorderRadius.circular(4),
            ),
          ),
          const SizedBox(width: 8),
          Text(
            title,
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: GopalCode.headingTextColor,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFamilyMemberCard(int index) {
    return Container(
      margin: const EdgeInsets.only(bottom: 24),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: GopalCode.cardBackgroundColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: GopalCode.cardBorderColor),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Family Member ${index + 1}',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  color: GopalCode.headingTextColor,
                ),
              ),
              IconButton(
                icon: Icon(Icons.remove_circle_outline,
                    color: GopalCode.errorColor),
                onPressed: () {
                  setState(() {
                    // Clear controllers
                    _familyNameControllers[index].clear();
                    _familyAgeControllers[index].clear();

                    // Shift data up
                    for (int i = index; i < _familyMembersCount - 1; i++) {
                      _familyNameControllers[i].text =
                          _familyNameControllers[i + 1].text;
                      _familyAgeControllers[i].text =
                          _familyAgeControllers[i + 1].text;
                    }

                    // Clear the last member
                    _familyNameControllers[_familyMembersCount - 1].clear();
                    _familyAgeControllers[_familyMembersCount - 1].clear();

                    _familyMembersCount--;
                  });
                },
              ),
            ],
          ),
          const SizedBox(height: 16),
          _buildTextFormField(
            controller: _familyNameControllers[index],
            label: 'Full Name',
            hint: 'Enter family member name',
            icon: Icons.person_outline,
            validator: (value) {
              if (value == null || value.isEmpty) {
                return 'Please enter name';
              }
              return null;
            },
          ),
          _buildTextFormField(
            controller: _familyAgeControllers[index],
            label: 'Age',
            hint: 'Enter family member age',
            icon: Icons.cake_outlined,
            keyboardType: TextInputType.number,
            validator: (value) {
              if (value == null || value.isEmpty) {
                return 'Please enter age';
              }
              try {
                int age = int.parse(value);
                if (age <= 0 || age > 120) {
                  return 'Please enter a valid age';
                }
              } catch (e) {
                return 'Please enter a valid number';
              }
              return null;
            },
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: GopalCode.backgroundColor,
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: Colors.black),
          onPressed: () {
            Navigator.of(context).maybePop();
          },
        ),
      ),
      body: Stack(
        children: [
          // Main content - always visible
          SingleChildScrollView(
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildSectionTitle('Account Information'),

                    _buildTextFormField(
                      controller: _nameController,
                      label: 'Full Name',
                      hint: 'Enter your full name',
                      icon: Icons.person_outline,
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Please enter your name';
                        }
                        return null;
                      },
                    ),

                    _buildTextFormField(
                      controller: _ageController,
                      label: 'Age',
                      hint: 'Enter your age',
                      icon: Icons.cake_outlined,
                      keyboardType: TextInputType.number,
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Please enter your age';
                        }
                        try {
                          int age = int.parse(value);
                          if (age <= 0 || age > 120) {
                            return 'Please enter a valid age';
                          }
                        } catch (e) {
                          return 'Please enter a valid number';
                        }
                        return null;
                      },
                    ),
                    // Add these imports at the top of your file

// Replace your current mobile field with this improved version:
                    _buildTextFormField(
                      controller: _mobileController,
                      label: 'Mobile Number',
                      hint: 'Enter your 10-digit mobile number',
                      icon: Icons.phone_outlined,
                      keyboardType: TextInputType.number,
                      inputFormatters: [
                        FilteringTextInputFormatter.digitsOnly, // Only allow digits
                        LengthLimitingTextInputFormatter(10), // Limit to 10 characters
                      ],
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Please enter your mobile number';
                        }
                        if (value.length != 10) {
                          return 'Please enter exactly 10 digits';
                        }
                        // Check if it starts with valid Indian mobile digits
                        if (!value.startsWith(RegExp(r'[6-9]'))) {
                          return 'Please enter a valid Indian mobile number';
                        }
                        return null;
                      },
                    ),
                    _buildTextFormField(
                      controller: _machineSerialController,
                      label: 'Machine Serial No',
                      hint: 'Enter machine serial number',
                      icon: Icons.qr_code,
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Please enter machine serial number';
                        }
                        return null;
                      },
                    ),

                    _buildTextFormField(
                      controller: _passwordController,
                      label: 'Password',
                      hint: 'Create a password',
                      icon: Icons.lock_outline,
                      obscureText: _obscurePassword,
                      suffixIcon: IconButton(
                        icon: Icon(
                          _obscurePassword
                              ? Icons.visibility_off
                              : Icons.visibility,
                          color: GopalCode.iconColor,
                        ),
                        onPressed: () {
                          setState(() {
                            _obscurePassword = !_obscurePassword;
                          });
                        },
                      ),
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Please enter a password';
                        }
                        if (value.length < 6) {
                          return 'Password must be at least 6 characters';
                        }
                        return null;
                      },
                    ),

                    _buildSectionTitle('Family Members'),

                    // Display existing family members
                    ...List.generate(_familyMembersCount,
                        (index) => _buildFamilyMemberCard(index)),

                    // Add family member button
                    if (_familyMembersCount < _maxFamilyMembers)
                      Container(
                        margin: const EdgeInsets.only(bottom: 30),
                        child: InkWell(
                          onTap: _addFamilyMember,
                          borderRadius: BorderRadius.circular(16),
                          child: Container(
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            decoration: BoxDecoration(
                              border: Border.all(
                                  color: GopalCode.textFieldBorderColor,
                                  width: 1.5),
                              borderRadius: BorderRadius.circular(16),
                              color: GopalCode.accentColor.withOpacity(0.05),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(Icons.person_add_rounded,
                                    color: GopalCode.iconColor),
                                const SizedBox(width: 10),
                                Text(
                                  'Add Family Member',
                                  style: TextStyle(
                                    color: GopalCode.headingTextColor,
                                    fontWeight: FontWeight.w600,
                                    fontSize: 16,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),

                    const SizedBox(height: 20),

                    // Submit Button with shadow and gradient
                    Container(
                      width: double.infinity,
                      height: 56,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(16),
                        gradient: GopalCode.buttonGradient,
                        boxShadow: [
                          BoxShadow(
                            color:
                                GopalCode.buttonGradientStart.withOpacity(0.3),
                            blurRadius: 10,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Material(
                        color: Colors.transparent,
                        child: InkWell(
                          onTap: _isLoading ? null : _submit,
                          // Disable button when loading
                          borderRadius: BorderRadius.circular(16),
                          child: Center(
                            child: Text(
                              'Save Information',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(height: 30),
                  ],
                ),
              ),
            ),
          ),

          // Loading overlay - only visible when _isLoading is true
          if (_isLoading)
            Container(
              color: Colors.black.withOpacity(0.5),
              width: double.infinity,
              height: double.infinity,
              child: Center(
                child: Container(
                  padding: EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: GopalCode.cardBackgroundColor,
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.1),
                        blurRadius: 10,
                        spreadRadius: 1,
                      ),
                    ],
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      GopalLoader.newtonLoader(),
                      const SizedBox(height: 16),
                      Text(
                        _statusMessage.isNotEmpty
                            ? _statusMessage
                            : 'Saving information...',
                        style: TextStyle(
                          color: GopalCode.headingTextColor,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      if (_statusCode != null)
                        Padding(
                          padding: const EdgeInsets.only(top: 8.0),
                          child: Text(
                            'Status Code: $_statusCode',
                            style: TextStyle(
                              color: (_statusCode! >= 200 && _statusCode! < 300)
                                  ? GopalCode.successColor
                                  : GopalCode.errorColor,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
