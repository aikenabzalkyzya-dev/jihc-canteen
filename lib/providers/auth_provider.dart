import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'dart:async';

import '../services/auth_service.dart';
import '../services/user_repository.dart';

class AuthProvider extends ChangeNotifier {
  AuthProvider({AuthService? authService, UserRepository? users})
    : _authService = authService ?? AuthService(),
      _users = users ?? UserRepository() {
    _sub = _authService.authStateChanges().listen((u) {
      _firebaseUser = u;
      if (u != null) {
        unawaited(_ensureFirebaseUserDoc(u));
      }
      notifyListeners();
    });
  }

  final AuthService _authService;
  final UserRepository _users;

  User? _firebaseUser;
  User? get firebaseUser => _firebaseUser;

  bool _demoLoggedIn = false;
  bool get isLoggedIn => _demoLoggedIn || _firebaseUser != null;
  String? get uid => _demoLoggedIn ? 'demo_student_aiken' : _firebaseUser?.uid;
  String? get email =>
      _demoLoggedIn ? UserRepository.demoUser.email : _firebaseUser?.email;
  bool get isAdmin {
    final currentUid = uid ?? '';
    final currentEmail = (email ?? '').toLowerCase();
    return currentUid.contains('admin') || currentEmail.startsWith('admin');
  }

  bool _loading = false;
  bool get loading => _loading;

  String? _error;
  String? get error => _error;

  late final StreamSubscription<User?> _sub;

  @override
  void dispose() {
    _sub.cancel();
    super.dispose();
  }

  void _setLoading(bool v) {
    _loading = v;
    notifyListeners();
  }

  void _setError(String? msg) {
    _error = msg;
    notifyListeners();
  }

  // Allow splashing into demo mode
  void bypassToDemo() {
    _demoLoggedIn = true;
    _setError(null);
    notifyListeners();
  }

  Future<void> _ensureFirebaseUserDoc(User user, {String? studentId}) async {
    try {
      await _users.ensureUserDoc(
        uid: user.uid,
        email: user.email ?? '',
        fullName: user.displayName ?? 'Student',
        studentId: studentId ?? '',
        photoUrl: user.photoURL,
      );
    } catch (e) {
      _setError(e.toString());
    }
  }

  Future<void> loginWithEmail(String email, String password) async {
    _setError(null);
    _setLoading(true);
    try {
      if (AuthService.useMock) {
        await Future<void>.delayed(const Duration(milliseconds: 650));
        _demoLoggedIn = true;
        await _users.ensureUserDoc(
          uid: 'demo_student_aiken',
          email: email,
          fullName: UserRepository.demoUser.fullName,
          studentId: UserRepository.demoUser.studentId,
        );
        return;
      }
      final cred = await _authService.signInWithEmail(
        email: email,
        password: password,
      );
      final u = cred.user;
      if (u != null) {
        await _ensureFirebaseUserDoc(u);
      }
    } on FirebaseAuthException catch (e) {
      _setError(e.message ?? e.code);
    } catch (e) {
      _setError(e.toString());
    } finally {
      _setLoading(false);
    }
  }

  Future<void> registerWithEmail({
    required String fullName,
    required String studentId,
    required String email,
    required String password,
  }) async {
    _setError(null);
    _setLoading(true);
    try {
      if (AuthService.useMock) {
        await Future<void>.delayed(const Duration(milliseconds: 650));
        _demoLoggedIn = true;
        await _users.ensureUserDoc(
          uid: 'demo_student_aiken',
          email: email,
          fullName: fullName,
          studentId: studentId,
        );
        return;
      }
      final cred = await _authService.registerWithEmail(
        email: email,
        password: password,
      );
      final u = cred.user;
      if (u != null) {
        await u.updateDisplayName(fullName);
        await u.reload();
        final currentUser = _authService.currentUser ?? u;
        await _users.ensureUserDoc(
          uid: currentUser.uid,
          email: currentUser.email ?? email,
          fullName: fullName,
          studentId: studentId,
          photoUrl: currentUser.photoURL,
        );
      }
    } on FirebaseAuthException catch (e) {
      _setError(e.message ?? e.code);
    } catch (e) {
      _setError(e.toString());
    } finally {
      _setLoading(false);
    }
  }

  Future<void> loginWithGoogle() async {
    _setError(null);
    _setLoading(true);
    try {
      if (AuthService.useMock) {
        await Future<void>.delayed(const Duration(milliseconds: 500));
        _demoLoggedIn = true;
        await _users.ensureUserDoc(
          uid: 'demo_student_aiken',
          email: 'student@jihc.edu.kz',
          fullName: UserRepository.demoUser.fullName,
          studentId: UserRepository.demoUser.studentId,
        );
        return;
      }
      final cred = await _authService.signInWithGoogle();
      final u = cred.user;
      if (u != null) {
        await _ensureFirebaseUserDoc(u);
      }
    } on FirebaseAuthException catch (e) {
      _setError(e.message ?? e.code);
    } catch (e) {
      _setError(e.toString());
    } finally {
      _setLoading(false);
    }
  }

  Future<void> sendPasswordReset(String email) async {
    _setError(null);
    _setLoading(true);
    try {
      if (AuthService.useMock) {
        await Future<void>.delayed(const Duration(milliseconds: 400));
        return;
      }
      await _authService.sendPasswordResetEmail(email);
    } on FirebaseAuthException catch (e) {
      _setError(e.message ?? e.code);
    } catch (e) {
      _setError(e.toString());
    } finally {
      _setLoading(false);
    }
  }

  Future<void> logout() async {
    _setError(null);
    _setLoading(true);
    try {
      if (AuthService.useMock) {
        _demoLoggedIn = false;
        return;
      }
      await _authService.signOut();
    } catch (e) {
      _setError(e.toString());
    } finally {
      _setLoading(false);
    }
  }
}
