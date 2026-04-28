import 'package:cloud_firestore/cloud_firestore.dart';
import 'constants.dart';

class EventModel {
  final String id;
  final String hostId;
  final String hostName;
  final String hostAvatar;
  final String title;
  final String description;
  final String category;
  final String location;
  final double? latitude;
  final double? longitude;
  final String imageUrl;
  final DateTime startTime;
  final DateTime endTime;
  final int maxAttendees;
  final List<String> attendees;
  final List<String> interestedUsers;
  final bool isFree;
  final double? ticketPrice;
  final EventStatus status;
  final List<String> tags;
  final DateTime createdAt;

  const EventModel({
    required this.id,
    required this.hostId,
    required this.hostName,
    required this.hostAvatar,
    required this.title,
    required this.description,
    this.category = 'Meetup',
    required this.location,
    this.latitude,
    this.longitude,
    this.imageUrl = '',
    required this.startTime,
    required this.endTime,
    this.maxAttendees = 0,
    this.attendees = const [],
    this.interestedUsers = const [],
    this.isFree = true,
    this.ticketPrice,
    this.status = EventStatus.upcoming,
    this.tags = const [],
    required this.createdAt,
  });

  factory EventModel.fromDoc(DocumentSnapshot doc) {
    final d = doc.data() as Map<String, dynamic>;
    return EventModel(
      id: doc.id,
      hostId: d['hostId'] ?? '',
      hostName: d['hostName'] ?? '',
      hostAvatar: d['hostAvatar'] ?? '',
      title: d['title'] ?? '',
      description: d['description'] ?? '',
      category: d['category'] ?? 'Meetup',
      location: d['location'] ?? '',
      latitude: d['latitude']?.toDouble(),
      longitude: d['longitude']?.toDouble(),
      imageUrl: d['imageUrl'] ?? '',
      startTime: (d['startTime'] as Timestamp?)?.toDate() ?? DateTime.now(),
      endTime: (d['endTime'] as Timestamp?)?.toDate() ?? DateTime.now().add(const Duration(hours: 2)),
      maxAttendees: d['maxAttendees'] ?? 0,
      attendees: List<String>.from(d['attendees'] ?? []),
      interestedUsers: List<String>.from(d['interestedUsers'] ?? []),
      isFree: d['isFree'] ?? true,
      ticketPrice: d['ticketPrice']?.toDouble(),
      status: EventStatus.values.firstWhere(
        (e) => e.name == (d['status'] ?? 'upcoming'),
        orElse: () => EventStatus.upcoming,
      ),
      tags: List<String>.from(d['tags'] ?? []),
      createdAt: (d['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() => {
    'hostId': hostId,
    'hostName': hostName,
    'hostAvatar': hostAvatar,
    'title': title,
    'description': description,
    'category': category,
    'location': location,
    'latitude': latitude,
    'longitude': longitude,
    'imageUrl': imageUrl,
    'startTime': Timestamp.fromDate(startTime),
    'endTime': Timestamp.fromDate(endTime),
    'maxAttendees': maxAttendees,
    'attendees': attendees,
    'interestedUsers': interestedUsers,
    'isFree': isFree,
    'ticketPrice': ticketPrice,
    'status': status.name,
    'tags': tags,
    'createdAt': Timestamp.fromDate(createdAt),
  };

  bool isAttending(String uid) => attendees.contains(uid);
  bool isInterested(String uid) => interestedUsers.contains(uid);
  int get attendeeCount => attendees.length;
  bool get hasCapacity => maxAttendees == 0 || attendees.length < maxAttendees;

  bool get isUpcoming => startTime.isAfter(DateTime.now());
  bool get isOngoing =>
      startTime.isBefore(DateTime.now()) && endTime.isAfter(DateTime.now());
  bool get isCompleted => endTime.isBefore(DateTime.now());
}
