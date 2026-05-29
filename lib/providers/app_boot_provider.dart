import 'package:flutter/foundation.dart';

import '../firebase/firebase_bootstrap.dart';
import '../services/auth_service.dart';

enum AppBootState { loading, firebaseReady, firebaseError }

class AppBootProvider extends ChangeNotifier {
  AppBootState _state = AppBootState.loading;
  Object? _firebaseError;
  bool _isDemoMode = false;

  AppBootState get state => _state;
  Object? get firebaseError => _firebaseError;
  bool get isDemoMode => _isDemoMode;

  void bypassToDemoMode() {
    _isDemoMode = true;
    _firebaseError = null;
    _state = AppBootState.firebaseReady;
    notifyListeners();
  }

  Future<void> init() async {
    _state = AppBootState.loading;
    notifyListeners();

    final result = await FirebaseBootstrap.init();
    if (result.ok) {
      AuthService.useMock = false;
      _isDemoMode = false;
      _firebaseError = null;
      _state = AppBootState.firebaseReady;
    } else {
      AuthService.useMock = true;
      _isDemoMode = true;
      _firebaseError = result.error;
      _state = AppBootState.firebaseReady;
    }

    notifyListeners();
  }
}
