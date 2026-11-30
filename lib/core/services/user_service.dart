import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:diet_cure/core/models/app_user.dart';
import 'package:diet_cure/core/services/onboarding_service.dart';

class ClientsPage {
  final List<AppUser> clients;
  final DocumentSnapshot<Map<String, dynamic>>? lastDoc;
  final bool hasMore;
  ClientsPage({
    required this.clients,
    this.lastDoc,
    required this.hasMore
  });
}

class UserService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  FirebaseFirestore get db => _db;
  
  final String _collection = 'users';
  static const int clientPagesSize = 25;

  Future<void> registerClient({
    required String uid,
    String? phoneNumber,
    String? email,
    String? displayName,
    String? photoUrl, 
  }) async {
    final data = {
      'uid': uid,
      'displayName': displayName ?? '',
      'role': UserRole.client.name,
      'email': email,
      'phoneNumber': phoneNumber,
      'photoUrl': photoUrl,
      'createdAt': FieldValue.serverTimestamp(),
    };
    await _db.collection(_collection).doc(uid).set(data);
  }

  Future<void> createDietitian({
    required String tempId,
    required String displayName,
    required String email,
  }) async {
    final data = {
      'uid': '',
      'displayName': displayName,
      'role': UserRole.dietitian.name,
      'email': email,
      'phoneNumber': null,
      'photoUrl': null,
      'assignedDietitianId': null,
      'createdAt': FieldValue.serverTimestamp(),
    };
    await _db.collection(_collection).doc(tempId).set(data);
  }

  Future<void> linkUid({
    required String tempId,
    required String uid,
  }) async {
    await _db.collection(_collection).doc(tempId).update({'uid' : uid});
  }

  Future<AppUser?> fetchByUid(String uid) async{
    final doc = await _db.collection(_collection).doc(uid).get();
    if(!doc.exists) return null;

    final user = AppUser.fromFirestore(doc.data()!, uid);

    final results = await OnboardingService().loadAll(uid);

    return user.copyWith(
      healthInfo: results.health,
      dietaryInfo: results.dietary
    );
  }

  Future<AppUser?> fetchByEmail(String email) async{
    final query = await _db.collection(_collection).where('email', isEqualTo: email).limit(1).get();
    if(query.docs.isEmpty) return null;
    final doc = query.docs.first;
    return AppUser.fromFirestore(doc.data(), doc.id);
  }

  Future<AppUser?> fetchByPhoneNumber(String phoneNumber) async{
    final query = await _db.collection(_collection).where('phoneNumber', isEqualTo: phoneNumber).limit(1).get();
    if(query.docs.isEmpty) return null;
    final doc = query.docs.first;
    return AppUser.fromFirestore(doc.data(), doc.id);
  }

  Future<void> updateUser(String uid, Map<String, dynamic> fields) async{
    await _db.collection(_collection).doc(uid).update(fields);
  }

  Future<void> deleteUser(String uid) async{
    await _db.collection(_collection).doc(uid).delete();
  }

  Future<List<AppUser>> fetchAllDietitians() async{
    final query = await _db.collection(_collection).where('role', isEqualTo: UserRole.dietitian.name).get();
    return query.docs.map((doc) => AppUser.fromFirestore(doc.data(), doc.id)).toList();
  }

  Future<ClientsPage> fetchClients({
    DocumentSnapshot? startAfter,
    String searchQuery = ''
  }) async {
    final Query<Map<String, dynamic>> query;

    if(startAfter != null){
      query = _db
        .collection(_collection)
        .where('role', isEqualTo: UserRole.client.name)
        .orderBy('createdAt', descending: true)
        .startAfterDocument(startAfter)
        .limit(clientPagesSize);
    } else {
      query = _db
        .collection(_collection)
        .where('role', isEqualTo: UserRole.client.name)
        .orderBy('createdAt', descending: true)
        .limit(clientPagesSize);
    }

    final snap = await query.get();
    final docs = snap.docs;

    var users = docs.map((d) => AppUser.fromFirestore(d.data(), d.id)).toList();

    if(searchQuery.trim().isNotEmpty) {
      final q = searchQuery.trim().toLowerCase();
      users = users.where((u) {
        return u.displayName.toLowerCase().contains(q) ||
        u.clientID.toLowerCase().contains(q) ||
        u.uid.toLowerCase().contains(q);
      }).toList();
    }

    return ClientsPage(
      clients: users, 
      lastDoc: docs.isEmpty ? null : docs.last,
      hasMore: docs.length == clientPagesSize
    );
  }

  Future<int> getClientCount() async {
    try {
      final snapshot = await FirebaseFirestore.instance.collection(_collection).where('role', isEqualTo: UserRole.client.name).count().get();
      return snapshot.count as int;
    } catch (e) {
      throw Exception('Error fetching count: $e');
    }
  }

  Stream<AppUser?> streamUser(String uid){
    return _db.collection(_collection).doc(uid).snapshots().map((doc) {
      if(!doc.exists) return null;
      return AppUser.fromFirestore(doc.data()!, uid);
    });
  }
}