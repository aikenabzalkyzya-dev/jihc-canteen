import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/foundation.dart';

import 'app_firebase_options.dart';

class FirebaseBootstrapResult {
  const FirebaseBootstrapResult({required this.ok, this.error});

  final bool ok;
  final Object? error;
}

class FirebaseBootstrap {
  static Future<FirebaseBootstrapResult> init() async {
    try {
      final app = Firebase.apps.isNotEmpty
          ? Firebase.app()
          : await _initializeDefaultApp();
      _configureFirebaseClients(app);
      return const FirebaseBootstrapResult(ok: true);
    } catch (e, st) {
      if (kDebugMode) {
        // This is intentionally printed in debug to help with Firebase setup.
        // In release, we show a friendly UI instead.
        debugPrint('Firebase init failed: $e');
        debugPrintStack(stackTrace: st);
      }
      return FirebaseBootstrapResult(ok: false, error: e);
    }
  }

  static Future<FirebaseApp> _initializeDefaultApp() {
    final options = AppFirebaseOptions.currentPlatform;
    if (options != null) {
      return Firebase.initializeApp(options: options);
    }

    return Firebase.initializeApp();
  }

  static void _configureFirebaseClients(FirebaseApp app) {
    FirebaseAuth.instanceFor(app: app);

    final firestore = FirebaseFirestore.instanceFor(app: app);
    firestore.settings = const Settings(
      persistenceEnabled: true,
      cacheSizeBytes: Settings.CACHE_SIZE_UNLIMITED,
    );

    final storage = FirebaseStorage.instanceFor(app: app);
    storage.setMaxUploadRetryTime(const Duration(seconds: 20));
    storage.setMaxDownloadRetryTime(const Duration(seconds: 20));
    storage.setMaxOperationRetryTime(const Duration(seconds: 20));
  }
}
