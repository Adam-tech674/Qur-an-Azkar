import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Stub Firebase service.
/// Firebase is not configured in this build. All methods are no-ops.
/// Once google-services.json is added, this can be replaced with real
/// Firebase Auth + Firestore integration.
final firebaseServiceProvider = Provider<FirebaseService>((ref) {
  return FirebaseService();
});

class FirebaseService {
  String? get userId => null;
  bool get isSignedIn => false;

  Future<String?> ensureSignedIn() async {
    debugPrint('[QuranFlow] Firebase not configured — running offline.');
    return null;
  }

  Future<void> syncBookmarks() async {}
  Future<void> pullBookmarks() async {}
  Future<void> sync() async {}
}
