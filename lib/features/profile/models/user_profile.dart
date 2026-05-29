import 'package:cloud_firestore/cloud_firestore.dart';

class UserProfile {
  const UserProfile({
    required this.name,
    required this.email,
    this.photoUrl = '',
    this.totalCompleted = 0,
    this.longestStreak = 0,
  });

  final String name;
  final String email;
  final String photoUrl;
  final int totalCompleted;
  final int longestStreak;

  factory UserProfile.fromFirestore(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data() ?? {};
    return UserProfile(
      name: data['name'] as String? ?? 'User',
      email: data['email'] as String? ?? '',
      photoUrl: data['photoUrl'] as String? ?? '',
      totalCompleted: (data['totalCompleted'] as num?)?.toInt() ?? 0,
      longestStreak: (data['longestStreak'] as num?)?.toInt() ?? 0,
    );
  }
}
