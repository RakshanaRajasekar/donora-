import 'dart:typed_data';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart' as fb_auth;
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_storage/firebase_storage.dart';

/// Central Firebase coordinator for Authentication, Cloud Firestore,
/// and Firebase Storage with safe offline fallback when Firebase is not
/// configured (e.g. unit tests or before adding `google-services.json`).
class FirebaseService {
  FirebaseService();

  bool _initialized = false;
  bool _available = false;

  bool get isInitialized => _initialized;
  bool get isAvailable => _available;

  fb_auth.FirebaseAuth? get auth =>
      _available ? fb_auth.FirebaseAuth.instance : null;

  FirebaseFirestore? get firestore =>
      _available ? FirebaseFirestore.instance : null;

  FirebaseStorage? get storage =>
      _available ? FirebaseStorage.instance : null;

  Future<bool> initialize() async {
    if (_initialized) return _available;
    try {
      if (Firebase.apps.isEmpty) {
        await Firebase.initializeApp();
      }
      _available = Firebase.apps.isNotEmpty;
    } catch (_) {
      _available = false;
    }
    _initialized = true;
    return _available;
  }

  // ---- Firebase Authentication Helpers ----

  Future<void> syncRegister({
    required String email,
    required String password,
    required String displayName,
  }) async {
    final client = auth;
    if (client == null) return;
    try {
      final cred = await client.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
      await cred.user?.updateDisplayName(displayName);
    } catch (_) {
      // Local auth continues to work offline.
    }
  }

  Future<void> syncSignIn({
    required String email,
    required String password,
  }) async {
    final client = auth;
    if (client == null) return;
    try {
      await client.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
    } catch (_) {
      // Local auth continues to work offline.
    }
  }

  Future<void> syncPasswordReset(String email) async {
    final client = auth;
    if (client == null) return;
    try {
      await client.sendPasswordResetEmail(email: email);
    } catch (_) {}
  }

  Future<void> syncSignOut() async {
    final client = auth;
    if (client == null) return;
    try {
      await client.signOut();
    } catch (_) {}
  }

  // ---- Cloud Firestore Helpers ----

  Future<void> upsertDocument({
    required String collection,
    required String docId,
    required Map<String, dynamic> data,
  }) async {
    final db = firestore;
    if (db == null) return;
    try {
      await db.collection(collection).doc(docId).set(
            data,
            SetOptions(merge: true),
          );
    } catch (_) {}
  }

  Future<void> deleteDocument({
    required String collection,
    required String docId,
  }) async {
    final db = firestore;
    if (db == null) return;
    try {
      await db.collection(collection).doc(docId).delete();
    } catch (_) {}
  }

  // ---- Firebase Storage Helpers ----

  Future<String?> uploadBytes({
    required String path,
    required Uint8List bytes,
    String contentType = 'image/jpeg',
  }) async {
    final bucket = storage;
    if (bucket == null) return null;
    try {
      final ref = bucket.ref().child(path);
      await ref.putData(
        bytes,
        SettableMetadata(contentType: contentType),
      );
      return await ref.getDownloadURL();
    } catch (_) {
      return null;
    }
  }
}
