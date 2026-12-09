
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class NotificationScreen extends StatefulWidget {
  const NotificationScreen({super.key});

  @override
  State<NotificationScreen> createState() =>
      _NotificationScreenState();
}

class _NotificationScreenState extends State<NotificationScreen> {
  static const Color backgroundColor = Color(0xFFF3EBDD);
  static const Color cardColor = Color(0xFFFFFDF8);
  static const Color primaryColor = Color(0xFFA67C52);
  static const Color darkColor = Color(0xFF5C4632);
  static const Color borderColor = Color(0xFFDCCBB5);
  static const Color lightBrown = Color(0xFFE9D9C2);
  static const Color greyColor = Color(0xFF8D877F);
  static const Color successColor = Color(0xFF6F8F72);

  String userId = '';

  @override
  void initState() {
    super.initState();

    // Get currently logged-in Firebase user UID.
    userId = FirebaseAuth.instance.currentUser?.uid ?? '';
  }

  // Notification icon according to type.
  IconData _getNotificationIcon(String type) {
    switch (type) {
      case 'enrollment':
        return Icons.school_outlined;

      case 'payment':
        return Icons.check_circle_outline;

      case 'course':
        return Icons.menu_book_outlined;

      case 'lesson':
        return Icons.play_lesson_outlined;

      default:
        return Icons.notifications_none_outlined;
    }
  }

  // Notification icon color.
  Color _getNotificationColor(String type) {
    switch (type) {
      case 'payment':
        return successColor;

      case 'enrollment':
        return primaryColor;

      case 'course':
        return const Color(0xFFC19A6B);

      case 'lesson':
        return const Color(0xFF8D765B);

      default:
        return primaryColor;
    }
  }

  // Format notification date and time.
  String _formatTime(Timestamp? timestamp) {
    if (timestamp == null) {
      return 'Just now';
    }

    final date = timestamp.toDate();
    final now = DateTime.now();

    final difference = now.difference(date);

    if (difference.isNegative) {
      return 'Just now';
    }

    if (difference.inMinutes < 1) {
      return 'Just now';
    }

    if (difference.inMinutes < 60) {
      return '${difference.inMinutes} min ago';
    }

    if (difference.inHours < 24) {
      return '${difference.inHours} hr ago';
    }

    if (difference.inDays == 1) {
      return 'Yesterday';
    }

    if (difference.inDays < 7) {
      return '${difference.inDays} days ago';
    }

    return '${date.day}/${date.month}/${date.year}';
  }

