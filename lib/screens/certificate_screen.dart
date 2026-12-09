import 'dart:typed_data';
import 'dart:ui' as ui;
import 'dart:io' show Platform;

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

import '../services/storage_service.dart';

class CertificateScreen extends StatefulWidget {
  const CertificateScreen({super.key});

  @override
  State<CertificateScreen> createState() => _CertificateScreenState();
}

class _CertificateScreenState extends State<CertificateScreen> {
  static const Color backgroundColor = Color(0xFFFFF9EF);
  static const Color cardColor = Color(0xFFFFFCF5);
  static const Color primaryColor = Color(0xFFAD804D);
  static const Color darkColor = Color(0xFF5C4532);
  static const Color borderColor = Color(0xFFE4C99F);
  static const Color greyColor = Color(0xFF898074);
  static const Color lightBrown = Color(0xFFF4E6CF);
  static const Color successColor = Color(0xFF6F8F72);

  late Future<List<Map<String, dynamic>>> _certificatesFuture;

  bool _isGeneratingPdf = false;

  @override
  void initState() {
    super.initState();
    _certificatesFuture = _loadCertificates();
  }

  void _refreshCertificates() {
    setState(() {
      _certificatesFuture = _loadCertificates();
    });
  }

  Future<String> _getEmail() async {
    final authEmail = FirebaseAuth.instance.currentUser?.email;

    if (authEmail != null && authEmail.trim().isNotEmpty) {
      return authEmail.trim().toLowerCase();
    }

    return (await StorageService.getEmail()).trim().toLowerCase();
  }

  Future<String> _getUserId() async {
    final user = FirebaseAuth.instance.currentUser;

    if (user != null) {
      return user.uid;
    }

    return _getEmail();
  }

  Future<String> _getUserName(String email) async {
    final savedName = (await StorageService.getName()).trim();

    if (savedName.isNotEmpty) {
      return savedName;
    }

    final displayName =
    FirebaseAuth.instance.currentUser?.displayName?.trim();

    if (displayName != null && displayName.isNotEmpty) {
      return displayName;
    }

    if (email.isNotEmpty) {
      try {
        final result = await FirebaseFirestore.instance
            .collection('users')
            .where('email', isEqualTo: email)
            .limit(1)
            .get();

        if (result.docs.isNotEmpty) {
          final data = result.docs.first.data();
          final name =
          (data['name'] ?? data['userName'] ?? '').toString().trim();

          if (name.isNotEmpty) return name;
        }
      } catch (_) {
        // Fallback name will be used.
      }
    }

    return 'Student';
  }

  Future<List<Map<String, dynamic>>> _loadCertificates() async {
    final email = await _getEmail();
    final userId = await _getUserId();

    if (email.isEmpty && userId.isEmpty) return [];

    final firestore = FirebaseFirestore.instance;
    final Map<String, Map<String, dynamic>> unique = {};

    if (FirebaseAuth.instance.currentUser != null && userId.isNotEmpty) {
      final result = await firestore
          .collection('certificates')
          .where('userId', isEqualTo: userId)
          .get();

      for (final doc in result.docs) {
        unique[doc.id] = {
          ...doc.data(),
          'certificateId': doc.data()['certificateId'] ?? doc.id,
        };
      }
    }

    if (email.isNotEmpty) {
      final result = await firestore
          .collection('certificates')
          .where('userEmail', isEqualTo: email)
          .get();

      for (final doc in result.docs) {
        unique[doc.id] = {
          ...doc.data(),
          'certificateId': doc.data()['certificateId'] ?? doc.id,
        };
      }
    }

    final certificates = unique.values.toList();

    certificates.sort((a, b) {
      return _readDate(b['completedAt'] ?? b['issuedAt'])
          .compareTo(_readDate(a['completedAt'] ?? a['issuedAt']));
    });

    return certificates;
  }

  DateTime _readDate(dynamic value) {
    if (value is Timestamp) return value.toDate();
    if (value is DateTime) return value;
    if (value is String) {
      return DateTime.tryParse(value) ?? DateTime(2000);
    }
    return DateTime(2000);
  }

