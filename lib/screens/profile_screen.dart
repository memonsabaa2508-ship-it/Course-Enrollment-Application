
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../services/storage_service.dart';

class ProfileScreen extends StatefulWidget {
const ProfileScreen({super.key});

@override
State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
String name = '';
String email = '';
String address = '';
String gender = '';
String country = '';
String state = '';
String city = '';

bool _isLoading = true;
String? _loadError;

static const Color backgroundColor = Color(0xFFF3EBDD);
static const Color cardColor = Color(0xFFFFFDF8);
static const Color primaryColor = Color(0xFFA67C52);
static const Color darkColor = Color(0xFF5C4632);
static const Color accentColor = Color(0xFFC19A6B);
static const Color borderColor = Color(0xFFDCCBB5);
static const Color lightFieldColor = Color(0xFFFAF5EC);

@override
void initState() {
super.initState();
_loadProfile();
}

// Load details for the currently logged-in user.
Future<void> _loadProfile() async {
if (mounted) {
setState(() {
_isLoading = true;
_loadError = null;
});
}

try {
final currentUser = FirebaseAuth.instance.currentUser;

// Prefer Firebase Authentication email.
final authEmail =
(currentUser?.email ?? '').trim().toLowerCase();

// Keep local data as a fallback for older accounts.
final savedName = await StorageService.getName();
final savedEmail = await StorageService.getEmail();
final savedDetails = await StorageService.getAllUserData();

String loadedName = savedName;
String loadedEmail = authEmail.isNotEmpty
? authEmail
    : savedEmail.trim().toLowerCase();

String loadedAddress = savedDetails['address'] ?? '';
String loadedGender = savedDetails['gender'] ?? '';
String loadedCountry = savedDetails['country'] ?? '';
String loadedState = savedDetails['state'] ?? '';
String loadedCity = savedDetails['city'] ?? '';

if (authEmail.isNotEmpty) {
// Find the current user's profile by email.
final query = await FirebaseFirestore.instance
    .collection('users')
    .where('email', isEqualTo: authEmail)
    .limit(1)
    .get();

if (query.docs.isNotEmpty) {
final data = query.docs.first.data();

loadedName = _readString(data, 'name', loadedName);
loadedAddress =
_readString(data, 'address', loadedAddress);
loadedGender =
_readString(data, 'gender', loadedGender);
loadedCountry =
_readString(data, 'country', loadedCountry);
loadedState = _readString(data, 'state', loadedState);
loadedCity = _readString(data, 'city', loadedCity);
}
}

if (!mounted) return;

setState(() {
name = loadedName;
email = loadedEmail;
address = loadedAddress;
gender = loadedGender;
country = loadedCountry;
state = loadedState;
city = loadedCity;
_isLoading = false;
});
} catch (e) {
// If Firestore cannot be reached, retain local profile data.
try {
final savedName = await StorageService.getName();
final savedEmail = await StorageService.getEmail();
final savedDetails = await StorageService.getAllUserData();

if (!mounted) return;

setState(() {
name = savedName;
email = (FirebaseAuth.instance.currentUser?.email ??
savedEmail)
    .trim()
    .toLowerCase();
address = savedDetails['address'] ?? '';
gender = savedDetails['gender'] ?? '';
country = savedDetails['country'] ?? '';
state = savedDetails['state'] ?? '';
city = savedDetails['city'] ?? '';
_isLoading = false;
_loadError = 'Could not refresh profile from Firebase.';
});
} catch (_) {
if (!mounted) return;

setState(() {
_isLoading = false;
_loadError = 'Unable to load profile details.';
});
}
}
}

String _readString(
Map<String, dynamic> data,
String key,
String fallback,
) {
final value = data[key];
if (value == null || value.toString().trim().isEmpty) {
return fallback;
}
return value.toString().trim();
}

Widget _buildProfileAvatar() {
final normalizedGender = gender.trim().toLowerCase();

String? imagePath;

if (normalizedGender == 'female') {
imagePath = 'assets/images/girl_avatar.png';
} else if (normalizedGender == 'male') {
imagePath = 'assets/images/boy_avatar.png';
}

if (imagePath == null) {
return const Icon(
Icons.person_rounded,
size: 43,
color: Colors.white,
);
}

return ClipOval(
child: Image.asset(
imagePath,
width: 68,
height: 68,
fit: BoxFit.cover,
errorBuilder: (context, error, stackTrace) {
return const Icon(
Icons.person_rounded,
size: 43,
color: Colors.white,
);
},
),
);
}

@override
Widget build(BuildContext context) {
return Scaffold(
backgroundColor: backgroundColor,
appBar: AppBar(
elevation: 0,
centerTitle: true,
toolbarHeight: 56,
backgroundColor: primaryColor,
foregroundColor: Colors.white,
title: const Text(
'My Profile',
style: TextStyle(
fontSize: 19,
fontWeight: FontWeight.bold,
letterSpacing: 0.2,
),
),
actions: [
IconButton(
tooltip: 'Refresh profile',
onPressed: _loadProfile,
icon: const Icon(Icons.refresh_rounded),
),
],
),
body: _isLoading
? const Center(
child: CircularProgressIndicator(
color: primaryColor,
),
)
    : RefreshIndicator(
onRefresh: _loadProfile,
color: primaryColor,
child: SingleChildScrollView(
physics: const AlwaysScrollableScrollPhysics(),
padding:
const EdgeInsets.fromLTRB(16, 14, 16, 22),
child: Column(
children: [
if (_loadError != null)
Container(
width: double.infinity,
margin: const EdgeInsets.only(bottom: 12),
padding: const EdgeInsets.all(12),
decoration: BoxDecoration(
color: cardColor,
borderRadius: BorderRadius.circular(12),
border: Border.all(color: borderColor),
),
child: Text(
_loadError!,
style: const TextStyle(
color: darkColor,
fontSize: 12,
),
),
),

// Profile header
Container(
width: double.infinity,
padding: const EdgeInsets.symmetric(
horizontal: 14,
vertical: 13,
),
decoration: BoxDecoration(
color: cardColor,
borderRadius: BorderRadius.circular(16),
border: Border.all(color: borderColor),
boxShadow: [
BoxShadow(
color: Colors.brown.withAlpha(16),
blurRadius: 8,
offset: const Offset(0, 3),
),
],
),
child: Column(
children: [
Container(
width: 72,
height: 72,
decoration: BoxDecoration(
shape: BoxShape.circle,
color: lightFieldColor,
border: Border.all(
color: accentColor,
width: 2,
),
),
child: CircleAvatar(
backgroundColor: accentColor,
child: _buildProfileAvatar(),
),
),
const SizedBox(height: 8),
Text(
name.isEmpty ? 'User' : name,
textAlign: TextAlign.center,
style: const TextStyle(
fontSize: 19,
fontWeight: FontWeight.bold,
color: darkColor,
),
),
const SizedBox(height: 3),
Text(
email.isEmpty
? 'Email not available'
    : email,
textAlign: TextAlign.center,
maxLines: 2,
overflow: TextOverflow.ellipsis,
style: const TextStyle(
fontSize: 12.5,
color: Color(0xFF806B58),
),
),
const SizedBox(height: 7),
Container(
padding: const EdgeInsets.symmetric(
horizontal: 10,
vertical: 4,
),
decoration: BoxDecoration(
color: const Color(0xFFF1E4D2),
borderRadius: BorderRadius.circular(14),
),
child: const Row(
mainAxisSize: MainAxisSize.min,
children: [
Icon(
Icons.verified_rounded,
size: 13,
color: primaryColor,
),
SizedBox(width: 4),
Text(
'Course Enrollment User',
style: TextStyle(
fontSize: 10.5,
fontWeight: FontWeight.w600,
color: darkColor,
),
),
],
),
),
],
),
),

const SizedBox(height: 15),

// Personal information heading
Align(
alignment: Alignment.centerLeft,
child: Row(
children: [
Container(
width: 4,
height: 18,
decoration: BoxDecoration(
color: primaryColor,
borderRadius: BorderRadius.circular(4),
),
),
const SizedBox(width: 7),
const Text(
'Personal Information',
style: TextStyle(
fontSize: 16,
fontWeight: FontWeight.bold,
color: darkColor,
),
),
],
),
),

const SizedBox(height: 8),

// Information card
Container(
width: double.infinity,
padding: const EdgeInsets.symmetric(
horizontal: 9,
vertical: 3,
),
decoration: BoxDecoration(
color: cardColor,
borderRadius: BorderRadius.circular(14),
border: Border.all(color: borderColor),
boxShadow: [
BoxShadow(
color: Colors.brown.withAlpha(10),
blurRadius: 7,
offset: const Offset(0, 3),
),
],
),
child: Column(
children: [
_profileItem(
Icons.email_rounded,
'Email Address',
email,
),
_divider(),
_profileItem(
Icons.home_rounded,
'Address',
address,
),
_divider(),
_profileItem(
Icons.person_outline_rounded,
'Gender',
gender,
),
_divider(),
_profileItem(
Icons.public_rounded,
'Country',
country,
),
_divider(),
_profileItem(
Icons.map_rounded,
'State',
state,
),
_divider(),
_profileItem(
Icons.location_city_rounded,
'City',
city,
),
],
),
),

const SizedBox(height: 14),

Text(
'COURSE ENROLLMENT • LEARN & GROW',
textAlign: TextAlign.center,
style: TextStyle(
fontSize: 9.5,
fontWeight: FontWeight.w600,
letterSpacing: 0.8,
color: primaryColor.withAlpha(175),
),
),
],
),
),
),
);
}

Widget _profileItem(
IconData icon,
String title,
String value,
) {
return Padding(
padding: const EdgeInsets.symmetric(
horizontal: 2,
vertical: 7,
),
child: Row(
crossAxisAlignment: CrossAxisAlignment.center,
children: [
Container(
width: 36,
height: 36,
decoration: BoxDecoration(
color: lightFieldColor,
borderRadius: BorderRadius.circular(9),
border: Border.all(color: borderColor),
),
child: Icon(
icon,
size: 17,
color: primaryColor,
),
),
const SizedBox(width: 10),
Expanded(
child: Column(
crossAxisAlignment: CrossAxisAlignment.start,
children: [
Text(
title,
style: const TextStyle(
fontSize: 10.5,
fontWeight: FontWeight.w600,
color: Color(0xFF927B66),
),
),
const SizedBox(height: 1),
Text(
value.trim().isEmpty ? 'Not available' : value,
maxLines: 2,
overflow: TextOverflow.ellipsis,
style: const TextStyle(
fontSize: 13.5,
fontWeight: FontWeight.w600,
color: darkColor,
height: 1.15,
),
),
],
),
),
],
),
);
}

Widget _divider() {
return const Divider(
height: 1,
thickness: 0.5,
color: borderColor,
indent: 46,
endIndent: 2,
);
}
}