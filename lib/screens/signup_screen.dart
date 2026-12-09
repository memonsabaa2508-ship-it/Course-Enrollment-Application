import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import 'login_screen.dart';
import '../services/storage_service.dart';

class SignupScreen extends StatefulWidget {
  const SignupScreen({super.key});

  @override
  State<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends State<SignupScreen> {
  final TextEditingController _nameController =
  TextEditingController();

  final TextEditingController _emailController =
  TextEditingController();

  final TextEditingController _passwordController =
  TextEditingController();

  final TextEditingController _confirmPasswordController =
  TextEditingController();

  final TextEditingController _addressController =
  TextEditingController();

  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;

  String? _gender;
  String? _country;
  String? _state;
  String? _city;

  final List<String> _countries = [
    'India',
    'USA',
    'Canada',
    'Germany',
  ];

  final List<String> _states = [
    'Gujarat',
    'Maharashtra',
    'Rajasthan',
    'Delhi',
  ];

  final List<String> _cities = [
    'Ahmedabad',
    'Mumbai',
    'Jaipur',
    'Delhi',
  ];

  // =========================
  // BEIGE THEME COLORS
  // =========================

  static const Color backgroundColor =
  Color(0xFFF3EBDD);

  static const Color cardColor =
  Color(0xFFFFFDF8);

  static const Color primaryColor =
  Color(0xFFA67C52);

  static const Color darkColor =
  Color(0xFF5C4632);

  static const Color fieldColor =
  Color(0xFFFAF5EC);

  static const Color borderColor =
  Color(0xFFDCCBB5);

  static const Color accentColor =
  Color(0xFFC19A6B);

  static const Color errorColor =
  Color(0xFFB76550);

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    _addressController.dispose();

    super.dispose();
  }

  // =========================
  // CREATE ACCOUNT
  // =========================

  Future<void> _createAccount() async {
    final name = _nameController.text.trim();
    final email = _emailController.text.trim();
    final password = _passwordController.text;
    final confirmPassword =
        _confirmPasswordController.text;
    final address = _addressController.text.trim();

    // =========================
    // EMPTY FIELD VALIDATION
    // =========================

    if (name.isEmpty ||
        email.isEmpty ||
        password.isEmpty ||
        confirmPassword.isEmpty ||
        address.isEmpty ||
        _gender == null ||
        _country == null ||
        _state == null ||
        _city == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Please fill all fields"),
        ),
      );

