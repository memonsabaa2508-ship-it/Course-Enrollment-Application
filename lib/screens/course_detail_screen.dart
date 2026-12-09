import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';

import '../services/storage_service.dart';
import 'lesson_screen.dart';
import 'payment_screen.dart';

class CourseDetailScreen extends StatefulWidget {
  final Map<String, dynamic> course;

  const CourseDetailScreen({
    super.key,
    required this.course,
  });

  @override
  State<CourseDetailScreen> createState() =>
      _CourseDetailScreenState();
}

class _CourseDetailScreenState
    extends State<CourseDetailScreen> {
  static const Color backgroundColor =
  Color(0xFFF3EBDD);

  static const Color cardColor =
  Color(0xFFFFFDF8);

  static const Color primaryColor =
  Color(0xFFA67C52);

  static const Color darkColor =
  Color(0xFF5C4632);

  static const Color accentColor =
  Color(0xFFC19A6B);

  static const Color borderColor =
  Color(0xFFDCCBB5);

  static const Color fieldColor =
  Color(0xFFFAF5EC);

  static const Color successColor =
  Color(0xFF6F8F72);

  bool _isEnrolled = false;
  bool _checkingEnrollment = true;
  bool _enrolling = false;

  @override
  void initState() {
    super.initState();
    _checkEnrollment();
  }

  // ---------------------------------------------------------
  // CHECK USER ENROLLMENT
  // ---------------------------------------------------------

  Future<void> _checkEnrollment() async {
    try {
      final email = (FirebaseAuth.instance.currentUser?.email ?? '')
          .trim()
          .toLowerCase();

      final courseId =
          widget.course['id']?.toString() ?? '';

      if (email.isEmpty || courseId.isEmpty) {
        if (!mounted) return;

        setState(() {
          _checkingEnrollment = false;
        });

        return;
      }

      final snapshot = await FirebaseFirestore.instance
          .collection('enrollments')
          .where(
        'userEmail',
        isEqualTo: email,
      )
          .where(
        'courseId',
        isEqualTo: courseId,
      )
          .limit(1)
          .get();

      if (!mounted) return;

      setState(() {
        _isEnrolled = snapshot.docs.isNotEmpty;
        _checkingEnrollment = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _checkingEnrollment = false;
        _isEnrolled = false;
      });
    }
  }

  // ---------------------------------------------------------
// ENROLL COURSE → PAYMENT
// ---------------------------------------------------------

  Future<void> _enrollCourse() async {
    if (_enrolling) return;

    setState(() {
      _enrolling = true;
    });

    try {
      final email = (FirebaseAuth.instance.currentUser?.email ?? '')
          .trim()
          .toLowerCase();

      if (email.isEmpty) {
        if (!mounted) return;

        setState(() {
          _enrolling = false;
        });

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Please login before enrolling in a course.',
            ),
            backgroundColor: Color(0xFFB76550),
          ),
        );

        return;
      }

      final courseId =
          widget.course['id']?.toString() ?? '';

      if (courseId.isEmpty) {
        if (!mounted) return;

        setState(() {
          _enrolling = false;
        });

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Course ID not found.',
            ),
            backgroundColor: Color(0xFFB76550),
          ),
        );

        return;
      }

      // Check again to prevent duplicate enrollment.
      final existing = await FirebaseFirestore.instance
          .collection('enrollments')
          .where(
        'userEmail',
        isEqualTo: email,
      )
          .where(
        'courseId',
        isEqualTo: courseId,
      )
          .limit(1)
          .get();

      if (existing.docs.isNotEmpty) {
        if (!mounted) return;

        setState(() {
          _isEnrolled = true;
          _enrolling = false;
        });

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'You are already enrolled in this course.',
            ),
            backgroundColor: successColor,
          ),
        );

        return;
      }

      // Convert course price into an integer.
      final dynamic rawPrice = widget.course['price'];

      int price = 0;

      if (rawPrice is int) {
        price = rawPrice;
      } else if (rawPrice is double) {
        price = rawPrice.toInt();
      } else {
        price = int.tryParse(
          rawPrice?.toString() ?? '0',
        ) ??
            0;
      }

      // Open Demo Payment Screen.
      final paymentResult = await Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => PaymentScreen(
            courseId: courseId,
            courseName:
            widget.course['title']?.toString() ??
                'Course',
            price: price,
          ),
        ),
      );

      if (!mounted) return;

      setState(() {
        _enrolling = false;
      });

      // PaymentScreen returns true only after
      // successful payment and Firebase enrollment.
      if (paymentResult == true) {
        setState(() {
          _isEnrolled = true;
        });

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Payment successful! You are now enrolled.',
            ),
            backgroundColor: successColor,
          ),
        );
      }
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _enrolling = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Unable to continue with payment: $e',
          ),
          backgroundColor: const Color(0xFFB76550),
        ),
      );
    }
  }
  // ---------------------------------------------------------
  // FIREBASE LESSON STREAM
  // ---------------------------------------------------------

  Stream<QuerySnapshot<Map<String, dynamic>>>
  _lessonStream() {
    final courseId =
        widget.course['id']?.toString() ?? '';

    if (courseId.isEmpty) {
      return const Stream.empty();
    }

    return FirebaseFirestore.instance
        .collection('lessons')
        .where(
      'courseId',
      isEqualTo: courseId,
    )
        .snapshots();
  }

  // ---------------------------------------------------------
  // CONVERT FIREBASE LESSONS INTO TITLES
  // ---------------------------------------------------------

  List<String> _getLessonTitles(
      QuerySnapshot<Map<String, dynamic>> snapshot,
      ) {
    final lessonData = snapshot.docs.map((document) {
      final data = document.data();

      return {
        'title':
        data['title']?.toString() ??
            'Untitled Lesson',
        'lessonNumber':
        _getLessonNumber(
          data['lessonNumber'],
        ),
      };
    }).toList();

    // Sort lessons according to lessonNumber.
    lessonData.sort(
          (a, b) =>
          (a['lessonNumber'] as int)
              .compareTo(
            b['lessonNumber'] as int,
          ),
    );

    return lessonData
        .map(
          (lesson) =>
      lesson['title']?.toString() ??
          'Untitled Lesson',
    )
        .toList();
  }

  int _getLessonNumber(dynamic value) {
    if (value is int) {
      return value;
    }

    if (value is double) {
      return value.toInt();
    }

    return int.tryParse(
      value?.toString() ?? '',
    ) ??
        0;
  }

  // ---------------------------------------------------------
  // OPEN LESSON
  // ---------------------------------------------------------

  void _openLesson(
      List<String> lessons,
      int index,
      ) {
    if (!_isEnrolled) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Please enroll in this course first.',
          ),
          backgroundColor: Color(0xFFB76550),
        ),
      );

      return;
    }

    if (lessons.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'No lessons are available for this course yet.',
          ),
          backgroundColor: Color(0xFFB76550),
        ),
      );

      return;
    }

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) =>LessonScreen(
          courseId: widget.course['id']?.toString() ?? '',
          courseName:
          widget.course['title']?.toString() ?? 'Course',
          lessons: lessons,
          currentIndex: index,
        ),
      ),
    );
  }

  // ---------------------------------------------------------
  // FORMAT PRICE
  // ---------------------------------------------------------

  String _formatPrice(dynamic price) {
    if (price == null) {
      return '0';
    }

    final number =
    double.tryParse(price.toString());

    if (number == null) {
      return price.toString();
    }

    if (number == number.toInt()) {
      return number.toInt().toString();
    }

    return number.toStringAsFixed(2);
  }

  // ---------------------------------------------------------
  // BUILD
  // ---------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    final title =
        widget.course['title']?.toString() ??
            'Course';

    final description =
        widget.course['description']
            ?.toString() ??
            'Learn this course step by step.';

    final category =
        widget.course['category']?.toString() ??
            'Programming';

    final level =
        widget.course['level']?.toString() ??
            'Beginner';

    final duration =
        widget.course['duration']?.toString() ??
            '';

    final price =
        widget.course['price'] ?? 0;

    return StreamBuilder<
        QuerySnapshot<Map<String, dynamic>>>(
      stream: _lessonStream(),
      builder: (context, snapshot) {
        // ---------------------------------------------------
        // LESSON DATA
        // ---------------------------------------------------

        List<String> lessons = [];

        if (snapshot.hasData) {
          lessons =
              _getLessonTitles(snapshot.data!);
        }

        final isLoadingLessons =
            snapshot.connectionState ==
                ConnectionState.waiting;

        final hasLessonError =
            snapshot.hasError;

        return Scaffold(
          backgroundColor: backgroundColor,

          // -------------------------------------------------
          // APP BAR
          // -------------------------------------------------

          appBar: AppBar(
            backgroundColor: backgroundColor,
            elevation: 0,
            iconTheme: const IconThemeData(
              color: darkColor,
            ),
            title: const Text(
              'Course Details',
              style: TextStyle(
                color: darkColor,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),

          // -------------------------------------------------
          // BODY
          // -------------------------------------------------

          body: SafeArea(
            child: SingleChildScrollView(
              padding:
              const EdgeInsets.fromLTRB(
                16,
                8,
                16,
                110,
              ),
              child: Column(
                crossAxisAlignment:
                CrossAxisAlignment.start,
                children: [

                  // -----------------------------------------
                  // COURSE HEADER
                  // -----------------------------------------

                  Container(
                    width: double.infinity,
                    padding:
                    const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: cardColor,
                      borderRadius:
                      BorderRadius.circular(18),
                      border: Border.all(
                        color: borderColor,
                      ),
                    ),
                    child: Column(
                      children: [
                        Container(
                          height: 72,
                          width: 72,
                          decoration:
                          BoxDecoration(
                            color: fieldColor,
                            borderRadius:
                            BorderRadius.circular(
                              18,
                            ),
                            border: Border.all(
                              color: borderColor,
                            ),
                          ),
                          child: const Icon(
                            Icons.school_rounded,
                            color: primaryColor,
                            size: 38,
                          ),
                        ),

                        const SizedBox(height: 14),

                        Text(
                          title,
                          textAlign:
                          TextAlign.center,
                          style:
                          const TextStyle(
                            color: darkColor,
                            fontSize: 23,
                            fontWeight:
                            FontWeight.bold,
                          ),
                        ),

                        const SizedBox(height: 8),

                        Text(
                          description,
                          textAlign:
                          TextAlign.center,
                          style: TextStyle(
                            color: darkColor
                                .withOpacity(0.68),
                            fontSize: 13,
                            height: 1.5,
                          ),
                        ),

                        const SizedBox(height: 16),

                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          alignment:
                          WrapAlignment.center,
                          children: [
                            _infoChip(
                              Icons
                                  .category_rounded,
                              category,
                            ),
                            _infoChip(
                              Icons
                                  .bar_chart_rounded,
                              level,
                            ),
                            if (duration.isNotEmpty)
                              _infoChip(
                                Icons
                                    .schedule_rounded,
                                duration,
                              ),
                          ],
                        ),

                        const SizedBox(height: 14),

                        Container(
                          padding:
                          const EdgeInsets
                              .symmetric(
                            horizontal: 18,
                            vertical: 10,
                          ),
                          decoration:
                          BoxDecoration(
                            color: fieldColor,
                            borderRadius:
                            BorderRadius.circular(
                              11,
                            ),
                            border: Border.all(
                              color: borderColor,
                            ),
                          ),
                          child: Row(
                            mainAxisSize:
                            MainAxisSize.min,
                            children: [
                              const Icon(
                                Icons
                                    .currency_rupee_rounded,
                                color:
                                primaryColor,
                                size: 20,
                              ),
                              const SizedBox(
                                width: 4,
                              ),
                              Text(
                                _formatPrice(price),
                                style:
                                const TextStyle(
                                  color: darkColor,
                                  fontSize: 19,
                                  fontWeight:
                                  FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),

                  // -----------------------------------------
                  // JAVA INTRO VIDEO (JAVA COURSE ONLY)
                  // -----------------------------------------

                  if (title.toLowerCase().contains('java')) ...[
                    const _JavaIntroVideo(),
                    const SizedBox(height: 22),
                  ],

                  // FLUTTER INTRO VIDEO (FLUTTER COURSE ONLY)
                  if (title.toLowerCase().contains('flutter')) ...[
                    const _FlutterIntroVideo(),
                    const SizedBox(height: 22),
                  ],

                  const SizedBox(height: 22),

                  // -----------------------------------------
                  // WHAT YOU WILL LEARN
                  // -----------------------------------------

                  const Text(
                    'What You Will Learn',
                    style: TextStyle(
                      color: darkColor,
                      fontSize: 19,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 12),

                  Container(
                    width: double.infinity,
                    padding:
                    const EdgeInsets.all(15),
                    decoration: BoxDecoration(
                      color: cardColor,
                      borderRadius:
                      BorderRadius.circular(15),
                      border: Border.all(
                        color: borderColor,
                      ),
                    ),
                    child: Column(
                      children: [
                        _learnPoint(
                          'Understand the core concepts.',
                        ),
                        _learnPoint(
                          'Learn through practical examples.',
                        ),
                        _learnPoint(
                          'Build your programming skills.',
                        ),
                        _learnPoint(
                          'Practice with real-world examples.',
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 22),

                  // -----------------------------------------
                  // COURSE LESSONS TITLE
                  // -----------------------------------------

                  Row(
                    mainAxisAlignment:
                    MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Course Lessons',
                        style: TextStyle(
                          color: darkColor,
                          fontSize: 19,
                          fontWeight:
                          FontWeight.bold,
                        ),
                      ),

                      if (!isLoadingLessons &&
                          !hasLessonError)
                        Text(
                          '${lessons.length} Lessons',
                          style:
                          const TextStyle(
                            color: primaryColor,
                            fontSize: 12,
                            fontWeight:
                            FontWeight.bold,
                          ),
                        ),
                    ],
                  ),

                  const SizedBox(height: 12),

                  // -----------------------------------------
                  // LESSON LOADING
                  // -----------------------------------------

                  if (isLoadingLessons)
                    Container(
                      width: double.infinity,
                      padding:
                      const EdgeInsets.all(25),
                      decoration: BoxDecoration(
                        color: cardColor,
                        borderRadius:
                        BorderRadius.circular(15),
                        border: Border.all(
                          color: borderColor,
                        ),
                      ),
                      child: const Column(
                        children: [
                          SizedBox(
                            height: 25,
                            width: 25,
                            child:
                            CircularProgressIndicator(
                              strokeWidth: 2.5,
                              color: primaryColor,
                            ),
                          ),
                          SizedBox(height: 12),
                          Text(
                            'Loading lessons...',
                            style: TextStyle(
                              color: darkColor,
                              fontSize: 13,
                            ),
                          ),
                        ],
                      ),
                    )

                  // -----------------------------------------
                  // LESSON ERROR
                  // -----------------------------------------

                  else if (hasLessonError)
                    Container(
                      width: double.infinity,
                      padding:
                      const EdgeInsets.all(18),
                      decoration: BoxDecoration(
                        color: cardColor,
                        borderRadius:
                        BorderRadius.circular(15),
                        border: Border.all(
                          color: borderColor,
                        ),
                      ),
                      child: Column(
                        children: [
                          const Icon(
                            Icons
                                .error_outline_rounded,
                            color: Color(0xFFB76550),
                            size: 30,
                          ),
                          const SizedBox(height: 8),
                          const Text(
                            'Unable to load lessons.',
                            textAlign:
                            TextAlign.center,
                            style: TextStyle(
                              color: darkColor,
                              fontSize: 14,
                              fontWeight:
                              FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 5),
                          Text(
                            'Please check your Firebase lesson data.',
                            textAlign:
                            TextAlign.center,
                            style: TextStyle(
                              color: darkColor
                                  .withOpacity(0.65),
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    )

                  // -----------------------------------------
                  // NO LESSONS
                  // -----------------------------------------

                  else if (lessons.isEmpty)
                      Container(
                        width: double.infinity,
                        padding:
                        const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: cardColor,
                          borderRadius:
                          BorderRadius.circular(15),
                          border: Border.all(
                            color: borderColor,
                          ),
                        ),
                        child: Column(
                          children: [
                            const Icon(
                              Icons
                                  .menu_book_outlined,
                              color: primaryColor,
                              size: 32,
                            ),
                            const SizedBox(height: 8),
                            const Text(
                              'No lessons added yet.',
                              style: TextStyle(
                                color: darkColor,
                                fontSize: 14,
                                fontWeight:
                                FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Lessons will appear here after the admin adds them.',
                              textAlign:
                              TextAlign.center,
                              style: TextStyle(
                                color: darkColor
                                    .withOpacity(0.65),
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      )

                    // -----------------------------------------
                    // FIREBASE LESSON LIST
                    // -----------------------------------------

                    else
                      ...List.generate(
                        lessons.length,
                            (index) {
                          final isLocked =
                          !_isEnrolled;

                          return GestureDetector(
                            onTap: () {
                              _openLesson(
                                lessons,
                                index,
                              );
                            },
                            child: Container(
                              margin:
                              const EdgeInsets.only(
                                bottom: 9,
                              ),
                              padding:
                              const EdgeInsets
                                  .symmetric(
                                horizontal: 13,
                                vertical: 13,
                              ),
                              decoration:
                              BoxDecoration(
                                color: cardColor,
                                borderRadius:
                                BorderRadius.circular(
                                  13,
                                ),
                                border: Border.all(
                                  color: borderColor,
                                ),
                              ),
                              child: Row(
                                children: [
                                  Container(
                                    height: 38,
                                    width: 38,
                                    decoration:
                                    BoxDecoration(
                                      color: fieldColor,
                                      borderRadius:
                                      BorderRadius
                                          .circular(
                                        10,
                                      ),
                                    ),
                                    child: Center(
                                      child: Text(
                                        '${index + 1}',
                                        style:
                                        const TextStyle(
                                          color:
                                          primaryColor,
                                          fontSize: 14,
                                          fontWeight:
                                          FontWeight.bold,
                                        ),
                                      ),
                                    ),
                                  ),

                                  const SizedBox(
                                    width: 12,
                                  ),

                                  Expanded(
                                    child: Text(
                                      lessons[index],
                                      maxLines: 2,
                                      overflow:
                                      TextOverflow
                                          .ellipsis,
                                      style:
                                      const TextStyle(
                                        color:
                                        darkColor,
                                        fontSize: 13,
                                        fontWeight:
                                        FontWeight.w600,
                                      ),
                                    ),
                                  ),

                                  Icon(
                                    isLocked
                                        ? Icons
                                        .lock_outline_rounded
                                        : Icons
                                        .arrow_forward_ios_rounded,
                                    color: isLocked
                                        ? darkColor
                                        .withOpacity(
                                      0.4,
                                    )
                                        : primaryColor,
                                    size: 17,
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                ],
              ),
            ),
          ),

          // -------------------------------------------------
          // BOTTOM ENROLLMENT BUTTON
          // -------------------------------------------------

          bottomNavigationBar: SafeArea(
            child: Container(
              padding:
              const EdgeInsets.fromLTRB(
                16,
                10,
                16,
                10,
              ),
              decoration:
              const BoxDecoration(
                color: cardColor,
                border: Border(
                  top: BorderSide(
                    color: borderColor,
                  ),
                ),
              ),
              child: SizedBox(
                height: 48,
                width: double.infinity,
                child: ElevatedButton(
                  onPressed:
                  _checkingEnrollment ||
                      _enrolling
                      ? null
                      : _isEnrolled
                      ? () {
                    if (lessons
                        .isNotEmpty) {
                      _openLesson(
                        lessons,
                        0,
                      );
                    } else {
                      ScaffoldMessenger
                          .of(context)
                          .showSnackBar(
                        const SnackBar(
                          content: Text(
                            'No lessons are available yet.',
                          ),
                          backgroundColor:
                          Color(
                            0xFFB76550,
                          ),
                        ),
                      );
                    }
                  }
                      : _enrollCourse,
                  style:
                  ElevatedButton.styleFrom(
                    backgroundColor:
                    primaryColor,
                    foregroundColor:
                    Colors.white,
                    disabledBackgroundColor:
                    accentColor
                        .withOpacity(0.5),
                    elevation: 0,
                    shape:
                    RoundedRectangleBorder(
                      borderRadius:
                      BorderRadius.circular(
                        12,
                      ),
                    ),
                  ),
                  child:
                  _checkingEnrollment ||
                      _enrolling
                      ? const SizedBox(
                    height: 22,
                    width: 22,
                    child:
                    CircularProgressIndicator(
                      strokeWidth: 2.5,
                      color:
                      Colors.white,
                    ),
                  )
                      : Text(
                    _isEnrolled
                        ? 'START LEARNING'
                        : 'ENROLL NOW',
                    style:
                    const TextStyle(
                      fontSize: 14,
                      fontWeight:
                      FontWeight.bold,
                      letterSpacing: 0.5,
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  // ---------------------------------------------------------
  // INFO CHIP
  // ---------------------------------------------------------

  Widget _infoChip(
      IconData icon,
      String text,
      ) {
    return Container(
      padding:
      const EdgeInsets.symmetric(
        horizontal: 9,
        vertical: 6,
      ),
      decoration: BoxDecoration(
        color: fieldColor,
        borderRadius:
        BorderRadius.circular(8),
        border: Border.all(
          color: borderColor,
        ),
      ),
      child: Row(
        mainAxisSize:
        MainAxisSize.min,
        children: [
          Icon(
            icon,
            color: primaryColor,
            size: 14,
          ),
          const SizedBox(width: 4),
          Text(
            text,
            style: const TextStyle(
              color: darkColor,
              fontSize: 11,
              fontWeight:
              FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  // ---------------------------------------------------------
  // WHAT YOU WILL LEARN POINT
  // ---------------------------------------------------------

  Widget _learnPoint(String text) {
    return Padding(
      padding:
      const EdgeInsets.only(
        bottom: 10,
      ),
      child: Row(
        crossAxisAlignment:
        CrossAxisAlignment.start,
        children: [
          const Icon(
            Icons.check_circle_rounded,
            color: successColor,
            size: 18,
          ),
          const SizedBox(width: 9),
          Expanded(
            child: Text(
              text,
              style: TextStyle(
                color: darkColor
                    .withOpacity(0.75),
                fontSize: 13,
              ),
            ),
          ),
        ],
      ),
    );
  }
}


// ---------------------------------------------------------
// JAVA INTRO VIDEO PLAYER
// This widget is shown only on Java course details.
// Video asset: assets/videos/java_intro.mp4
// ---------------------------------------------------------

class _JavaIntroVideo extends StatefulWidget {
  const _JavaIntroVideo();

  @override
  State<_JavaIntroVideo> createState() => _JavaIntroVideoState();
}

class _JavaIntroVideoState extends State<_JavaIntroVideo> {
  late final VideoPlayerController _controller;
  bool _videoError = false;

  static const Color _cardColor = Color(0xFFFFFDF8);
  static const Color _primaryColor = Color(0xFFA67C52);
  static const Color _darkColor = Color(0xFF5C4632);
  static const Color _borderColor = Color(0xFFDCCBB5);

  @override
  void initState() {
    super.initState();
    _controller = VideoPlayerController.asset(
      'assets/videos/java_intro.mp4',
    )
      ..initialize().then((_) {
        if (mounted) {
          setState(() {});
        }
      }).catchError((Object error) {
        if (mounted) {
          setState(() {
            _videoError = true;
          });
        }
      });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: _cardColor,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: _borderColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(
                Icons.play_circle_outline_rounded,
                color: _primaryColor,
                size: 23,
              ),
              SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Java Introduction Video',
                  style: TextStyle(
                    color: _darkColor,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              Text(
                '30 sec',
                style: TextStyle(
                  color: _primaryColor,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Center(
            child: ConstrainedBox(
              // Keeps the video a comfortable size on large screens,
              // while remaining responsive on mobile screens.
              constraints: const BoxConstraints(maxWidth: 560),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(11),
                child: AspectRatio(
                  aspectRatio: 16 / 9,
                  child: _videoError
                      ? const ColoredBox(
                    color: Color(0xFFFAF5EC),
                    child: Center(
                      child: Text(
                        'Video could not be loaded. Check assets/videos/java_intro.mp4.',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: _darkColor),
                      ),
                    ),
                  )
                      : _controller.value.isInitialized
                      ? Stack(
                    alignment: Alignment.center,
                    children: [
                      VideoPlayer(_controller),
                      IconButton(
                        onPressed: () {
                          setState(() {
                            if (_controller.value.isPlaying) {
                              _controller.pause();
                            } else {
                              _controller.play();
                            }
                          });
                        },
                        iconSize: 54,
                        color: Colors.white,
                        style: IconButton.styleFrom(
                          backgroundColor:
                          Colors.black.withOpacity(0.35),
                        ),
                        icon: Icon(
                          _controller.value.isPlaying
                              ? Icons.pause_circle_filled_rounded
                              : Icons.play_circle_fill_rounded,
                        ),
                      ),
                      Positioned(
                        left: 8,
                        right: 8,
                        bottom: 4,
                        child: VideoProgressIndicator(
                          _controller,
                          allowScrubbing: true,
                          colors: const VideoProgressColors(
                            playedColor: _primaryColor,
                            bufferedColor: Colors.white54,
                            backgroundColor: Colors.white30,
                          ),
                        ),
                      ),
                    ],
                  )
                      : const ColoredBox(
                    color: Color(0xFFFAF5EC),
                    child: Center(
                      child: CircularProgressIndicator(
                        color: _primaryColor,
                        strokeWidth: 2.5,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Watch a short introduction to Java before you start learning.',
            style: TextStyle(
              color: _darkColor,
              fontSize: 12,
              height: 1.4,
            ),
          ),
        ],
      ),
    );
  }
}


class _FlutterIntroVideo extends StatefulWidget {
  const _FlutterIntroVideo();

  @override
  State<_FlutterIntroVideo> createState() => _FlutterIntroVideoState();
}

class _FlutterIntroVideoState extends State<_FlutterIntroVideo> {
  late final VideoPlayerController _controller;
  bool _videoError = false;

  static const Color _cardColor = Color(0xFFFFFDF8);
  static const Color _primaryColor = Color(0xFFA67C52);
  static const Color _darkColor = Color(0xFF5C4632);
  static const Color _borderColor = Color(0xFFDCCBB5);

  @override
  void initState() {
    super.initState();
    _controller = VideoPlayerController.asset(
      'assets/videos/flutter_intro.mp4',
    )
      ..initialize().then((_) {
        if (mounted) {
          setState(() {});
        }
      }).catchError((Object error) {
        if (mounted) {
          setState(() {
            _videoError = true;
          });
        }
      });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: _cardColor,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: _borderColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(
                Icons.play_circle_outline_rounded,
                color: _primaryColor,
                size: 23,
              ),
              SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Flutter Introduction Video',
                  style: TextStyle(
                    color: _darkColor,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              Text(
                '30 sec',
                style: TextStyle(
                  color: _primaryColor,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Center(
            child: ConstrainedBox(
              // Keeps the video a comfortable size on large screens,
              // while remaining responsive on mobile screens.
              constraints: const BoxConstraints(maxWidth: 560),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(11),
                child: AspectRatio(
                  aspectRatio: 16 / 9,
                  child: _videoError
                      ? const ColoredBox(
                    color: Color(0xFFFAF5EC),
                    child: Center(
                      child: Text(
                        'Video could not be loaded. Check assets/videos/flutter_intro.mp4.',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: _darkColor),
                      ),
                    ),
                  )
                      : _controller.value.isInitialized
                      ? Stack(
                    alignment: Alignment.center,
                    children: [
                      VideoPlayer(_controller),
                      IconButton(
                        onPressed: () {
                          setState(() {
                            if (_controller.value.isPlaying) {
                              _controller.pause();
                            } else {
                              _controller.play();
                            }
                          });
                        },
                        iconSize: 54,
                        color: Colors.white,
                        style: IconButton.styleFrom(
                          backgroundColor:
                          Colors.black.withOpacity(0.35),
                        ),
                        icon: Icon(
                          _controller.value.isPlaying
                              ? Icons.pause_circle_filled_rounded
                              : Icons.play_circle_fill_rounded,
                        ),
                      ),
                      Positioned(
                        left: 8,
                        right: 8,
                        bottom: 4,
                        child: VideoProgressIndicator(
                          _controller,
                          allowScrubbing: true,
                          colors: const VideoProgressColors(
                            playedColor: _primaryColor,
                            bufferedColor: Colors.white54,
                            backgroundColor: Colors.white30,
                          ),
                        ),
                      ),
                    ],
                  )
                      : const ColoredBox(
                    color: Color(0xFFFAF5EC),
                    child: Center(
                      child: CircularProgressIndicator(
                        color: _primaryColor,
                        strokeWidth: 2.5,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Watch a short introduction to Flutter before you start learning.',
            style: TextStyle(
              color: _darkColor,
              fontSize: 12,
              height: 1.4,
            ),
          ),
        ],
      ),
    );
  }
}
