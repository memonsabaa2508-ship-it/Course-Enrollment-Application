import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import '../screens/login_screen.dart';
import '../services/storage_service.dart';

class AdminDashboardScreen extends StatefulWidget {
  const AdminDashboardScreen({super.key});

  @override
  State<AdminDashboardScreen> createState() =>
      _AdminDashboardScreenState();
}

class _AdminDashboardScreenState
    extends State<AdminDashboardScreen> {
  final FirebaseFirestore _firestore =
      FirebaseFirestore.instance;

  final TextEditingController _searchController =
  TextEditingController();

  String _searchText = '';

  // ============================================================
  // COLORS
  // ============================================================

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

  static const Color lightBrown =
  Color(0xFFE9D9C2);

  static const Color greyColor =
  Color(0xFF8D877F);

  static const Color accentColor =
  Color(0xFFC19A6B);

  // ============================================================
  // INIT
  // ============================================================

  @override
  void initState() {
    super.initState();

    // Search text ko listen karenge.
    // Isme setState nahi hai, isliye typing ke waqt
    // TextField ka focus/cursor nahi hatega.
    _searchController.addListener(_onSearchChanged);
  }

  void _onSearchChanged() {
    _searchText = _searchController.text;
  }

  // ============================================================
  // DISPOSE
  // ============================================================

  @override
  void dispose() {
    _searchController.removeListener(_onSearchChanged);
    _searchController.dispose();
    super.dispose();
  }

  // ============================================================
  // LOGOUT
  // ============================================================

  Future<void> _logout() async {
    final bool? shouldLogout = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: cardColor,
          insetPadding: const EdgeInsets.symmetric(horizontal: 32),
          contentPadding: const EdgeInsets.fromLTRB(22, 8, 22, 4),
          titlePadding: const EdgeInsets.fromLTRB(22, 18, 22, 6),
          actionsPadding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
            side: const BorderSide(color: borderColor),
          ),
          title: const Row(
            children: [
              Icon(Icons.logout_rounded, color: primaryColor, size: 22),
              SizedBox(width: 9),
              Expanded(
                child: Text(
                  'Confirm Logout',
                  style: TextStyle(
                    color: darkColor,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          content: const Text(
            'Are you sure you want to logout?',
            style: TextStyle(color: greyColor, fontSize: 13, height: 1.3),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              style: TextButton.styleFrom(foregroundColor: greyColor),
              child: const Text('CANCEL'),
            ),
            ElevatedButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              style: ElevatedButton.styleFrom(
                backgroundColor: primaryColor,
                foregroundColor: Colors.white,
                elevation: 0,
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 9),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              child: const Text(
                'YES, LOGOUT',
                style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
              ),
            ),
          ],
        );
      },
    );

    if (shouldLogout != true || !mounted) return;

    await StorageService.setAdminLoggedIn(false);
    if (!mounted) return;

    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(
        builder: (context) => const LoginScreen(),
      ),
          (route) => false,
    );
  }

  // ============================================================
  // SEARCH
  // ============================================================

  bool _matchesSearch(
      DocumentSnapshot<Map<String, dynamic>> document,
      ) {
    if (_searchText.trim().isEmpty) {
      return true;
    }

    final data = document.data() ?? {};

    final searchText = _searchText
        .trim()
        .toLowerCase()
        .replaceAll(RegExp(r'\s+'), ' ');

    final title =
    (data['title'] ?? '').toString().toLowerCase();

    final description =
    (data['description'] ?? '').toString().toLowerCase();

    final category =
    (data['category'] ?? '').toString().toLowerCase();

    final level =
    (data['level'] ?? '').toString().toLowerCase();

    final duration =
    (data['duration'] ?? '').toString().toLowerCase();

    final lessons =
    (data['lessons'] ?? '').toString().toLowerCase();

    final price =
    (data['price'] ?? '').toString().toLowerCase();

    return title.contains(searchText) ||
        description.contains(searchText) ||
        category.contains(searchText) ||
        level.contains(searchText) ||
        duration.contains(searchText) ||
        lessons.contains(searchText) ||
        price.contains(searchText);
  }

  // ============================================================
  // ADD / EDIT COURSE
  // ============================================================

  void _showCourseDialog({
    DocumentSnapshot<Map<String, dynamic>>? document,
  }) {
    final data = document?.data();

    final titleController = TextEditingController(
      text: data?['title'] ?? '',
    );

    final descriptionController = TextEditingController(
      text: data?['description'] ?? '',
    );

    final categoryController = TextEditingController(
      text: data?['category'] ?? '',
    );

    final levelController = TextEditingController(
      text: data?['level'] ?? '',
    );

    final durationController = TextEditingController(
      text: data?['duration'] ?? '',
    );

    final lessonsController = TextEditingController(
      text: data?['lessons']?.toString() ?? '',
    );

    final priceController = TextEditingController(
      text: data?['price']?.toString() ?? '',
    );

    final formKey = GlobalKey<FormState>();

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        bool isSaving = false;

        return StatefulBuilder(
          builder: (context, setDialogState) {
            return Dialog(
              backgroundColor: cardColor,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(24),
              ),
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  maxWidth: 520,
                ),
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(26),
                  child: Form(
                    key: formKey,
                    child: Column(
                      crossAxisAlignment:
                      CrossAxisAlignment.stretch,
                      children: [
                        Row(
                          children: [
                            Container(
                              width: 46,
                              height: 46,
                              decoration: BoxDecoration(
                                color: lightBrown,
                                borderRadius:
                                BorderRadius.circular(14),
                              ),
                              child: const Icon(
                                Icons.menu_book_rounded,
                                color: primaryColor,
                                size: 25,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                document == null
                                    ? 'Add New Course'
                                    : 'Edit Course',
                                style: const TextStyle(
                                  fontSize: 21,
                                  fontWeight: FontWeight.bold,
                                  color: darkColor,
                                ),
                              ),
                            ),
                            IconButton(
                              onPressed: isSaving
                                  ? null
                                  : () {
                                Navigator.pop(
                                  dialogContext,
                                );
                              },
                              icon: const Icon(
                                Icons.close_rounded,
                                color: greyColor,
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 24),

                        _fieldLabel('Course Title'),
                        const SizedBox(height: 8),
                        _textField(
                          controller: titleController,
                          hint: 'Enter course title',
                          icon: Icons.title_rounded,
                          validator: (value) {
                            if (value == null ||
                                value.trim().isEmpty) {
                              return 'Please enter course title';
                            }
                            return null;
                          },
                        ),

                        const SizedBox(height: 17),

                        _fieldLabel('Description'),
                        const SizedBox(height: 8),
                        TextFormField(
                          controller: descriptionController,
                          maxLines: 4,
                          decoration: _inputDecoration(
                            hintText:
                            'Enter course description',
                            icon:
                            Icons.description_outlined,
                            alignIconTop: true,
                          ),
                          validator: (value) {
                            if (value == null ||
                                value.trim().isEmpty) {
                              return 'Please enter description';
                            }
                            return null;
                          },
                        ),

                        const SizedBox(height: 17),

                        _fieldLabel('Category'),
                        const SizedBox(height: 8),
                        _textField(
                          controller: categoryController,
                          hint: 'Example: Programming',
                          icon: Icons.category_outlined,
                          validator: (value) {
                            if (value == null ||
                                value.trim().isEmpty) {
                              return 'Please enter category';
                            }
                            return null;
                          },
                        ),

                        const SizedBox(height: 17),

                        _fieldLabel('Level'),
                        const SizedBox(height: 8),
                        _textField(
                          controller: levelController,
                          hint: 'Example: Beginner',
                          icon:
                          Icons.signal_cellular_alt_rounded,
                          validator: (value) {
                            if (value == null ||
                                value.trim().isEmpty) {
                              return 'Please enter level';
                            }
                            return null;
                          },
                        ),

                        const SizedBox(height: 17),

                        _fieldLabel('Duration'),
                        const SizedBox(height: 8),
                        _textField(
                          controller: durationController,
                          hint: 'Example: 8 Weeks',
                          icon: Icons.schedule_outlined,
                          validator: (value) {
                            if (value == null ||
                                value.trim().isEmpty) {
                              return 'Please enter duration';
                            }
                            return null;
                          },
                        ),

                        const SizedBox(height: 17),

                        _fieldLabel('Number of Lessons'),
                        const SizedBox(height: 8),
                        _textField(
                          controller: lessonsController,
                          hint: 'Example: 20',
                          icon: Icons.play_lesson_outlined,
                          keyboardType: TextInputType.number,
                          validator: (value) {
                            if (value == null ||
                                value.trim().isEmpty) {
                              return 'Please enter number of lessons';
                            }

                            final number =
                            int.tryParse(value.trim());

                            if (number == null) {
                              return 'Please enter a valid number';
                            }

                            if (number <= 0) {
                              return 'Lessons must be greater than 0';
                            }

                            return null;
                          },
                        ),

                        const SizedBox(height: 17),

                        _fieldLabel('Course Price'),
                        const SizedBox(height: 8),
                        _textField(
                          controller: priceController,
                          hint: 'Example: 999',
                          icon:
                          Icons.currency_rupee_rounded,
                          keyboardType:
                          const TextInputType.numberWithOptions(
                            decimal: true,
                          ),
                          validator: (value) {
                            if (value == null ||
                                value.trim().isEmpty) {
                              return 'Please enter course price';
                            }

                            final number =
                            double.tryParse(value.trim());

                            if (number == null) {
                              return 'Please enter a valid price';
                            }

                            if (number < 0) {
                              return 'Price cannot be negative';
                            }

                            return null;
                          },
                        ),

                        const SizedBox(height: 25),

                        SizedBox(
                          height: 52,
                          child: ElevatedButton(
                            onPressed: isSaving
                                ? null
                                : () async {
                              if (!formKey
                                  .currentState!
                                  .validate()) {
                                return;
                              }

                              setDialogState(() {
                                isSaving = true;
                              });

                              try {
                                final Map<String, dynamic>
                                courseData = {
                                  'title':
                                  titleController.text
                                      .trim(),
                                  'description':
                                  descriptionController
                                      .text
                                      .trim(),
                                  'category':
                                  categoryController.text
                                      .trim(),
                                  'level':
                                  levelController.text
                                      .trim(),
                                  'duration':
                                  durationController.text
                                      .trim(),
                                  'lessons': int.parse(
                                    lessonsController.text
                                        .trim(),
                                  ),
                                  'price': double.parse(
                                    priceController.text
                                        .trim(),
                                  ),
                                  'updatedAt':
                                  FieldValue
                                      .serverTimestamp(),
                                };

                                if (document == null) {
                                  courseData['createdAt'] =
                                      FieldValue
                                          .serverTimestamp();

                                  await _firestore
                                      .collection('courses')
                                      .add(courseData);
                                } else {
                                  await _firestore
                                      .collection('courses')
                                      .doc(document.id)
                                      .update(courseData);
                                }

                                if (!dialogContext
                                    .mounted) {
                                  return;
                                }

                                Navigator.pop(
                                  dialogContext,
                                );

                                if (!mounted) return;

                                ScaffoldMessenger.of(
                                  this.context,
                                ).showSnackBar(
                                  SnackBar(
                                    content: Text(
                                      document == null
                                          ? 'Course added successfully'
                                          : 'Course updated successfully',
                                      style:
                                      const TextStyle(
                                        fontWeight:
                                        FontWeight.w600,
                                      ),
                                    ),
                                    backgroundColor:
                                    primaryColor,
                                    behavior:
                                    SnackBarBehavior
                                        .floating,
                                    shape:
                                    RoundedRectangleBorder(
                                      borderRadius:
                                      BorderRadius.circular(
                                        12,
                                      ),
                                    ),
                                  ),
                                );
                              } catch (e) {
                                if (!dialogContext
                                    .mounted) {
                                  return;
                                }

                                setDialogState(() {
                                  isSaving = false;
                                });

                                ScaffoldMessenger.of(
                                  dialogContext,
                                ).showSnackBar(
                                  SnackBar(
                                    content: Text(
                                      'Something went wrong: $e',
                                    ),
                                    backgroundColor:
                                    const Color(
                                      0xFF8D5F4A,
                                    ),
                                    behavior:
                                    SnackBarBehavior
                                        .floating,
                                  ),
                                );
                              }
                            },
                            style:
                            ElevatedButton.styleFrom(
                              backgroundColor: primaryColor,
                              disabledBackgroundColor:
                              primaryColor.withOpacity(0.5),
                              foregroundColor: Colors.white,
                              elevation: 0,
                              shape:
                              RoundedRectangleBorder(
                                borderRadius:
                                BorderRadius.circular(14),
                              ),
                            ),
                            child: isSaving
                                ? const SizedBox(
                              width: 22,
                              height: 22,
                              child:
                              CircularProgressIndicator(
                                strokeWidth: 2.5,
                                valueColor:
                                AlwaysStoppedAnimation<
                                    Color>(
                                  Colors.white,
                                ),
                              ),
                            )
                                : Text(
                              document == null
                                  ? 'ADD COURSE'
                                  : 'UPDATE COURSE',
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
                      ],
                    ),
                  ),
                ),
              ),
            );
          },
        );
      },
    ).whenComplete(() {
      titleController.dispose();
      descriptionController.dispose();
      categoryController.dispose();
      levelController.dispose();
      durationController.dispose();
      lessonsController.dispose();
      priceController.dispose();
    });
  }

  // ============================================================
  // DELETE COURSE
  // ============================================================

  Future<void> _deleteCourse(
      DocumentSnapshot<Map<String, dynamic>> document,
      ) async {
    final data = document.data();

    final shouldDelete = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: cardColor,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          title: const Text(
            'Delete Course?',
            style: TextStyle(
              color: darkColor,
              fontWeight: FontWeight.bold,
            ),
          ),
          content: Text(
            'Are you sure you want to delete '
                '"${data?['title'] ?? 'this course'}"?',
            style: const TextStyle(
              color: greyColor,
              height: 1.4,
            ),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext, false);
              },
              child: const Text(
                'CANCEL',
                style: TextStyle(
                  color: greyColor,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(dialogContext, true);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor:
                const Color(0xFF8D5F4A),
                foregroundColor: Colors.white,
                elevation: 0,
              ),
              child: const Text(
                'DELETE',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        );
      },
    );

    if (shouldDelete != true) {
      return;
    }

    try {
      await _firestore
          .collection('courses')
          .doc(document.id)
          .delete();

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Course deleted successfully',
            style: TextStyle(
              fontWeight: FontWeight.w600,
            ),
          ),
          backgroundColor: Color(0xFF8D5F4A),
          behavior: SnackBarBehavior.floating,
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Delete failed: $e',
          ),
          backgroundColor:
          const Color(0xFF8D5F4A),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  // ============================================================
  // MANAGE LESSONS
  // ============================================================

  void _showManageLessonsDialog(
      DocumentSnapshot<Map<String, dynamic>> courseDocument,
      ) {
    final courseData =
        courseDocument.data() ?? {};

    final courseId =
        courseDocument.id;

    final courseName =
        courseData['title']?.toString() ??
            'Course';

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        return Dialog(
          backgroundColor: cardColor,
          shape: RoundedRectangleBorder(
            borderRadius:
            BorderRadius.circular(24),
          ),
          child: ConstrainedBox(
            constraints:
            const BoxConstraints(
              maxWidth: 600,
              maxHeight: 680,
            ),
            child: Column(
              children: [
                Padding(
                  padding:
                  const EdgeInsets.fromLTRB(
                    22,
                    20,
                    12,
                    16,
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 46,
                        height: 46,
                        decoration:
                        BoxDecoration(
                          color: lightBrown,
                          borderRadius:
                          BorderRadius.circular(
                            14,
                          ),
                        ),
                        child: const Icon(
                          Icons
                              .play_lesson_outlined,
                          color: primaryColor,
                          size: 25,
                        ),
                      ),
                      const SizedBox(
                        width: 12,
                      ),
                      Expanded(
                        child: Column(
                          crossAxisAlignment:
                          CrossAxisAlignment
                              .start,
                          children: [
                            const Text(
                              'Manage Lessons',
                              style:
                              TextStyle(
                                fontSize: 20,
                                fontWeight:
                                FontWeight
                                    .bold,
                                color: darkColor,
                              ),
                            ),
                            const SizedBox(
                              height: 3,
                            ),
                            Text(
                              courseName,
                              maxLines: 1,
                              overflow:
                              TextOverflow
                                  .ellipsis,
                              style:
                              const TextStyle(
                                fontSize: 12,
                                color:
                                greyColor,
                              ),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        onPressed: () {
                          Navigator.pop(
                            dialogContext,
                          );
                        },
                        icon: const Icon(
                          Icons.close_rounded,
                          color: greyColor,
                        ),
                      ),
                    ],
                  ),
                ),

                const Divider(
                  height: 1,
                  color: borderColor,
                ),

                Expanded(
                  child: StreamBuilder<
                      QuerySnapshot<
                          Map<String, dynamic>>>(
                    stream: _firestore
                        .collection('lessons')
                        .where(
                      'courseId',
                      isEqualTo: courseId,
                    )
                        .snapshots(),
                    builder:
                        (context, snapshot) {
                      if (snapshot.hasError) {
                        return Center(
                          child: Padding(
                            padding:
                            const EdgeInsets
                                .all(24),
                            child: Text(
                              'Something went wrong:\n${snapshot.error}',
                              textAlign:
                              TextAlign.center,
                              style:
                              const TextStyle(
                                color:
                                greyColor,
                                fontSize: 12,
                              ),
                            ),
                          ),
                        );
                      }

                      if (snapshot.connectionState ==
                          ConnectionState.waiting) {
                        return const Center(
                          child:
                          CircularProgressIndicator(
                            color: primaryColor,
                          ),
                        );
                      }

                      final lessons =
                          snapshot.data?.docs ?? [];

                      lessons.sort(
                            (a, b) {
                          final aNumber =
                              int.tryParse(
                                a.data()[
                                'lessonNumber']
                                    ?.toString() ??
                                    '0',
                              ) ??
                                  0;

                          final bNumber =
                              int.tryParse(
                                b.data()[
                                'lessonNumber']
                                    ?.toString() ??
                                    '0',
                              ) ??
                                  0;

                          return aNumber
                              .compareTo(bNumber);
                        },
                      );

                      if (lessons.isEmpty) {
                        return _emptyLessonsState(
                          onAdd: () {
                            _showLessonDialog(
                              courseId: courseId,
                              courseName: courseName,
                            );
                          },
                        );
                      }

                      return ListView.separated(
                        padding:
                        const EdgeInsets.all(
                          16,
                        ),
                        itemCount: lessons.length,
                        separatorBuilder:
                            (context, index) =>
                        const SizedBox(
                          height: 8,
                        ),
                        itemBuilder:
                            (context, index) {
                          final lesson =
                          lessons[index];

                          final data =
                          lesson.data();

                          final number =
                              data['lessonNumber']
                                  ?.toString() ??
                                  '${index + 1}';

                          final title =
                              data['title']
                                  ?.toString() ??
                                  'Untitled Lesson';

                          return Container(
                            padding:
                            const EdgeInsets.all(
                              13,
                            ),
                            decoration:
                            BoxDecoration(
                              color: fieldColor,
                              borderRadius:
                              BorderRadius
                                  .circular(
                                13,
                              ),
                              border:
                              Border.all(
                                color:
                                borderColor,
                              ),
                            ),
                            child: Row(
                              children: [
                                Container(
                                  width: 38,
                                  height: 38,
                                  decoration:
                                  BoxDecoration(
                                    color:
                                    lightBrown,
                                    borderRadius:
                                    BorderRadius
                                        .circular(
                                      10,
                                    ),
                                  ),
                                  child: Center(
                                    child: Text(
                                      number,
                                      style:
                                      const TextStyle(
                                        fontSize: 13,
                                        fontWeight:
                                        FontWeight
                                            .bold,
                                        color:
                                        primaryColor,
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(
                                  width: 11,
                                ),
                                Expanded(
                                  child: Text(
                                    title,
                                    maxLines: 2,
                                    overflow:
                                    TextOverflow
                                        .ellipsis,
                                    style:
                                    const TextStyle(
                                      fontSize: 13,
                                      fontWeight:
                                      FontWeight
                                          .w600,
                                      color:
                                      darkColor,
                                    ),
                                  ),
                                ),
                                IconButton(
                                  tooltip:
                                  'Edit Lesson',
                                  onPressed: () {
                                    _showLessonDialog(
                                      courseId:
                                      courseId,
                                      courseName:
                                      courseName,
                                      document:
                                      lesson,
                                    );
                                  },
                                  icon:
                                  const Icon(
                                    Icons
                                        .edit_outlined,
                                    color:
                                    primaryColor,
                                    size: 20,
                                  ),
                                ),
                                IconButton(
                                  tooltip:
                                  'Delete Lesson',
                                  onPressed: () {
                                    _deleteLesson(
                                      lesson,
                                    );
                                  },
                                  icon:
                                  const Icon(
                                    Icons
                                        .delete_outline_rounded,
                                    color: Color(
                                      0xFF8D5F4A,
                                    ),
                                    size: 20,
                                  ),
                                ),
                              ],
                            ),
                          );
                        },
                      );
                    },
                  ),
                ),

                Container(
                  padding:
                  const EdgeInsets.fromLTRB(
                    16,
                    10,
                    16,
                    16,
                  ),
                  decoration:
                  const BoxDecoration(
                    color: cardColor,
                  ),
                  child: SizedBox(
                    width: double.infinity,
                    height: 48,
                    child:
                    ElevatedButton.icon(
                      onPressed: () {
                        _showLessonDialog(
                          courseId: courseId,
                          courseName: courseName,
                        );
                      },
                      icon: const Icon(
                        Icons.add_rounded,
                        size: 20,
                      ),
                      label: const Text(
                        'ADD NEW LESSON',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight:
                          FontWeight.bold,
                          letterSpacing: 0.4,
                        ),
                      ),
                      style:
                      ElevatedButton.styleFrom(
                        backgroundColor:
                        primaryColor,
                        foregroundColor:
                        Colors.white,
                        elevation: 0,
                        shape:
                        RoundedRectangleBorder(
                          borderRadius:
                          BorderRadius.circular(
                            13,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  // ============================================================
  // EMPTY LESSON STATE
  // ============================================================

  Widget _emptyLessonsState({
    required VoidCallback onAdd,
  }) {
    return Center(
      child: Padding(
        padding:
        const EdgeInsets.all(30),
        child: Column(
          mainAxisSize:
          MainAxisSize.min,
          children: [
            Container(
              width: 65,
              height: 65,
              decoration:
              const BoxDecoration(
                color: lightBrown,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.menu_book_outlined,
                color: primaryColor,
                size: 32,
              ),
            ),
            const SizedBox(height: 14),
            const Text(
              'No lessons added yet',
              style: TextStyle(
                fontSize: 16,
                fontWeight:
                FontWeight.bold,
                color: darkColor,
              ),
            ),
            const SizedBox(height: 6),
            const Text(
              'Add your first lesson for this course.',
              textAlign:
              TextAlign.center,
              style: TextStyle(
                fontSize: 12,
                color: greyColor,
              ),
            ),
            const SizedBox(height: 18),
            ElevatedButton.icon(
              onPressed: onAdd,
              icon: const Icon(
                Icons.add_rounded,
                size: 18,
              ),
              label:
              const Text('ADD LESSON'),
              style:
              ElevatedButton.styleFrom(
                backgroundColor:
                primaryColor,
                foregroundColor:
                Colors.white,
                elevation: 0,
                shape:
                RoundedRectangleBorder(
                  borderRadius:
                  BorderRadius.circular(
                    11,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ============================================================
  // ADD / EDIT LESSON
  // ============================================================

  void _showLessonDialog({
    required String courseId,
    required String courseName,
    DocumentSnapshot<Map<String, dynamic>>?
    document,
  }) {
    final data = document?.data();

    final lessonNumberController =
    TextEditingController(
      text: data?['lessonNumber']
          ?.toString() ??
          '',
    );

    final titleController =
    TextEditingController(
      text:
      data?['title']?.toString() ?? '',
    );

    final theoryController =
    TextEditingController(
      text:
      data?['theory']?.toString() ?? '',
    );

    final pointsController =
    TextEditingController(
      text: _pointsToText(
        data?['points'],
      ),
    );

    final exampleController =
    TextEditingController(
      text:
      data?['example']?.toString() ??
          '',
    );

    final formKey =
    GlobalKey<FormState>();

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        bool isSaving = false;

        return StatefulBuilder(
          builder:
              (context, setDialogState) {
            return Dialog(
              backgroundColor: cardColor,
              shape:
              RoundedRectangleBorder(
                borderRadius:
                BorderRadius.circular(
                  24,
                ),
              ),
              child: ConstrainedBox(
                constraints:
                const BoxConstraints(
                  maxWidth: 560,
                ),
                child:
                SingleChildScrollView(
                  padding:
                  const EdgeInsets.all(
                    26,
                  ),
                  child: Form(
                    key: formKey,
                    child: Column(
                      crossAxisAlignment:
                      CrossAxisAlignment
                          .stretch,
                      children: [
                        Row(
                          children: [
                            Container(
                              width: 46,
                              height: 46,
                              decoration:
                              BoxDecoration(
                                color:
                                lightBrown,
                                borderRadius:
                                BorderRadius
                                    .circular(
                                  14,
                                ),
                              ),
                              child:
                              const Icon(
                                Icons
                                    .play_lesson_outlined,
                                color:
                                primaryColor,
                                size: 25,
                              ),
                            ),
                            const SizedBox(
                              width: 12,
                            ),
                            Expanded(
                              child:
                              Column(
                                crossAxisAlignment:
                                CrossAxisAlignment
                                    .start,
                                children: [
                                  Text(
                                    document ==
                                        null
                                        ? 'Add New Lesson'
                                        : 'Edit Lesson',
                                    style:
                                    const TextStyle(
                                      fontSize:
                                      21,
                                      fontWeight:
                                      FontWeight
                                          .bold,
                                      color:
                                      darkColor,
                                    ),
                                  ),
                                  const SizedBox(
                                    height: 3,
                                  ),
                                  Text(
                                    courseName,
                                    maxLines:
                                    1,
                                    overflow:
                                    TextOverflow
                                        .ellipsis,
                                    style:
                                    const TextStyle(
                                      fontSize:
                                      11,
                                      color:
                                      greyColor,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            IconButton(
                              onPressed:
                              isSaving
                                  ? null
                                  : () {
                                Navigator
                                    .pop(
                                  dialogContext,
                                );
                              },
                              icon:
                              const Icon(
                                Icons
                                    .close_rounded,
                                color:
                                greyColor,
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(
                          height: 22,
                        ),

                        _fieldLabel(
                          'Lesson Number',
                        ),
                        const SizedBox(
                          height: 8,
                        ),
                        _textField(
                          controller:
                          lessonNumberController,
                          hint:
                          'Example: 1',
                          icon: Icons
                              .format_list_numbered_rounded,
                          keyboardType:
                          TextInputType
                              .number,
                          validator:
                              (value) {
                            if (value ==
                                null ||
                                value
                                    .trim()
                                    .isEmpty) {
                              return 'Please enter lesson number';
                            }

                            final number =
                            int.tryParse(
                              value.trim(),
                            );

                            if (number ==
                                null ||
                                number <= 0) {
                              return 'Enter a valid lesson number';
                            }

                            return null;
                          },
                        ),

                        const SizedBox(
                          height: 16,
                        ),

                        _fieldLabel(
                          'Lesson Title',
                        ),
                        const SizedBox(
                          height: 8,
                        ),
                        _textField(
                          controller:
                          titleController,
                          hint:
                          'Example: Introduction to Java',
                          icon: Icons
                              .title_rounded,
                          validator:
                              (value) {
                            if (value ==
                                null ||
                                value
                                    .trim()
                                    .isEmpty) {
                              return 'Please enter lesson title';
                            }

                            return null;
                          },
                        ),

                        const SizedBox(
                          height: 16,
                        ),

                        _fieldLabel(
                          'Theory',
                        ),
                        const SizedBox(
                          height: 8,
                        ),
                        TextFormField(
                          controller:
                          theoryController,
                          maxLines: 6,
                          decoration:
                          _inputDecoration(
                            hintText:
                            'Enter lesson theory...',
                            icon: Icons
                                .menu_book_outlined,
                            alignIconTop:
                            true,
                          ),
                          validator:
                              (value) {
                            if (value ==
                                null ||
                                value
                                    .trim()
                                    .isEmpty) {
                              return 'Please enter lesson theory';
                            }

                            return null;
                          },
                        ),

                        const SizedBox(
                          height: 16,
                        ),

                        _fieldLabel(
                          'Learning Points',
                        ),
                        const SizedBox(
                          height: 8,
                        ),
                        TextFormField(
                          controller:
                          pointsController,
                          maxLines: 5,
                          decoration:
                          _inputDecoration(
                            hintText:
                            'Enter one point per line',
                            icon: Icons
                                .checklist_rounded,
                            alignIconTop:
                            true,
                          ),
                          validator:
                              (value) {
                            if (value ==
                                null ||
                                value
                                    .trim()
                                    .isEmpty) {
                              return 'Please enter learning points';
                            }

                            return null;
                          },
                        ),

                        const SizedBox(
                          height: 16,
                        ),

                        _fieldLabel(
                          'Example',
                        ),
                        const SizedBox(
                          height: 8,
                        ),
                        TextFormField(
                          controller:
                          exampleController,
                          maxLines: 5,
                          decoration:
                          _inputDecoration(
                            hintText:
                            'Enter lesson example...',
                            icon: Icons
                                .code_rounded,
                            alignIconTop:
                            true,
                          ),
                          validator:
                              (value) {
                            if (value ==
                                null ||
                                value
                                    .trim()
                                    .isEmpty) {
                              return 'Please enter example';
                            }

                            return null;
                          },
                        ),

                        const SizedBox(
                          height: 24,
                        ),

                        SizedBox(
                          height: 52,
                          child:
                          ElevatedButton(
                            onPressed:
                            isSaving
                                ? null
                                : () async {
                              if (!formKey
                                  .currentState!
                                  .validate()) {
                                return;
                              }

                              setDialogState(
                                    () {
                                  isSaving =
                                  true;
                                },
                              );

                              try {
                                final points =
                                pointsController
                                    .text
                                    .trim()
                                    .split(
                                  '\n',
                                )
                                    .map(
                                      (item) =>
                                      item.trim(),
                                )
                                    .where(
                                      (item) =>
                                  item.isNotEmpty,
                                )
                                    .toList();

                                final lessonData =
                                <String,
                                    dynamic>{
                                  'courseId':
                                  courseId,
                                  'courseName':
                                  courseName,
                                  'lessonNumber':
                                  int.parse(
                                    lessonNumberController
                                        .text
                                        .trim(),
                                  ),
                                  'title':
                                  titleController
                                      .text
                                      .trim(),
                                  'theory':
                                  theoryController
                                      .text
                                      .trim(),
                                  'points':
                                  points,
                                  'example':
                                  exampleController
                                      .text
                                      .trim(),
                                  'updatedAt':
                                  FieldValue
                                      .serverTimestamp(),
                                };

                                if (document ==
                                    null) {
                                  lessonData[
                                  'createdAt'] =
                                      FieldValue
                                          .serverTimestamp();

                                  await _firestore
                                      .collection(
                                    'lessons',
                                  )
                                      .add(
                                    lessonData,
                                  );
                                } else {
                                  await _firestore
                                      .collection(
                                    'lessons',
                                  )
                                      .doc(
                                    document.id,
                                  )
                                      .update(
                                    lessonData,
                                  );
                                }

                                if (!dialogContext
                                    .mounted) {
                                  return;
                                }

                                Navigator.pop(
                                  dialogContext,
                                );

                                if (!mounted) {
                                  return;
                                }

                                ScaffoldMessenger
                                    .of(
                                  this.context,
                                )
                                    .showSnackBar(
                                  SnackBar(
                                    content:
                                    Text(
                                      document ==
                                          null
                                          ? 'Lesson added successfully'
                                          : 'Lesson updated successfully',
                                      style:
                                      const TextStyle(
                                        fontWeight:
                                        FontWeight.w600,
                                      ),
                                    ),
                                    backgroundColor:
                                    primaryColor,
                                    behavior:
                                    SnackBarBehavior
                                        .floating,
                                    shape:
                                    RoundedRectangleBorder(
                                      borderRadius:
                                      BorderRadius.circular(
                                        12,
                                      ),
                                    ),
                                  ),
                                );
                              } catch (e) {
                                if (!dialogContext
                                    .mounted) {
                                  return;
                                }

                                setDialogState(
                                      () {
                                    isSaving =
                                    false;
                                  },
                                );

                                ScaffoldMessenger
                                    .of(
                                  dialogContext,
                                )
                                    .showSnackBar(
                                  SnackBar(
                                    content:
                                    Text(
                                      'Something went wrong: $e',
                                    ),
                                    backgroundColor:
                                    const Color(
                                      0xFF8D5F4A,
                                    ),
                                    behavior:
                                    SnackBarBehavior
                                        .floating,
                                  ),
                                );
                              }
                            },
                            style:
                            ElevatedButton
                                .styleFrom(
                              backgroundColor:
                              primaryColor,
                              disabledBackgroundColor:
                              primaryColor
                                  .withOpacity(
                                0.5,
                              ),
                              foregroundColor:
                              Colors.white,
                              elevation: 0,
                              shape:
                              RoundedRectangleBorder(
                                borderRadius:
                                BorderRadius
                                    .circular(
                                  14,
                                ),
                              ),
                            ),
                            child: isSaving
                                ? const SizedBox(
                              width: 22,
                              height: 22,
                              child:
                              CircularProgressIndicator(
                                strokeWidth:
                                2.5,
                                valueColor:
                                AlwaysStoppedAnimation<
                                    Color>(
                                  Colors
                                      .white,
                                ),
                              ),
                            )
                                : Text(
                              document ==
                                  null
                                  ? 'ADD LESSON'
                                  : 'UPDATE LESSON',
                              style:
                              const TextStyle(
                                fontSize:
                                14,
                                fontWeight:
                                FontWeight
                                    .bold,
                                letterSpacing:
                                0.5,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          },
        );
      },
    ).whenComplete(() {
      lessonNumberController.dispose();
      titleController.dispose();
      theoryController.dispose();
      pointsController.dispose();
      exampleController.dispose();
    });
  }

  // ============================================================
  // POINTS TO TEXT
  // ============================================================

  String _pointsToText(dynamic points) {
    if (points == null) {
      return '';
    }

    if (points is List) {
      return points
          .map(
            (item) => item.toString(),
      )
          .join('\n');
    }

    return points.toString();
  }

  // ============================================================
  // DELETE LESSON
  // ============================================================

  Future<void> _deleteLesson(
      DocumentSnapshot<Map<String, dynamic>>
      document,
      ) async {
    final data = document.data();

    final title =
        data?['title']?.toString() ??
            'this lesson';

    final shouldDelete =
    await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: cardColor,
          shape:
          RoundedRectangleBorder(
            borderRadius:
            BorderRadius.circular(
              20,
            ),
          ),
          title: const Text(
            'Delete Lesson?',
            style: TextStyle(
              color: darkColor,
              fontWeight:
              FontWeight.bold,
            ),
          ),
          content: Text(
            'Are you sure you want to delete '
                '"$title"?',
            style: const TextStyle(
              color: greyColor,
              height: 1.4,
            ),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(
                  dialogContext,
                  false,
                );
              },
              child: const Text(
                'CANCEL',
                style: TextStyle(
                  color: greyColor,
                  fontWeight:
                  FontWeight.w600,
                ),
              ),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(
                  dialogContext,
                  true,
                );
              },
              style:
              ElevatedButton.styleFrom(
                backgroundColor:
                const Color(
                  0xFF8D5F4A,
                ),
                foregroundColor:
                Colors.white,
                elevation: 0,
              ),
              child: const Text(
                'DELETE',
                style: TextStyle(
                  fontWeight:
                  FontWeight.bold,
                ),
              ),
            ),
          ],
        );
      },
    );

    if (shouldDelete != true) {
      return;
    }

    try {
      await _firestore
          .collection('lessons')
          .doc(document.id)
          .delete();

      if (!mounted) return;

      ScaffoldMessenger.of(context)
          .showSnackBar(
        const SnackBar(
          content: Text(
            'Lesson deleted successfully',
            style: TextStyle(
              fontWeight:
              FontWeight.w600,
            ),
          ),
          backgroundColor:
          Color(0xFF8D5F4A),
          behavior:
          SnackBarBehavior.floating,
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context)
          .showSnackBar(
        SnackBar(
          content: Text(
            'Delete failed: $e',
          ),
          backgroundColor:
          const Color(
            0xFF8D5F4A,
          ),
          behavior:
          SnackBarBehavior.floating,
        ),
      );
    }
  }

  // ============================================================
  // FIELD LABEL
  // ============================================================

  Widget _fieldLabel(String text) {
    return Text(
      text,
      style: const TextStyle(
        fontSize: 13,
        fontWeight:
        FontWeight.w600,
        color: darkColor,
      ),
    );
  }

  // ============================================================
  // TEXT FIELD
  // ============================================================

  Widget _textField({
    required TextEditingController
    controller,
    required String hint,
    required IconData icon,
    required String? Function(String?)
    validator,
    TextInputType keyboardType =
        TextInputType.text,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      decoration:
      _inputDecoration(
        hintText: hint,
        icon: icon,
      ),
      validator: validator,
    );
  }

  // ============================================================
  // INPUT DECORATION
  // ============================================================

  InputDecoration _inputDecoration({
    required String hintText,
    required IconData icon,
    bool alignIconTop = false,
  }) {
    return InputDecoration(
      hintText: hintText,
      hintStyle:
      const TextStyle(
        color: Color(0xFF9A9187),
        fontSize: 14,
      ),
      prefixIcon: Padding(
        padding: EdgeInsets.only(
          top: alignIconTop ? 12 : 0,
        ),
        child: Icon(
          icon,
          color: primaryColor,
          size: 21,
        ),
      ),
      filled: true,
      fillColor: fieldColor,
      contentPadding:
      const EdgeInsets.symmetric(
        horizontal: 16,
        vertical: 15,
      ),
      border:
      OutlineInputBorder(
        borderRadius:
        BorderRadius.circular(
          14,
        ),
        borderSide:
        const BorderSide(
          color: borderColor,
        ),
      ),
      enabledBorder:
      OutlineInputBorder(
        borderRadius:
        BorderRadius.circular(
          14,
        ),
        borderSide:
        const BorderSide(
          color: borderColor,
        ),
      ),
      focusedBorder:
      OutlineInputBorder(
        borderRadius:
        BorderRadius.circular(
          14,
        ),
        borderSide:
        const BorderSide(
          color: primaryColor,
          width: 1.5,
        ),
      ),
      errorBorder:
      OutlineInputBorder(
        borderRadius:
        BorderRadius.circular(
          14,
        ),
        borderSide:
        const BorderSide(
          color: Color(0xFFB56B5C),
        ),
      ),
      focusedErrorBorder:
      OutlineInputBorder(
        borderRadius:
        BorderRadius.circular(
          14,
        ),
        borderSide:
        const BorderSide(
          color: Color(0xFFB56B5C),
          width: 1.5,
        ),
      ),
    );
  }

  // ============================================================
  // COURSE CARD
  // ============================================================

  Widget _courseCard(
      DocumentSnapshot<Map<String, dynamic>>
      document,
      ) {
    final data =
        document.data() ?? {};

    final title =
        data['title']?.toString() ??
            'Untitled Course';

    final description =
        data['description']?.toString() ??
            'No description available.';

    final category =
        data['category']?.toString() ??
            'General';

    final level =
        data['level']?.toString() ??
            'Beginner';

    final duration =
        data['duration']?.toString() ??
            'N/A';

    final lessons =
        data['lessons']?.toString() ??
            '0';

    final price =
        data['price']?.toString() ??
            '0';

    return Container(
      margin:
      const EdgeInsets.only(
        bottom: 12,
      ),
      padding:
      const EdgeInsets.all(
        14,
      ),
      decoration:
      BoxDecoration(
        color: cardColor,
        borderRadius:
        BorderRadius.circular(
          16,
        ),
        border:
        Border.all(
          color: borderColor,
        ),
      ),
      child: Column(
        crossAxisAlignment:
        CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment:
            CrossAxisAlignment.start,
            children: [
              Container(
                width: 48,
                height: 48,
                decoration:
                BoxDecoration(
                  color: lightBrown,
                  borderRadius:
                  BorderRadius.circular(
                    13,
                  ),
                ),
                child: const Icon(
                  Icons
                      .menu_book_rounded,
                  color: primaryColor,
                  size: 24,
                ),
              ),
              const SizedBox(
                width: 11,
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment:
                  CrossAxisAlignment
                      .start,
                  children: [
                    Text(
                      title,
                      maxLines: 1,
                      overflow:
                      TextOverflow
                          .ellipsis,
                      style:
                      const TextStyle(
                        fontSize: 16,
                        fontWeight:
                        FontWeight.bold,
                        color:
                        darkColor,
                      ),
                    ),
                    const SizedBox(
                      height: 4,
                    ),
                    Container(
                      padding:
                      const EdgeInsets
                          .symmetric(
                        horizontal: 8,
                        vertical: 3,
                      ),
                      decoration:
                      BoxDecoration(
                        color:
                        lightBrown,
                        borderRadius:
                        BorderRadius
                            .circular(
                          6,
                        ),
                      ),
                      child: Text(
                        category,
                        maxLines: 1,
                        overflow:
                        TextOverflow
                            .ellipsis,
                        style:
                        const TextStyle(
                          fontSize: 10,
                          fontWeight:
                          FontWeight.w700,
                          color:
                          primaryColor,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(
                width: 5,
              ),
              PopupMenuButton<String>(
                padding:
                EdgeInsets.zero,
                constraints:
                const BoxConstraints(
                  minWidth: 38,
                  minHeight: 38,
                ),
                color: cardColor,
                icon:
                const Icon(
                  Icons
                      .more_vert_rounded,
                  color: greyColor,
                  size: 21,
                ),
                onSelected:
                    (value) {
                  if (value ==
                      'edit') {
                    _showCourseDialog(
                      document:
                      document,
                    );
                  } else if (value ==
                      'lessons') {
                    _showManageLessonsDialog(
                      document,
                    );
                  } else if (value ==
                      'delete') {
                    _deleteCourse(
                      document,
                    );
                  }
                },
                itemBuilder:
                    (context) {
                  return const [
                    PopupMenuItem(
                      value: 'edit',
                      child: Row(
                        children: [
                          Icon(
                            Icons
                                .edit_outlined,
                            size: 19,
                            color:
                            primaryColor,
                          ),
                          SizedBox(
                            width: 10,
                          ),
                          Text(
                            'Edit Course',
                          ),
                        ],
                      ),
                    ),
                    PopupMenuItem(
                      value: 'lessons',
                      child: Row(
                        children: [
                          Icon(
                            Icons
                                .play_lesson_outlined,
                            size: 19,
                            color:
                            primaryColor,
                          ),
                          SizedBox(
                            width: 10,
                          ),
                          Text(
                            'Manage Lessons',
                          ),
                        ],
                      ),
                    ),
                    PopupMenuItem(
                      value: 'delete',
                      child: Row(
                        children: [
                          Icon(
                            Icons
                                .delete_outline_rounded,
                            size: 19,
                            color: Color(
                              0xFF8D5F4A,
                            ),
                          ),
                          SizedBox(
                            width: 10,
                          ),
                          Text(
                            'Delete Course',
                          ),
                        ],
                      ),
                    ),
                  ];
                },
              ),
            ],
          ),

          const SizedBox(
            height: 10,
          ),

          Text(
            description,
            maxLines: 1,
            overflow:
            TextOverflow.ellipsis,
            style:
            const TextStyle(
              fontSize: 12,
              color: greyColor,
              height: 1.35,
            ),
          ),

          const SizedBox(
            height: 11,
          ),

          Wrap(
            spacing: 7,
            runSpacing: 6,
            children: [
              _infoChip(
                Icons
                    .signal_cellular_alt_rounded,
                level,
              ),
              _infoChip(
                Icons
                    .schedule_outlined,
                duration,
              ),
              _infoChip(
                Icons
                    .play_lesson_outlined,
                '$lessons Lessons',
              ),
              _priceChip(
                '₹$price',
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ============================================================
  // INFO CHIP
  // ============================================================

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
      decoration:
      BoxDecoration(
        color: fieldColor,
        borderRadius:
        BorderRadius.circular(
          9,
        ),
        border:
        Border.all(
          color: borderColor,
        ),
      ),
      child: Row(
        mainAxisSize:
        MainAxisSize.min,
        children: [
          Icon(
            icon,
            size: 14,
            color: primaryColor,
          ),
          const SizedBox(
            width: 5,
          ),
          Text(
            text,
            style:
            const TextStyle(
              fontSize: 10.5,
              fontWeight:
              FontWeight.w600,
              color: darkColor,
            ),
          ),
        ],
      ),
    );
  }

  // ============================================================
  // PRICE CHIP
  // ============================================================

  Widget _priceChip(
      String price,
      ) {
    return Container(
      padding:
      const EdgeInsets.symmetric(
        horizontal: 10,
        vertical: 6,
      ),
      decoration:
      BoxDecoration(
        color: lightBrown,
        borderRadius:
        BorderRadius.circular(
          9,
        ),
        border:
        Border.all(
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
            size: 14,
            color: primaryColor,
          ),
          const SizedBox(
            width: 4,
          ),
          Text(
            price.replaceFirst(
              '₹',
              '',
            ),
            style:
            const TextStyle(
              fontSize: 10.5,
              fontWeight:
              FontWeight.bold,
              color: darkColor,
            ),
          ),
        ],
      ),
    );
  }

  // ============================================================
  // STAT CARD
  // ============================================================

  Widget _statCard({
    required String title,
    required String value,
    required IconData icon,
  }) {
    return Container(
      height: 76,
      padding:
      const EdgeInsets.symmetric(
        horizontal: 14,
        vertical: 11,
      ),
      decoration:
      BoxDecoration(
        color: cardColor,
        borderRadius:
        BorderRadius.circular(
          15,
        ),
        border:
        Border.all(
          color: borderColor,
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 42,
            height: 42,
            decoration:
            BoxDecoration(
              color: lightBrown,
              borderRadius:
              BorderRadius.circular(
                12,
              ),
            ),
            child: Icon(
              icon,
              color: primaryColor,
              size: 21,
            ),
          ),
          const SizedBox(
            width: 11,
          ),
          Expanded(
            child: Column(
              mainAxisAlignment:
              MainAxisAlignment
                  .center,
              crossAxisAlignment:
              CrossAxisAlignment
                  .start,
              children: [
                Text(
                  title,
                  style:
                  const TextStyle(
                    fontSize: 10.5,
                    color:
                    greyColor,
                    fontWeight:
                    FontWeight.w500,
                  ),
                ),
                const SizedBox(
                  height: 2,
                ),
                Text(
                  value,
                  style:
                  const TextStyle(
                    fontSize: 19,
                    fontWeight:
                    FontWeight.bold,
                    color:
                    darkColor,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ============================================================
  // REGISTERED USER CARD
  // ============================================================

  Widget _registeredUserCard(
      DocumentSnapshot<Map<String, dynamic>> document,
      ) {
    final data = document.data() ?? {};
    final name = data['name']?.toString().trim();
    final email = data['email']?.toString().trim();
    final address = data['address']?.toString().trim();
    final gender = data['gender']?.toString().trim();
    final country = data['country']?.toString().trim();
    final state = data['state']?.toString().trim();
    final city = data['city']?.toString().trim();

    String value(String? text) {
      return text == null || text.isEmpty ? 'Not provided' : text;
    }

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: borderColor),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.035),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: lightBrown,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Icon(
                  Icons.person_outline_rounded,
                  color: primaryColor,
                  size: 25,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      value(name),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: darkColor,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      value(email),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 11.5,
                        color: greyColor,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 8,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFFEAF1E8),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.check_circle_outline_rounded,
                      color: Color(0xFF6F8F72),
                      size: 13,
                    ),
                    SizedBox(width: 4),
                    Text(
                      'Active',
                      style: TextStyle(
                        fontSize: 9.5,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF5E7B61),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Container(
            height: 1,
            color: borderColor.withOpacity(0.75),
          ),
          const SizedBox(height: 12),
          _userInfoRow(
            Icons.location_on_outlined,
            'Address',
            value(address),
          ),
          _userInfoRow(
            Icons.person_outline_rounded,
            'Gender',
            value(gender),
          ),
          _userInfoRow(
            Icons.public_rounded,
            'Country',
            value(country),
          ),
          _userInfoRow(
            Icons.map_outlined,
            'State',
            value(state),
          ),
          _userInfoRow(
            Icons.location_city_outlined,
            'City',
            value(city),
          ),
        ],
      ),
    );
  }

  Widget _userInfoRow(
      IconData icon,
      String label,
      String value,
      ) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 7),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 22,
            child: Icon(
              icon,
              color: primaryColor,
              size: 16,
            ),
          ),
          const SizedBox(width: 7),
          SizedBox(
            width: 62,
            child: Text(
              label,
              style: const TextStyle(
                fontSize: 10.5,
                fontWeight: FontWeight.w600,
                color: greyColor,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 11.5,
                color: darkColor,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ============================================================
  // BUILD
  // ============================================================

  // ============================================================
  // REGISTERED USERS DIALOG
  // ============================================================

  void _showRegisteredUsersDialog() {
    showDialog(
      context: context,
      builder: (context) {
        return Dialog(
          backgroundColor: backgroundColor,
          insetPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 900, maxHeight: 650),
            child: Padding(
              padding: const EdgeInsets.all(22),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 44, height: 44,
                        decoration: BoxDecoration(color: lightBrown, borderRadius: BorderRadius.circular(13)),
                        child: const Icon(Icons.people_alt_outlined, color: primaryColor, size: 23),
                      ),
                      const SizedBox(width: 12),
                      const Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Registered Users', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: darkColor)),
                            SizedBox(height: 3),
                            Text('View all registered user details', style: TextStyle(fontSize: 11.5, color: greyColor)),
                          ],
                        ),
                      ),
                      IconButton(
                        onPressed: () => Navigator.pop(context),
                        icon: const Icon(Icons.close_rounded, color: greyColor),
                        tooltip: 'Close',
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Container(height: 1, color: borderColor),
                  const SizedBox(height: 14),
                  Expanded(
                    child: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
                      stream: _firestore.collection('users').snapshots(),
                      builder: (context, userSnapshot) {
                        if (userSnapshot.hasError) {
                          return const Center(child: Text('Unable to load registered users.', style: TextStyle(fontSize: 13, color: greyColor)));
                        }
                        if (userSnapshot.connectionState == ConnectionState.waiting) {
                          return const Center(child: CircularProgressIndicator(color: primaryColor));
                        }

                        final users = userSnapshot.data?.docs ?? [];
                        if (users.isEmpty) {
                          return const Center(
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(Icons.people_outline_rounded, color: primaryColor, size: 42),
                                SizedBox(height: 10),
                                Text('No registered users yet', style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: darkColor)),
                                SizedBox(height: 5),
                                Text('Users who create an account will appear here.', textAlign: TextAlign.center, style: TextStyle(fontSize: 11.5, color: greyColor)),
                              ],
                            ),
                          );
                        }

                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                              decoration: BoxDecoration(color: lightBrown, borderRadius: BorderRadius.circular(9)),
                              child: Text('${users.length} ${users.length == 1 ? 'user' : 'users'}', style: const TextStyle(fontSize: 10.5, fontWeight: FontWeight.w700, color: primaryColor)),
                            ),
                            const SizedBox(height: 12),
                            Expanded(
                              child: LayoutBuilder(
                                builder: (context, constraints) {
                                  const double spacing = 12;
                                  final double availableWidth = constraints.maxWidth;
                                  final int columns = availableWidth >= 760 ? 2 : 1;
                                  final double cardWidth = columns == 1 ? availableWidth : (availableWidth - spacing) / 2;
                                  return SingleChildScrollView(
                                    child: Wrap(
                                      spacing: spacing,
                                      runSpacing: spacing,
                                      children: users.map((document) => SizedBox(width: cardWidth, child: _registeredUserCard(document))).toList(),
                                    ),
                                  );
                                },
                              ),
                            ),
                          ],
                        );
                      },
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

  @override
  Widget build(
      BuildContext context,
      ) {
    return Scaffold(
      backgroundColor:
      backgroundColor,

      // ========================================================
      // APP BAR
      // ========================================================

      appBar: AppBar(
        backgroundColor:
        backgroundColor,
        elevation: 0,
        automaticallyImplyLeading:
        false,
        centerTitle: true,

        // LEFT ICON
        leading: Padding(
          padding:
          const EdgeInsets.only(
            left: 14,
            top: 5,
            bottom: 5,
          ),
          child: Container(
            decoration:
            BoxDecoration(
              color: lightBrown,
              borderRadius:
              BorderRadius.circular(
                12,
              ),
            ),
            child: const Icon(
              Icons
                  .admin_panel_settings_outlined,
              color: primaryColor,
              size: 22,
            ),
          ),
        ),

        // CENTER TITLE
        title: const Column(
          mainAxisSize:
          MainAxisSize.min,
          children: [
            Text(
              'Admin Dashboard',
              textAlign:
              TextAlign.center,
              style: TextStyle(
                fontSize: 18,
                fontWeight:
                FontWeight.bold,
                color: darkColor,
              ),
            ),
            SizedBox(
              height: 1,
            ),
            Text(
              'Manage your courses',
              textAlign:
              TextAlign.center,
              style: TextStyle(
                fontSize: 10.5,
                color: greyColor,
              ),
            ),
          ],
        ),

        // RIGHT LOGOUT
        actions: [
          IconButton(
            tooltip: 'Logout',
            onPressed: _logout,
            icon: const Icon(
              Icons.logout_rounded,
              color: primaryColor,
              size: 22,
            ),
          ),
          const SizedBox(
            width: 8,
          ),
        ],
      ),

      // ========================================================
      // BODY
      // ========================================================

      body: StreamBuilder<
          QuerySnapshot<
              Map<String, dynamic>>>(
        stream: _firestore
            .collection('courses')
            .snapshots(),

        builder:
            (context, snapshot) {
          // ======================================================
          // ERROR
          // ======================================================

          if (snapshot.hasError) {
            return Center(
              child: Padding(
                padding:
                const EdgeInsets.all(
                  24,
                ),
                child: Column(
                  mainAxisSize:
                  MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons
                          .error_outline_rounded,
                      size: 50,
                      color:
                      Color(0xFF8D5F4A),
                    ),
                    const SizedBox(
                      height: 15,
                    ),
                    const Text(
                      'Something went wrong',
                      style:
                      TextStyle(
                        fontSize: 18,
                        fontWeight:
                        FontWeight.bold,
                        color: darkColor,
                      ),
                    ),
                    const SizedBox(
                      height: 8,
                    ),
                    Text(
                      '${snapshot.error}',
                      textAlign:
                      TextAlign.center,
                      style:
                      const TextStyle(
                        fontSize: 12,
                        color: greyColor,
                      ),
                    ),
                  ],
                ),
              ),
            );
          }

          // ======================================================
          // LOADING
          // ======================================================

          if (snapshot.connectionState ==
              ConnectionState.waiting) {
            return const Center(
              child:
              CircularProgressIndicator(
                color: primaryColor,
              ),
            );
          }

          // ======================================================
          // ALL COURSES
          // ======================================================

          final allCourses =
              snapshot.data?.docs ?? [];

          // ======================================================
          // UNIQUE CATEGORIES
          // ======================================================

          final categories =
          allCourses
              .map(
                (document) =>
                document.data()[
                'category']
                    ?.toString()
                    .trim()
                    .toLowerCase(),
          )
              .where(
                (category) =>
            category != null &&
                category.isNotEmpty,
          )
              .toSet();

          final categoryCount =
              categories.length;

          // ======================================================
          // MAIN CONTENT
          // ======================================================

          return SafeArea(
            child: SingleChildScrollView(
              padding:
              const EdgeInsets.fromLTRB(
                20,
                5,
                20,
                24,
              ),
              child: Column(
                crossAxisAlignment:
                CrossAxisAlignment
                    .stretch,
                children: [
                  // ==================================================
                  // WELCOME BOX
                  // ==================================================

                  Container(
                    padding:
                    const EdgeInsets
                        .symmetric(
                      horizontal: 16,
                      vertical: 14,
                    ),
                    decoration:
                    BoxDecoration(
                      color: cardColor,
                      borderRadius:
                      BorderRadius
                          .circular(
                        17,
                      ),
                      border:
                      Border.all(
                        color:
                        borderColor,
                      ),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 46,
                          height: 46,
                          decoration:
                          BoxDecoration(
                            color:
                            lightBrown,
                            borderRadius:
                            BorderRadius
                                .circular(
                              13,
                            ),
                          ),
                          child:
                          const Icon(
                            Icons
                                .dashboard_customize_outlined,
                            color:
                            primaryColor,
                            size: 24,
                          ),
                        ),
                        const SizedBox(
                          width: 12,
                        ),
                        const Expanded(
                          child:
                          Column(
                            crossAxisAlignment:
                            CrossAxisAlignment
                                .start,
                            children: [
                              Text(
                                'Welcome, Admin',
                                style:
                                TextStyle(
                                  fontSize:
                                  17,
                                  fontWeight:
                                  FontWeight
                                      .bold,
                                  color:
                                  darkColor,
                                ),
                              ),
                              SizedBox(
                                height: 3,
                              ),
                              Text(
                                'Manage courses and keep your learning platform updated.',
                                maxLines: 1,
                                overflow:
                                TextOverflow
                                    .ellipsis,
                                style:
                                TextStyle(
                                  fontSize:
                                  11,
                                  color:
                                  greyColor,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(
                    height: 12,
                  ),

                  // ==================================================
                  // STAT BOXES
                  // ==================================================

                  LayoutBuilder(
                    builder:
                        (context,
                        constraints) {
                      if (constraints
                          .maxWidth <
                          600) {
                        return Column(
                          children: [
                            _statCard(
                              title:
                              'Total Courses',
                              value:
                              '${allCourses.length}',
                              icon: Icons
                                  .menu_book_rounded,
                            ),
                            const SizedBox(
                              height: 8,
                            ),
                            _statCard(
                              title:
                              'Categories',
                              value:
                              '$categoryCount',
                              icon: Icons
                                  .category_outlined,
                            ),
                          ],
                        );
                      }

                      return Row(
                        children: [
                          Expanded(
                            child:
                            _statCard(
                              title:
                              'Total Courses',
                              value:
                              '${allCourses.length}',
                              icon: Icons
                                  .menu_book_rounded,
                            ),
                          ),
                          const SizedBox(
                            width: 10,
                          ),
                          Expanded(
                            child:
                            _statCard(
                              title:
                              'Categories',
                              value:
                              '$categoryCount',
                              icon: Icons
                                  .category_outlined,
                            ),
                          ),
                        ],
                      );
                    },
                  ),

                  const SizedBox(
                    height: 12,
                  ),

                  // ==================================================
                  // ADMIN ACTION BUTTONS
                  // ==================================================

                  Row(
                    children: [
                      Expanded(
                        child: SizedBox(
                          height: 46,
                          child: ElevatedButton.icon(
                            onPressed: _showCourseDialog,
                            icon: const Icon(Icons.add_rounded, size: 20),
                            label: const Text('ADD NEW COURSE', style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, letterSpacing: 0.4)),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: primaryColor,
                              foregroundColor: Colors.white,
                              elevation: 0,
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: SizedBox(
                          height: 46,
                          child: OutlinedButton.icon(
                            onPressed: _showRegisteredUsersDialog,
                            icon: const Icon(Icons.people_alt_outlined, size: 20),
                            label: const Text('REGISTERED USERS', style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, letterSpacing: 0.4)),
                            style: OutlinedButton.styleFrom(
                              foregroundColor: primaryColor,
                              backgroundColor: cardColor,
                              side: const BorderSide(color: primaryColor, width: 1.2),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 12),

                  // ==================================================
                  // SEARCH BOX
                  // ==================================================

                  SizedBox(
                    height: 46,
                    child: TextField(
                      controller:
                      _searchController,
                      textInputAction:
                      TextInputAction
                          .search,
                      decoration:
                      InputDecoration(
                        hintText:
                        'Search courses, categories, level...',
                        hintStyle:
                        const TextStyle(
                          color:
                          Color(
                            0xFF9A9187,
                          ),
                          fontSize: 12,
                        ),
                        prefixIcon:
                        const Icon(
                          Icons
                              .search_rounded,
                          color:
                          primaryColor,
                          size: 21,
                        ),

                        // Only suffix icon rebuilds.
                        // Main TextField rebuild nahi hota.
                        suffixIcon:
                        ValueListenableBuilder<
                            TextEditingValue>(
                          valueListenable:
                          _searchController,
                          builder:
                              (
                              context,
                              value,
                              child,
                              ) {
                            if (value
                                .text
                                .isEmpty) {
                              return const SizedBox
                                  .shrink();
                            }

                            return IconButton(
                              tooltip:
                              'Clear search',
                              onPressed: () {
                                _searchController
                                    .clear();
                              },
                              icon:
                              const Icon(
                                Icons
                                    .clear_rounded,
                                color:
                                greyColor,
                                size: 19,
                              ),
                            );
                          },
                        ),

                        filled: true,
                        fillColor:
                        cardColor,
                        contentPadding:
                        const EdgeInsets
                            .symmetric(
                          horizontal: 14,
                          vertical: 10,
                        ),
                        border:
                        OutlineInputBorder(
                          borderRadius:
                          BorderRadius
                              .circular(
                            12,
                          ),
                          borderSide:
                          const BorderSide(
                            color:
                            borderColor,
                          ),
                        ),
                        enabledBorder:
                        OutlineInputBorder(
                          borderRadius:
                          BorderRadius
                              .circular(
                            12,
                          ),
                          borderSide:
                          const BorderSide(
                            color:
                            borderColor,
                          ),
                        ),
                        focusedBorder:
                        OutlineInputBorder(
                          borderRadius:
                          BorderRadius
                              .circular(
                            12,
                          ),
                          borderSide:
                          const BorderSide(
                            color:
                            primaryColor,
                            width: 1.5,
                          ),
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(
                    height: 16,
                  ),

                  // ==================================================
                  // SEARCH RESULTS
                  // ==================================================

                  ValueListenableBuilder<
                      TextEditingValue>(
                    valueListenable:
                    _searchController,
                    builder:
                        (
                        context,
                        searchValue,
                        child,
                        ) {
                      final courses =
                      allCourses
                          .where(
                        _matchesSearch,
                      )
                          .toList();

                      return Column(
                        crossAxisAlignment:
                        CrossAxisAlignment
                            .stretch,
                        children: [
                          // ==================================================
                          // COURSE HEADING
                          // ==================================================

                          Row(
                            children: [
                              const Expanded(
                                child:
                                Text(
                                  'All Courses',
                                  style:
                                  TextStyle(
                                    fontSize:
                                    18,
                                    fontWeight:
                                    FontWeight
                                        .bold,
                                    color:
                                    darkColor,
                                  ),
                                ),
                              ),
                              Container(
                                padding:
                                const EdgeInsets
                                    .symmetric(
                                  horizontal: 9,
                                  vertical: 4,
                                ),
                                decoration:
                                BoxDecoration(
                                  color:
                                  lightBrown,
                                  borderRadius:
                                  BorderRadius
                                      .circular(
                                    8,
                                  ),
                                ),
                                child:
                                Text(
                                  '${courses.length} found',
                                  style:
                                  const TextStyle(
                                    fontSize:
                                    10,
                                    color:
                                    primaryColor,
                                    fontWeight:
                                    FontWeight
                                        .w700,
                                  ),
                                ),
                              ),
                            ],
                          ),

                          const SizedBox(
                            height: 9,
                          ),

                          // ==================================================
                          // EMPTY STATE
                          // ==================================================

                          if (courses.isEmpty)
                            Container(
                              padding:
                              const EdgeInsets
                                  .symmetric(
                                horizontal:
                                24,
                                vertical: 38,
                              ),
                              decoration:
                              BoxDecoration(
                                color:
                                cardColor,
                                borderRadius:
                                BorderRadius
                                    .circular(
                                  17,
                                ),
                                border:
                                Border.all(
                                  color:
                                  borderColor,
                                ),
                              ),
                              child:
                              Column(
                                children: [
                                  Container(
                                    width: 62,
                                    height: 62,
                                    decoration:
                                    BoxDecoration(
                                      color:
                                      lightBrown,
                                      shape:
                                      BoxShape
                                          .circle,
                                    ),
                                    child:
                                    const Icon(
                                      Icons
                                          .menu_book_outlined,
                                      color:
                                      primaryColor,
                                      size: 31,
                                    ),
                                  ),
                                  const SizedBox(
                                    height: 14,
                                  ),
                                  Text(
                                    _searchText
                                        .trim()
                                        .isEmpty
                                        ? 'No courses added yet'
                                        : 'No courses found',
                                    style:
                                    const TextStyle(
                                      fontSize:
                                      16,
                                      fontWeight:
                                      FontWeight
                                          .bold,
                                      color:
                                      darkColor,
                                    ),
                                  ),
                                  const SizedBox(
                                    height: 6,
                                  ),
                                  Text(
                                    _searchText
                                        .trim()
                                        .isEmpty
                                        ? 'Click "Add New Course" to create your first course.'
                                        : 'Try searching with another course name, category, level or duration.',
                                    textAlign:
                                    TextAlign
                                        .center,
                                    style:
                                    const TextStyle(
                                      fontSize:
                                      11.5,
                                      color:
                                      greyColor,
                                      height:
                                      1.5,
                                    ),
                                  ),
                                ],
                              ),
                            )
                          else
                            ...courses.map(
                                  (document) =>
                                  _courseCard(
                                    document,
                                  ),
                            ),
                        ],
                      );
                    },
                  ),

                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
