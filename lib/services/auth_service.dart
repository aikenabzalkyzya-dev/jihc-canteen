import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';

class AuthService {
  AuthService({FirebaseAuth? auth}) : _customAuth = auth;

  final FirebaseAuth? _customAuth;
  static bool useMock = false;

  FirebaseAuth get _auth {
    final auth = _customAuth;
    if (auth != null) return auth;
    return FirebaseAuth.instance;
  }

  Stream<User?> authStateChanges() {
    if (useMock) {
      // Return an empty/null stream for mock state, we will manage the user in AuthProvider.
      return Stream.value(null);
    }
    return _auth.authStateChanges();
  }

  User? get currentUser {
    if (useMock) return null;
    return _auth.currentUser;
  }

  Future<UserCredential> signInWithEmail({
    required String email,
    required String password,
  }) async {
    if (useMock) {
      throw FirebaseAuthException(
        code: 'mock-auth',
        message: 'Mock Mode enabled, AuthProvider handles in-memory login.',
      );
    }
    return _auth.signInWithEmailAndPassword(email: email, password: password);
  }

  Future<UserCredential> registerWithEmail({
    required String email,
    required String password,
  }) async {
    if (useMock) {
      throw FirebaseAuthException(
        code: 'mock-auth',
        message: 'Mock Mode enabled, AuthProvider handles in-memory register.',
      );
    }
    return _auth.createUserWithEmailAndPassword(
      email: email,
      password: password,
    );
  }

  Future<void> sendPasswordResetEmail(String email) async {
    if (useMock) return;
    await _auth.sendPasswordResetEmail(email: email);
  }

  Future<UserCredential> signInWithGoogle() async {
    if (useMock) {
      throw FirebaseAuthException(
        code: 'mock-auth',
        message:
            'Mock Mode enabled, AuthProvider handles in-memory Google login.',
      );
    }
    final googleSignIn = GoogleSignIn(scopes: const ['email', 'profile']);
    final googleUser = await googleSignIn.signIn();
    if (googleUser == null) {
      throw FirebaseAuthException(
        code: 'google-sign-in-cancelled',
        message: 'Google sign-in was cancelled.',
      );
    }

    final googleAuth = await googleUser.authentication;
    final credential = GoogleAuthProvider.credential(
      accessToken: googleAuth.accessToken,
      idToken: googleAuth.idToken,
    );

    return _auth.signInWithCredential(credential);
  }

  Future<void> signOut() async {
    if (useMock) return;
    await _auth.signOut();
    try {
      await GoogleSignIn().signOut();
    } catch (_) {}
  }
}
