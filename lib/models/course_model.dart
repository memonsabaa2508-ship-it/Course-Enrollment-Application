import 'package:flutter/material.dart';

class CourseModel {
  final String id;
  final String title;
  final String description;
  final String category;
  final String level;
  final String lessons;
  final String iconName;

  const CourseModel({
    this.id = '',
    required this.title,
    required this.description,
    required this.category,
    required this.level,
    required this.lessons,
    required this.iconName,
  });

  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'description': description,
      'category': category,
      'level': level,
      'lessons': lessons,
      'iconName': iconName,
    };
  }

  factory CourseModel.fromMap(
      Map<String, dynamic> map,
      String documentId,
      ) {
    return CourseModel(
      id: documentId,
      title: map['title'] ?? '',
      description: map['description'] ?? '',
      category: map['category'] ?? 'Other',
      level: map['level'] ?? 'Beginner',
      lessons: map['lessons'] ?? '0 Lessons',
      iconName: map['iconName'] ?? 'school',
    );
  }

  IconData get icon {
    switch (iconName) {
      case 'code':
        return Icons.code;

      case 'javascript':
        return Icons.javascript;

      case 'coffee':
        return Icons.coffee;

      case 'language':
        return Icons.language;

      case 'web':
        return Icons.web;

      case 'phone_android':
        return Icons.phone_android;

      case 'android':
        return Icons.android;

      case 'psychology':
        return Icons.psychology;

      case 'smart_toy':
        return Icons.smart_toy_outlined;

      case 'cloud':
        return Icons.cloud_outlined;

      case 'security':
        return Icons.security;

      case 'analytics':
        return Icons.analytics_outlined;

      case 'business':
        return Icons.business_center_outlined;

      case 'database':
        return Icons.storage;

      case 'design':
        return Icons.palette_outlined;

      case 'testing':
        return Icons.bug_report_outlined;

      case 'network':
        return Icons.router_outlined;

      case 'computer':
        return Icons.computer_outlined;

      case 'dashboard':
        return Icons.dashboard_outlined;

      case 'git':
        return Icons.account_tree_outlined;

      default:
        return Icons.school_outlined;
    }
  }
}