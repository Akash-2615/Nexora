import 'dart:io';
import 'package:flutter/foundation.dart';
import '../services/firestore_service.dart';
import '../services/storage_service.dart';
import '../models/event_model.dart';
import '../models/message_model.dart';
import '../models/user_model.dart';

class EventProvider extends ChangeNotifier {
  final FirestoreService _db = FirestoreService();
  final StorageService _storage = StorageService();

  bool _loading = false;
  String? _error;

  bool get loading => _loading;
  String? get error => _error;

  Stream<List<EventModel>> get eventsStream => _db.eventsStream();

  Future<bool> createEvent({
    required UserModel host,
    required String title,
    required String description,
    required String category,
    required String location,
    required DateTime startTime,
    required DateTime endTime,
    int maxAttendees = 0,
    bool isFree = true,
    double? ticketPrice,
    List<String> tags = const [],
    File? imageFile,
  }) async {
    _loading = true;
    notifyListeners();
    try {
      final event = EventModel(
        id: '',
        hostId: host.uid,
        hostName: host.displayName,
        hostAvatar: host.avatarUrl,
        title: title,
        description: description,
        category: category,
        location: location,
        startTime: startTime,
        endTime: endTime,
        maxAttendees: maxAttendees,
        isFree: isFree,
        ticketPrice: ticketPrice,
        tags: tags,
        createdAt: DateTime.now(),
      );
      final eventId = await _db.createEvent(event);

      if (imageFile != null) {
        final url = await _storage.uploadEventImage(imageFile, eventId);
        await _db.db
            .collection('events')
            .doc(eventId)
            .update({'imageUrl': url});
      }
      return true;
    } catch (_) {
      _error = 'Failed to create event.';
      return false;
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  Future<void> rsvpEvent(String eventId, String uid) async {
    await _db.rsvpEvent(eventId, uid);
  }

  Future<void> markInterested(String eventId, String uid) async {
    await _db.markInterested(eventId, uid);
  }

  Future<EventModel?> getEvent(String id) => _db.getEvent(id);
}

