import 'dart:io';
import 'dart:typed_data';

import 'package:firebase_storage/firebase_storage.dart';

import 'auth_service.dart';

class StorageService {
  StorageService({FirebaseStorage? storage}) : _customStorage = storage;

  final FirebaseStorage? _customStorage;

  FirebaseStorage get _storage {
    final st = _customStorage;
    if (st != null) return st;
    return FirebaseStorage.instance;
  }

  Future<String> uploadProfileImage({
    required String uid,
    required String filePath,
  }) async {
    if (AuthService.useMock) {
      // In Demo Mode, return a nice dummy profile photo URL
      return 'https://images.unsplash.com/photo-1539571696357-5a69c17a67c6?q=80&w=200&auto=format&fit=crop';
    }
    final ref = _storage.ref().child('users/$uid/profile.jpg');
    final task = await ref.putFile(File(filePath));
    if (task.state != TaskState.success) {
      throw Exception('Upload failed (${task.state})');
    }
    return ref.getDownloadURL();
  }

  Future<String> uploadUserImageData({
    required String uid,
    required Uint8List bytes,
    required String fileName,
  }) async {
    if (AuthService.useMock) {
      return 'https://images.unsplash.com/photo-1539571696357-5a69c17a67c6?q=80&w=200&auto=format&fit=crop';
    }

    final extension = _extensionFor(fileName);
    final ref = _storage.ref().child(
      'users/$uid/profile_${DateTime.now().millisecondsSinceEpoch}.$extension',
    );
    final task = await ref.putData(
      bytes,
      SettableMetadata(contentType: 'image/$extension'),
    );
    if (task.state != TaskState.success) {
      throw Exception('Upload failed (${task.state})');
    }
    return ref.getDownloadURL();
  }

  String _extensionFor(String fileName) {
    final ext = fileName.split('.').last.toLowerCase();
    if (ext == 'jpg' || ext == 'jpeg') return 'jpeg';
    if (ext == 'webp') return 'webp';
    return 'png';
  }
}