      return;
    }

    // =========================
    // EMAIL VALIDATION
    // =========================

    // Maximum 50 characters
    if (email.length > 50) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            "Email must not be more than 50 characters",
          ),
        ),
      );

      return;
    }

    // Valid email format
    if (!RegExp(
      r'^[\w\-\.]+@([\w\-]+\.)+[\w\-]{2,4}$',
    ).hasMatch(email)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            "Please enter a valid email address",
          ),
        ),
      );

      return;
    }

    // =========================
    // PASSWORD VALIDATION
    // =========================

    // Minimum 6 characters
    if (password.length < 6) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            "Password must be at least 6 characters",
          ),
        ),
      );

      return;
    }

    // Maximum 50 characters
    if (password.length > 50) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            "Password must not be more than 50 characters",
          ),
        ),
      );

      return;
    }

    // Confirm password maximum 50 characters
    if (confirmPassword.length > 50) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            "Confirm password must not be more than 50 characters",
          ),
        ),
      );

      return;
    }

    // Password match
    if (password != confirmPassword) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Passwords do not match"),
        ),
      );

      return;
    }

    // =========================
    // FIREBASE SIGNUP
    // =========================

    try {
      // Create user in Firebase Authentication
      final UserCredential userCredential =
      await FirebaseAuth.instance
          .createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      final User? user = userCredential.user;

      if (user == null) {
        throw Exception(
          'Unable to create account.',
        );
      }

      // =========================
      // SAVE USER DATA IN FIRESTORE
      // =========================

      await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .set({
        'name': name,
        'email': email,
        'address': address,
        'gender': _gender ?? '',
        'country': _country ?? '',
        'state': _state ?? '',
        'city': _city ?? '',
        'createdAt':
        FieldValue.serverTimestamp(),
      });

      // =========================
      // KEEP LOCAL DATA FOR
      // EXISTING APP SCREENS
      // =========================

      await StorageService.saveUserData(
        name: name,
        email: email,
        password: password,
        address: address,
        gender: _gender ?? '',
        country: _country ?? '',
        state: _state ?? '',
        city: _city ?? '',
      );

      // =========================
      // SUCCESS MESSAGE
      // =========================

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            "Account Created Successfully",
          ),
          backgroundColor:
          Color(0xFF6F8F72),
        ),
      );

      // Go to Login after successful signup
      Future.delayed(
        const Duration(seconds: 1),
            () {
          if (!mounted) return;

          Navigator.pushReplacement(
            context,
            MaterialPageRoute(
              builder: (context) =>
              const LoginScreen(),
            ),
          );
        },
      );
    }

    // =========================
    // FIREBASE AUTH ERRORS
    // =========================

    on FirebaseAuthException catch (e) {
      if (!mounted) return;

      String message =
          'Unable to create account.';

      if (e.code == 'email-already-in-use') {
        message =
        'This email is already registered.';
      } else if (e.code == 'invalid-email') {
        message =
        'Please enter a valid email address.';
      } else if (e.code == 'weak-password') {
        message =
        'Password is too weak.';
      } else if (e.code == 'operation-not-allowed') {
        message =
        'Email/Password sign-in is not enabled.';
      } else if (e.code == 'network-request-failed') {
        message =
        'Please check your internet connection.';
      }

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: errorColor,
        ),
      );
    }

    // =========================
    // OTHER ERRORS
    // =========================

    catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Something went wrong: $e',
          ),
          backgroundColor: errorColor,
        ),
      );
    }
  }

  // =========================
  // UI
  // =========================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: backgroundColor,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(
              horizontal: 20,
              vertical: 25,
            ),
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                maxWidth: 500,
              ),
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.fromLTRB(
                  25,
                  30,
                  25,
                  25,
                ),
                decoration: BoxDecoration(
                  color: cardColor,
                  borderRadius:
                  BorderRadius.circular(28),
                  border: Border.all(
                    color: borderColor,
                    width: 1,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.brown
                          .withOpacity(0.12),
                      blurRadius: 30,
                      spreadRadius: 2,
                      offset:
                      const Offset(0, 12),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment:
                  CrossAxisAlignment.stretch,
                  children: [

                    // =========================
                    // LOGO
                    // =========================

                    Center(
                      child: Image.asset(
                        'assets/images/logo.png',
                        width: 115,
                        height: 115,
                        fit: BoxFit.contain,
                        errorBuilder:
                            (context, error,
                            stackTrace) {
                          return const Icon(
                            Icons.school,
                            size: 100,
                            color: primaryColor,
                          );
                        },
                      ),
                    ),

                    const SizedBox(height: 5),

                    // APP NAME
                    const Text(
                      'COURSE ENROLLMENT',
                      textAlign:
                      TextAlign.center,
                      style: TextStyle(
                        color: darkColor,
                        fontSize: 24,
                        fontWeight:
                        FontWeight.bold,
                        letterSpacing: 2,
                      ),
                    ),

                    const SizedBox(height: 12),

                    // ACCENT LINE
                    Center(
                      child: Container(
                        width: 50,
                        height: 3,
                        decoration:
                        BoxDecoration(
                          color: accentColor,
                          borderRadius:
                          BorderRadius
                              .circular(10),
                        ),
                      ),
                    ),

                    const SizedBox(height: 12),

                    // TAGLINE
                    const Text(
                      'Learn • Enroll • Grow',
                      textAlign:
                      TextAlign.center,
                      style: TextStyle(
                        color: primaryColor,
                        fontSize: 13,
                        letterSpacing: 1.5,
                      ),
                    ),

                    const SizedBox(height: 35),

                    // CREATE ACCOUNT
                    const Text(
                      'Create Account',
                      style: TextStyle(
                        color: darkColor,
                        fontSize: 29,
                        fontWeight:
                        FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 7),

                    const Text(
                      'Create your account to start learning',
                      style: TextStyle(
                        color: Colors.grey,
                        fontSize: 14,
                      ),
                    ),

                    const SizedBox(height: 27),

                    // =========================
                    // FULL NAME
                    // =========================

                    const Text(
                      'Full Name',
                      style: TextStyle(
                        color: darkColor,
                        fontSize: 13,
                        fontWeight:
                        FontWeight.w600,
                      ),
                    ),

                    const SizedBox(height: 8),

                    _textField(
                      controller:
                      _nameController,
                      hint:
                      'Enter your full name',
                      icon:
                      Icons.person_outline,
                    ),

                    const SizedBox(height: 18),

                    // =========================
                    // EMAIL
                    // =========================

                    const Text(
                      'Email Address',
                      style: TextStyle(
                        color: darkColor,
                        fontSize: 13,
                        fontWeight:
                        FontWeight.w600,
                      ),
                    ),

                    const SizedBox(height: 8),

                    _textField(
                      controller:
                      _emailController,
                      hint:
                      'Enter your email',
                      icon:
                      Icons.email_outlined,
                      keyboardType:
                      TextInputType
                          .emailAddress,
                      maxLength: 50,
                    ),

                    const SizedBox(height: 18),

                    // =========================
                    // PASSWORD
                    // =========================

                    const Text(
                      'Password',
                      style: TextStyle(
                        color: darkColor,
                        fontSize: 13,
                        fontWeight:
                        FontWeight.w600,
                      ),
                    ),

                    const SizedBox(height: 8),

                    _textField(
                      controller:
                      _passwordController,
                      hint:
                      'Create a password',
                      icon:
                      Icons.lock_outline,
                      obscureText:
                      _obscurePassword,
                      maxLength: 50,
                      suffixIcon:
                      IconButton(
                        onPressed: () {
                          setState(() {
                            _obscurePassword =
                            !_obscurePassword;
                          });
                        },
                        icon: Icon(
                          _obscurePassword
                              ? Icons
                              .visibility_off_outlined
                              : Icons
                              .visibility_outlined,
                          color: Colors.grey,
                        ),
                      ),
                    ),

                    const SizedBox(height: 18),

                    // =========================
                    // CONFIRM PASSWORD
                    // =========================

                    const Text(
                      'Confirm Password',
                      style: TextStyle(
                        color: darkColor,
                        fontSize: 13,
                        fontWeight:
                        FontWeight.w600,
                      ),
                    ),

                    const SizedBox(height: 8),

                    _textField(
                      controller:
                      _confirmPasswordController,
                      hint:
                      'Confirm your password',
                      icon:
                      Icons.lock_outline,
                      obscureText:
                      _obscureConfirmPassword,
                      maxLength: 50,
                      suffixIcon:
                      IconButton(
                        onPressed: () {
                          setState(() {
                            _obscureConfirmPassword =
                            !_obscureConfirmPassword;
                          });
                        },
                        icon: Icon(
                          _obscureConfirmPassword
                              ? Icons
                              .visibility_off_outlined
                              : Icons
                              .visibility_outlined,
                          color: Colors.grey,
                        ),
                      ),
                    ),

                    const SizedBox(height: 22),

                    // =========================
                    // GENDER
                    // =========================

                    const Text(
                      'Gender',
                      style: TextStyle(
                        color: darkColor,
                        fontSize: 13,
                        fontWeight:
                        FontWeight.w600,
                      ),
                    ),

                    const SizedBox(height: 5),

                    Row(
                      children: [
                        _genderRadio('Male'),
                        _genderRadio('Female'),
                        _genderRadio('Other'),
                      ],
                    ),

                    const SizedBox(height: 12),

                    // =========================
                    // COUNTRY
                    // =========================

                    _dropdown(
                      label: 'Country',
                      value: _country,
                      items: _countries,
                      icon: Icons.public,
                      onChanged: (value) {
                        setState(() {
                          _country = value;
                        });
                      },
                    ),

                    const SizedBox(height: 16),

                    // =========================
                    // STATE
                    // =========================

                    _dropdown(
                      label: 'State',
                      value: _state,
                      items: _states,
                      icon:
                      Icons.map_outlined,
                      onChanged: (value) {
                        setState(() {
                          _state = value;
                        });
                      },
                    ),

                    const SizedBox(height: 16),

                    // =========================
                    // CITY
                    // =========================

                    _dropdown(
                      label: 'City',
                      value: _city,
                      items: _cities,
                      icon:
                      Icons.location_city_outlined,
                      onChanged: (value) {
                        setState(() {
                          _city = value;
                        });
                      },
                    ),

                    const SizedBox(height: 18),

                    // =========================
                    // ADDRESS
                    // =========================

                    const Text(
                      'Address',
                      style: TextStyle(
                        color: darkColor,
                        fontSize: 13,
                        fontWeight:
                        FontWeight.w600,
                      ),
                    ),

                    const SizedBox(height: 8),

                    _textField(
                      controller:
                      _addressController,
                      hint:
                      'Enter your address',
                      icon: Icons
                          .location_on_outlined,
                      maxLines: 3,
                    ),

                    const SizedBox(height: 25),

                    // =========================
                    // CREATE ACCOUNT BUTTON
                    // =========================

                    SizedBox(
                      width: double.infinity,
                      height: 54,
                      child:
                      ElevatedButton(
                        onPressed:
                        _createAccount,
                        style:
                        ElevatedButton.styleFrom(
                          backgroundColor:
                          primaryColor,
                          foregroundColor:
                          Colors.white,
                          elevation: 3,
                          shadowColor:
                          primaryColor
                              .withOpacity(
                              0.3),
                          shape:
                          RoundedRectangleBorder(
                            borderRadius:
                            BorderRadius
                                .circular(13),
                          ),
                        ),
                        child: const Text(
                          'CREATE ACCOUNT',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight:
                            FontWeight.bold,
                            letterSpacing: 2,
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(height: 24),

                    // =========================
                    // OR
                    // =========================

                    Row(
                      children: [
                        Expanded(
                          child: Container(
                            height: 1,
                            color:
                            borderColor,
                          ),
                        ),
                        const Padding(
                          padding:
                          EdgeInsets
                              .symmetric(
                            horizontal: 14,
                          ),
                          child: Text(
                            'OR',
                            style: TextStyle(
                              color:
                              Colors.grey,
                              fontSize: 12,
                              letterSpacing:
                              1,
                            ),
                          ),
                        ),
                        Expanded(
                          child: Container(
                            height: 1,
                            color:
                            borderColor,
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 20),

                    // =========================
                    // LOGIN
                    // =========================

                    Row(
                      mainAxisAlignment:
                      MainAxisAlignment
                          .center,
                      children: [
                        const Text(
                          'Already have an account?',
                          style: TextStyle(
                            color:
                            Colors.grey,
                            fontSize: 14,
                          ),
                        ),
                        TextButton(
                          onPressed: () {
                            Navigator
                                .pushReplacement(
                              context,
                              MaterialPageRoute(
                                builder:
                                    (context) =>
                                const LoginScreen(),
                              ),
                            );
                          },
                          child: const Text(
                            'Login',
                            style: TextStyle(
                              color:
                              primaryColor,
                              fontSize: 14,
                              fontWeight:
                              FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 8),

                    // =========================
                    // BOTTOM TEXT
                    // =========================

                    const Text(
                      'COURSE ENROLLMENT • LEARN & GROW',
                      textAlign:
                      TextAlign.center,
                      style: TextStyle(
                        color:
                        Color(0xFFB5A48F),
                        fontSize: 10,
                        letterSpacing: 1.5,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  // =========================
  // TEXT FIELD
  // =========================

  Widget _textField({
    required TextEditingController controller,
    required String hint,
    required IconData icon,
    bool obscureText = false,
    Widget? suffixIcon,
    TextInputType? keyboardType,
    int maxLines = 1,
    int? maxLength,
  }) {
    return TextField(
      controller: controller,
      obscureText: obscureText,
      keyboardType: keyboardType,
      maxLines:
      obscureText ? 1 : maxLines,
      maxLength: maxLength,
      style: const TextStyle(
        color: darkColor,
      ),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: const TextStyle(
          color: Color(0xFF9E9181),
        ),
        prefixIcon: Icon(
          icon,
          color: primaryColor,
          size: 21,
        ),
        suffixIcon: suffixIcon,
        filled: true,
        fillColor: fieldColor,
        contentPadding:
        const EdgeInsets.symmetric(
          vertical: 17,
          horizontal: 16,
        ),
        enabledBorder:
        OutlineInputBorder(
          borderRadius:
          BorderRadius.circular(13),
          borderSide:
          const BorderSide(
            color: borderColor,
          ),
        ),
        focusedBorder:
        OutlineInputBorder(
          borderRadius:
          BorderRadius.circular(13),
          borderSide:
          const BorderSide(
            color: primaryColor,
            width: 1.5,
          ),
        ),
      ),
    );
  }

  // =========================
  // GENDER RADIO
  // =========================

  Widget _genderRadio(String gender) {
    return Expanded(
      child: RadioListTile<String>(
        contentPadding: EdgeInsets.zero,
        dense: true,
        title: Text(
          gender,
          style: const TextStyle(
            color: darkColor,
            fontSize: 12,
          ),
        ),
        value: gender,
        groupValue: _gender,
        activeColor: primaryColor,
        onChanged: (value) {
          setState(() {
            _gender = value;
          });
        },
      ),
    );
  }

  // =========================
  // DROPDOWN
  // =========================

  Widget _dropdown({
    required String label,
    required String? value,
    required List<String> items,
    required IconData icon,
    required ValueChanged<String?> onChanged,
  }) {
    return DropdownButtonFormField<String>(
      initialValue: value,
      dropdownColor: cardColor,
      style: const TextStyle(
        color: darkColor,
      ),
      iconEnabledColor: primaryColor,
      decoration: InputDecoration(
        labelText: label,
        labelStyle: const TextStyle(
          color: Colors.grey,
        ),
        prefixIcon: Icon(
          icon,
          color: primaryColor,
          size: 21,
        ),
        filled: true,
        fillColor: fieldColor,
        contentPadding:
        const EdgeInsets.symmetric(
          vertical: 4,
          horizontal: 10,
        ),
        enabledBorder:
        OutlineInputBorder(
          borderRadius:
          BorderRadius.circular(13),
          borderSide:
          const BorderSide(
            color: borderColor,
          ),
        ),
        focusedBorder:
        OutlineInputBorder(
          borderRadius:
          BorderRadius.circular(13),
          borderSide:
          const BorderSide(
            color: primaryColor,
            width: 1.5,
          ),
        ),
      ),
      items: items.map((item) {
        return DropdownMenuItem<String>(
          value: item,
          child: Text(item),
        );
      }).toList(),
      onChanged: onChanged,
    );
  }
}