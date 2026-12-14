import 'package:cloud_firestore/cloud_firestore.dart';

enum UserRole { farmer, customer }

class UserProfile {
  const UserProfile({
    required this.uid,
    required this.role,
    required this.fullName,
    required this.phone,
    required this.email,
    required this.district,
  });

  final String uid;
  final UserRole role;
  final String fullName;
  final String? phone;
  final String? email;
  final String? district;

  factory UserProfile.fromDocument(String uid, Map<String, dynamic> data) {
    final role = switch (data['role']) {
      'farmer' => UserRole.farmer,
      'customer' => UserRole.customer,
      _ => throw const FormatException('Unknown account role'),
    };
    return UserProfile(
      uid: uid,
      role: role,
      fullName: (data['fullName'] ?? data['name']) as String? ?? '',
      phone: data['phone'] as String?,
      email: data['email'] as String?,
      district: data['district'] as String?,
    );
  }
}

class UserProfileService {
  UserProfileService(this._firestore);

  final FirebaseFirestore _firestore;

  DocumentReference<Map<String, dynamic>> _document(String uid) =>
      _firestore.collection('users').doc(uid);

  static UserProfileService get instance =>
      UserProfileService(FirebaseFirestore.instance);

  DocumentReference<Map<String, dynamic>> _publicFarmer(String uid) =>
      _firestore.collection('farmerProfiles').doc(uid);

  Stream<UserProfile?> watch(String uid) =>
      _document(uid).snapshots().map((snapshot) {
        final data = snapshot.data();
        return data == null ? null : UserProfile.fromDocument(uid, data);
      });

  Stream<FarmerPublicProfile?> watchFarmer(String uid) =>
      _publicFarmer(uid).snapshots().map((snapshot) {
        final data = snapshot.data();
        return data == null
            ? null
            : FarmerPublicProfile(
                name: data['fullName'] as String,
                district: data['district'] as String? ?? '',
                description: data['description'] as String? ?? '',
              );
      });

  Future<void> edit(
    UserProfile current, {
    required String fullName,
    required String phone,
    required String email,
    required String district,
    required String description,
  }) async {
    final batch = _firestore.batch();
    batch.update(_document(current.uid), {
      'fullName': fullName,
      'name': fullName,
      'district': district,
      if (current.role == UserRole.customer) 'phone': phone,
      if (current.role == UserRole.farmer)
        'email': email.isEmpty ? FieldValue.delete() : email,
      'updatedAt': FieldValue.serverTimestamp(),
    });
    if (current.role == UserRole.farmer) {
      batch.set(_publicFarmer(current.uid), {
        'fullName': fullName,
        'district': district,
        'description': description,
        'updatedAt': FieldValue.serverTimestamp(),
      });
    }
    await batch.commit();
  }

  Future<UserProfile?> read(String uid) async {
    final snapshot = await _document(uid)
        .get(const GetOptions(source: Source.server));
    final data = snapshot.data();
    return data == null ? null : UserProfile.fromDocument(snapshot.id, data);
  }

  Future<bool> createIfMissing(UserProfile profile) {
    final document = _document(profile.uid);
    return _firestore.runTransaction((transaction) async {
      final existing = await transaction.get(document);
      if (existing.exists) return false;

      transaction.set(document, {
        'uid': profile.uid,
        'role': profile.role.name,
        'fullName': profile.fullName,
        'name': profile.fullName,
        'phone': profile.phone,
        if (profile.email != null) 'email': profile.email,
        if (profile.district != null) 'district': profile.district,
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      });
      if (profile.role == UserRole.farmer) {
        transaction.set(_publicFarmer(profile.uid), {
          'fullName': profile.fullName,
          'district': profile.district ?? '',
          'description': '',
          'updatedAt': FieldValue.serverTimestamp(),
        });
      }
      return true;
    });
  }
}

class FarmerPublicProfile {
  const FarmerPublicProfile({
    required this.name,
    required this.district,
    required this.description,
  });

  final String name;
  final String district;
  final String description;
}
