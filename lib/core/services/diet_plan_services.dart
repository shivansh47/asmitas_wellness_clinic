import 'package:cloud_firestore/cloud_firestore.dart';

class DietPlanServices {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  static const String _users = 'users';
  static const String _dietPlans = 'dietPlans';
  static const String _counters = 'counters';
  static const String _dietPlanCounterDoc = 'dietPlanCounter';

  static const List<String> mealSlots = [
    'earlyMorning',
    'breakfast',
    'midMorning',
    'lunch',
    'evening',
    'midEvening',
    'dinner',
    'postDinner'
  ];

  Future<String> generateDietCode() async {
    final counterRef = _db.collection(_counters).doc(_dietPlanCounterDoc);

    return await _db.runTransaction((transaction) async {
      final snap = await transaction.get(counterRef);
      final next = (snap.data()?['seq'] ?? 0) + 1;
      transaction.set(counterRef, {'seq': next}, SetOptions(merge: true));
      return 'DC${next.toString().padLeft(4, '0')}';
    });
  }

  Future<void> _saveDietPlanDoc({
    required String uid,
    required String dietCode,
    required Map<String, String> meals,
    required String createdBy,
    String? createdByUid
  }) async {
    final docRef = _db.collection(_users).doc(uid).collection(_dietPlans).doc();

    await docRef.set({
      'dietCode': dietCode,
      'date': FieldValue.serverTimestamp(),
      'createdBy': createdBy,
      'createdByUid': createdByUid,
      'meals': meals,
      'createdAt': FieldValue.serverTimestamp()
    });
  }

  Future<void> saveInitialDietPlan({
    required String uid,
    required Map<String, String> meals
  }) async {
    final dietCode = await generateDietCode();
    await _saveDietPlanDoc(
      uid: uid, 
      dietCode: dietCode, 
      meals: meals, 
      createdBy: 'client'
    );
  }

  Future<void> saveDietPlanVersion({
    required String uid,
    required Map<String, String> meals,
    required String createdByUid,
  }) async {
    final dietCode = await generateDietCode();
    await _saveDietPlanDoc(
      uid: uid, 
      dietCode: dietCode, 
      meals: meals, 
      createdBy: 'dietitian',
      createdByUid: createdByUid
    );
  }

  Stream<QuerySnapshot<Map<String, dynamic>>> getDietPlans(String uid) {
    return _db.collection(_users).doc(uid).collection(_dietPlans).orderBy('date', descending: true).snapshots();
  }

  Future<DocumentSnapshot<Map<String, dynamic>>?> getLatestDietPlan(String uid) async {
    final snap = await _db.collection(_users).doc(uid).collection(_dietPlans).orderBy('date', descending: true).limit(1).get();

    return snap.docs.isNotEmpty? snap.docs.first : null;
  }

  Future<List<String>> fetchFoodItems({
    required String mealType,
    required String dietType
  }) async {
    final snap = await _db.collection('food_itmes').doc(mealType).collection(dietType).get();

    return snap.docs.map((doc) => doc.data()['name'] as String).where((name) => name.isNotEmpty).toList();
  }
}