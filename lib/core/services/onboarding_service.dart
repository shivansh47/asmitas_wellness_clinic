import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';

class OnboardingService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  static const String _users = 'users';
  static const String _healthSub = 'health';
  static const String _dietarySub = 'dietary';
  static const String _mainDoc = 'main';

  Future<void> saveAll({
    required String uid,
    required Map<String, dynamic> personal,
    required Map<String, dynamic> health,
    required Map<String, dynamic> dietary,
  }) async {
    final batch = _db.batch();

    batch.set(
      _db.collection(_users).doc(uid),
      personal,
      SetOptions(merge: true)
    );

    batch.set(
      _db.collection(_users).doc(uid).collection(_healthSub).doc(_mainDoc),
      {
        ...health,
        'updatedAt': FieldValue.serverTimestamp()
      },
      SetOptions(merge: true)
    );

    batch.set(
      _db.collection(_users).doc(uid).collection(_dietarySub).doc(_mainDoc),
      {
        ...dietary,
        'updatedAt': FieldValue.serverTimestamp()
      },
      SetOptions(merge: true)
    );

    batch.set(
      _db.collection(_users).doc(uid),
      {
        'onBoarded': true,
      },
      SetOptions(merge: true)
    );

    await batch.commit();
  }

  Future<({
    Map<String, dynamic> personal,
    Map<String, dynamic> health,
    Map<String, dynamic> dietary
  })> loadAll(String uid) async {
    final results = await Future.wait([
      _db.collection(_users).doc(uid).get(),
      _db.collection(_users).doc(uid).collection(_healthSub).doc(_mainDoc).get(),
      _db.collection(_users).doc(uid).collection(_dietarySub).doc(_mainDoc).get(),
    ]);

    final userDoc = results[0];
    final healthDoc = results[1];
    final dietaryDoc = results[2];

    return (
      personal: userDoc.data() ?? <String, dynamic>{},
      health: healthDoc.data() ?? <String, dynamic>{},
      dietary: dietaryDoc.data() ?? <String, dynamic>{}
    );
  }

  Future<String> uploadMedicalRecords(String uid, File file) async {
    try {
      String fileName = '${DateTime.now().millisecondsSinceEpoch}_${file.path.split('/').last}';
      Reference ref = FirebaseStorage.instance.ref().child('medical_records/$uid/$fileName');

      await ref.putFile(file);
      String downloadUrl = await ref.getDownloadURL();

      await _db.collection('users').doc(uid).collection('medical_records').add({
        'fileName': fileName,
        'url': downloadUrl,
        'uploadedAt': FieldValue.serverTimestamp()
      });

      return 'File uploaded successfully !!';
    } catch (e) {
      throw Exception('Upload failed: $e');
    }
  }
}