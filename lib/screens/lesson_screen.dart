
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class LessonScreen extends StatefulWidget {
  final String courseId;
  final String courseName;
  final List<String> lessons;
  final int currentIndex;

  const LessonScreen({
    super.key,
    required this.courseId,
    required this.courseName,
    required this.lessons,
    required this.currentIndex,
  });

  @override
  State<LessonScreen> createState() => _LessonScreenState();
}

class _LessonScreenState extends State<LessonScreen> {
  late int _currentIndex;

  bool _isCompleted = false;
  bool _isLoading = true;
  bool _isSavingCompletion = false;
  String? _errorMessage;

  String _userEmail = '';
  String _userId = '';

  final Set<String> _completedLessonIds = {};
  List<Map<String, dynamic>> _firebaseLessons = [];

  static const Color backgroundColor = Color(0xFFF3EBDD);
  static const Color cardColor = Color(0xFFFFFDF8);
  static const Color primaryColor = Color(0xFFA67C52);
  static const Color darkColor = Color(0xFF5C4632);
  static const Color borderColor = Color(0xFFDCCBB5);
  static const Color greyColor = Color(0xFF8D877F);
  static const Color lightBrown = Color(0xFFE9D9C2);
  static const Color accentColor = Color(0xFF6F8F72);

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.currentIndex;
    _loadLessons();
  }

  // LOAD LESSONS, USER AND SAVED PROGRESS

  Future<void> _loadLessons() async {
    if (widget.courseId.trim().isEmpty) {
      if (!mounted) return;

      setState(() {
        _isLoading = false;
        _errorMessage = 'Course ID not found.';
      });
      return;
    }

    try {
      final prefs = await SharedPreferences.getInstance();
      final firebaseUser = FirebaseAuth.instance.currentUser;

      final email = (
          firebaseUser?.email ?? prefs.getString('user_email') ?? ''
      ).trim().toLowerCase();

      final userId = firebaseUser?.uid ?? email;

      if (email.isEmpty) {
        throw Exception('Please log in before opening lessons.');
      }

      final snapshot = await FirebaseFirestore.instance
          .collection('lessons')
          .where('courseId', isEqualTo: widget.courseId)
          .get();

      final lessons = snapshot.docs.map((doc) {
        final data = doc.data();

        return <String, dynamic>{
          'id': doc.id,
          'courseId': data['courseId']?.toString() ?? '',
          'courseName':
          data['courseName']?.toString() ?? widget.courseName,
          'lessonNumber': _parseLessonNumber(data['lessonNumber']),
          'title': data['title']?.toString() ?? 'Untitled Lesson',
          'theory': data['theory']?.toString() ?? '',
          'points': _parsePoints(data['points']),
          'example': data['example']?.toString() ?? '',
        };
      }).toList();

      lessons.sort(
            (a, b) => (a['lessonNumber'] as int)
            .compareTo(b['lessonNumber'] as int),
      );

      final completedIds = <String>{};

      // Read progress by email to match the existing app's saved data.
      final progressSnapshot = await FirebaseFirestore.instance
          .collection('lesson_progress')
          .where('userEmail', isEqualTo: email)
          .where('courseId', isEqualTo: widget.courseId)
          .get();

      for (final doc in progressSnapshot.docs) {
        final data = doc.data();

        if (data['completed'] == true) {
          final lessonId = data['lessonId']?.toString() ?? '';

          if (lessonId.isNotEmpty) {
            completedIds.add(lessonId);
          }
        }
      }

      if (!mounted) return;

      setState(() {
        _userEmail = email;
        _userId = userId;
        _firebaseLessons = lessons;

        _completedLessonIds
          ..clear()
          ..addAll(completedIds);

        _isLoading = false;
        _errorMessage = null;

        if (_firebaseLessons.isEmpty) {
          _currentIndex = 0;
        } else if (_currentIndex >= _firebaseLessons.length) {
          _currentIndex = _firebaseLessons.length - 1;
        } else if (_currentIndex < 0) {
          _currentIndex = 0;
        }

        _updateCurrentCompletion();
      });

      // If all lessons were already completed, ensure a certificate exists.
      if (lessons.isNotEmpty &&
          lessons.every(
                (lesson) => completedIds.contains(lesson['id'].toString()),
          )) {
        await _ensureCertificate();
      }
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _isLoading = false;
        _errorMessage = 'Unable to load lesson data. Please try again.';
      });
    }
  }

  // HELPERS

  int _parseLessonNumber(dynamic value) {
    if (value is int) return value;
    if (value is double) return value.toInt();

    return int.tryParse(value?.toString() ?? '') ?? 0;
  }

  List<String> _parsePoints(dynamic value) {
    if (value is List) {
      return value
          .map((item) => item.toString())
          .where((item) => item.trim().isNotEmpty)
          .toList();
    }

    if (value is String && value.trim().isNotEmpty) {
      return value
          .split('\n')
          .map((item) => item.trim())
          .where((item) => item.isNotEmpty)
          .toList();
    }

    return [];
  }

  Map<String, dynamic>? get _currentLesson {
    if (_firebaseLessons.isEmpty ||
        _currentIndex < 0 ||
        _currentIndex >= _firebaseLessons.length) {
      return null;
    }

    return _firebaseLessons[_currentIndex];
  }

  void _updateCurrentCompletion() {
    final lesson = _currentLesson;

    _isCompleted = lesson != null &&
        _completedLessonIds.contains(lesson['id'].toString());
  }

  String _progressDocumentId(String lessonId) {
    return '${Uri.encodeComponent(_userEmail)}_'
        '${Uri.encodeComponent(widget.courseId)}_'
        '${Uri.encodeComponent(lessonId)}';
  }

  String _certificateDocumentId() {
    // Stable document ID: one certificate per email and course.
    return '${Uri.encodeComponent(_userEmail)}_'
        '${Uri.encodeComponent(widget.courseId)}';
  }

  // CREATE OR CHECK CERTIFICATE

  Future<void> _ensureCertificate() async {
    if (_userEmail.isEmpty || _firebaseLessons.isEmpty) return;

    final allCompleted = _firebaseLessons.every(
          (lesson) =>
          _completedLessonIds.contains(lesson['id'].toString()),
    );

    if (!allCompleted) return;

    final certificateId = _certificateDocumentId();
    final certificateRef = FirebaseFirestore.instance
        .collection('certificates')
        .doc(certificateId);

    final existing = await certificateRef.get();

    if (existing.exists) return;

    await certificateRef.set({
      'userEmail': _userEmail,
      'userId': _userId,
      'courseId': widget.courseId,
      'courseName': widget.courseName,
      'certificateId': certificateId,
      'completedLessons': _firebaseLessons.length,
      'totalLessons': _firebaseLessons.length,
      'status': 'completed',
      'completedAt': FieldValue.serverTimestamp(),
      'issuedAt': FieldValue.serverTimestamp(),
    });
  }

  // NEXT LESSON

  void _nextLesson() {
    if (_currentIndex < _firebaseLessons.length - 1) {
      setState(() {
        _currentIndex++;
        _updateCurrentCompletion();
      });
      return;
    }

    final allCompleted = _firebaseLessons.isNotEmpty &&
        _firebaseLessons.every(
              (lesson) =>
              _completedLessonIds.contains(lesson['id'].toString()),
        );

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          allCompleted
              ? 'Congratulations! All course lessons completed.'
              : 'Complete all lessons to finish this course.',
        ),
        backgroundColor: primaryColor,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  // PREVIOUS LESSON

  void _previousLesson() {
    if (_currentIndex > 0) {
      setState(() {
        _currentIndex--;
        _updateCurrentCompletion();
      });
    }
  }

  // MARK LESSON COMPLETED AND SAVE PROGRESS

  Future<void> _markCompleted() async {
    final lesson = _currentLesson;

    if (lesson == null || _isSavingCompletion || _isCompleted) {
      return;
    }

    setState(() {
      _isSavingCompletion = true;
    });

    try {
      final prefs = await SharedPreferences.getInstance();
      final firebaseUser = FirebaseAuth.instance.currentUser;

      final email = (
          firebaseUser?.email ?? prefs.getString('user_email') ?? ''
      ).trim().toLowerCase();

      if (email.isEmpty) {
        throw Exception('Please log in before completing lessons.');
      }

      _userEmail = email;
      _userId = firebaseUser?.uid ?? email;

      final lessonId = lesson['id'].toString();
      final progressId = _progressDocumentId(lessonId);

      await FirebaseFirestore.instance
          .collection('lesson_progress')
          .doc(progressId)
          .set({
        'userEmail': email,
        'userId': _userId,
        'courseId': widget.courseId,
        'courseName': widget.courseName,
        'lessonId': lessonId,
        'lessonTitle': lesson['title'],
        'completed': true,
        'completedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));

      _completedLessonIds.add(lessonId);

      final allCompleted = _firebaseLessons.isNotEmpty &&
          _firebaseLessons.every(
                (item) =>
                _completedLessonIds.contains(item['id'].toString()),
          );

      if (allCompleted) {
        await _ensureCertificate();
      }

      if (!mounted) return;

      setState(() {
        _isCompleted = true;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            allCompleted
                ? '${widget.courseName} completed! Certificate saved.'
                : 'Lesson marked as completed ✓',
          ),
          backgroundColor: primaryColor,
          behavior: SnackBarBehavior.floating,
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Unable to save progress: $e'),
          backgroundColor: const Color(0xFFB76550),
          behavior: SnackBarBehavior.floating,
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isSavingCompletion = false;
        });
      }
    }
  }

  // BUILD

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return Scaffold(
        backgroundColor: backgroundColor,
        appBar: AppBar(
          backgroundColor: backgroundColor,
          elevation: 0,
          iconTheme: const IconThemeData(color: darkColor),
          title: _appBarTitle(),
        ),
        body: const Center(
          child: CircularProgressIndicator(color: primaryColor),
        ),
      );
    }

    if (_errorMessage != null) {
      return _buildErrorScreen();
    }

    if (_firebaseLessons.isEmpty) {
      return _buildEmptyScreen();
    }

    final lesson = _currentLesson;

    if (lesson == null) {
      return _buildEmptyScreen();
    }

    final title = lesson['title']?.toString() ?? 'Untitled Lesson';
    final theory = lesson['theory']?.toString() ?? '';
    final points = lesson['points'] as List<String>;
    final example = lesson['example']?.toString() ?? '';

    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: AppBar(
        backgroundColor: backgroundColor,
        elevation: 0,
        iconTheme: const IconThemeData(color: darkColor),
        title: _appBarTitle(),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(18, 8, 18, 30),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // PROGRESS
              Container(
                padding: const EdgeInsets.all(15),
                decoration: BoxDecoration(
                  color: cardColor,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: borderColor),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Lesson ${_currentIndex + 1} of ${_firebaseLessons.length}',
                          style: const TextStyle(
                            color: darkColor,
                            fontWeight: FontWeight.bold,
                            fontSize: 14,
                          ),
                        ),
                        Text(
                          '${((_currentIndex + 1) / _firebaseLessons.length * 100).round()}%',
                          style: const TextStyle(
                            color: primaryColor,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(20),
                      child: LinearProgressIndicator(
                        value:
                        (_currentIndex + 1) / _firebaseLessons.length,
                        minHeight: 7,
                        backgroundColor: lightBrown,
                        valueColor: const AlwaysStoppedAnimation<Color>(
                          primaryColor,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 22),

              // LESSON TITLE
              Text(
                title,
                style: const TextStyle(
                  color: darkColor,
                  fontSize: 27,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Learn ${widget.courseName} step by step',
                style: const TextStyle(color: greyColor, fontSize: 14),
              ),
              const SizedBox(height: 22),

              // THEORY
              _sectionTitle(
                icon: Icons.menu_book_rounded,
                title: 'Theory',
              ),
              const SizedBox(height: 10),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: cardColor,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: borderColor),
                ),
                child: Text(
                  theory.isEmpty
                      ? 'Theory content has not been added for this lesson yet.'
                      : theory,
                  style: const TextStyle(
                    color: darkColor,
                    fontSize: 15,
                    height: 1.65,
                  ),
                ),
              ),
              const SizedBox(height: 22),

              // KEY POINTS
              if (points.isNotEmpty) ...[
                _sectionTitle(
                  icon: Icons.lightbulb_outline_rounded,
                  title: 'Key Points',
                ),
                const SizedBox(height: 10),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(17),
                  decoration: BoxDecoration(
                    color: cardColor,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: borderColor),
                  ),
                  child: Column(
                    children: List.generate(points.length, (index) {
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              width: 25,
                              height: 25,
                              decoration: BoxDecoration(
                                color: lightBrown,
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Center(
                                child: Text(
                                  '${index + 1}',
                                  style: const TextStyle(
                                    color: darkColor,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 12,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                points[index],
                                style: const TextStyle(
                                  color: darkColor,
                                  fontSize: 14,
                                  height: 1.5,
                                ),
                              ),
                            ),
                          ],
                        ),
                      );
                    }),
                  ),
                ),
                const SizedBox(height: 22),
              ],

              // EXAMPLE
              if (example.isNotEmpty) ...[
                _sectionTitle(
                  icon: Icons.code_rounded,
                  title: 'Example',
                ),
                const SizedBox(height: 10),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: darkColor,
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Text(
                      example,
                      style: const TextStyle(
                        color: Color(0xFFFFF8ED),
                        fontSize: 13,
                        height: 1.6,
                        fontFamily: 'monospace',
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 24),
              ],

              // COMPLETED BUTTON
              SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton.icon(
                  onPressed: (_isCompleted || _isSavingCompletion)
                      ? null
                      : _markCompleted,
                  icon: _isSavingCompletion
                      ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.white,
                    ),
                  )
                      : Icon(
                    _isCompleted
                        ? Icons.check_circle
                        : Icons.check_circle_outline,
                  ),
                  label: Text(
                    _isSavingCompletion
                        ? 'SAVING PROGRESS...'
                        : _isCompleted
                        ? 'LESSON COMPLETED'
                        : 'MARK AS COMPLETED',
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor:
                    _isCompleted ? accentColor : primaryColor,
                    disabledBackgroundColor: accentColor,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(15),
                    ),
                    elevation: 0,
                  ),
                ),
              ),
              const SizedBox(height: 15),

              // PREVIOUS / NEXT
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: _currentIndex > 0 ? _previousLesson : null,
                      icon: const Icon(Icons.arrow_back_rounded),
                      label: const Text('PREVIOUS'),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: primaryColor,
                        side: const BorderSide(color: primaryColor),
                        minimumSize: const Size(double.infinity, 50),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(15),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: _nextLesson,
                      icon: const Icon(Icons.arrow_forward_rounded),
                      label: Text(
                        _currentIndex == _firebaseLessons.length - 1
                            ? 'FINISH'
                            : 'NEXT',
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: primaryColor,
                        foregroundColor: Colors.white,
                        minimumSize: const Size(double.infinity, 50),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(15),
                        ),
                        elevation: 0,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),

              // FOOTER
              Center(
                child: Text(
                  'COURSE ENROLLMENT • LEARN & GROW',
                  style: TextStyle(
                    color: greyColor.withOpacity(0.8),
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 0.8,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _appBarTitle() {
    return Text(
      widget.courseName,
      style: const TextStyle(
        color: darkColor,
        fontWeight: FontWeight.bold,
        fontSize: 19,
      ),
    );
  }

  // ERROR SCREEN

  Widget _buildErrorScreen() {
    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: AppBar(
        backgroundColor: backgroundColor,
        elevation: 0,
        iconTheme: const IconThemeData(color: darkColor),
        title: _appBarTitle(),
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.all(22),
            decoration: BoxDecoration(
              color: cardColor,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: borderColor),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.error_outline_rounded,
                  color: Color(0xFFB76550),
                  size: 42,
                ),
                const SizedBox(height: 12),
                const Text(
                  'Unable to load lesson',
                  style: TextStyle(
                    color: darkColor,
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 7),
                Text(
                  _errorMessage ?? 'Something went wrong.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: darkColor.withOpacity(0.7),
                    fontSize: 13,
                  ),
                ),
                const SizedBox(height: 18),
                ElevatedButton(
                  onPressed: _loadLessons,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: primaryColor,
                    foregroundColor: Colors.white,
                    elevation: 0,
                  ),
                  child: const Text('TRY AGAIN'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // EMPTY SCREEN

  Widget _buildEmptyScreen() {
    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: AppBar(
        backgroundColor: backgroundColor,
        elevation: 0,
        iconTheme: const IconThemeData(color: darkColor),
        title: _appBarTitle(),
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.all(22),
            decoration: BoxDecoration(
              color: cardColor,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: borderColor),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.menu_book_outlined,
                  color: primaryColor,
                  size: 42,
                ),
                const SizedBox(height: 12),
                const Text(
                  'No lessons available',
                  style: TextStyle(
                    color: darkColor,
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 7),
                Text(
                  'The admin has not added any lessons for this course yet.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: darkColor.withOpacity(0.7),
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // SECTION TITLE

  Widget _sectionTitle({
    required IconData icon,
    required String title,
  }) {
    return Row(
      children: [
        Container(
          width: 38,
          height: 38,
          decoration: BoxDecoration(
            color: lightBrown,
            borderRadius: BorderRadius.circular(11),
          ),
          child: Icon(
            icon,
            color: primaryColor,
            size: 21,
          ),
        ),
        const SizedBox(width: 10),
        Text(
          title,
          style: const TextStyle(
            color: darkColor,
            fontSize: 19,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }
}
