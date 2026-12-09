import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../services/storage_service.dart';

class PaymentScreen extends StatefulWidget {
  final String courseId;
  final String courseName;
  final int price;

  const PaymentScreen({
    super.key,
    required this.courseId,
    required this.courseName,
    required this.price,
  });

  @override
  State<PaymentScreen> createState() => _PaymentScreenState();
}

class _PaymentScreenState extends State<PaymentScreen> {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final _formKey = GlobalKey<FormState>();

  final _upiController = TextEditingController();
  final _cardNameController = TextEditingController();
  final _cardNumberController = TextEditingController();
  final _expiryController = TextEditingController();
  final _cvvController = TextEditingController();

  String _selectedMethod = 'UPI';
  bool _isProcessing = false;
  bool _showCvv = false;

  static const Color backgroundColor = Color(0xFFF3EBDD);
  static const Color cardColor = Color(0xFFFFFDF8);
  static const Color primaryColor = Color(0xFFA67C52);
  static const Color darkColor = Color(0xFF5C4632);
  static const Color accentColor = Color(0xFFC19A6B);
  static const Color borderColor = Color(0xFFDCCBB5);
  static const Color successColor = Color(0xFF6F8F72);

  @override
  void dispose() {
    _upiController.dispose();
    _cardNameController.dispose();
    _cardNumberController.dispose();
    _expiryController.dispose();
    _cvvController.dispose();
    super.dispose();
  }

