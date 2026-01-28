import 'package:cloud_firestore/cloud_firestore.dart';

class UserModel {
  final String uid;
  final String phoneNumber;
  final String? displayName;
  final String? photoURL;
  final String? bio;
  final String status; // online, offline, away
  final DateTime? lastSeen;
  final String? publicKey; // For encryption
  final DateTime createdAt;
  final DateTime updatedAt;
  final Map<String, dynamic>? privacySettings;
  final bool isBlocked;
  final List<String> blockedUsers;

  UserModel({
    required this.uid,
    required this.phoneNumber,
    this.displayName,
    this.photoURL,
    this.bio,
    this.status = 'offline',
    this.lastSeen,
    this.publicKey,
    required this.createdAt,
    required this.updatedAt,
    this.privacySettings,
    this.isBlocked = false,
    this.blockedUsers = const [],
  });

  // Convert UserModel to Map for Firestore
  Map<String, dynamic> toMap() {
    return {
      'uid': uid,
      'phoneNumber': phoneNumber,
      'displayName': displayName,
      'photoURL': photoURL,
      'bio': bio,
      'status': status,
      'lastSeen': lastSeen?.toIso8601String(),
      'publicKey': publicKey,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
      'privacySettings': privacySettings ?? {
        'lastSeen': 'everyone',
        'profilePhoto': 'everyone',
        'about': 'everyone',
        'status': 'contacts',
      },
      'isBlocked': isBlocked,
      'blockedUsers': blockedUsers,
    };
  }

  // Create UserModel from Firestore document
  factory UserModel.fromMap(Map<String, dynamic> map) {
    return UserModel(
      uid: map['uid'] ?? '',
      phoneNumber: map['phoneNumber'] ?? '',
      displayName: map['displayName'],
      photoURL: map['photoURL'],
      bio: map['bio'],
      status: map['status'] ?? 'offline',
      lastSeen: map['lastSeen'] != null ? DateTime.parse(map['lastSeen']) : null,
      publicKey: map['publicKey'],
      createdAt: DateTime.parse(map['createdAt']),
      updatedAt: DateTime.parse(map['updatedAt']),
      privacySettings: map['privacySettings'],
      isBlocked: map['isBlocked'] ?? false,
      blockedUsers: List<String>.from(map['blockedUsers'] ?? []),
    );
  }

  // Create UserModel from Firestore DocumentSnapshot
  factory UserModel.fromSnapshot(DocumentSnapshot snapshot) {
    final data = snapshot.data() as Map<String, dynamic>;
    return UserModel.fromMap(data);
  }

  // Copy with method for updating user data
  UserModel copyWith({
    String? uid,
    String? phoneNumber,
    String? displayName,
    String? photoURL,
    String? bio,
    String? status,
    DateTime? lastSeen,
    String? publicKey,
    DateTime? createdAt,
    DateTime? updatedAt,
    Map<String, dynamic>? privacySettings,
    bool? isBlocked,
    List<String>? blockedUsers,
  }) {
    return UserModel(
      uid: uid ?? this.uid,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      displayName: displayName ?? this.displayName,
      photoURL: photoURL ?? this.photoURL,
      bio: bio ?? this.bio,
      status: status ?? this.status,
      lastSeen: lastSeen ?? this.lastSeen,
      publicKey: publicKey ?? this.publicKey,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      privacySettings: privacySettings ?? this.privacySettings,
      isBlocked: isBlocked ?? this.isBlocked,
      blockedUsers: blockedUsers ?? this.blockedUsers,
    );
  }

  @override
  String toString() {
    return 'UserModel(uid: $uid, phoneNumber: $phoneNumber, displayName: $displayName, status: $status)';
  }
}
