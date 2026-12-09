
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import 'login_screen.dart';
import 'signup_screen.dart';
import 'profile_screen.dart';
import '../services/storage_service.dart';
import 'course_detail_screen.dart';
import 'notification_screen.dart';
import 'certificate_screen.dart';


class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
// BEIGE THEME COLORS

  static const Color backgroundColor = Color(0xFFF3EBDD);
  static const Color cardColor = Color(0xFFFFFDF8);
  static const Color primaryColor = Color(0xFFA67C52);
  static const Color darkColor = Color(0xFF5C4632);
  static const Color fieldColor = Color(0xFFFFFAF3);
  static const Color borderColor = Color(0xFFDCCBB5);
  static const Color lightBrown = Color(0xFFE9D9C2);
  static const Color greyColor = Color(0xFF8D877F);
  static const Color accentColor = Color(0xFFC19A6B);
  static const Color errorColor = Color(0xFFB76550);

// CONTROLLERS

  final TextEditingController _searchController =
  TextEditingController();

  final ScrollController _scrollController =
  ScrollController();

// KEYS

  final GlobalKey _coursesKey = GlobalKey();

// VARIABLES

  String userName = '';
  String userGender = '';
  String? selectedCategory;
  String searchText = '';

  bool showAllCategories = false;

// Bottom navigation
  int currentIndex = 0;

// Saved courses
  final Set<String> savedCourseIds = <String>{};

  bool showSavedOnly = false;

// CATEGORIES

  final List<Map<String, dynamic>> categories = [
    {'name': 'All', 'icon': Icons.apps_outlined},
    {'name': 'Programming', 'icon': Icons.code},
    {'name': 'Web Development', 'icon': Icons.language},
    {'name': 'Database', 'icon': Icons.storage_outlined},
    {'name': 'Design', 'icon': Icons.brush_outlined},
    {'name': 'Mobile App', 'icon': Icons.phone_android_outlined},
    {'name': 'AI & ML', 'icon': Icons.psychology_outlined},
    {'name': 'Cloud', 'icon': Icons.cloud_outlined},
    {'name': 'Cyber Security', 'icon': Icons.security_outlined},
    {'name': 'Data Science', 'icon': Icons.analytics_outlined},
    {'name': 'Business', 'icon': Icons.business_center_outlined},
    {'name': 'Other', 'icon': Icons.more_horiz},
  ];

// INIT STATE

  @override
  void initState() {
    super.initState();

    _loadUserName();

    _searchController.addListener(() {
      if (!mounted) return;

      setState(() {
        searchText = _searchController.text.toLowerCase();
      });
    });
  }

// LOAD USER NAME AND GENDER

  Future<void> _loadUserName() async {
    final name = await StorageService.getName();
    final gender = await StorageService.getGender();

    if (!mounted) return;

    setState(() {
      userName = name;
      userGender = gender.trim().toLowerCase();
    });
  }

// GENDER-BASED PROFILE AVATAR

  Widget _buildProfileAvatar() {
    String? imagePath;

    if (userGender == 'female') {
      imagePath = 'assets/images/girl_avatar.png';
    } else if (userGender == 'male') {
      imagePath = 'assets/images/boy_avatar.png';
    }

    if (imagePath == null) {
      return const Icon(
        Icons.person_outline,
        color: primaryColor,
        size: 20,
      );
    }

    return ClipOval(
      child: Image.asset(
        imagePath,
        width: 34,
        height: 34,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) {
          return const Icon(
            Icons.person_outline,
            color: primaryColor,
            size: 20,
          );
        },
      ),
    );
  }

// DISPOSE

  @override
  void dispose() {
    _searchController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

// SHOW ALL CATEGORIES

  void _showAllCategories() {
    setState(() {
      showAllCategories = !showAllCategories;
    });
  }

// CATEGORY CLICK

  void _openCategory(String categoryName) {
    setState(() {
      showSavedOnly = false;
      currentIndex = 0;

      if (categoryName == 'All') {
        selectedCategory = null;
      } else if (selectedCategory == categoryName) {
        selectedCategory = null;
      } else {
        selectedCategory = categoryName;
      }
    });

    _scrollToCourses();
  }

// EXPLORE COURSES

  void _exploreCourses() {
    setState(() {
      selectedCategory = null;
      showSavedOnly = false;
      currentIndex = 1;
      _searchController.clear();
    });

    _scrollToCourses();
  }

// SCROLL TO COURSES

  void _scrollToCourses() {
    Future.delayed(const Duration(milliseconds: 150), () {
      if (!mounted) return;

      final context = _coursesKey.currentContext;

      if (context != null) {
        Scrollable.ensureVisible(
          context,
          duration: const Duration(milliseconds: 600),
          curve: Curves.easeInOut,
          alignment: 0.05,
        );
      }
    });
  }

// SCROLL TO TOP

  void _scrollToTop() {
    Future.delayed(const Duration(milliseconds: 100), () {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          0,
          duration: const Duration(milliseconds: 500),
          curve: Curves.easeInOut,
        );
      }
    });
  }

