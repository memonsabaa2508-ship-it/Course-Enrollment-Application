import 'package:flutter/material.dart';

import '../models/course_model.dart';
import '../services/firebase_service.dart';

class CourseManagementScreen extends StatefulWidget {
  final bool openAddForm;

  const CourseManagementScreen({
    super.key,
    this.openAddForm = false,
  });

  @override
  State<CourseManagementScreen> createState() =>
      _CourseManagementScreenState();
}

class _CourseManagementScreenState
    extends State<CourseManagementScreen> {
  static const Color background = Color(0xFFF3EBDD);
  static const Color card = Color(0xFFFFFDF8);
  static const Color primary = Color(0xFFA67C52);
  static const Color dark = Color(0xFF5C4632);
  static const Color field = Color(0xFFFAF5EC);
  static const Color border = Color(0xFFDCCBB5);

  final TextEditingController _searchController =
  TextEditingController();

  String _searchText = '';

  @override
  void initState() {
    super.initState();

    _searchController.addListener(() {
      setState(() {
        _searchText =
            _searchController.text.trim().toLowerCase();
      });
    });

    if (widget.openAddForm) {
      WidgetsBinding.instance.addPostFrameCallback(
            (_) {
          _showCourseForm();
        },
      );
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<CourseModel> _filterCourses(
      List<CourseModel> courses,
      ) {
    if (_searchText.isEmpty) {
      return courses;
    }

    return courses.where((course) {
      return course.title
          .toLowerCase()
          .contains(_searchText) ||
          course.category
              .toLowerCase()
              .contains(_searchText);
    }).toList();
  }

  Future<void> _showCourseForm({
    CourseModel? course,
  }) async {
    final titleController =
    TextEditingController(
      text: course?.title ?? '',
    );

    final descriptionController =
    TextEditingController(
      text: course?.description ?? '',
    );

    final lessonsController =
    TextEditingController(
      text: course?.lessons
          .replaceAll(' Lessons', '') ??
          '',
    );

    String category =
        course?.category ?? 'Programming';

    String level =
        course?.level ?? 'Beginner';

    String iconName =
        course?.iconName ?? 'code';

    final formKey =
    GlobalKey<FormState>();

    bool saving = false;

    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) {
        return StatefulBuilder(
          builder: (
              context,
              setModalState,
              ) {
            return Container(
              height:
              MediaQuery.of(context).size.height *
                  0.90,
              decoration: const BoxDecoration(
                color: card,
                borderRadius: BorderRadius.vertical(
                  top: Radius.circular(28),
                ),
              ),
              child: SafeArea(
                child: Padding(
                  padding: EdgeInsets.only(
                    left: 22,
                    right: 22,
                    top: 12,
                    bottom:
                    MediaQuery.of(context)
                        .viewInsets
                        .bottom +
                        15,
                  ),
                  child: Form(
                    key: formKey,
                    child: Column(
                      children: [
                        Container(
                          width: 42,
                          height: 4,
                          decoration: BoxDecoration(
                            color: border,
                            borderRadius:
                            BorderRadius.circular(20),
                          ),
                        ),

                        const SizedBox(height: 18),

                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                course == null
                                    ? 'Add New Course'
                                    : 'Edit Course',
                                style:
                                const TextStyle(
                                  color: dark,
                                  fontSize: 21,
                                  fontWeight:
                                  FontWeight.w700,
                                ),
                              ),
                            ),
                            IconButton(
                              onPressed:
                              saving
                                  ? null
                                  : () =>
                                  Navigator.pop(
                                    context,
                                  ),
                              icon: const Icon(
                                Icons.close_rounded,
                                color: dark,
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 12),

                        Expanded(
                          child: SingleChildScrollView(
                            child: Column(
                              children: [
                                _textField(
                                  controller:
                                  titleController,
                                  label:
                                  'Course Name',
                                  hint:
                                  'e.g. Java Programming',
                                  icon:
                                  Icons.menu_book_outlined,
                                  validator: (value) {
                                    if (value == null ||
                                        value
                                            .trim()
                                            .isEmpty) {
                                      return 'Enter course name';
                                    }

                                    return null;
                                  },
                                ),

                                const SizedBox(
                                  height: 14,
                                ),

                                _textField(
                                  controller:
                                  descriptionController,
                                  label:
                                  'Description',
                                  hint:
                                  'Enter course description',
                                  icon:
                                  Icons.description_outlined,
                                  maxLines: 3,
                                  validator: (value) {
                                    if (value == null ||
                                        value
                                            .trim()
                                            .isEmpty) {
                                      return 'Enter description';
                                    }

                                    return null;
                                  },
                                ),

                                const SizedBox(
                                  height: 14,
                                ),

                                DropdownButtonFormField<
                                    String>(
                                  value: category,
                                  decoration:
                                  _dropdownDecoration(
                                    'Category',
                                    Icons.category_outlined,
                                  ),
                                  items: const [
                                    'Programming',
                                    'Web Development',
                                    'Database',
                                    'Design',
                                    'Mobile App',
                                    'AI & ML',
                                    'Cyber Security',
                                    'Cloud',
                                    'Data Science',
                                    'Business',
                                    'Other',
                                  ].map(
                                        (item) {
                                      return DropdownMenuItem<
                                          String>(
                                        value: item,
                                        child:
                                        Text(item),
                                      );
                                    },
                                  ).toList(),
                                  onChanged: saving
                                      ? null
                                      : (value) {
                                    if (value !=
                                        null) {
                                      setModalState(
                                            () {
                                          category =
                                              value;
                                        },
                                      );
                                    }
                                  },
                                ),

                                const SizedBox(
                                  height: 14,
                                ),

                                Row(
                                  children: [
                                    Expanded(
                                      child:
                                      DropdownButtonFormField<
                                          String>(
                                        value: level,
                                        decoration:
                                        _dropdownDecoration(
                                          'Level',
                                          Icons
                                              .signal_cellular_alt_rounded,
                                        ),
                                        items: const [
                                          'Beginner',
                                          'Intermediate',
                                          'Advanced',
                                        ].map(
                                              (item) {
                                            return DropdownMenuItem<
                                                String>(
                                              value:
                                              item,
                                              child:
                                              Text(item),
                                            );
                                          },
                                        ).toList(),
                                        onChanged: saving
                                            ? null
                                            : (value) {
                                          if (value !=
                                              null) {
                                            setModalState(
                                                  () {
                                                level =
                                                    value;
                                              },
                                            );
                                          }
                                        },
                                      ),
                                    ),

                                    const SizedBox(
                                      width: 12,
                                    ),

                                    Expanded(
                                      child: _textField(
                                        controller:
                                        lessonsController,
                                        label:
                                        'Lessons',
                                        hint:
                                        '30',
                                        icon:
                                        Icons.play_lesson_outlined,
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
                                            return 'Required';
                                          }

                                          if (int.tryParse(
                                              value
                                                  .trim()) ==
                                              null) {
                                            return 'Number only';
                                          }

                                          return null;
                                        },
                                      ),
                                    ),
                                  ],
                                ),

                                const SizedBox(
                                  height: 14,
                                ),

                                DropdownButtonFormField<
                                    String>(
                                  value: iconName,
                                  decoration:
                                  _dropdownDecoration(
                                    'Course Icon',
                                    Icons
                                        .category_outlined,
                                  ),
                                  items: const [
                                    DropdownMenuItem(
                                      value: 'code',
                                      child: Text(
                                        'Programming',
                                      ),
                                    ),
                                    DropdownMenuItem(
                                      value: 'javascript',
                                      child: Text(
                                        'JavaScript',
                                      ),
                                    ),
                                    DropdownMenuItem(
                                      value: 'coffee',
                                      child: Text(
                                        'Java',
                                      ),
                                    ),
                                    DropdownMenuItem(
                                      value: 'language',
                                      child: Text(
                                        'Web',
                                      ),
                                    ),
                                    DropdownMenuItem(
                                      value:
                                      'phone_android',
                                      child: Text(
                                        'Mobile',
                                      ),
                                    ),
                                    DropdownMenuItem(
                                      value: 'psychology',
                                      child: Text(
                                        'AI / ML',
                                      ),
                                    ),
                                    DropdownMenuItem(
                                      value: 'cloud',
                                      child: Text(
                                        'Cloud',
                                      ),
                                    ),
                                    DropdownMenuItem(
                                      value: 'security',
                                      child: Text(
                                        'Security',
                                      ),
                                    ),
                                    DropdownMenuItem(
                                      value: 'analytics',
                                      child: Text(
                                        'Analytics',
                                      ),
                                    ),
                                    DropdownMenuItem(
                                      value: 'design',
                                      child: Text(
                                        'Design',
                                      ),
                                    ),
                                    DropdownMenuItem(
                                      value: 'testing',
                                      child: Text(
                                        'Testing',
                                      ),
                                    ),
                                    DropdownMenuItem(
                                      value: 'network',
                                      child: Text(
                                        'Network',
                                      ),
                                    ),
                                    DropdownMenuItem(
                                      value: 'computer',
                                      child: Text(
                                        'Computer',
                                      ),
                                    ),
                                    DropdownMenuItem(
                                      value: 'dashboard',
                                      child: Text(
                                        'Dashboard',
                                      ),
                                    ),
                                    DropdownMenuItem(
                                      value: 'git',
                                      child: Text(
                                        'Git / GitHub',
                                      ),
                                    ),
                                  ],
                                  onChanged: saving
                                      ? null
                                      : (value) {
                                    if (value !=
                                        null) {
                                      setModalState(
                                            () {
                                          iconName =
                                              value;
                                        },
                                      );
                                    }
                                  },
                                ),

                                const SizedBox(
                                  height: 25,
                                ),

                                SizedBox(
                                  width:
                                  double.infinity,
                                  height: 52,
                                  child:
                                  ElevatedButton(
                                    onPressed: saving
                                        ? null
                                        : () async {
                                      if (!formKey
                                          .currentState!
                                          .validate()) {
                                        return;
                                      }

                                      setModalState(
                                            () {
                                          saving =
                                          true;
                                        },
                                      );

                                      try {
                                        final newCourse =
                                        CourseModel(
                                          id: course
                                              ?.id ??
                                              '',
                                          title:
                                          titleController
                                              .text
                                              .trim(),
                                          description:
                                          descriptionController
                                              .text
                                              .trim(),
                                          category:
                                          category,
                                          level:
                                          level,
                                          lessons:
                                          '${lessonsController.text.trim()} Lessons',
                                          iconName:
                                          iconName,
                                        );

                                        if (course ==
                                            null) {
                                          await FirebaseService
                                              .addCourse(
                                            newCourse,
                                          );
                                        } else {
                                          await FirebaseService
                                              .updateCourse(
                                            newCourse,
                                          );
                                        }

                                        if (!context
                                            .mounted) {
                                          return;
                                        }

                                        Navigator.pop(
                                          context,
                                        );

                                        _showMessage(
                                          course ==
                                              null
                                              ? 'Course added successfully.'
                                              : 'Course updated successfully.',
                                        );
                                      } catch (e) {
                                        setModalState(
                                              () {
                                            saving =
                                            false;
                                          },
                                        );

                                        _showMessage(
                                          'Something went wrong. Please try again.',
                                        );
                                      }
                                    },
                                    style:
                                    ElevatedButton
                                        .styleFrom(
                                      backgroundColor:
                                      primary,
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
                                    child: saving
                                        ? const SizedBox(
                                      width: 22,
                                      height: 22,
                                      child:
                                      CircularProgressIndicator(
                                        strokeWidth:
                                        2.5,
                                        color:
                                        Colors.white,
                                      ),
                                    )
                                        : Text(
                                      course ==
                                          null
                                          ? 'ADD COURSE'
                                          : 'SAVE CHANGES',
                                      style:
                                      const TextStyle(
                                        fontWeight:
                                        FontWeight
                                            .w700,
                                      ),
                                    ),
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
          },
        );
      },
    );

    titleController.dispose();
    descriptionController.dispose();
    lessonsController.dispose();
  }

  Future<void> _deleteCourse(
      CourseModel course,
      ) async {
    final shouldDelete =
    await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: card,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          title: const Text(
            'Delete Course?',
            style: TextStyle(
              color: dark,
              fontWeight: FontWeight.w700,
            ),
          ),
          content: Text(
            'Are you sure you want to delete "${course.title}"?',
            style: TextStyle(
              color: dark.withOpacity(0.7),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () =>
                  Navigator.pop(context, false),
              child: const Text(
                'CANCEL',
                style: TextStyle(
                  color: dark,
                ),
              ),
            ),
            ElevatedButton(
              onPressed: () =>
                  Navigator.pop(context, true),
              style: ElevatedButton.styleFrom(
                backgroundColor:
                Colors.redAccent,
                foregroundColor: Colors.white,
                elevation: 0,
              ),
              child: const Text('DELETE'),
            ),
          ],
        );
      },
    );

    if (shouldDelete != true) {
      return;
    }

    try {
      await FirebaseService.deleteCourse(
        course.id,
      );

      _showMessage(
        'Course deleted successfully.',
      );
    } catch (e) {
      _showMessage(
        'Unable to delete course.',
      );
    }
  }

  void _showMessage(String message) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  InputDecoration _dropdownDecoration(
      String label,
      IconData icon,
      ) {
    return InputDecoration(
      labelText: label,
      prefixIcon: Icon(
        icon,
        color: primary,
      ),
      filled: true,
      fillColor: field,
      labelStyle: TextStyle(
        color: dark.withOpacity(0.7),
      ),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(
          color: border,
        ),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(
          color: border,
        ),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(
          color: primary,
          width: 1.5,
        ),
      ),
    );
  }

  Widget _textField({
    required TextEditingController controller,
    required String label,
    required String hint,
    required IconData icon,
    required String? Function(String?) validator,
    TextInputType? keyboardType,
    int maxLines = 1,
  }) {
    return TextFormField(
      controller: controller,
      validator: validator,
      keyboardType: keyboardType,
      maxLines: maxLines,
      style: const TextStyle(
        color: dark,
        fontSize: 14,
      ),
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        prefixIcon: Padding(
          padding: EdgeInsets.only(
            bottom: maxLines > 1 ? 28 : 0,
          ),
          child: Icon(
            icon,
            color: primary,
          ),
        ),
        filled: true,
        fillColor: field,
        labelStyle: TextStyle(
          color: dark.withOpacity(0.7),
        ),
        hintStyle: TextStyle(
          color: dark.withOpacity(0.4),
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(
            color: border,
          ),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(
            color: border,
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(
            color: primary,
            width: 1.5,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: background,

      appBar: AppBar(
        backgroundColor: background,
        elevation: 0,
        scrolledUnderElevation: 0,
        title: const Text(
          'Manage Courses',
          style: TextStyle(
            color: dark,
            fontWeight: FontWeight.w700,
          ),
        ),
        actions: [
          IconButton(
            tooltip: 'Add Course',
            onPressed: () => _showCourseForm(),
            icon: const Icon(
              Icons.add_circle_outline,
              color: primary,
            ),
          ),
          const SizedBox(width: 8),
        ],
      ),

      floatingActionButton: FloatingActionButton(
        onPressed: () => _showCourseForm(),
        backgroundColor: primary,
        foregroundColor: Colors.white,
        elevation: 3,
        child: const Icon(
          Icons.add,
        ),
      ),

      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(
                20,
                8,
                20,
                15,
              ),
              child: TextField(
                controller: _searchController,
                style: const TextStyle(
                  color: dark,
                ),
                decoration: InputDecoration(
                  hintText:
                  'Search courses...',
                  prefixIcon: const Icon(
                    Icons.search_rounded,
                    color: primary,
                  ),
                  suffixIcon:
                  _searchText.isNotEmpty
                      ? IconButton(
                    onPressed: () {
                      _searchController
                          .clear();
                    },
                    icon: const Icon(
                      Icons.clear,
                      color: dark,
                    ),
                  )
                      : null,
                  filled: true,
                  fillColor: card,
                  border: OutlineInputBorder(
                    borderRadius:
                    BorderRadius.circular(15),
                    borderSide: const BorderSide(
                      color: border,
                    ),
                  ),
                  enabledBorder:
                  OutlineInputBorder(
                    borderRadius:
                    BorderRadius.circular(15),
                    borderSide: const BorderSide(
                      color: border,
                    ),
                  ),
                  focusedBorder:
                  OutlineInputBorder(
                    borderRadius:
                    BorderRadius.circular(15),
                    borderSide: const BorderSide(
                      color: primary,
                      width: 1.5,
                    ),
                  ),
                ),
              ),
            ),

            Expanded(
              child: StreamBuilder<
                  List<CourseModel>>(
                stream:
                FirebaseService.getCourses(),
                builder: (
                    context,
                    snapshot,
                    ) {
                  if (snapshot.connectionState ==
                      ConnectionState.waiting) {
                    return const Center(
                      child:
                      CircularProgressIndicator(
                        color: primary,
                      ),
                    );
                  }

                  if (snapshot.hasError) {
                    return Center(
                      child: Padding(
                        padding:
                        const EdgeInsets.all(25),
                        child: Column(
                          mainAxisSize:
                          MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons
                                  .cloud_off_outlined,
                              color:
                              Colors.redAccent,
                              size: 45,
                            ),
                            const SizedBox(
                              height: 12,
                            ),
                            const Text(
                              'Unable to load courses',
                              style: TextStyle(
                                color: dark,
                                fontSize: 17,
                                fontWeight:
                                FontWeight.w700,
                              ),
                            ),
                            const SizedBox(
                              height: 6,
                            ),
                            Text(
                              'Please check your Firebase connection.',
                              textAlign:
                              TextAlign.center,
                              style: TextStyle(
                                color: dark
                                    .withOpacity(0.6),
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  }

                  final courses =
                  _filterCourses(
                    snapshot.data ?? [],
                  );

                  if (courses.isEmpty) {
                    return Center(
                      child: Padding(
                        padding:
                        const EdgeInsets.all(25),
                        child: Column(
                          mainAxisSize:
                          MainAxisSize.min,
                          children: [
                            Container(
                              width: 72,
                              height: 72,
                              decoration:
                              BoxDecoration(
                                color: primary
                                    .withOpacity(
                                    0.10),
                                shape:
                                BoxShape.circle,
                              ),
                              child: const Icon(
                                Icons
                                    .menu_book_outlined,
                                color: primary,
                                size: 34,
                              ),
                            ),
                            const SizedBox(
                              height: 15,
                            ),
                            const Text(
                              'No Courses Found',
                              style: TextStyle(
                                color: dark,
                                fontSize: 18,
                                fontWeight:
                                FontWeight.w700,
                              ),
                            ),
                            const SizedBox(
                              height: 6,
                            ),
                            Text(
                              _searchText.isEmpty
                                  ? 'Add your first course to get started.'
                                  : 'Try another search term.',
                              textAlign:
                              TextAlign.center,
                              style: TextStyle(
                                color: dark
                                    .withOpacity(0.6),
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  }

                  return ListView.separated(
                    padding:
                    const EdgeInsets.fromLTRB(
                      20,
                      0,
                      20,
                      90,
                    ),
                    itemCount: courses.length,
                    separatorBuilder:
                        (_, __) =>
                    const SizedBox(
                      height: 12,
                    ),
                    itemBuilder:
                        (context, index) {
                      final course =
                      courses[index];

                      return _courseCard(
                        course,
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _courseCard(
      CourseModel course,
      ) {
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: card,
        borderRadius:
        BorderRadius.circular(18),
        border: Border.all(
          color: border,
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 55,
            height: 55,
            decoration: BoxDecoration(
              color: primary.withOpacity(0.11),
              borderRadius:
              BorderRadius.circular(15),
            ),
            child: Icon(
              course.icon,
              color: primary,
              size: 28,
            ),
          ),

          const SizedBox(width: 14),

          Expanded(
            child: Column(
              crossAxisAlignment:
              CrossAxisAlignment.start,
              children: [
                Text(
                  course.title,
                  maxLines: 1,
                  overflow:
                  TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: dark,
                    fontSize: 16,
                    fontWeight:
                    FontWeight.w700,
                  ),
                ),

                const SizedBox(height: 5),

                Text(
                  course.description,
                  maxLines: 2,
                  overflow:
                  TextOverflow.ellipsis,
                  style: TextStyle(
                    color:
                    dark.withOpacity(0.60),
                    fontSize: 12.5,
                    height: 1.3,
                  ),
                ),

                const SizedBox(height: 8),

                Wrap(
                  spacing: 6,
                  runSpacing: 5,
                  children: [
                    _tag(course.category),
                    _tag(course.level),
                    _tag(course.lessons),
                  ],
                ),
              ],
            ),
          ),

          const SizedBox(width: 8),

          PopupMenuButton<String>(
            color: card,
            icon: const Icon(
              Icons.more_vert_rounded,
              color: dark,
            ),
            onSelected: (value) {
              if (value == 'edit') {
                _showCourseForm(
                  course: course,
                );
              } else if (value == 'delete') {
                _deleteCourse(course);
              }
            },
            itemBuilder: (context) => [
              const PopupMenuItem(
                value: 'edit',
                child: Row(
                  children: [
                    Icon(
                      Icons.edit_outlined,
                      size: 20,
                      color: primary,
                    ),
                    SizedBox(width: 10),
                    Text('Edit Course'),
                  ],
                ),
              ),
              const PopupMenuItem(
                value: 'delete',
                child: Row(
                  children: [
                    Icon(
                      Icons.delete_outline,
                      size: 20,
                      color: Colors.redAccent,
                    ),
                    SizedBox(width: 10),
                    Text('Delete Course'),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _tag(String text) {
    return Container(
      padding:
      const EdgeInsets.symmetric(
        horizontal: 8,
        vertical: 4,
      ),
      decoration: BoxDecoration(
        color: primary.withOpacity(0.08),
        borderRadius:
        BorderRadius.circular(7),
      ),
      child: Text(
        text,
        style: const TextStyle(
          color: primary,
          fontSize: 10.5,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}