  InputDecoration _decoration({
    required String label,
    String? hint,
    IconData? icon,
    Widget? suffixIcon,
  }) {
    return InputDecoration(
      labelText: label,
      hintText: hint,
      prefixIcon: icon == null ? null : Icon(icon, color: primaryColor),
      suffixIcon: suffixIcon,
      filled: true,
      fillColor: const Color(0xFFFAF5EC),
      labelStyle: const TextStyle(color: darkColor),
      hintStyle: const TextStyle(color: Colors.black38),
      contentPadding: const EdgeInsets.symmetric(
        horizontal: 14,
        vertical: 14,
      ),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(13),
        borderSide: const BorderSide(color: borderColor),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(13),
        borderSide: const BorderSide(color: borderColor),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(13),
        borderSide: const BorderSide(color: primaryColor, width: 1.5),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(13),
        borderSide: const BorderSide(color: Colors.redAccent),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(13),
        borderSide: const BorderSide(color: Colors.redAccent, width: 1.5),
      ),
    );
  }

  String? _validateUpi(String? value) {
    final upi = (value ?? '').trim();

    if (upi.isEmpty) return 'Please enter your UPI ID';
    if (upi.contains(' ')) return 'UPI ID must not contain spaces';

    // Validate the common UPI ID shape: username@provider.
    // Provider handles differ; this checks format only, not account existence.
    final validUpi = RegExp(
      r'^[A-Za-z0-9][A-Za-z0-9._-]{3,19}@[A-Za-z][A-Za-z0-9.-]{1,}$',
    );
    if (!validUpi.hasMatch(upi)) {
      return 'Enter a valid UPI ID, e.g. name@okaxis';
    }

    final parts = upi.split('@');
    if (parts.length != 2 ||
        parts[0].endsWith('.') ||
        parts[0].endsWith('-') ||
        parts[1].startsWith('.') ||
        parts[1].endsWith('.') ||
        parts[1].contains('..')) {
      return 'Enter a valid UPI ID format';
    }

    return null;
  }

  String? _validateCardNumber(String? value) {
    final digits = (value ?? '').replaceAll(RegExp(r'\D'), '');

    if (digits.isEmpty) return 'Please enter card number';
    if (digits.length != 16) return 'Card number must contain 16 digits';

    // This app uses demo payments only, so check the 16-digit format.
    // A Luhn checksum is intentionally not required for fictional test data.
    return null;
  }

  String? _validateExpiry(String? value) {
    final expiry = value?.trim() ?? '';

    if (!RegExp(r'^(0[1-9]|1[0-2])\/\d{2}$').hasMatch(expiry)) {
      return 'Enter expiry as MM/YY';
    }

    final parts = expiry.split('/');
    final month = int.parse(parts[0]);
    final year = 2000 + int.parse(parts[1]);
    final now = DateTime.now();

    if (year < now.year || (year == now.year && month < now.month)) {
      return 'Card expiry date has passed';
    }

    return null;
  }

  String? _validateCvv(String? value) {
    if (!RegExp(r'^\d{3,4}$').hasMatch(value ?? '')) {
      return 'Enter 3 or 4 digits';
    }

    return null;
  }

  String _lastFourCardDigits() {
    final digits =
    _cardNumberController.text.replaceAll(RegExp(r'\D'), '');

    if (digits.length < 4) return 'Not provided';

    return '•••• ${digits.substring(digits.length - 4)}';
  }

  Future<void> _makeDemoPayment() async {
    if (_isProcessing) return;

    FocusScope.of(context).unfocus();

    if (!_formKey.currentState!.validate()) return;

    setState(() => _isProcessing = true);

    try {
      // Prefer the currently authenticated Firebase user. Older accounts may
      // still have their email saved only in SharedPreferences, so keep that
      // as a fallback for backward compatibility.
      final firebaseUser = FirebaseAuth.instance.currentUser;
      final authEmail = (firebaseUser?.email ?? '').trim().toLowerCase();
      final storedEmail = (await StorageService.getEmail()).trim().toLowerCase();
      final userEmail = authEmail.isNotEmpty ? authEmail : storedEmail;

      if (!mounted) return;

      if (userEmail.isEmpty) {
        setState(() => _isProcessing = false);
        _showMessage(
          'User information not found. Please login again.',
          isError: true,
        );
        return;
      }

      if (widget.courseId.trim().isEmpty) {
        setState(() => _isProcessing = false);
        _showMessage(
          'Course ID not found. Please go back and try again.',
          isError: true,
        );
        return;
      }

      // Check again here so reopening the payment screen cannot
      // create a second enrollment for the same user and course.
      final existingEnrollment = await _firestore
          .collection('enrollments')
          .where('userEmail', isEqualTo: userEmail)
          .where('courseId', isEqualTo: widget.courseId)
          .limit(1)
          .get();

      if (existingEnrollment.docs.isNotEmpty) {
        if (!mounted) return;
        setState(() => _isProcessing = false);
        _showMessage(
          'You are already enrolled in this course.',
          isError: true,
        );
        Navigator.pop(context, true);
        return;
      }

      // Demo processing only; no real payment is made.
      await Future.delayed(const Duration(seconds: 2));

      if (!mounted) return;

      final paymentDate = DateTime.now();

      // Do not save card number, CVV, expiry, or UPI ID in Firestore.
      await _firestore.collection('enrollments').add({
        'userEmail': userEmail,
        'courseId': widget.courseId,
        'courseName': widget.courseName,
        'price': widget.price,
        'paymentMethod': _selectedMethod,
        'paymentStatus': 'success',
        'paymentType': 'demo',
        'enrolledAt': FieldValue.serverTimestamp(),
      });

      await _firestore.collection('notifications').add({
        // Firebase UID links this notification to the currently logged-in user.
        'userId': firebaseUser?.uid ?? '',
        'userEmail': userEmail,
        'title': 'Enrollment Successful',
        'message':
        'You have successfully enrolled in ${widget.courseName}.',
        'type': 'enrollment',
        'courseId': widget.courseId,
        'isRead': false,
        'createdAt': FieldValue.serverTimestamp(),
      });

      if (!mounted) return;

      setState(() => _isProcessing = false);

      final paymentDetail = _selectedMethod == 'UPI'
          ? _upiController.text.trim()
          : _lastFourCardDigits();

      await _showSuccessDialog(
        paymentDetail,
        paymentDate,
      );

      if (!mounted) return;

      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;

      setState(() => _isProcessing = false);

      _showMessage(
        'Could not complete the demo. Please try again.',
        isError: true,
      );

      debugPrint('Demo enrollment error: $e');
    }
  }

  void _showMessage(String message, {bool isError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? Colors.red.shade700 : darkColor,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
    );
  }

  Future<void> _showSuccessDialog(
      String paymentDetail,
      DateTime paymentDate,
      ) async {
    final dateText =
        '${paymentDate.day.toString().padLeft(2, '0')}/'
        '${paymentDate.month.toString().padLeft(2, '0')}/'
        '${paymentDate.year}';

    final timeText =
        '${paymentDate.hour.toString().padLeft(2, '0')}:'
        '${paymentDate.minute.toString().padLeft(2, '0')}';

    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        return Dialog(
          backgroundColor: cardColor,
          insetPadding: const EdgeInsets.symmetric(
            horizontal: 20,
            vertical: 24,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(22),
            side: const BorderSide(color: borderColor),
          ),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 430),
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(22),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    height: 58,
                    width: 58,
                    decoration: BoxDecoration(
                      color: successColor.withValues(alpha: 0.13),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.check_circle_rounded,
                      color: successColor,
                      size: 38,
                    ),
                  ),
                  const SizedBox(height: 13),
                  const Text(
                    'Payment Successful',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: darkColor,
                      fontSize: 21,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    'Your course enrollment is confirmed.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: darkColor.withValues(alpha: 0.7),
                      fontSize: 12,
                    ),
                  ),
                  const SizedBox(height: 22),

                  // Receipt heading
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(16),
                    decoration: const BoxDecoration(
                      color: backgroundColor,
                      borderRadius: BorderRadius.vertical(
                        top: Radius.circular(14),
                      ),
                    ),
                    child: const Column(
                      children: [
                        Icon(
                          Icons.receipt_long_rounded,
                          color: primaryColor,
                          size: 30,
                        ),
                        SizedBox(height: 7),
                        Text(
                          'PAYMENT RECEIPT',
                          style: TextStyle(
                            color: darkColor,
                            fontWeight: FontWeight.bold,
                            fontSize: 14,
                            letterSpacing: 1.2,
                          ),
                        ),
                      ],
                    ),
                  ),

                  // Receipt information
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFAF5EC),
                      borderRadius: const BorderRadius.vertical(
                        bottom: Radius.circular(14),
                      ),
                      border: Border.all(color: borderColor),
                    ),
                    child: Column(
                      children: [
                        _detailRow('Course', widget.courseName),
                        const Padding(
                          padding: EdgeInsets.symmetric(vertical: 11),
                          child: Divider(color: borderColor, height: 1),
                        ),
                        _detailRow('Payment method', _selectedMethod),
                        const SizedBox(height: 12),
                        _detailRow(
                          _selectedMethod == 'UPI'
                              ? 'UPI ID'
                              : 'Card number',
                          paymentDetail,
                        ),
                        const SizedBox(height: 12),
                        _detailRow('Date', dateText),
                        const SizedBox(height: 12),
                        _detailRow('Time', timeText),
                        const Padding(
                          padding: EdgeInsets.symmetric(vertical: 13),
                          child: Divider(color: borderColor, height: 1),
                        ),
                        Row(
                          children: [
                            const Expanded(
                              child: Text(
                                'Total Amount',
                                style: TextStyle(
                                  color: darkColor,
                                  fontSize: 14,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                            Text(
                              '₹${widget.price}',
                              style: const TextStyle(
                                color: primaryColor,
                                fontSize: 23,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                  Text(
                    'Demo transaction only. No money was transferred.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: darkColor.withValues(alpha: 0.65),
                      fontSize: 11,
                    ),
                  ),
                  const SizedBox(height: 18),
                  SizedBox(
                    width: double.infinity,
                    height: 47,
                    child: ElevatedButton(
                      onPressed: () => Navigator.pop(dialogContext),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: primaryColor,
                        foregroundColor: Colors.white,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: const Text(
                        'CONTINUE TO COURSE',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 13,
                          letterSpacing: 0.4,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _detailRow(String label, String value) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          flex: 4,
          child: Text(
            label,
            style: TextStyle(
              color: darkColor.withValues(alpha: 0.65),
              fontSize: 11,
            ),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          flex: 6,
          child: Text(
            value,
            textAlign: TextAlign.right,
            softWrap: true,
            style: const TextStyle(
              color: darkColor,
              fontSize: 11,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }

  Widget _methodTile({
    required String title,
    required String subtitle,
    required IconData icon,
    required String value,
  }) {
    final selected = _selectedMethod == value;

    return GestureDetector(
      onTap: _isProcessing
          ? null
          : () => setState(() => _selectedMethod = value),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(15),
        decoration: BoxDecoration(
          color: selected
              ? primaryColor.withValues(alpha: 0.07)
              : cardColor,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: selected ? primaryColor : borderColor,
            width: selected ? 1.5 : 1,
          ),
        ),
        child: Row(
          children: [
            Container(
              height: 46,
              width: 46,
              decoration: BoxDecoration(
                color: backgroundColor,
                borderRadius: BorderRadius.circular(13),
              ),
              child: Icon(icon, color: primaryColor, size: 24),
            ),
            const SizedBox(width: 13),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      color: darkColor,
                      fontWeight: FontWeight.bold,
                      fontSize: 15,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    style: TextStyle(
                      color: darkColor.withValues(alpha: 0.62),
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              selected
                  ? Icons.radio_button_checked
                  : Icons.radio_button_off,
              color: selected ? primaryColor : borderColor,
            ),
          ],
        ),
      ),
    );
  }

  Widget _upiDetails() {
    return Container(
      padding: const EdgeInsets.all(17),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: borderColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(
                Icons.account_balance_wallet_outlined,
                color: primaryColor,
                size: 24,
              ),
              SizedBox(width: 9),
              Text(
                'Pay using UPI',
                style: TextStyle(
                  color: darkColor,
                  fontSize: 17,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 7),
          Text(
            'Enter a UPI ID format such as learner@okaxis.',
            style: TextStyle(
              color: darkColor.withValues(alpha: 0.65),
              fontSize: 12,
            ),
          ),
          const SizedBox(height: 18),
          TextFormField(
            controller: _upiController,
            enabled: !_isProcessing,
            keyboardType: TextInputType.emailAddress,
            textInputAction: TextInputAction.done,
            autocorrect: false,
            decoration: _decoration(
              label: 'Your UPI ID',
              hint: 'yourname@upi',
              icon: Icons.alternate_email,
            ),
            validator: (value) {
              if (_selectedMethod != 'UPI') return null;
              return _validateUpi(value);
            },
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: backgroundColor,
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  Icons.info_outline,
                  color: primaryColor,
                  size: 18,
                ),
                SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Demo only: format is checked, but no bank account is contacted and no money is transferred. ',
                    style: TextStyle(
                      color: darkColor,
                      fontSize: 11,
                      height: 1.5,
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

  Widget _cardDetails() {
    return Container(
      padding: const EdgeInsets.all(17),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: borderColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Debit / Credit Card',
            style: TextStyle(
              color: darkColor,
              fontSize: 17,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 16),

          // Live card preview: network label and colors update as the number is typed.
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: _cardGradientColors,
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: _cardGradientColors.first.withValues(alpha: 0.20),
                  blurRadius: 14,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Icon(Icons.contactless_rounded,
                        color: Colors.white, size: 29),
                    _buildCardNetworkMark(),
                  ],
                ),
                const SizedBox(height: 23),
                Text(
                  _cardNumberController.text.isEmpty
                      ? '••••  ••••  ••••  ••••'
                      : _maskedCardNumber(_cardNumberController.text),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 17,
                    letterSpacing: 1.2,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 19),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        _cardNameController.text.trim().isEmpty
                            ? 'CARDHOLDER NAME'
                            : _cardNameController.text.toUpperCase(),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 10,
                          fontWeight: FontWeight.w600,
                          letterSpacing: 0.7,
                        ),
                      ),
                    ),
                    Text(
                      _expiryController.text.isEmpty
                          ? 'MM/YY'
                          : _expiryController.text,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 9),
          Row(
            children: [
              Icon(Icons.info_outline, size: 15, color: primaryColor),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  'Detected network: $_cardNetworkName',
                  style: const TextStyle(
                    color: darkColor,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 17),
          TextFormField(
            controller: _cardNameController,
            enabled: !_isProcessing,
            textCapitalization: TextCapitalization.words,
            inputFormatters: [CardholderNameInputFormatter()],
            maxLength: 50,
            onChanged: (_) => setState(() {}),
            decoration: _decoration(
              label: 'Cardholder name',
              icon: Icons.person_outline,
            ).copyWith(counterText: ''),
            validator: (value) {
              if (_selectedMethod != 'Card') return null;
              final name = (value ?? '').trim();
              if (name.isEmpty) return 'Enter cardholder name';
              if (name.length > 50) return 'Name must be 50 characters or fewer';
              if (name.length < 3) return 'Enter the full name on card';
              if (!RegExp(r"^[A-Za-z]+(?:[ '-][A-Za-z]+)*$").hasMatch(name)) {
                return 'Use letters, spaces, apostrophe or hyphen only';
              }
              if (!name.contains(' ')) {
                return 'Enter first and last name';
              }
              return null;
            },
          ),
          const SizedBox(height: 13),
          TextFormField(
            controller: _cardNumberController,
            enabled: !_isProcessing,
            keyboardType: TextInputType.number,
            inputFormatters: [CardNumberInputFormatter()],
            maxLength: 19,
            onChanged: (_) => setState(() {}),
            decoration: _decoration(
              label: 'Card number',
              hint: '1234 5678 9012 3456',
              icon: Icons.credit_card,
            ).copyWith(counterText: ''),
            validator: (value) {
              if (_selectedMethod != 'Card') return null;
              return _validateCardNumber(value);
            },
          ),
          const SizedBox(height: 13),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: TextFormField(
                  controller: _expiryController,
                  enabled: !_isProcessing,
                  keyboardType: TextInputType.datetime,
                  inputFormatters: [ExpiryDateInputFormatter()],
                  maxLength: 5,
                  onChanged: (_) => setState(() {}),
                  decoration: _decoration(
                    label: 'Expiry MM/YY',
                    hint: 'MM/YY',
                    icon: Icons.calendar_month,
                  ).copyWith(counterText: ''),
                  validator: (value) {
                    if (_selectedMethod != 'Card') return null;
                    return _validateExpiry(value);
                  },
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: TextFormField(
                  controller: _cvvController,
                  enabled: !_isProcessing,
                  keyboardType: TextInputType.number,
                  obscureText: !_showCvv,
                  maxLength: 4,
                  decoration: _decoration(
                    label: 'CVV',
                    hint: '•••',
                    icon: Icons.lock_outline,
                    suffixIcon: IconButton(
                      onPressed: () {
                        setState(() => _showCvv = !_showCvv);
                      },
                      icon: Icon(
                        _showCvv
                            ? Icons.visibility_off
                            : Icons.visibility,
                        color: primaryColor,
                        size: 20,
                      ),
                    ),
                  ).copyWith(counterText: ''),
                  validator: (value) {
                    if (_selectedMethod != 'Card') return null;
                    return _validateCvv(value);
                  },
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          const Text(
            'Use fictional test details only. This demo does not contact a bank or transfer money.',
            style: TextStyle(
              color: Colors.black54,
              fontSize: 11,
              height: 1.4,
            ),
          ),
        ],
      ),
    );
  }

  String get _cardDigits =>
      _cardNumberController.text.replaceAll(RegExp(r'\D'), '');

  String get _cardNetworkName {
    final digits = _cardDigits;
    if (digits.isEmpty) return 'Card network will appear here';

    if (digits.startsWith('4')) return 'Visa';
    if (RegExp(r'^(5[1-5]|222[1-9]|22[3-9]|2[3-6]|27[01]|2720)')
        .hasMatch(digits)) return 'Mastercard';
    if (RegExp(r'^(34|37)').hasMatch(digits)) return 'American Express';
    if (RegExp(r'^(6011|65|64[4-9]|622)').hasMatch(digits)) {
      return 'Discover';
    }
    if (RegExp(r'^(508|6069|607|608|609|81|82|83|84|85|86|87|88|89)')
        .hasMatch(digits)) return 'RuPay';
    return digits.length < 6 ? 'Detecting card type…' : 'Unknown card network';
  }

  List<Color> get _cardGradientColors {
    switch (_cardNetworkName) {
      case 'Visa':
        return const [Color(0xFF143A72), Color(0xFF2474B8)];
      case 'Mastercard':
      // Warm gold/yellow style with Mastercard's recognizable red/orange mark.
        return const [Color(0xFFB8860B), Color(0xFFF0C75E)];
      case 'American Express':
        return const [Color(0xFF176B9B), Color(0xFF45B5D8)];
      case 'Discover':
        return const [Color(0xFF282828), Color(0xFF555555)];
      case 'RuPay':
        return const [Color(0xFF176B4D), Color(0xFF54A878)];
      default:
        return const [darkColor, primaryColor];
    }
  }

  Widget _buildCardNetworkMark() {
    switch (_cardNetworkName) {
      case 'Mastercard':
        return SizedBox(
          width: 57,
          height: 31,
          child: Stack(
            children: [
              Positioned(
                left: 5,
                top: 3,
                child: Container(
                  width: 25,
                  height: 25,
                  decoration: const BoxDecoration(
                    color: Color(0xFFEB001B),
                    shape: BoxShape.circle,
                  ),
                ),
              ),
              Positioned(
                left: 23,
                top: 3,
                child: Container(
                  width: 25,
                  height: 25,
                  decoration: const BoxDecoration(
                    color: Color(0xFFF79E1B),
                    shape: BoxShape.circle,
                  ),
                ),
              ),
            ],
          ),
        );
      case 'Visa':
        return const Text('VISA', style: TextStyle(
            color: Colors.white, fontSize: 21, fontWeight: FontWeight.w900,
            fontStyle: FontStyle.italic, letterSpacing: 1.1));
      case 'American Express':
        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
          decoration: BoxDecoration(
            border: Border.all(color: Colors.white70, width: 1.2),
            borderRadius: BorderRadius.circular(4),
          ),
          child: const Text('AMEX', style: TextStyle(
              color: Colors.white, fontSize: 13, fontWeight: FontWeight.w900)),
        );
      case 'Discover':
        return const Text('DISCOVER', style: TextStyle(
            color: Colors.white, fontSize: 12, fontWeight: FontWeight.w900,
            letterSpacing: 0.6));
      case 'RuPay':
        return const Text('RuPay', style: TextStyle(
            color: Colors.white, fontSize: 19, fontWeight: FontWeight.w900,
            fontStyle: FontStyle.italic));
      default:
        return const Icon(Icons.credit_card_rounded,
            color: Colors.white, size: 29);
    }
  }

  String _maskedCardNumber(String input) {
    final digits = input.replaceAll(RegExp(r'\D'), '');
    if (digits.isEmpty) return '••••  ••••  ••••  ••••';

    final visible = digits.length <= 4
        ? digits
        : '${'•' * (digits.length - 4)}'
        '${digits.substring(digits.length - 4)}';

    final groups = <String>[];
    for (var i = 0; i < visible.length; i += 4) {
      groups.add(
        visible.substring(
          i,
          i + 4 > visible.length ? visible.length : i + 4,
        ),
      );
    }

    return groups.join('  ');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: AppBar(
        backgroundColor: backgroundColor,
        foregroundColor: darkColor,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: true,
        leading: IconButton(
          onPressed: _isProcessing ? null : () => Navigator.pop(context),
          icon: const Icon(Icons.arrow_back_rounded),
        ),
        title: const Text(
          'Secure Checkout',
          style: TextStyle(
            color: darkColor,
            fontSize: 19,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 30),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Complete Your Enrollment',
                  style: TextStyle(
                    color: darkColor,
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 7),
                Text(
                  'Review your course and choose a payment method.',
                  style: TextStyle(
                    color: darkColor.withValues(alpha: 0.65),
                    fontSize: 13,
                    height: 1.5,
                  ),
                ),
                const SizedBox(height: 22),

                // Course summary
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: cardColor,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: borderColor),
                    boxShadow: [
                      BoxShadow(
                        color: darkColor.withValues(alpha: 0.04),
                        blurRadius: 14,
                        offset: const Offset(0, 5),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Row(
                        children: [
                          Icon(
                            Icons.school_outlined,
                            color: primaryColor,
                            size: 25,
                          ),
                          SizedBox(width: 10),
                          Text(
                            'COURSE ENROLLMENT',
                            style: TextStyle(
                              color: accentColor,
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                              letterSpacing: 1,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 18),
                      Text(
                        widget.courseName,
                        style: const TextStyle(
                          color: darkColor,
                          fontSize: 19,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 16),
                      const Divider(color: borderColor),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Total amount',
                            style: TextStyle(
                              color: darkColor.withValues(alpha: 0.7),
                              fontSize: 13,
                            ),
                          ),
                          Text(
                            '₹${widget.price}',
                            style: const TextStyle(
                              color: primaryColor,
                              fontSize: 23,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 26),
                const Text(
                  'Payment Method',
                  style: TextStyle(
                    color: darkColor,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  'Choose how you want to pay',
                  style: TextStyle(
                    color: darkColor.withValues(alpha: 0.6),
                    fontSize: 12,
                  ),
                ),
                const SizedBox(height: 14),

                _methodTile(
                  title: 'UPI',
                  subtitle: 'Enter your UPI ID',
                  icon: Icons.account_balance_wallet_outlined,
                  value: 'UPI',
                ),
                _methodTile(
                  title: 'Debit / Credit Card',
                  subtitle: 'Visa, Mastercard and other cards',
                  icon: Icons.credit_card_outlined,
                  value: 'Card',
                ),

                const SizedBox(height: 4),
                if (_selectedMethod == 'UPI')
                  _upiDetails()
                else
                  _cardDetails(),

                const SizedBox(height: 20),

                // Order summary
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: cardColor,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: borderColor),
                  ),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Course fee',
                            style: TextStyle(
                              color: darkColor.withValues(alpha: 0.65),
                              fontSize: 13,
                            ),
                          ),
                          Text(
                            '₹${widget.price}',
                            style: const TextStyle(
                              color: darkColor,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                      const Padding(
                        padding: EdgeInsets.symmetric(vertical: 12),
                        child: Divider(color: borderColor, height: 1),
                      ),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'Total payable',
                            style: TextStyle(
                              color: darkColor,
                              fontWeight: FontWeight.bold,
                              fontSize: 14,
                            ),
                          ),
                          Text(
                            '₹${widget.price}',
                            style: const TextStyle(
                              color: primaryColor,
                              fontWeight: FontWeight.bold,
                              fontSize: 20,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  height: 55,
                  child: ElevatedButton(
                    onPressed: _isProcessing ? null : _makeDemoPayment,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: primaryColor,
                      disabledBackgroundColor:
                      primaryColor.withValues(alpha: 0.5),
                      foregroundColor: Colors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(15),
                      ),
                    ),
                    child: _isProcessing
                        ? const SizedBox(
                      height: 24,
                      width: 24,
                      child: CircularProgressIndicator(
                        color: Colors.white,
                        strokeWidth: 2.5,
                      ),
                    )
                        : Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.lock_outline, size: 18),
                        const SizedBox(width: 9),
                        Text(
                          'PAY ₹${widget.price}',
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 0.5,
                          ),
                        ),
                      ],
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
}

/// Formats a 16-digit demo card number as groups of four digits.
/// This is only a UI formatter; it does not verify or charge a real card.
class CardNumberInputFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
      TextEditingValue oldValue,
      TextEditingValue newValue,
      ) {
    final digits = newValue.text.replaceAll(RegExp(r'\D'), '');
    final limited = digits.length > 16 ? digits.substring(0, 16) : digits;
    final buffer = StringBuffer();
    for (var i = 0; i < limited.length; i++) {
      if (i > 0 && i % 4 == 0) buffer.write(' ');
      buffer.write(limited[i]);
    }
    final formatted = buffer.toString();
    return TextEditingValue(
      text: formatted,
      selection: TextSelection.collapsed(offset: formatted.length),
      composing: TextRange.empty,
    );
  }
}

/// Inserts the slash after the two-digit month in MM/YY.
class ExpiryDateInputFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
      TextEditingValue oldValue,
      TextEditingValue newValue,
      ) {
    final digits = newValue.text.replaceAll(RegExp(r'\D'), '');
    final limited = digits.length > 4 ? digits.substring(0, 4) : digits;
    final formatted = limited.length <= 2
        ? limited
        : '${limited.substring(0, 2)}/${limited.substring(2)}';
    return TextEditingValue(
      text: formatted,
      selection: TextSelection.collapsed(offset: formatted.length),
      composing: TextRange.empty,
    );
  }
}


/// Allows only letters, spaces, apostrophes and hyphens in the cardholder name,
/// with a hard maximum of 50 characters. Validation still checks the full name.
class CardholderNameInputFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
      TextEditingValue oldValue,
      TextEditingValue newValue,
      ) {
    final filtered = newValue.text.replaceAll(
      RegExp(r"[^A-Za-z '-]"),
      '',
    );
    final limited = filtered.length > 50 ? filtered.substring(0, 50) : filtered;
    return TextEditingValue(
      text: limited,
      selection: TextSelection.collapsed(offset: limited.length),
      composing: TextRange.empty,
    );
  }
}