// COURSE ICON

  IconData _getCourseIcon(String category) {
    switch (category) {
      case 'Programming':
        return Icons.code;
      case 'Web Development':
        return Icons.language;
      case 'Database':
        return Icons.storage_outlined;
      case 'Design':
        return Icons.brush_outlined;
      case 'Mobile App':
        return Icons.phone_android_outlined;
      case 'AI & ML':
        return Icons.psychology_outlined;
      case 'Cloud':
        return Icons.cloud_outlined;
      case 'Cyber Security':
        return Icons.security_outlined;
      case 'Data Science':
        return Icons.analytics_outlined;
      case 'Business':
        return Icons.business_center_outlined;
      default:
        return Icons.school_outlined;
    }
  }

// PRICE FORMAT

  String _formatPrice(dynamic price) {
    if (price == null) return '0';

    final number = double.tryParse(price.toString());

    if (number == null) return price.toString();

    if (number == number.toInt()) {
      return number.toInt().toString();
    }

    return number.toStringAsFixed(2);
  }

// COURSE CLICK

  void _openCourse(Map<String, dynamic> course) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => CourseDetailScreen(course: course),
      ),
    );
  }

// SAVE / UNSAVE COURSE

  void _toggleSavedCourse(String courseId) {
    setState(() {
      if (savedCourseIds.contains(courseId)) {
        savedCourseIds.remove(courseId);
      } else {
        savedCourseIds.add(courseId);
      }
    });
  }

// LOGIN

  void _openLogin() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const LoginScreen()),
    );
  }

// SIGN UP

  void _openSignup() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const SignupScreen()),
    );
  }

// PROFILE

  void _openProfile() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const ProfileScreen()),
    );
  }

// NOTIFICATIONS

  void _openNotifications() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const NotificationScreen(),
      ),
    );
  }

// CERTIFICATES

  void _openCertificates() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const CertificateScreen(),
      ),
    );
  }

// LOGOUT WITH CONFIRMATION DIALOG

  Future<void> _logout() async {
    final bool? shouldLogout = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: cardColor,
          surfaceTintColor: Colors.transparent,
          insetPadding: const EdgeInsets.symmetric(horizontal: 32),
          titlePadding: const EdgeInsets.fromLTRB(20, 16, 20, 4),
          contentPadding: const EdgeInsets.fromLTRB(20, 4, 20, 8),
          actionsPadding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: const BorderSide(color: borderColor),
          ),
          title: Row(
            children: [
              const Icon(Icons.logout_rounded, color: errorColor, size: 21),
              const SizedBox(width: 9),
              const Expanded(
                child: Text(
                  'Confirm Logout',
                  style: TextStyle(
                    color: darkColor,
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          content: const Text(
            'Are you sure you want to logout?',
            style: TextStyle(color: greyColor, fontSize: 13, height: 1.35),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              style: TextButton.styleFrom(
                foregroundColor: darkColor,
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              style: ElevatedButton.styleFrom(
                backgroundColor: errorColor,
                foregroundColor: Colors.white,
                elevation: 0,
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              child: const Text(
                'Yes, Logout',
                style: TextStyle(fontWeight: FontWeight.w600),
              ),
            ),
          ],
        );
      },
    );

    if (shouldLogout != true || !mounted) return;

    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (context) => const LoginScreen()),
          (route) => false,
    );
  }

