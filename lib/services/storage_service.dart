import 'dart:io';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:firebase_storage/firebase_storage.dart';
import 'package:uuid/uuid.dart';
import '../core/constants.dart';

class StorageService {
  final _uuid = const Uuid();

  // Returns null if Storage is not available (Spark plan)
  FirebaseStorage? _getStorage() {
    try {
      return FirebaseStorage.instance;
    } catch (_) {
      return null;
    }
  }

  Future<String> uploadImage(File file, String folder) async {
    final storage = _getStorage();
    if (storage == null) return '';
    try {
      final ext = file.path.split('.').last;
      final name = '${_uuid.v4()}.$ext';
      final ref = storage.ref().child(folder).child(name);
      final task = await ref.putFile(
        file,
        SettableMetadata(contentType: 'image/$ext'),
      );
      return await task.ref.getDownloadURL();
    } catch (_) {
      return ''; // Storage not available
    }
  }

  Future<String> uploadAvatar(File file, String uid) async {
    final storage = _getStorage();
    if (storage == null) return '';
    try {
      final ref = storage
          .ref()
          .child(AppConstants.avatarsPath)
          .child('$uid.jpg');
      await ref.putFile(file, SettableMetadata(contentType: 'image/jpeg'));
      return await ref.getDownloadURL();
    } catch (_) {
      return '';
    }
  }

  Future<List<String>> uploadPostImages(List<File> files, String postId) async {
    final urls = <String>[];
    for (final file in files) {
      final url = await uploadImage(file, '${AppConstants.postsPath}/$postId');
      if (url.isNotEmpty) urls.add(url);
    }
    return urls;
  }

  Future<String> uploadEventImage(File file, String eventId) async {
    return await uploadImage(file, '${AppConstants.eventsPath}/$eventId');
  }

  Future<void> deleteFile(String url) async {
    try {
      final storage = _getStorage();
      if (storage == null || url.isEmpty) return;
      final ref = storage.refFromURL(url);
      await ref.delete();
    } catch (_) {}
  }
}
