import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';

class AppFirebaseOptions {
  const AppFirebaseOptions._();

  static FirebaseOptions? get currentPlatform {
    final apiKey = const String.fromEnvironment('FIREBASE_API_KEY');
    final appId = _appIdForPlatform;
    final messagingSenderId = const String.fromEnvironment(
      'FIREBASE_MESSAGING_SENDER_ID',
    );
    final projectId = const String.fromEnvironment('FIREBASE_PROJECT_ID');
    final storageBucket = const String.fromEnvironment(
      'FIREBASE_STORAGE_BUCKET',
    );
    final authDomain = const String.fromEnvironment('FIREBASE_AUTH_DOMAIN');

    if ([apiKey, appId, messagingSenderId, projectId].any((v) => v.isEmpty)) {
      return null;
    }

    return FirebaseOptions(
      apiKey: apiKey,
      appId: appId,
      messagingSenderId: messagingSenderId,
      projectId: projectId,
      storageBucket: storageBucket.isEmpty ? null : storageBucket,
      authDomain: authDomain.isEmpty ? null : authDomain,
      iosBundleId: defaultTargetPlatform == TargetPlatform.iOS
          ? const String.fromEnvironment('FIREBASE_IOS_BUNDLE_ID')
          : null,
      androidClientId: defaultTargetPlatform == TargetPlatform.android
          ? const String.fromEnvironment('FIREBASE_ANDROID_CLIENT_ID')
          : null,
      iosClientId: defaultTargetPlatform == TargetPlatform.iOS
          ? const String.fromEnvironment('FIREBASE_IOS_CLIENT_ID')
          : null,
    );
  }

  static String get _appIdForPlatform {
    if (defaultTargetPlatform == TargetPlatform.iOS) {
      return const String.fromEnvironment('FIREBASE_IOS_APP_ID');
    }
    if (defaultTargetPlatform == TargetPlatform.android) {
      return const String.fromEnvironment('FIREBASE_ANDROID_APP_ID');
    }
    return const String.fromEnvironment('FIREBASE_APP_ID');
  }
}