// BOTTOM NAVIGATION

  void _onBottomNavigationTap(int index) {
    if (index == 0) {
      setState(() {
        currentIndex = 0;
        showSavedOnly = false;
        selectedCategory = null;
      });

      _scrollToTop();
    } else if (index == 1) {
      setState(() {
        currentIndex = 1;
        showSavedOnly = false;
        selectedCategory = null;
      });

      _scrollToCourses();
    } else if (index == 2) {
      setState(() {
        currentIndex = 2;
        showSavedOnly = true;
        selectedCategory = null;
      });

      _scrollToCourses();
    } else if (index == 3) {
      setState(() {
        currentIndex = 3;
      });

      _openProfile();
    }
  }

// BUILD

  @override
  Widget build(BuildContext context) {
    final displayedCategories =
    showAllCategories ? categories : categories.take(6).toList();

    return Scaffold(
      backgroundColor: backgroundColor,

// APP BAR

      appBar: AppBar(
        automaticallyImplyLeading: false,
        backgroundColor: cardColor,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
        titleSpacing: 18,
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color: lightBrown,
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(
                Icons.school_outlined,
                color: primaryColor,
                size: 25,
              ),
            ),
            const SizedBox(width: 11),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Course Enrollment',
                  style: TextStyle(
                    color: darkColor,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  userName.isEmpty
                      ? 'Learn • Enroll • Grow'
                      : 'Welcome, $userName 👋',
                  style: const TextStyle(
                    color: greyColor,
                    fontSize: 10.5,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ],
        ),

// APP BAR ACTIONS

        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 3),
            child: IconButton(
              onPressed: _openNotifications,
              tooltip: 'Notifications',
              icon: const Icon(
                Icons.notifications_none_outlined,
                color: primaryColor,
                size: 22,
              ),
            ),
          ),