  String _formatDate(dynamic value) {
    final date = _readDate(value);

    if (date.year == 2000) return 'Date not available';

    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
    ];

    return '${date.day.toString().padLeft(2, '0')} '
        '${months[date.month - 1]} ${date.year}';
  }

  // Load the project's logo from assets/images/logo.png.
  Future<Uint8List?> _loadLogoBytes() async {
    try {
      final data = await rootBundle.load('assets/images/logo.png');
      return data.buffer.asUint8List();
    } catch (_) {
      return null;
    }
  }

  String _safeFileName(String value) {
    final cleaned = value
        .replaceAll(RegExp(r'[\\/:*?"<>|]'), '_')
        .replaceAll(RegExp(r'\s+'), '_')
        .trim();

    return cleaned.isEmpty ? 'Course_Certificate' : cleaned;
  }

  Future<Uint8List> _createCertificatePdf({
    required String studentName,
    required String courseName,
    required String certificateId,
    required String completedDate,
  }) async {
    final document = pw.Document();
    final logoBytes = await _loadLogoBytes();

    final logo = logoBytes != null
        ? pw.MemoryImage(logoBytes)
        : null;

    final regularFont = pw.Font.helvetica();
    final boldFont = pw.Font.helveticaBold();
    final italicFont = pw.Font.helveticaOblique();

    document.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4.landscape,
        margin: pw.EdgeInsets.zero,
        theme: pw.ThemeData.withFont(
          base: regularFont,
          bold: boldFont,
          italic: italicFont,
        ),
        build: (context) {
          return pw.Container(
            color: PdfColor.fromHex('#FFFCF5'),
            child: pw.Stack(
              children: [
                pw.Positioned.fill(
                  child: pw.CustomPaint(
                    painter: (canvas, size) {
                      final gold = PdfColor.fromHex('#E4C99F');
                      final darkGold = PdfColor.fromHex('#AD804D');

                      canvas
                        ..setStrokeColor(gold)
                        ..setLineWidth(1.1);

                      // Top-left decorative curves.
                      canvas
                        ..moveTo(0, 95)
                        ..curveTo(45, 55, 55, 25, 82, 0)
                        ..strokePath();

                      canvas
                        ..moveTo(0, 65)
                        ..curveTo(28, 42, 35, 18, 52, 0)
                        ..strokePath();

                      // Bottom-right decorative curves.
                      canvas
                        ..moveTo(size.x, size.y - 95)
                        ..curveTo(
                          size.x - 45,
                          size.y - 55,
                          size.x - 55,
                          size.y - 25,
                          size.x - 82,
                          size.y,
                        )
                        ..strokePath();

                      canvas
                        ..moveTo(size.x, size.y - 65)
                        ..curveTo(
                          size.x - 28,
                          size.y - 42,
                          size.x - 35,
                          size.y - 18,
                          size.x - 52,
                          size.y,
                        )
                        ..strokePath();

                      // Four decorative corners.
                      canvas
                        ..setStrokeColor(darkGold)
                        ..setLineWidth(2);

                      const m = 18.0;
                      const l = 22.0;

                      canvas
                        ..moveTo(m, m + l)
                        ..lineTo(m, m)
                        ..lineTo(m + l, m)
                        ..strokePath();

                      canvas
                        ..moveTo(size.x - m - l, m)
                        ..lineTo(size.x - m, m)
                        ..lineTo(size.x - m, m + l)
                        ..strokePath();

                      canvas
                        ..moveTo(m, size.y - m - l)
                        ..lineTo(m, size.y - m)
                        ..lineTo(m + l, size.y - m)
                        ..strokePath();

                      canvas
                        ..moveTo(size.x - m - l, size.y - m)
                        ..lineTo(size.x - m, size.y - m)
                        ..lineTo(size.x - m, size.y - m - l)
                        ..strokePath();
                    },
                  ),
                ),

                pw.Positioned.fill(
                  child: pw.Container(
                    margin: const pw.EdgeInsets.all(15),
                    decoration: pw.BoxDecoration(
                      border: pw.Border.all(
                        color: PdfColor.fromHex('#E4C99F'),
                        width: 1.2,
                      ),
                    ),
                  ),
                ),

                pw.Padding(
                  padding: const pw.EdgeInsets.fromLTRB(48, 28, 48, 25),
                  child: pw.Column(
                    mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                    children: [
                      pw.SizedBox(height: 1),

                      // Logo
                      if (logo != null)
                        pw.Image(
                          logo,
                          width: 65,
                          height: 55,
                          fit: pw.BoxFit.contain,
                        )
                      else
                        pw.Text(
                          '◆',
                          style: pw.TextStyle(
                            font: boldFont,
                            fontSize: 43,
                            color: PdfColor.fromHex('#AD804D'),
                          ),
                        ),

                      pw.SizedBox(height: 7),

                      pw.Text(
                        'CERTIFICATE',
                        textAlign: pw.TextAlign.center,
                        style: pw.TextStyle(
                          font: boldFont,
                          fontSize: 35,
                          letterSpacing: 4,
                          color: PdfColor.fromHex('#5C4532'),
                        ),
                      ),

                      pw.Row(
                        mainAxisAlignment: pw.MainAxisAlignment.center,
                        children: [
                          pw.Container(
                            width: 35,
                            height: 1,
                            color: PdfColor.fromHex('#AD804D'),
                          ),
                          pw.SizedBox(width: 13),
                          pw.Text(
                            'O F   C O M P L E T I O N',
                            style: pw.TextStyle(
                              font: boldFont,
                              fontSize: 10,
                              color: PdfColor.fromHex('#AD804D'),
                            ),
                          ),
                          pw.SizedBox(width: 13),
                          pw.Container(
                            width: 35,
                            height: 1,
                            color: PdfColor.fromHex('#AD804D'),
                          ),
                        ],
                      ),

                      pw.SizedBox(height: 8),

                      pw.Text(
                        'This certificate is proudly presented to',
                        style: pw.TextStyle(
                          font: regularFont,
                          fontSize: 12,
                          color: PdfColor.fromHex('#898074'),
                        ),
                      ),

                      pw.SizedBox(height: 3),

                      pw.Text(
                        studentName,
                        textAlign: pw.TextAlign.center,
                        style: pw.TextStyle(
                          font: italicFont,
                          fontSize: 31,
                          color: PdfColor.fromHex('#5C4532'),
                        ),
                      ),

                      pw.Row(
                        mainAxisAlignment: pw.MainAxisAlignment.center,
                        children: [
                          pw.Container(
                            width: 80,
                            height: 1,
                            color: PdfColor.fromHex('#AD804D'),
                          ),
                          pw.Padding(
                            padding: const pw.EdgeInsets.symmetric(
                              horizontal: 12,
                            ),
                            child: pw.Text(
                              '◆',
                              style: pw.TextStyle(
                                font: boldFont,
                                fontSize: 12,
                                color: PdfColor.fromHex('#AD804D'),
                              ),
                            ),
                          ),
                          pw.Container(
                            width: 80,
                            height: 1,
                            color: PdfColor.fromHex('#AD804D'),
                          ),
                        ],
                      ),

                      pw.Text(
                        'for successfully completing the course',
                        style: pw.TextStyle(
                          font: regularFont,
                          fontSize: 12,
                          color: PdfColor.fromHex('#898074'),
                        ),
                      ),

                      pw.SizedBox(height: 2),

                      pw.Text(
                        courseName,
                        textAlign: pw.TextAlign.center,
                        style: pw.TextStyle(
                          font: boldFont,
                          fontSize: 25,
                          color: PdfColor.fromHex('#AD804D'),
                        ),
                      ),

                      pw.SizedBox(height: 7),

                      pw.Container(
                        width: double.infinity,
                        height: 1,
                        color: PdfColor.fromHex('#E4C99F'),
                      ),

                      pw.SizedBox(height: 8),

                      pw.Row(
                        crossAxisAlignment: pw.CrossAxisAlignment.start,
                        children: [
                          pw.Expanded(
                            child: pw.Column(
                              crossAxisAlignment:
                              pw.CrossAxisAlignment.start,
                              children: [
                                pw.Text(
                                  'COMPLETION DATE',
                                  style: pw.TextStyle(
                                    font: boldFont,
                                    fontSize: 8,
                                    color: PdfColor.fromHex('#898074'),
                                  ),
                                ),
                                pw.SizedBox(height: 4),
                                pw.Text(
                                  completedDate,
                                  style: pw.TextStyle(
                                    font: boldFont,
                                    fontSize: 10,
                                    color: PdfColor.fromHex('#5C4532'),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          pw.SizedBox(width: 30),
                          pw.Expanded(
                            child: pw.Column(
                              crossAxisAlignment:
                              pw.CrossAxisAlignment.start,
                              children: [
                                pw.Text(
                                  'CERTIFICATE ID',
                                  style: pw.TextStyle(
                                    font: boldFont,
                                    fontSize: 8,
                                    color: PdfColor.fromHex('#898074'),
                                  ),
                                ),
                                pw.SizedBox(height: 4),
                                pw.Text(
                                  certificateId.isEmpty
                                      ? 'Not available'
                                      : certificateId,
                                  style: pw.TextStyle(
                                    font: boldFont,
                                    fontSize: 9,
                                    color: PdfColor.fromHex('#5C4532'),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),

                      pw.SizedBox(height: 7),

                      pw.Text(
                        'COURSE ENROLLMENT   •   LEARN & GROW',
                        textAlign: pw.TextAlign.center,
                        style: pw.TextStyle(
                          font: boldFont,
                          fontSize: 9,
                          letterSpacing: 1.5,
                          color: PdfColor.fromHex('#5C4532'),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );

    return document.save();
  }

  Future<void> _downloadCertificate(
      Map<String, dynamic> certificate,
      String studentName,
      ) async {
    if (_isGeneratingPdf) return;

    setState(() => _isGeneratingPdf = true);

    try {
      final courseName =
      (certificate['courseName'] ?? 'Course').toString();

      final certificateId =
      (certificate['certificateId'] ?? '').toString();

      final date = _formatDate(
        certificate['completedAt'] ?? certificate['issuedAt'],
      );

      final bytes = await _createCertificatePdf(
        studentName: studentName,
        courseName: courseName,
        certificateId: certificateId,
        completedDate: date,
      );

      await Printing.sharePdf(
        bytes: bytes,
        filename: '${_safeFileName(courseName)}_Certificate.pdf',
      );
    } catch (e) {
      _showMessage('Could not create PDF. Please try again.');
    } finally {
      if (mounted) setState(() => _isGeneratingPdf = false);
    }
  }

  Future<void> _printCertificate(
      Map<String, dynamic> certificate,
      String studentName,
      ) async {
    if (_isGeneratingPdf) return;

    setState(() => _isGeneratingPdf = true);

    try {
      final courseName =
      (certificate['courseName'] ?? 'Course').toString();

      final certificateId =
      (certificate['certificateId'] ?? '').toString();

      final date = _formatDate(
        certificate['completedAt'] ?? certificate['issuedAt'],
      );

      final bytes = await _createCertificatePdf(
        studentName: studentName,
        courseName: courseName,
        certificateId: certificateId,
        completedDate: date,
      );

      await Printing.layoutPdf(
        onLayout: (_) async => bytes,
        name: '${_safeFileName(courseName)}_Certificate.pdf',
        format: PdfPageFormat.a4.landscape,
      );
    } catch (e) {
      _showMessage('Could not print certificate. Please try again.');
    } finally {
      if (mounted) setState(() => _isGeneratingPdf = false);
    }
  }

  void _showMessage(String message) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: darkColor,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  void _showCertificate(
      Map<String, dynamic> certificate,
      String studentName,
      ) {
    final courseName =
    (certificate['courseName'] ?? 'Course').toString();

    final certificateId =
    (certificate['certificateId'] ?? '').toString();

    final completedDate = _formatDate(
      certificate['completedAt'] ?? certificate['issuedAt'],
    );

    showDialog<void>(
      context: context,
      barrierDismissible: true,
      builder: (dialogContext) {
        final screenWidth = MediaQuery.of(dialogContext).size.width;
        final isWide = screenWidth >= 650;

        return Dialog(
          backgroundColor: Colors.transparent,
          elevation: 0,
          insetPadding: EdgeInsets.symmetric(
            horizontal: isWide ? 28 : 10,
            vertical: 16,
          ),
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxWidth: 1100,
              maxHeight: MediaQuery.of(dialogContext).size.height * 0.94,
            ),
            child: Container(
              padding: const EdgeInsets.all(7),
              decoration: BoxDecoration(
                color: primaryColor,
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: darkColor.withValues(alpha: 0.2),
                    blurRadius: 28,
                    offset: const Offset(0, 12),
                  ),
                ],
              ),
              child: Container(
                decoration: BoxDecoration(
                  color: cardColor,
                  borderRadius: BorderRadius.circular(13),
                  border: Border.all(color: borderColor, width: 1.3),
                ),
                child: Stack(
                  children: [
                    Positioned.fill(
                      child: IgnorePointer(
                        child: CustomPaint(
                          painter: CertificateBackgroundPainter(),
                        ),
                      ),
                    ),
                    SingleChildScrollView(
                      padding: EdgeInsets.symmetric(
                        horizontal: isWide ? 38 : 17,
                        vertical: isWide ? 25 : 19,
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          FutureBuilder<Uint8List?>(
                            future: _loadLogoBytes(),
                            builder: (context, snapshot) {
                              if (snapshot.data != null) {
                                return Image.memory(
                                  snapshot.data!,
                                  width: isWide ? 76 : 58,
                                  height: isWide ? 60 : 48,
                                  fit: BoxFit.contain,
                                );
                              }

                              return Icon(
                                Icons.school_rounded,
                                color: primaryColor,
                                size: isWide ? 62 : 48,
                              );
                            },
                          ),

                          const SizedBox(height: 9),

                          Text(
                            'CERTIFICATE',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: darkColor,
                              fontSize: isWide ? 43 : 28,
                              fontWeight: FontWeight.w800,
                              letterSpacing: isWide ? 4 : 2.5,
                              height: 1.1,
                            ),
                          ),

                          const SizedBox(height: 8),

                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Container(
                                width: isWide ? 48 : 22,
                                height: 1.2,
                                color: primaryColor,
                              ),
                              const SizedBox(width: 12),
                              const Text(
                                'O F   C O M P L E T I O N',
                                style: TextStyle(
                                  color: primaryColor,
                                  fontSize: 10,
                                  fontWeight: FontWeight.w700,
                                  letterSpacing: 1.4,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Container(
                                width: isWide ? 48 : 22,
                                height: 1.2,
                                color: primaryColor,
                              ),
                            ],
                          ),

                          SizedBox(height: isWide ? 25 : 20),

                          const Text(
                            'This certificate is proudly presented to',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: greyColor,
                              fontSize: 13,
                            ),
                          ),

                          const SizedBox(height: 8),

                          Text(
                            studentName.trim().isEmpty
                                ? 'Student'
                                : studentName,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: darkColor,
                              fontSize: isWide ? 37 : 29,
                              fontWeight: FontWeight.w800,
                              fontStyle: FontStyle.italic,
                              letterSpacing: 0.3,
                            ),
                          ),

                          const SizedBox(height: 15),

                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Container(
                                width: isWide ? 100 : 55,
                                height: 1,
                                color: primaryColor,
                              ),
                              const Padding(
                                padding: EdgeInsets.symmetric(horizontal: 12),
                                child: Icon(
                                  Icons.diamond_rounded,
                                  color: primaryColor,
                                  size: 15,
                                ),
                              ),
                              Container(
                                width: isWide ? 100 : 55,
                                height: 1,
                                color: primaryColor,
                              ),
                            ],
                          ),

                          const SizedBox(height: 15),

                          const Text(
                            'for successfully completing the course',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: greyColor,
                              fontSize: 13,
                            ),
                          ),

                          const SizedBox(height: 8),

                          Text(
                            courseName,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: primaryColor,
                              fontSize: isWide ? 29 : 23,
                              fontWeight: FontWeight.w800,
                            ),
                          ),

                          SizedBox(height: isWide ? 27 : 21),

                          const Divider(
                            color: borderColor,
                            thickness: 1.1,
                          ),

                          const SizedBox(height: 16),

                          isWide
                              ? Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(
                                child: _certificateInfo(
                                  icon: Icons.calendar_month_rounded,
                                  label: 'COMPLETION DATE',
                                  value: completedDate,
                                ),
                              ),
                              const SizedBox(width: 35),
                              Expanded(
                                child: _certificateInfo(
                                  icon: Icons.verified_user_rounded,
                                  label: 'CERTIFICATE ID',
                                  value: certificateId.isEmpty
                                      ? 'Not available'
                                      : certificateId,
                                ),
                              ),
                            ],
                          )
                              : Column(
                            children: [
                              _certificateInfo(
                                icon: Icons.calendar_month_rounded,
                                label: 'COMPLETION DATE',
                                value: completedDate,
                              ),
                              const SizedBox(height: 15),
                              _certificateInfo(
                                icon: Icons.verified_user_rounded,
                                label: 'CERTIFICATE ID',
                                value: certificateId.isEmpty
                                    ? 'Not available'
                                    : certificateId,
                              ),
                            ],
                          ),

                          const SizedBox(height: 23),

                          const Text(
                            'COURSE ENROLLMENT',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: darkColor,
                              fontSize: 11,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 1.8,
                            ),
                          ),

                          const SizedBox(height: 5),

                          const Text(
                            'LEARN  •  ENROLL  •  GROW',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: primaryColor,
                              fontSize: 10,
                              fontWeight: FontWeight.w600,
                              letterSpacing: 1.3,
                            ),
                          ),

                          const SizedBox(height: 21),

                          Wrap(
                            alignment: WrapAlignment.center,
                            spacing: 10,
                            runSpacing: 10,
                            children: [
                              ElevatedButton.icon(
                                onPressed: _isGeneratingPdf
                                    ? null
                                    : () => _downloadCertificate(
                                  certificate,
                                  studentName,
                                ),
                                icon: const Icon(
                                  Icons.download_rounded,
                                  size: 19,
                                ),
                                label: const Text('Download PDF'),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: primaryColor,
                                  foregroundColor: Colors.white,
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 19,
                                    vertical: 15,
                                  ),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                ),
                              ),

                              ElevatedButton.icon(
                                onPressed: _isGeneratingPdf
                                    ? null
                                    : () => _printCertificate(
                                  certificate,
                                  studentName,
                                ),
                                icon: const Icon(
                                  Icons.print_rounded,
                                  size: 19,
                                ),
                                label: const Text('Print'),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: primaryColor,
                                  foregroundColor: Colors.white,
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 19,
                                    vertical: 15,
                                  ),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                ),
                              ),

                              OutlinedButton.icon(
                                onPressed: () =>
                                    Navigator.pop(dialogContext),
                                icon: const Icon(Icons.close_rounded, size: 18),
                                label: const Text('Close'),
                                style: OutlinedButton.styleFrom(
                                  foregroundColor: darkColor,
                                  side: const BorderSide(color: borderColor),
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 19,
                                    vertical: 15,
                                  ),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                ),
                              ),
                            ],
                          ),

                          if (_isGeneratingPdf) ...[
                            const SizedBox(height: 15),
                            const CircularProgressIndicator(
                              color: primaryColor,
                            ),
                            const SizedBox(height: 7),
                            const Text(
                              'Preparing your certificate...',
                              style: TextStyle(
                                color: greyColor,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ],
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
  }

  Widget _certificateInfo({
    required IconData icon,
    required String label,
    required String value,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 35,
          height: 35,
          decoration: BoxDecoration(
            color: lightBrown,
            borderRadius: BorderRadius.circular(9),
          ),
          child: Icon(icon, size: 19, color: primaryColor),
        ),
        const SizedBox(width: 11),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: const TextStyle(
                  color: greyColor,
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.8,
                ),
              ),
              const SizedBox(height: 5),
              SelectableText(
                value,
                style: const TextStyle(
                  color: darkColor,
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _messageState({
    required IconData icon,
    required String title,
    required String subtitle,
    required String buttonText,
    required VoidCallback onPressed,
  }) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              height: 84,
              width: 84,
              decoration: BoxDecoration(
                color: lightBrown,
                borderRadius: BorderRadius.circular(24),
              ),
              child: Icon(icon, color: primaryColor, size: 43),
            ),
            const SizedBox(height: 20),
            Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: darkColor,
                fontSize: 19,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 9),
            Text(
              subtitle,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: greyColor,
                fontSize: 13,
                height: 1.5,
              ),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: onPressed,
              style: ElevatedButton.styleFrom(
                backgroundColor: primaryColor,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(
                  horizontal: 28,
                  vertical: 12,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              child: Text(buttonText),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final userEmail =
    (FirebaseAuth.instance.currentUser?.email ?? '').trim().toLowerCase();

    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: AppBar(
        backgroundColor: backgroundColor,
        foregroundColor: darkColor,
        elevation: 0,
        title: const Text(
          'My Certificates',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 21,
          ),
        ),
        actions: [
          IconButton(
            tooltip: 'Refresh certificates',
            onPressed: _refreshCertificates,
            icon: const Icon(Icons.refresh_rounded),
          ),
        ],
      ),
      body: FutureBuilder<List<Map<String, dynamic>>>(
        future: _certificatesFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(color: primaryColor),
            );
          }

          if (snapshot.hasError) {
            return _messageState(
              icon: Icons.cloud_off_rounded,
              title: 'Could not load certificates',
              subtitle:
              'Check your internet connection and Firebase permissions, then try again.',
              buttonText: 'Try again',
              onPressed: _refreshCertificates,
            );
          }

          final certificates = snapshot.data ?? [];

          if (certificates.isEmpty) {
            return _messageState(
              icon: Icons.workspace_premium_outlined,
              title: 'No certificates yet',
              subtitle:
              'Complete every lesson in a course to earn its certificate.',
              buttonText: 'Refresh',
              onPressed: _refreshCertificates,
            );
          }

          return FutureBuilder<String>(
            future: _getUserName(userEmail),
            builder: (context, nameSnapshot) {
              final studentName = nameSnapshot.data ?? 'Student';

              return ListView(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                children: [
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [primaryColor, Color(0xFF8C6746)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: Row(
                      children: [
                        Container(
                          height: 54,
                          width: 54,
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.18),
                            borderRadius: BorderRadius.circular(15),
                          ),
                          child: const Icon(
                            Icons.workspace_premium_rounded,
                            color: Colors.white,
                            size: 31,
                          ),
                        ),
                        const SizedBox(width: 15),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Your Achievements',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 19,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 5),
                              Text(
                                '${certificates.length} certificate${certificates.length == 1 ? '' : 's'} earned',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 13,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const Icon(
                          Icons.verified_rounded,
                          color: Colors.white,
                          size: 27,
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 25),

                  const Text(
                    'Completed Courses',
                    style: TextStyle(
                      color: darkColor,
                      fontSize: 19,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 13),

                  ...certificates.map((certificate) {
                    final courseName =
                    (certificate['courseName'] ?? 'Course').toString();

                    final certificateId =
                    (certificate['certificateId'] ?? '').toString();

                    final dateValue = certificate['completedAt'] ??
                        certificate['issuedAt'];

                    return Container(
                      margin: const EdgeInsets.only(bottom: 14),
                      decoration: BoxDecoration(
                        color: cardColor,
                        borderRadius: BorderRadius.circular(17),
                        border: Border.all(color: borderColor),
                        boxShadow: [
                          BoxShadow(
                            color: darkColor.withValues(alpha: 0.05),
                            blurRadius: 12,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Container(
                                  width: 50,
                                  height: 50,
                                  decoration: BoxDecoration(
                                    color: lightBrown,
                                    borderRadius: BorderRadius.circular(13),
                                  ),
                                  child: const Icon(
                                    Icons.school_rounded,
                                    color: primaryColor,
                                    size: 28,
                                  ),
                                ),
                                const SizedBox(width: 13),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                    CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        courseName,
                                        style: const TextStyle(
                                          color: darkColor,
                                          fontSize: 16,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                      const SizedBox(height: 6),
                                      Text(
                                        'Completed on ${_formatDate(dateValue)}',
                                        style: const TextStyle(
                                          color: greyColor,
                                          fontSize: 12,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const Icon(
                                  Icons.verified_rounded,
                                  color: successColor,
                                  size: 24,
                                ),
                              ],
                            ),

                            const SizedBox(height: 15),

                            Container(
                              padding: const EdgeInsets.all(11),
                              decoration: BoxDecoration(
                                color: backgroundColor,
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Row(
                                children: [
                                  const Icon(
                                    Icons.badge_outlined,
                                    color: primaryColor,
                                    size: 19,
                                  ),
                                  const SizedBox(width: 8),
                                  const Text(
                                    'Certificate ID',
                                    style: TextStyle(
                                      color: greyColor,
                                      fontSize: 11,
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Text(
                                      certificateId.isEmpty
                                          ? 'Not available'
                                          : certificateId,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        color: darkColor,
                                        fontSize: 11,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),

                            const SizedBox(height: 13),

                            SizedBox(
                              width: double.infinity,
                              height: 46,
                              child: ElevatedButton.icon(
                                onPressed: () => _showCertificate(
                                  certificate,
                                  studentName,
                                ),
                                icon: const Icon(
                                  Icons.workspace_premium_outlined,
                                  size: 20,
                                ),
                                label: const Text(
                                  'View Certificate',
                                  style: TextStyle(
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: primaryColor,
                                  foregroundColor: Colors.white,
                                  elevation: 0,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(11),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  }),

                  const SizedBox(height: 12),

                  const Center(
                    child: Text(
                      'COURSE ENROLLMENT • LEARN & GROW',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: greyColor,
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 1.2,
                      ),
                    ),
                  ),
                ],
              );
            },
          );
        },
      ),
    );
  }
}

class CertificateBackgroundPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final gold = Paint()
      ..color = const Color(0xFFEBD7B7)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.1;

    final darkGold = Paint()
      ..color = const Color(0xFFAD804D)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;

    final topLeft = Path()
      ..moveTo(0, 105)
      ..quadraticBezierTo(45, 65, 75, 0)
      ..moveTo(0, 80)
      ..quadraticBezierTo(30, 48, 48, 0)
      ..moveTo(0, 55)
      ..quadraticBezierTo(20, 30, 25, 0);

    canvas.drawPath(topLeft, gold);

    final bottomRight = Path()
      ..moveTo(size.width, size.height - 105)
      ..quadraticBezierTo(
        size.width - 45,
        size.height - 65,
        size.width - 75,
        size.height,
      )
      ..moveTo(size.width, size.height - 80)
      ..quadraticBezierTo(
        size.width - 30,
        size.height - 48,
        size.width - 48,
        size.height,
      )
      ..moveTo(size.width, size.height - 55)
      ..quadraticBezierTo(
        size.width - 20,
        size.height - 30,
        size.width - 25,
        size.height,
      );

    canvas.drawPath(bottomRight, gold);

    const margin = 12.0;
    const length = 20.0;

    final corners = Path()
      ..moveTo(margin, margin + length)
      ..lineTo(margin, margin)
      ..lineTo(margin + length, margin)
      ..moveTo(size.width - margin - length, margin)
      ..lineTo(size.width - margin, margin)
      ..lineTo(size.width - margin, margin + length)
      ..moveTo(margin, size.height - margin - length)
      ..lineTo(margin, size.height - margin)
      ..lineTo(margin + length, size.height - margin)
      ..moveTo(
        size.width - margin - length,
        size.height - margin,
      )
      ..lineTo(size.width - margin, size.height - margin)
      ..lineTo(
        size.width - margin,
        size.height - margin - length,
      );

    canvas.drawPath(corners, darkGold);
  }

  @override
  bool shouldRepaint(covariant CertificateBackgroundPainter oldDelegate) {
    return false;
  }
}