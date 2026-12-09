# 📚 Course Enrollment Application

A Flutter-based Course Enrollment and Management Application that provides a simple and user-friendly platform for students to explore courses, enroll in learning programs, and manage their learning activities. The application also provides administrative functionality to manage courses and monitor the application.

---

## 📌 Table of Contents

1. [About the Project](#-about-the-project)
2. [Project Objectives](#-project-objectives)
3. [Key Features](#-key-features)
4. [Application Modules](#-application-modules)
5. [Technologies Used](#-technologies-used)
6. [Firebase Integration](#-firebase-integration)
7. [Project Structure](#-project-structure)
8. [Application Workflow](#-application-workflow)
9. [Installation and Setup](#-installation-and-setup)
10. [How to Run the Project](#-how-to-run-the-project)
11. [Dependencies](#-dependencies)
12. [Security](#-security)
13. [Future Enhancements](#-future-enhancements)
14. [Conclusion](#-conclusion)
15. [Author](#-author)

---

## 📖 About the Project

The **Course Enrollment Application** is a mobile application developed using Flutter and Dart. It is designed to make online course discovery and enrollment easier for students.

The application provides two main sections:

- **User Module:** Allows students to register, log in, explore available courses, search for courses, save their favourite courses, view course details, and access their profile.
- **Admin Module:** Allows administrators to manage course information and maintain the available courses in the application.

The application uses Firebase services for authentication and cloud-based data management. Cloud Firestore is used to store and retrieve dynamic course information.

The application follows a clean and professional user interface with a light beige and brown colour theme.

## 🎯 Project Objectives

- To provide an easy-to-use online course enrollment platform.
- To allow students to explore different learning opportunities.
- To provide secure user authentication.
- To make course information dynamic using Firebase.
- To allow administrators to add, edit, update, and manage courses.
- To provide an organized learning experience.
- To reduce manual course management work.
- To provide a user-friendly and responsive application interface.

## ✨ Key Features

### 1. User Authentication

- User registration and login.
- Firebase Authentication integration.
- Email and password authentication.
- Input validation for registration and login.
- Password visibility option.
- Forgot Password functionality.
- Google Sign-In dependency included in the project.

### 2. Home Screen

- Professional and user-friendly dashboard.
- Personalized welcome message.
- Display of available courses.
- Course categories.
- Search functionality.
- Navigation between application sections.

### 3. Dynamic Course Management

- Courses are stored in Firebase Cloud Firestore.
- Courses are retrieved dynamically.
- Administrators can add new courses.
- Existing course information can be updated.
- Courses can be managed from the admin section.
- Changes to course data can be reflected in the user application.

### 4. Course Categories

The application organizes courses into different categories:

- Programming
- Web Development
- Database
- Design
- Mobile App Development
- Artificial Intelligence and Machine Learning
- Cloud Computing
- Cyber Security
- Data Science
- Business
- Other

### 5. Search Courses

- Search courses by name.
- Quickly find relevant courses.
- Display matching search results.
- Clear the search to return to the normal category view.

### 6. Saved Courses

- Save favourite courses.
- Access saved courses separately.
- Manage the saved course list.

### 7. Course Details

- View selected course information.
- Access course details.
- Explore the learning content associated with a course.
- Navigate to the lesson section.

### 8. Learning Videos

- Video player integration using the Video Player package.
- Support for learning videos within the course experience.
- Video-based learning support.

### 9. User Profile

- View user profile information.
- Display registered user details.
- Access profile information.
- Manage user-related information.

### 10. Notification Module

- Dedicated notification screen.
- Firebase integration for notification-related data.
- Display notification information to users.

### 11. Admin Module

- Separate admin dashboard.
- Course management functionality.
- Add new courses.
- Edit existing course information.
- Manage available courses.
- Maintain dynamic course records.

### 12. Professional UI Design

- Light beige and brown colour theme.
- Clean and organized layouts.
- User-friendly navigation.
- Consistent application styling.
- Responsive Flutter interface.

---

## 👥 Application Modules

### A. User Module

The User Module is designed for students who want to explore and enroll in courses.

**Main functionalities:**

1. User Registration
2. User Login
3. Forgot Password
4. Home Dashboard
5. Browse Courses
6. Search Courses
7. Browse Course Categories
8. Save Favourite Courses
9. View Course Details
10. Access Learning Lessons
11. Watch Learning Videos
12. View Notifications
13. Manage User Profile
14. Logout

### B. Admin Module

The Admin Module is designed to manage the application's course information.

**Main functionalities:**

1. Admin Login
2. Admin Dashboard
3. Add New Courses
4. View Available Courses
5. Edit Course Information
6. Manage Courses
7. Update Course Data

**Note:** Admin access and permissions should be configured securely through the authentication and backend rules.

---

## 🛠️ Technologies Used

| Technology | Purpose |
|---|---|
| Flutter | Cross-platform application development |
| Dart | Programming language |
| Firebase Authentication | User authentication |
| Cloud Firestore | Cloud database |
| Google Sign-In | Google authentication integration |
| SharedPreferences | Local data storage |
| Google Fonts | Typography and fonts |
| Video Player | Course video playback |
| PDF | PDF document generation support |
| Printing | Printing support |
| Material Design | User interface components |
| Git & GitHub | Version control and project hosting |

---

## 🔥 Firebase Integration

Firebase is used as the backend service of the application.

### 1. Firebase Authentication

Firebase Authentication provides user authentication functionality.

It supports:
- User sign-in.
- User account registration.
- Email and password authentication.
- Password reset functionality.

### 2. Cloud Firestore

Cloud Firestore is used as the cloud database.

It helps to:
- Store course information.
- Retrieve course records.
- Update course details.
- Manage dynamic course data.
- Store notification-related information.

### 3. SharedPreferences

SharedPreferences is used for local storage of selected application data and user preferences.

---

## 📂 Project Structure

The project follows a modular Flutter folder structure.

```text
Course-Enrollment-Application/
│
├── android/
├── ios/
├── linux/
├── macos/
├── windows/
├── web/
│
├── assets/
│   ├── images/
│   └── videos/
│
├── lib/
│   │
│   ├── main.dart
│   │
│   ├── screens/
│   │   ├── splash_screen.dart
│   │   ├── login_screen.dart
│   │   ├── signup_screen.dart
│   │   ├── home_screen.dart
│   │   ├── profile_screen.dart
│   │   ├── course_detail_screen.dart
│   │   ├── lesson_screen.dart
│   │   └── notification_screen.dart
│   │
│   ├── admin/
│   │   ├── admin_dashboard.dart
│   │   └── course_management_screen.dart
│   │
│   ├── services/
│   │   └── storage_service.dart
│   │
│   └── models/
│
├── test/
│
├── pubspec.yaml
├── pubspec.lock
├── analysis_options.yaml
├── .gitignore
└── README.md
```

*Note: This is a logical project structure based on the discussed application modules. Verify the actual filenames and folders against your local `lib` directory before treating it as an exact file inventory.*

---

## 🔄 Application Workflow

```text
             Start Application
                    |
                    v
                Splash Screen
                    |
                    v
              Login / Sign Up
                    |
                    v
              Authentication
                    |
             +------+------+
             |             |
             v             v
         User Login     Admin Login
             |             |
             v             v
         Home Screen   Admin Dashboard
             |             |
             v             v
       Browse Courses   Manage Courses
             |             |
             v             v
       Search / Filter   Add / Edit Courses
             |             |
             v             v
       Course Details   Firebase Database
             |
             v
        Lessons / Videos
             |
             v
       Profile / Saved Courses
             |
             v
            Logout
```

---

## 💻 Installation and Setup

Follow these steps to run the project on your computer.

### Step 1: Install Required Software

Install the following:

- Flutter SDK
- Dart SDK (included with Flutter)
- Android Studio
- Visual Studio Code (optional)
- Git
- Firebase CLI
- FlutterFire CLI

### Step 2: Clone the Repository

Open your terminal and execute:

```bash
git clone https://github.com/memonsabaa2508-ship-it/Course-Enrollment-Application.git
```

### Step 3: Open the Project

```bash
cd Course-Enrollment-Application
```

### Step 4: Install Dependencies

```bash
flutter pub get
```

### Step 5: Configure Firebase

1. Open the Firebase Console.
2. Create or select your Firebase project.
3. Register your Android application.
4. Use the correct Android package name.
5. Enable Firebase Authentication.
6. Configure the required sign-in methods.
7. Create a Cloud Firestore database.
8. Configure Firebase for your Flutter application.

Install FlutterFire CLI if required:

```bash
dart pub global activate flutterfire_cli
```

Install the official Firebase CLI and log in:

```bash
firebase login
```

Configure Firebase:

```bash
flutterfire configure
```

This configuration generates the Firebase options file for your application.

**Important:** Do not upload private credentials, service account keys, or other sensitive Firebase configuration secrets to a public repository.

### Step 6: Run the Application

```bash
flutter run
```

---

## 📦 Dependencies

The project uses the following main packages:

```yaml
dependencies:
  flutter:
    sdk: flutter

  cupertino_icons: ^1.0.8
  google_fonts: ^6.2.1
  shared_preferences: ^2.5.3
  google_sign_in: ^7.2.0

  firebase_core: ^4.15.0
  cloud_firestore: ^6.10.0
  firebase_auth: ^6.7.0

  video_player: ^2.14.1
  pdf: ^3.13.1
  printing: ^5.15.1
```

Development dependency:

```yaml
dev_dependencies:
  flutter_test:
    sdk: flutter

  flutter_lints: ^6.0.0
```

---

## 🔐 Security

The application uses Firebase Authentication for user authentication.

Recommended security practices:

- Use Firebase Authentication for account management.
- Configure appropriate Firestore Security Rules.
- Restrict admin operations to authorized administrators.
- Never expose private API keys or service account credentials.
- Validate user input.
- Avoid storing plain-text passwords in local storage.

---

## 🚀 Future Enhancements

The following features can be considered for future development:

- Online payment integration.
- Course completion certificates.
- Student progress tracking.
- Course ratings and reviews.
- Advanced course recommendations.
- Live classes and interactive sessions.
- Improved admin analytics dashboard.
- Push notifications.
- More learning resources and quizzes.

---

## 🎓 Conclusion

The Course Enrollment Application provides a digital platform for managing and exploring educational courses.

By combining Flutter with Firebase Authentication and Cloud Firestore, the application provides a dynamic and organized course management experience.

The project focuses on improving accessibility to learning resources, simplifying course management for administrators, and providing students with an easy-to-use learning platform.

---

## 👩‍💻 Author

**Sabaa Memon**

**Project Name:** Course Enrollment Application

**Technology:** Flutter & Firebase

**GitHub Repository:**

https://github.com/memonsabaa2508-ship-it/Course-Enrollment-Application

---

⭐ If you find this project useful, consider giving the repository a star!

**Thank you for visiting the Course Enrollment Application repository!**
