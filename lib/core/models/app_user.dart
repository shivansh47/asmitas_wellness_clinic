import 'package:cloud_firestore/cloud_firestore.dart';

enum UserRole{dietitian, client, unknown}

class AppUser {
  final String uid;
  final String clientID;
  final String displayName;
  final String? email;
  final String? phoneNumber;
  final String? photoUrl;
  final String? dob;
  final String? profession;
  final String? address;
  final String? gender;
  final UserRole role;

  final Map<String, dynamic>? personalInfo;
  final Map<String, dynamic>? healthInfo;
  final Map<String, dynamic>? dietaryInfo;

  AppUser({
    required this.uid,
    required this.displayName,
    required this.role,
    required this.clientID,
    this.email,
    this.phoneNumber,
    this.photoUrl,
    this.dob,
    this.profession,
    this.address,
    this.gender,
    this.personalInfo,
    this.healthInfo,
    this.dietaryInfo
  });

  AppUser copyWith({
    String? uid,
    String? clientID,
    String? displayName,
    String? email,
    String? phoneNumber,
    String? photoUrl,
    String? dob,
    String? profession,
    String? address,
    String? gender,
    UserRole? role,
    Map<String, dynamic>? personalInfo,
    Map<String, dynamic>? healthInfo,
    Map<String, dynamic>? dietaryInfo,
  }) {
    return AppUser(
      uid: uid ?? this.uid,
      clientID: clientID ?? this.clientID,
      displayName: displayName ?? this.displayName,
      email: email ?? this.email,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      photoUrl: photoUrl ?? this.photoUrl,
      dob: dob ?? this.dob,
      profession: profession ?? this.profession,
      address: address ?? this.address,
      gender: gender ?? this.gender,
      role: role ?? this.role,
      personalInfo: personalInfo ?? this.personalInfo,
      healthInfo: healthInfo ?? this.healthInfo,
      dietaryInfo: dietaryInfo ?? this.dietaryInfo,
    );
  }

  factory AppUser.fromFirestore(Map<String, dynamic> data, String uid){
    return AppUser(
      uid: uid,
      displayName: data['displayName'] ?? '',
      role: UserRole.values.firstWhere(
        (r) => r.name == data['role'],
        orElse: () => UserRole.unknown
      ),
      email: data['email'],
      phoneNumber: data['phoneNumber'],
      photoUrl: data['photoUrl'],
      clientID: data['clientID'],
      dob: data['dob'],
      address: data['address'],
      gender: data['gender'],
      profession: data['profession'],
      personalInfo: data['personal'],
      healthInfo: data['health'],
      dietaryInfo: data['dietary']
    );
  }

  factory AppUser.fromSnapshot(DocumentSnapshot snap){
    final data = snap.data()! as Map<String, dynamic>;
    return AppUser(
      uid: snap.id,
      displayName: data['displayName'] ?? '',
      role: UserRole.values.firstWhere(
        (r) => r.name == data['role'],
        orElse: () => UserRole.unknown
      ),
      email: data['email'],
      phoneNumber: data['phoneNumber'],
      photoUrl: data['photoUrl'],
      clientID: data['clientID'],
      dob: data['dob'],
      address: data['address'],
      gender: data['gender'],
      profession: data['profession'],
      personalInfo: data['personal'],
      healthInfo: data['health'],
      dietaryInfo: data['dietary']
    );
  }

  Map<String, dynamic> toMap() => {
    'uid' : uid,
    'displayName' : displayName,
    'role' : role.name,
    'email' : email,
    'phoneNumber' : phoneNumber,
    'photoUrl' : photoUrl,
    'clientID' : clientID,
    'createdAt' : FieldValue.serverTimestamp()
  };
}