// CERTIFICATES BUTTON
          Padding(
            padding: const EdgeInsets.only(right: 3),
            child: IconButton(
              onPressed: _openCertificates,
              tooltip: 'My Certificates',
              icon: const Icon(
                Icons.workspace_premium_outlined,
                color: primaryColor,
                size: 22,
              ),
            ),
          ),

          TextButton(
            onPressed: _openLogin,
            style: TextButton.styleFrom(
              minimumSize: const Size(48, 30),
              padding: const EdgeInsets.symmetric(horizontal: 5),
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
            child: const Text(
              'Login',
              style: TextStyle(
                color: darkColor,
                fontSize: 11.5,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),

          Padding(
            padding: const EdgeInsets.only(left: 2, right: 5),
            child: SizedBox(
              height: 32,
              child: ElevatedButton(
                onPressed: _openSignup,
                style: ElevatedButton.styleFrom(
                  backgroundColor: primaryColor,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  minimumSize: const Size(62, 32),
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                child: const Text(
                  'Sign Up',
                  style: TextStyle(
                    fontSize: 10.5,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          ),

// PROFILE AVATAR: GENDER BASED

          Padding(
            padding: const EdgeInsets.only(right: 5),
            child: InkWell(
              onTap: _openProfile,
              borderRadius: BorderRadius.circular(18),
              child: CircleAvatar(
                radius: 17,
                backgroundColor: lightBrown,
                child: _buildProfileAvatar(),
              ),
            ),
          ),

          Padding(
            padding: const EdgeInsets.only(left: 2, right: 10),
            child: SizedBox(
              height: 32,
              child: ElevatedButton.icon(
                onPressed: _logout,
                icon: const Icon(Icons.logout_rounded, size: 15),
                label: const Text(
                  'Logout',
                  style: TextStyle(
                    fontSize: 10.5,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: errorColor,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  minimumSize: const Size(78, 32),
                  padding: const EdgeInsets.symmetric(horizontal: 9),
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),

// BODY

      body: SafeArea(
        child: SingleChildScrollView(
          controller: _scrollController,
          padding: const EdgeInsets.fromLTRB(20, 15, 20, 30),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1100),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
// WELCOME CARD

                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: cardColor,
                      borderRadius: BorderRadius.circular(22),
                      border: Border.all(color: lightBrown),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.brown.withOpacity(0.08),
                          blurRadius: 18,
                          offset: const Offset(0, 7),
                        ),
                      ],
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 70,
                          height: 70,
                          decoration: const BoxDecoration(
                            color: lightBrown,
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.auto_stories_outlined,
                            color: primaryColor,
                            size: 38,
                          ),
                        ),
                        const SizedBox(width: 18),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                userName.isEmpty
                                    ? 'Welcome Back! 👋'
                                    : 'Welcome, $userName! 👋',
                                style: const TextStyle(
                                  color: darkColor,
                                  fontSize: 21,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 5),
                              const Text(
                                'Continue your learning journey\n'
                                    'and discover new courses.',
                                style: TextStyle(
                                  color: greyColor,
                                  fontSize: 12,
                                  height: 1.4,
                                ),
                              ),
                              const SizedBox(height: 10),
                              SizedBox(
                                height: 35,
                                child: ElevatedButton.icon(
                                  onPressed: _exploreCourses,
                                  icon: const Icon(
                                    Icons.explore_outlined,
                                    size: 17,
                                  ),
                                  label: const Text(
                                    'Explore Courses',
                                    style: TextStyle(
                                      fontSize: 11.5,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: primaryColor,
                                    foregroundColor: Colors.white,
                                    elevation: 0,
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 15,
                                    ),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 22),

// SEARCH BAR

                  Container(
                    height: 52,
                    decoration: BoxDecoration(
                      color: fieldColor,
                      borderRadius: BorderRadius.circular(15),
                      border: Border.all(color: borderColor),
                    ),
                    child: TextField(
                      controller: _searchController,
                      style: const TextStyle(
                        color: darkColor,
                        fontSize: 14,
                      ),
                      decoration: InputDecoration(
                        hintText: 'Search courses...',
                        hintStyle: const TextStyle(
                          color: greyColor,
                          fontSize: 14,
                        ),
                        prefixIcon: const Icon(
                          Icons.search,
                          color: primaryColor,
                        ),
                        suffixIcon: IconButton(
                          onPressed: () => _searchController.clear(),
                          icon: const Icon(
                            Icons.clear,
                            color: primaryColor,
                            size: 20,
                          ),
                        ),
                        border: InputBorder.none,
                        contentPadding: const EdgeInsets.symmetric(
                          vertical: 15,
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 27),

// CATEGORIES

                  if (searchText.trim().isEmpty) ...[
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Explore Categories',
                          style: TextStyle(
                            color: darkColor,
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        TextButton(
                          onPressed: _showAllCategories,
                          child: Text(
                            showAllCategories ? 'Show Less' : 'View All',
                            style: const TextStyle(
                              color: primaryColor,
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 7),

                    LayoutBuilder(
                      builder: (context, constraints) {
                        int crossAxisCount = 3;

                        if (constraints.maxWidth >= 900) {
                          crossAxisCount = 6;
                        } else if (constraints.maxWidth >= 600) {
                          crossAxisCount = 4;
                        }

                        return GridView.builder(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: displayedCategories.length,
                          gridDelegate:
                          SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: crossAxisCount,
                            crossAxisSpacing: 10,
                            mainAxisSpacing: 10,
                            childAspectRatio: 1.05,
                          ),
                          itemBuilder: (context, index) {
                            final category = displayedCategories[index];

                            final bool isSelected =
                            category['name'] == 'All'
                                ? selectedCategory == null
                                : selectedCategory == category['name'];

                            return InkWell(
                              borderRadius: BorderRadius.circular(16),
                              onTap: () => _openCategory(category['name']),
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 5,
                                  vertical: 9,
                                ),
                                decoration: BoxDecoration(
                                  color: isSelected ? lightBrown : cardColor,
                                  borderRadius: BorderRadius.circular(16),
                                  border: Border.all(
                                    color: isSelected
                                        ? primaryColor
                                        : lightBrown,
                                    width: isSelected ? 1.5 : 1,
                                  ),
                                ),
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Container(
                                      width: 44,
                                      height: 44,
                                      decoration: const BoxDecoration(
                                        color: backgroundColor,
                                        shape: BoxShape.circle,
                                      ),
                                      child: Icon(
                                        category['icon'],
                                        color: primaryColor,
                                        size: 23,
                                      ),
                                    ),
                                    const SizedBox(height: 7),
                                    Text(
                                      category['name'],
                                      textAlign: TextAlign.center,
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        color: darkColor,
                                        fontSize: 11.5,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                        );
                      },
                    ),

                    const SizedBox(height: 28),
                  ],

// FIREBASE COURSES

                  Container(
                    key: _coursesKey,
                    child: StreamBuilder<
                        QuerySnapshot<Map<String, dynamic>>>(
                      stream: FirebaseFirestore.instance
                          .collection('courses')
                          .snapshots(),
                      builder: (context, snapshot) {
                        if (snapshot.connectionState ==
                            ConnectionState.waiting) {
                          return Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Row(
                                mainAxisAlignment:
                                MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    showSavedOnly
                                        ? 'Saved Courses'
                                        : selectedCategory == null
                                        ? 'All Courses'
                                        : '$selectedCategory Courses',
                                    style: const TextStyle(
                                      color: darkColor,
                                      fontSize: 20,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  const Text(
                                    'Loading...',
                                    style: TextStyle(
                                      color: primaryColor,
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 20),
                              const Center(
                                child: CircularProgressIndicator(
                                  color: primaryColor,
                                ),
                              ),
                            ],
                          );
                        }

                        if (snapshot.hasError) {
                          return Container(
                            padding: const EdgeInsets.all(30),
                            decoration: BoxDecoration(
                              color: cardColor,
                              borderRadius: BorderRadius.circular(17),
                              border: Border.all(color: lightBrown),
                            ),
                            child: const Column(
                              children: [
                                Icon(
                                  Icons.error_outline,
                                  color: errorColor,
                                  size: 45,
                                ),
                                SizedBox(height: 10),
                                Text(
                                  'Unable to load courses',
                                  style: TextStyle(
                                    color: darkColor,
                                    fontSize: 15,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                SizedBox(height: 5),
                                Text(
                                  'Please check your Firebase connection.',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    color: greyColor,
                                    fontSize: 11,
                                  ),
                                ),
                              ],
                            ),
                          );
                        }

                        final documents = snapshot.data?.docs ?? [];
                        List<Map<String, dynamic>> filteredCourses = [];

                        for (final document in documents) {
                          final data = document.data();

                          final String title =
                              data['title']?.toString() ?? '';
                          final String description =
                              data['description']?.toString() ?? '';
                          final String category =
                              data['category']?.toString() ?? '';
                          final String level =
                              data['level']?.toString() ?? '';
                          final String duration =
                              data['duration']?.toString() ?? '';

                          final dynamic lessons = data['lessons'];
                          final dynamic price = data['price'];

                          final Map<String, dynamic> course = {
                            ...data,
                            'id': document.id,
                            'title': title,
                            'description': description,
                            'intro': description,
                            'category': category,
                            'level': level,
                            'duration': duration,
                            'lessons': lessons ?? 'Lessons',
                            'price': price ?? 0,
                            'icon': _getCourseIcon(category),
                          };

                          if (showSavedOnly &&
                              !savedCourseIds.contains(document.id)) {
                            continue;
                          }

                          if (selectedCategory != null &&
                              category != selectedCategory) {
                            continue;
                          }

                          if (searchText.isNotEmpty) {
                            final String searchableText =
                            '$title $category $description $level '
                                '$duration ${lessons ?? ''} ${price ?? ''}'
                                .toLowerCase();

                            if (!searchableText.contains(searchText)) {
                              continue;
                            }
                          }

                          filteredCourses.add(course);
                        }

                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  showSavedOnly
                                      ? 'Saved Courses'
                                      : selectedCategory == null
                                      ? 'All Courses'
                                      : '$selectedCategory Courses',
                                  style: const TextStyle(
                                    color: darkColor,
                                    fontSize: 20,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                Text(
                                  '${filteredCourses.length} Courses',
                                  style: const TextStyle(
                                    color: primaryColor,
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),

                            const SizedBox(height: 10),

                            LayoutBuilder(
                              builder: (context, constraints) {
                                int crossAxisCount = 2;

                                if (constraints.maxWidth >= 1000) {
                                  crossAxisCount = 5;
                                } else if (constraints.maxWidth >= 750) {
                                  crossAxisCount = 4;
                                } else if (constraints.maxWidth >= 500) {
                                  crossAxisCount = 3;
                                }

                                if (filteredCourses.isEmpty) {
                                  return Container(
                                    padding: const EdgeInsets.all(30),
                                    decoration: BoxDecoration(
                                      color: cardColor,
                                      borderRadius: BorderRadius.circular(17),
                                      border: Border.all(color: lightBrown),
                                    ),
                                    child: Column(
                                      children: [
                                        Icon(
                                          showSavedOnly
                                              ? Icons.bookmark_border
                                              : Icons.search_off,
                                          color: primaryColor,
                                          size: 45,
                                        ),
                                        const SizedBox(height: 10),
                                        Text(
                                          showSavedOnly
                                              ? 'No saved courses yet'
                                              : 'No courses available',
                                          style: const TextStyle(
                                            color: darkColor,
                                            fontSize: 15,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                        const SizedBox(height: 5),
                                        Text(
                                          showSavedOnly
                                              ? 'Tap the bookmark icon on a course to save it.'
                                              : 'Try another search or category.',
                                          textAlign: TextAlign.center,
                                          style: const TextStyle(
                                            color: greyColor,
                                            fontSize: 11,
                                          ),
                                        ),
                                      ],
                                    ),
                                  );
                                }

                                return GridView.builder(
                                  shrinkWrap: true,
                                  physics:
                                  const NeverScrollableScrollPhysics(),
                                  itemCount: filteredCourses.length,
                                  gridDelegate:
                                  SliverGridDelegateWithFixedCrossAxisCount(
                                    crossAxisCount: crossAxisCount,
                                    crossAxisSpacing: 12,
                                    mainAxisSpacing: 12,
                                    childAspectRatio: 0.80,
                                  ),
                                  itemBuilder: (context, index) {
                                    final course = filteredCourses[index];
                                    final String courseId =
                                    course['id'].toString();
                                    final bool isSaved =
                                    savedCourseIds.contains(courseId);

                                    return Container(
                                      padding: const EdgeInsets.all(11),
                                      decoration: BoxDecoration(
                                        color: cardColor,
                                        borderRadius: BorderRadius.circular(16),
                                        border: Border.all(color: lightBrown),
                                        boxShadow: [
                                          BoxShadow(
                                            color:
                                            Colors.brown.withOpacity(0.06),
                                            blurRadius: 10,
                                            offset: const Offset(0, 4),
                                          ),
                                        ],
                                      ),
                                      child: Column(
                                        crossAxisAlignment:
                                        CrossAxisAlignment.center,
                                        children: [
// COURSE ICON + SAVE BUTTON

                                          SizedBox(
                                            height: 52,
                                            width: double.infinity,
                                            child: Stack(
                                              alignment: Alignment.center,
                                              children: [
                                                Container(
                                                  width: 52,
                                                  height: 52,
                                                  decoration:
                                                  const BoxDecoration(
                                                    color: lightBrown,
                                                    shape: BoxShape.circle,
                                                  ),
                                                  child: Icon(
                                                    course['icon'] as IconData,
                                                    color: primaryColor,
                                                    size: 28,
                                                  ),
                                                ),
                                                Positioned(
                                                  right: -4,
                                                  top: -7,
                                                  child: IconButton(
                                                    onPressed: () {
                                                      _toggleSavedCourse(
                                                        courseId,
                                                      );
                                                    },
                                                    padding: EdgeInsets.zero,
                                                    constraints:
                                                    const BoxConstraints(
                                                      minWidth: 34,
                                                      minHeight: 34,
                                                    ),
                                                    splashRadius: 19,
                                                    icon: Icon(
                                                      isSaved
                                                          ? Icons.bookmark
                                                          : Icons
                                                          .bookmark_border,
                                                      color: isSaved
                                                          ? primaryColor
                                                          : greyColor,
                                                      size: 22,
                                                    ),
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),

                                          const SizedBox(height: 8),

// COURSE TITLE

                                          Text(
                                            course['title'].toString(),
                                            textAlign: TextAlign.center,
                                            maxLines: 2,
                                            overflow: TextOverflow.ellipsis,
                                            style: const TextStyle(
                                              color: darkColor,
                                              fontSize: 15,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),

                                          const SizedBox(height: 5),

// COURSE DESCRIPTION

                                          Text(
                                            course['intro'].toString(),
                                            textAlign: TextAlign.center,
                                            maxLines: 2,
                                            overflow: TextOverflow.ellipsis,
                                            style: const TextStyle(
                                              color: greyColor,
                                              fontSize: 11.5,
                                              height: 1.3,
                                            ),
                                          ),

                                          const SizedBox(height: 8),

// LESSON + LEVEL

                                          Row(
                                            mainAxisAlignment:
                                            MainAxisAlignment.center,
                                            children: [
                                              Flexible(
                                                child: Container(
                                                  padding: const EdgeInsets
                                                      .symmetric(
                                                    horizontal: 7,
                                                    vertical: 5,
                                                  ),
                                                  decoration: BoxDecoration(
                                                    color: backgroundColor,
                                                    borderRadius:
                                                    BorderRadius.circular(7),
                                                  ),
                                                  child: Text(
                                                    course['lessons'].toString(),
                                                    overflow:
                                                    TextOverflow.ellipsis,
                                                    style: const TextStyle(
                                                      color: darkColor,
                                                      fontSize: 10,
                                                      fontWeight:
                                                      FontWeight.w600,
                                                    ),
                                                  ),
                                                ),
                                              ),
                                              const SizedBox(width: 5),
                                              Flexible(
                                                child: Container(
                                                  padding: const EdgeInsets
                                                      .symmetric(
                                                    horizontal: 7,
                                                    vertical: 5,
                                                  ),
                                                  decoration: BoxDecoration(
                                                    color: backgroundColor,
                                                    borderRadius:
                                                    BorderRadius.circular(7),
                                                  ),
                                                  child: Text(
                                                    course['level'].toString(),
                                                    overflow:
                                                    TextOverflow.ellipsis,
                                                    style: const TextStyle(
                                                      color: primaryColor,
                                                      fontSize: 10,
                                                      fontWeight:
                                                      FontWeight.w600,
                                                    ),
                                                  ),
                                                ),
                                              ),
                                            ],
                                          ),

                                          const SizedBox(height: 8),

// PRICE

                                          Container(
                                            width: double.infinity,
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 8,
                                              vertical: 6,
                                            ),
                                            decoration: BoxDecoration(
                                              color: lightBrown,
                                              borderRadius:
                                              BorderRadius.circular(8),
                                              border:
                                              Border.all(color: borderColor),
                                            ),
                                            child: Row(
                                              mainAxisAlignment:
                                              MainAxisAlignment.center,
                                              children: [
                                                const Icon(
                                                  Icons
                                                      .currency_rupee_rounded,
                                                  color: primaryColor,
                                                  size: 16,
                                                ),
                                                const SizedBox(width: 3),
                                                Text(
                                                  _formatPrice(course['price']),
                                                  style: const TextStyle(
                                                    color: darkColor,
                                                    fontSize: 14,
                                                    fontWeight: FontWeight.bold,
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),

                                          const SizedBox(height: 8),

// ENROLL NOW

                                          SizedBox(
                                            width: double.infinity,
                                            height: 34,
                                            child: ElevatedButton.icon(
                                              onPressed: () {
                                                _openCourse(course);
                                              },
                                              icon: const Icon(
                                                Icons.school_outlined,
                                                size: 16,
                                              ),
                                              label: const Text(
                                                'Enroll Now',
                                                style: TextStyle(
                                                  fontSize: 11.5,
                                                  fontWeight: FontWeight.bold,
                                                ),
                                              ),
                                              style: ElevatedButton.styleFrom(
                                                backgroundColor: primaryColor,
                                                foregroundColor: Colors.white,
                                                elevation: 0,
                                                padding:
                                                const EdgeInsets.symmetric(
                                                  horizontal: 8,
                                                ),
                                                shape: RoundedRectangleBorder(
                                                  borderRadius:
                                                  BorderRadius.circular(8),
                                                ),
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    );
                                  },
                                );
                              },
                            ),
                          ],
                        );
                      },
                    ),
                  ),

                  const SizedBox(height: 20),
                ],
              ),
            ),
          ),
        ),
      ),

// BOTTOM NAVIGATION

      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: cardColor,
          boxShadow: [
            BoxShadow(
              color: Colors.brown.withOpacity(0.08),
              blurRadius: 15,
              offset: const Offset(0, -4),
            ),
          ],
        ),
        child: BottomNavigationBar(
          backgroundColor: cardColor,
          selectedItemColor: primaryColor,
          unselectedItemColor: greyColor,
          currentIndex: currentIndex,
          type: BottomNavigationBarType.fixed,
          elevation: 0,
          onTap: _onBottomNavigationTap,
          items: const [
            BottomNavigationBarItem(
              icon: Icon(Icons.home_outlined),
              activeIcon: Icon(Icons.home),
              label: 'Home',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.menu_book_outlined),
              activeIcon: Icon(Icons.menu_book),
              label: 'Courses',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.bookmark_border),
              activeIcon: Icon(Icons.bookmark),
              label: 'Saved',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.person_outline),
              activeIcon: Icon(Icons.person),
              label: 'Profile',
            ),
          ],
        ),
      ),
    );
  }
}
