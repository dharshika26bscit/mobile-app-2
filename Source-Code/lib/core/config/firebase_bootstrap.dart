import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';

import '../../firebase_options.dart';

/// Current initialization state of Firebase services for Splitra.
class FirebaseBootstrapStatus {
  const FirebaseBootstrapStatus({
    required this.isConfigured,
    required this.isInitialized,
    required this.message,
  });

  final bool isConfigured;
  final bool isInitialized;
  final String message;

  bool get isReadyForCloud => isConfigured && isInitialized;

  String get shortLabel => isReadyForCloud
      ? 'Cloud sync active'
      : 'Firebase ready · Local mode';
}

/// Safely initializes Firebase Auth and Cloud Firestore when real project
/// credentials are present, falling back to local storage otherwise.
abstract final class FirebaseBootstrap {
  static FirebaseBootstrapStatus _status = const FirebaseBootstrapStatus(
    isConfigured: false,
    isInitialized: false,
    message: 'Run flutterfire configure to enable cloud sync.',
  );

  static FirebaseBootstrapStatus get status => _status;

  static Future<FirebaseBootstrapStatus> initialize({
    bool? configuredOverride,
  }) async {
    final configured = configuredOverride ?? DefaultFirebaseOptions.isConfigured;
    if (!configured) {
      _status = const FirebaseBootstrapStatus(
        isConfigured: false,
        isInitialized: false,
        message:
            'Firebase SDK integrated. Add project keys via flutterfire configure to enable Cloud Firestore sync.',
      );
      return _status;
    }

    try {
      if (Firebase.apps.isEmpty) {
        await Firebase.initializeApp(
          options: DefaultFirebaseOptions.currentPlatform,
        );
      }
      _status = const FirebaseBootstrapStatus(
        isConfigured: true,
        isInitialized: true,
        message: 'Connected to Firebase Auth and Cloud Firestore.',
      );
    } catch (error) {
      debugPrint('Firebase initialization skipped: $error');
      _status = FirebaseBootstrapStatus(
        isConfigured: true,
        isInitialized: false,
        message: 'Firebase unavailable on this session; using local storage.',
      );
    }
    return _status;
  }
}
