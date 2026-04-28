import 'package:cloud_firestore/cloud_firestore.dart';

class UserModel {
  final String uid;
  final String displayName;
  final String username;
  final String email;
  final String avatarUrl;
  final String bio;
  final String location;
  final List<String> interests;
  final List<String> followers;
  final List<String> following;
  final int postCount;
  final int reputationScore;
  final bool isVerified;
  final DateTime createdAt;
  final DateTime lastSeen;
  final String? fcmToken;

  const UserModel({
    required this.uid,
    required this.displayName,
    required this.username,
    required this.email,
    this.avatarUrl = '',
    this.bio = '',
    this.location = '',
    this.interests = const [],
    this.followers = const [],
    this.following = const [],
    this.postCount = 0,
    this.reputationScore = 0,
    this.isVerified = false,
    required this.createdAt,
    required this.lastSeen,
    this.fcmToken,
  });

  factory UserModel.fromMap(Map<String, dynamic> map, String uid) {
    return UserModel(
      uid: uid,
      displayName: map['displayName'] ?? '',
      username: map['username'] ?? '',
      email: map['email'] ?? '',
      avatarUrl: map['avatarUrl'] ?? '',
      bio: map['bio'] ?? '',
      location: map['location'] ?? '',
      interests: List<String>.from(map['interests'] ?? []),
      followers: List<String>.from(map['followers'] ?? []),
      following: List<String>.from(map['following'] ?? []),
      postCount: map['postCount'] ?? 0,
      reputationScore: map['reputationScore'] ?? 0,
      isVerified: map['isVerified'] ?? false,
      createdAt: (map['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      lastSeen: (map['lastSeen'] as Timestamp?)?.toDate() ?? DateTime.now(),
      fcmToken: map['fcmToken'],
    );
  }

  factory UserModel.fromDoc(DocumentSnapshot doc) {
    return UserModel.fromMap(doc.data() as Map<String, dynamic>, doc.id);
  }

  Map<String, dynamic> toMap() => {
    'displayName': displayName,
    'username': username,
    'email': email,
    'avatarUrl': avatarUrl,
    'bio': bio,
    'location': location,
    'interests': interests,
    'followers': followers,
    'following': following,
    'postCount': postCount,
    'reputationScore': reputationScore,
    'isVerified': isVerified,
    'createdAt': Timestamp.fromDate(createdAt),
    'lastSeen': Timestamp.fromDate(lastSeen),
    'fcmToken': fcmToken,
  };

  UserModel copyWith({
    String? displayName,
    String? username,
    String? avatarUrl,
    String? bio,
    String? location,
    List<String>? interests,
    List<String>? followers,
    List<String>? following,
    int? postCount,
    int? reputationScore,
    bool? isVerified,
    String? fcmToken,
  }) {
    return UserModel(
      uid: uid,
      displayName: displayName ?? this.displayName,
      username: username ?? this.username,
      email: email,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      bio: bio ?? this.bio,
      location: location ?? this.location,
      interests: interests ?? this.interests,
      followers: followers ?? this.followers,
      following: following ?? this.following,
      postCount: postCount ?? this.postCount,
      reputationScore: reputationScore ?? this.reputationScore,
      isVerified: isVerified ?? this.isVerified,
      createdAt: createdAt,
      lastSeen: DateTime.now(),
      fcmToken: fcmToken ?? this.fcmToken,
    );
  }

  bool get isFollowing => following.isNotEmpty;
  int get followerCount => followers.length;
  int get followingCount => following.length;
}
