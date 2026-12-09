import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/course_model.dart';

class FirebaseService {
  static final FirebaseFirestore _firestore =
      FirebaseFirestore.instance;

  static final CollectionReference<Map<String, dynamic>>
  _coursesCollection = _firestore.collection('courses');

  // --------------------------------------------------
  // ADD COURSE
  // --------------------------------------------------

  static Future<void> addCourse(CourseModel course) async {
    await _coursesCollection.add(
      course.toMap(),
    );
  }

  // --------------------------------------------------
  // UPDATE COURSE
  // --------------------------------------------------

  static Future<void> updateCourse(CourseModel course) async {
    if (course.id.isEmpty) {
      throw Exception('Course ID is missing.');
    }

    await _coursesCollection
        .doc(course.id)
        .update(course.toMap());
  }

  // --------------------------------------------------
  // DELETE COURSE
  // --------------------------------------------------

  static Future<void> deleteCourse(String courseId) async {
    if (courseId.isEmpty) {
      throw Exception('Course ID is missing.');
    }

    await _coursesCollection
        .doc(courseId)
        .delete();
  }

  // --------------------------------------------------
  // GET ALL COURSES
  // --------------------------------------------------

  static Stream<List<CourseModel>> getCourses() {
    return _coursesCollection
        .orderBy('title')
        .snapshots()
        .map(
          (snapshot) {
        return snapshot.docs.map(
              (doc) {
            return CourseModel.fromMap(
              doc.data(),
              doc.id,
            );
          },
        ).toList();
      },
    );
  }

  // --------------------------------------------------
  // GET SINGLE COURSE
  // --------------------------------------------------

  static Future<CourseModel?> getCourse(
      String courseId,
      ) async {
    final document =
    await _coursesCollection.doc(courseId).get();

    if (!document.exists) {
      return null;
    }

    return CourseModel.fromMap(
      document.data()!,
      document.id,
    );
  }
}