  // Mark one notification as read.
  Future<void> _markAsRead(String documentId) async {
    try {
      await FirebaseFirestore.instance
          .collection('notifications')
          .doc(documentId)
          .update({
        'isRead': true,
      });
    } catch (e) {
      debugPrint('Mark notification as read error: $e');

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Unable to update notification.'),
        ),
      );
    }
  }

  // Mark all notifications as read.
  Future<void> _markAllAsRead(
      List<QueryDocumentSnapshot<Map<String, dynamic>>> documents,
      ) async {
    try {
      final batch = FirebaseFirestore.instance.batch();

      for (final document in documents) {
        final data = document.data();

        if (data['isRead'] != true &&
            data['userId'] == userId) {
          batch.update(
            document.reference,
            {'isRead': true},
          );
        }
      }

      await batch.commit();

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('All notifications marked as read.'),
          backgroundColor: successColor,
        ),
      );
    } catch (e) {
      debugPrint('Mark all notifications error: $e');

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Unable to update notifications.'),
        ),
      );
    }
  }

  // Notification card UI.
  Widget _notificationCard(
      QueryDocumentSnapshot<Map<String, dynamic>> document,
      ) {
    final data = document.data();

    final String title =
        data['title']?.toString() ?? 'Notification';

    final String message =
        data['message']?.toString() ?? '';

    final String type =
        data['type']?.toString() ?? 'general';

    final bool isRead = data['isRead'] == true;

    final Timestamp? createdAt =
    data['createdAt'] is Timestamp
        ? data['createdAt'] as Timestamp
        : null;

    final Color iconColor = _getNotificationColor(type);

    return InkWell(
      onTap: () {
        if (!isRead) {
          _markAsRead(document.id);
        }
      },
      borderRadius: BorderRadius.circular(16),
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(15),
        decoration: BoxDecoration(
          color: isRead
              ? cardColor
              : lightBrown.withValues(alpha: 0.30),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isRead
                ? borderColor
                : primaryColor.withValues(alpha: 0.45),
          ),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 45,
              height: 45,
              decoration: const BoxDecoration(
                color: lightBrown,
                shape: BoxShape.circle,
              ),
              child: Icon(
                _getNotificationIcon(type),
                color: iconColor,
                size: 23,
              ),
            ),

            const SizedBox(width: 13),

            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Text(
                          title,
                          style: const TextStyle(
                            color: darkColor,
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),

                      if (!isRead)
                        Container(
                          width: 8,
                          height: 8,
                          margin: const EdgeInsets.only(
                            top: 5,
                            left: 8,
                          ),
                          decoration: const BoxDecoration(
                            color: primaryColor,
                            shape: BoxShape.circle,
                          ),
                        ),
                    ],
                  ),

                  const SizedBox(height: 5),

                  Text(
                    message,
                    style: const TextStyle(
                      color: greyColor,
                      fontSize: 12,
                      height: 1.4,
                    ),
                  ),

                  const SizedBox(height: 7),

                  Text(
                    _formatTime(createdAt),
                    style: const TextStyle(
                      color: primaryColor,
                      fontSize: 10.5,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Empty notification UI.
  Widget _emptyNotifications() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(30),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 75,
              height: 75,
              decoration: const BoxDecoration(
                color: lightBrown,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.notifications_none_outlined,
                color: primaryColor,
                size: 38,
              ),
            ),

            const SizedBox(height: 16),

            const Text(
              'No Notifications',
              style: TextStyle(
                color: darkColor,
                fontSize: 17,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 6),

            const Text(
              'Your course and payment updates\n'
                  'will appear here.',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: greyColor,
                fontSize: 12,
                height: 1.4,
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: backgroundColor,

      appBar: AppBar(
        backgroundColor: cardColor,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
        centerTitle: true,

        leading: IconButton(
          onPressed: () {
            Navigator.pop(context);
          },
          icon: const Icon(
            Icons.arrow_back_ios_new,
            color: darkColor,
            size: 19,
          ),
        ),

        title: const Text(
          'Notifications',
          style: TextStyle(
            color: darkColor,
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),

      body: userId.isEmpty
          ? const Center(
        child: Text(
          'Please login to view notifications.',
          style: TextStyle(
            color: darkColor,
            fontSize: 15,
          ),
        ),
      )
          : StreamBuilder<
          QuerySnapshot<Map<String, dynamic>>>(
        stream: FirebaseFirestore.instance
            .collection('notifications')
            .where(
          'userId',
          isEqualTo: userId,
        )
            .snapshots(),

        builder: (context, snapshot) {
          if (snapshot.connectionState ==
              ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(
                color: primaryColor,
              ),
            );
          }

          if (snapshot.hasError) {
            debugPrint(
              'Notification Firebase error: ${snapshot.error}',
            );

            return const Center(
              child: Padding(
                padding: EdgeInsets.all(30),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.notifications_off_outlined,
                      color: primaryColor,
                      size: 50,
                    ),
                    SizedBox(height: 15),
                    Text(
                      'Unable to load notifications',
                      style: TextStyle(
                        color: darkColor,
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: 7),
                    Text(
                      'Please check your Firebase connection '
                          'and Firestore permissions.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: greyColor,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
            );
          }

          final documents =
              snapshot.data?.docs ?? [];

          // Sort latest notifications first.
          documents.sort((a, b) {
            final aTime =
            a.data()['createdAt'] as Timestamp?;
            final bTime =
            b.data()['createdAt'] as Timestamp?;

            if (aTime == null && bTime == null) return 0;
            if (aTime == null) return 1;
            if (bTime == null) return -1;

            return bTime.compareTo(aTime);
          });

          final unreadDocuments = documents
              .where((document) =>
          document.data()['isRead'] != true)
              .toList();

          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  20,
                  20,
                  20,
                  10,
                ),
                child: Row(
                  mainAxisAlignment:
                  MainAxisAlignment.spaceBetween,
                  children: [
                    const Column(
                      crossAxisAlignment:
                      CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Your Updates',
                          style: TextStyle(
                            color: darkColor,
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        SizedBox(height: 3),
                        Text(
                          'Stay updated with your learning journey.',
                          style: TextStyle(
                            color: greyColor,
                            fontSize: 11.5,
                          ),
                        ),
                      ],
                    ),

                    if (unreadDocuments.isNotEmpty)
                      TextButton(
                        onPressed: () {
                          _markAllAsRead(documents);
                        },
                        child: const Text(
                          'Mark all read',
                          style: TextStyle(
                            color: primaryColor,
                            fontSize: 11.5,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                  ],
                ),
              ),

              Expanded(
                child: documents.isEmpty
                    ? _emptyNotifications()
                    : ListView.builder(
                  padding: const EdgeInsets.fromLTRB(
                    20,
                    8,
                    20,
                    25,
                  ),
                  itemCount: documents.length,
                  itemBuilder: (context, index) {
                    return _notificationCard(
                      documents[index],
                    );
                  },
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
