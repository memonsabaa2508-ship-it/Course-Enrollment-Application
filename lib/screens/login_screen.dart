
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';

import 'signup_screen.dart';
import 'home_screen.dart';
import '../admin/admin_dashboard.dart';

class LoginScreen extends StatefulWidget {
const LoginScreen({super.key});

@override
State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
final TextEditingController _emailController =
TextEditingController();
final TextEditingController _passwordController =
TextEditingController();

bool _obscurePassword = true;
bool _isLoading = false;
bool _isResetLoading = false;

static const String adminEmail = 'admin@gmail.com';
static const String adminPassword = 'Admin@123';

static const Color backgroundColor = Color(0xFFF3EBDD);
static const Color cardColor = Color(0xFFFFFDF8);
static const Color primaryColor = Color(0xFFA67C52);
static const Color darkColor = Color(0xFF5C4632);
static const Color fieldColor = Color(0xFFFAF5EC);
static const Color borderColor = Color(0xFFDCCBB5);
static const Color accentColor = Color(0xFFC19A6B);
static const Color successColor = Color(0xFF6F8F72);
static const Color errorColor = Color(0xFFB76550);

@override
void dispose() {
_emailController.dispose();
_passwordController.dispose();
super.dispose();
}

bool _isValidEmail(String email) {
return RegExp(
r'^[\w\.-]+@([\w-]+\.)+[\w-]{2,}$',
).hasMatch(email);
}

void _showMessage(String message, Color color) {
if (!mounted) return;

ScaffoldMessenger.of(context)
..hideCurrentSnackBar()
..showSnackBar(
SnackBar(
content: Text(
message,
style: const TextStyle(
fontWeight: FontWeight.w600,
),
),
backgroundColor: color,
behavior: SnackBarBehavior.floating,
shape: RoundedRectangleBorder(
borderRadius: BorderRadius.circular(12),
),
),
);
}

// REAL FIREBASE PASSWORD RESET EMAIL
Future<void> _forgotPassword() async {
final email = _emailController.text.trim();

if (email.isEmpty) {
_showMessage(
'Please enter your registered email first.',
errorColor,
);
return;
}

if (email.length > 50) {
_showMessage(
'Email must not exceed 50 characters.',
errorColor,
);
return;
}

if (!_isValidEmail(email)) {
_showMessage(
'Please enter a valid email address.',
errorColor,
);
return;
}

// Demo admin has no Firebase password-reset account.
if (email.toLowerCase() == adminEmail) {
_showMessage(
'Password reset is not available for the demo admin account.',
errorColor,
);
return;
}

setState(() {
_isResetLoading = true;
});

try {
await FirebaseAuth.instance.sendPasswordResetEmail(
email: email,
);

if (!mounted) return;

_showMessage(
'If an account exists for this email, '
'a password reset link will be sent. '
'Please check your inbox and spam folder.',
successColor,
);
} on FirebaseAuthException catch (e) {
if (!mounted) return;

String message =
'Unable to send reset email. Please try again.';

if (e.code == 'invalid-email') {
message = 'Please enter a valid email address.';
} else if (e.code == 'too-many-requests') {
message = 'Too many attempts. Please try again later.';
} else if (e.code == 'network-request-failed') {
message = 'Please check your internet connection.';
}

_showMessage(message, errorColor);
} catch (_) {
if (!mounted) return;

_showMessage(
'Something went wrong. Please try again.',
errorColor,
);
} finally {
if (mounted) {
setState(() {
_isResetLoading = false;
});
}
}
}

// USER AND ADMIN LOGIN
Future<void> _login() async {
final email = _emailController.text.trim();
final password = _passwordController.text;

if (email.isEmpty || password.isEmpty) {
_showMessage('Please fill all fields', errorColor);
return;
}

if (email.length > 50) {
_showMessage(
'Email must not exceed 50 characters',
errorColor,
);
return;
}

if (!_isValidEmail(email)) {
_showMessage(
'Please enter a valid email address',
errorColor,
);
return;
}

if (password.length < 6 || password.length > 50) {
_showMessage(
'Password must be between 6 and 50 characters',
errorColor,
);
return;
}

setState(() => _isLoading = true);

// Demo admin login
if (email.toLowerCase() == adminEmail &&
password == adminPassword) {
await Future.delayed(
const Duration(milliseconds: 400),
);

if (!mounted) return;

setState(() => _isLoading = false);
_showMessage('Admin Login Successful', successColor);

await Future.delayed(
const Duration(milliseconds: 400),
);

if (!mounted) return;

Navigator.pushReplacement(
context,
MaterialPageRoute(
builder: (_) => const AdminDashboardScreen(),
),
);
return;
}

try {
await FirebaseAuth.instance.signInWithEmailAndPassword(
email: email,
password: password,
);

if (!mounted) return;

setState(() => _isLoading = false);
_showMessage('Login Successful', successColor);

await Future.delayed(
const Duration(milliseconds: 400),
);

if (!mounted) return;

Navigator.pushReplacement(
context,
MaterialPageRoute(
builder: (_) => const HomeScreen(),
),
);
} on FirebaseAuthException catch (e) {
if (!mounted) return;

setState(() => _isLoading = false);

String message = 'Login failed. Please try again.';

if (e.code == 'user-not-found') {
message = 'No account found. Please sign up first.';
} else if (e.code == 'wrong-password' ||
e.code == 'invalid-credential') {
message = 'Incorrect email or password.';
} else if (e.code == 'invalid-email') {
message = 'Please enter a valid email address.';
} else if (e.code == 'user-disabled') {
message = 'This account has been disabled.';
} else if (e.code == 'too-many-requests') {
message = 'Too many attempts. Please try again later.';
} else if (e.code == 'network-request-failed') {
message = 'Please check your internet connection.';
}

_showMessage(message, errorColor);
} catch (_) {
if (!mounted) return;

setState(() => _isLoading = false);
_showMessage(
'Something went wrong. Please try again.',
errorColor,
);
}
}

InputDecoration _inputDecoration({
required String hint,
required IconData icon,
Widget? suffixIcon,
}) {
return InputDecoration(
hintText: hint,
counterText: '',
prefixIcon: Icon(icon, color: primaryColor),
suffixIcon: suffixIcon,
filled: true,
fillColor: fieldColor,
contentPadding: const EdgeInsets.symmetric(
vertical: 17,
horizontal: 16,
),
enabledBorder: OutlineInputBorder(
borderRadius: BorderRadius.circular(13),
borderSide: const BorderSide(color: borderColor),
),
focusedBorder: OutlineInputBorder(
borderRadius: BorderRadius.circular(13),
borderSide: const BorderSide(
color: primaryColor,
width: 1.5,
),
),
border: OutlineInputBorder(
borderRadius: BorderRadius.circular(13),
borderSide: const BorderSide(color: borderColor),
),
);
}

@override
Widget build(BuildContext context) {
return Scaffold(
backgroundColor: backgroundColor,
body: SafeArea(
child: Center(
child: SingleChildScrollView(
padding: const EdgeInsets.symmetric(
horizontal: 20,
vertical: 30,
),
child: ConstrainedBox(
constraints: const BoxConstraints(maxWidth: 500),
child: Container(
width: double.infinity,
padding: const EdgeInsets.fromLTRB(
25, 30, 25, 25,
),
decoration: BoxDecoration(
color: cardColor,
borderRadius: BorderRadius.circular(28),
border: Border.all(color: borderColor),
boxShadow: [
BoxShadow(
color: Colors.brown.withValues(alpha: 0.12),
blurRadius: 30,
spreadRadius: 2,
offset: const Offset(0, 12),
),
],
),
child: Column(
crossAxisAlignment: CrossAxisAlignment.stretch,
children: [
Center(
child: Image.asset(
'assets/images/logo.png',
width: 125,
height: 125,
fit: BoxFit.contain,
errorBuilder: (_, __, ___) =>
const Icon(
Icons.school,
size: 100,
color: primaryColor,
),
),
),

const SizedBox(height: 10),

const Text(
'COURSE ENROLLMENT',
textAlign: TextAlign.center,
style: TextStyle(
color: darkColor,
fontSize: 24,
fontWeight: FontWeight.bold,
letterSpacing: 2,
),
),

const SizedBox(height: 12),

Center(
child: Container(
width: 50,
height: 3,
decoration: BoxDecoration(
color: accentColor,
borderRadius: BorderRadius.circular(10),
),
),
),

const SizedBox(height: 12),

const Text(
'Learn • Enroll • Grow',
textAlign: TextAlign.center,
style: TextStyle(
color: Colors.grey,
fontSize: 13,
letterSpacing: 1.5,
),
),

const SizedBox(height: 38),

const Text(
'Welcome Back',
style: TextStyle(
color: darkColor,
fontSize: 29,
fontWeight: FontWeight.bold,
),
),

const SizedBox(height: 7),

const Text(
'Sign in to continue to Course Enrollment',
style: TextStyle(
color: Colors.grey,
fontSize: 14,
),
),

const SizedBox(height: 28),

const Text(
'Email Address',
style: TextStyle(
color: Colors.black87,
fontSize: 13,
fontWeight: FontWeight.w600,
),
),

const SizedBox(height: 8),

TextField(
controller: _emailController,
keyboardType: TextInputType.emailAddress,
maxLength: 50,
autofillHints: const [AutofillHints.email],
decoration: _inputDecoration(
hint: 'Enter your email',
icon: Icons.email_outlined,
),
),

const SizedBox(height: 19),

const Text(
'Password',
style: TextStyle(
color: Colors.black87,
fontSize: 13,
fontWeight: FontWeight.w600,
),
),

const SizedBox(height: 8),

TextField(
controller: _passwordController,
obscureText: _obscurePassword,
maxLength: 50,
decoration: _inputDecoration(
hint: 'Enter your password',
icon: Icons.lock_outline,
suffixIcon: IconButton(
onPressed: () {
setState(() {
_obscurePassword = !_obscurePassword;
});
},
icon: Icon(
_obscurePassword
? Icons.visibility_off_outlined
    : Icons.visibility_outlined,
color: Colors.grey,
),
),
),
),

// FORGOT PASSWORD - REAL EMAIL RESET
Align(
alignment: Alignment.centerRight,
child: TextButton(
onPressed:
_isResetLoading ? null : _forgotPassword,
child: _isResetLoading
? const SizedBox(
width: 18,
height: 18,
child: CircularProgressIndicator(
strokeWidth: 2,
color: primaryColor,
),
)
    : const Text(
'Forgot Password?',
style: TextStyle(
color: primaryColor,
fontWeight: FontWeight.w600,
),
),
),
),

const SizedBox(height: 12),

SizedBox(
height: 54,
child: ElevatedButton(
onPressed: _isLoading ? null : _login,
style: ElevatedButton.styleFrom(
backgroundColor: primaryColor,
foregroundColor: Colors.white,
disabledBackgroundColor:
primaryColor.withValues(alpha: 0.6),
elevation: 4,
shadowColor:
primaryColor.withValues(alpha: 0.25),
shape: RoundedRectangleBorder(
borderRadius: BorderRadius.circular(13),
),
),
child: _isLoading
? const SizedBox(
width: 22,
height: 22,
child: CircularProgressIndicator(
strokeWidth: 2.5,
color: Colors.white,
),
)
    : const Text(
'LOGIN',
style: TextStyle(
fontSize: 15,
fontWeight: FontWeight.bold,
letterSpacing: 2.5,
),
),
),
),

const SizedBox(height: 25),

Row(
mainAxisAlignment: MainAxisAlignment.center,
children: [
const Flexible(
child: Text(
"Don't have an account?",
style: TextStyle(
color: Colors.grey,
fontSize: 14,
),
),
),
TextButton(
onPressed: () {
Navigator.push(
context,
MaterialPageRoute(
builder: (_) => const SignupScreen(),
),
);
},
child: const Text(
'Sign Up',
style: TextStyle(
color: primaryColor,
fontSize: 14,
fontWeight: FontWeight.bold,
),
),
),
],
),

const SizedBox(height: 10),

const Text(
'COURSE ENROLLMENT • LEARN & GROW',
textAlign: TextAlign.center,
style: TextStyle(
color: Colors.black26,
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
}
