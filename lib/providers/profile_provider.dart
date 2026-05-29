import 'package:flutter/foundation.dart';

import '../services/storage_service.dart';
import '../services/user_repository.dart';

class ProfileProvider extends ChangeNotifier {
  ProfileProvider({UserRepository? users, StorageService? storage})
    : _users = users ?? UserRepository(),
      _storage = storage ?? StorageService();

  final UserRepository _users;
  final StorageService _storage;

  bool _loading = false;
  bool get loading => _loading;

  String? _error;
  String? get error => _error;

  void _setLoading(bool v) {
    _loading = v;
    notifyListeners();
  }

  void _setError(String? msg) {
    _error = msg;
    notifyListeners();
  }

  Future<void> updateProfile({
    required String uid,
    required String fullName,
    required String studentId,
  }) async {
    _setError(null);
    _setLoading(true);
    try {
      await _users.updateProfile(
        uid: uid,
        fullName: fullName,
        studentId: studentId,
      );
    } catch (e) {
      _setError(e.toString());
    } finally {
      _setLoading(false);
    }
  }

  Future<String?> uploadAndSaveProfilePhoto({
    required String uid,
    required String filePath,
  }) async {
    _setError(null);
    _setLoading(true);
    try {
      final url = await _storage.uploadProfileImage(
        uid: uid,
        filePath: filePath,
      );
      await _users.saveUserImageUrl(uid: uid, imageUrl: url);
      return url;
    } catch (e) {
      _setError(e.toString());
      return null;
    } finally {
      _setLoading(false);
    }
  }

  Future<String?> uploadAndSaveUserImage({
    required String uid,
    required Uint8List bytes,
    required String fileName,
  }) async {
    _setError(null);
    _setLoading(true);
    try {
      final url = await _storage.uploadUserImageData(
        uid: uid,
        bytes: bytes,
        fileName: fileName,
      );
      await _users.saveUserImageUrl(uid: uid, imageUrl: url);
      return url;
    } catch (e) {
      _setError(e.toString());
      return null;
    } finally {
      _setLoading(false);
    }
  }
}
