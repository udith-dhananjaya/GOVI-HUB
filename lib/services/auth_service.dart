import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import 'user_profile_service.dart';

class AuthService {
  AuthService();

  FirebaseAuth get firebase => FirebaseAuth.instance;
  UserProfileService get _profiles =>
      UserProfileService(FirebaseFirestore.instance);

  User? get currentUser => firebase.currentUser;

  Future<User?> restoreUser() => firebase.authStateChanges().first;

  Future<UserProfile?> profileFor(User user) async {
    final profile = await _profiles.read(user.uid);
    _requireCurrentUser(user);
    return profile;
  }

  Future<User> registerEmail(String email, String password) async {
    final credential = await firebase.createUserWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
    return credential.user!;
  }

  Future<User> signInWithEmail(String email, String password) async {
    final credential = await firebase.signInWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
    return credential.user!;
  }

  Future<User> signInWithPhone(PhoneAuthCredential code) async {
    final credential = await firebase.signInWithCredential(code);
    return credential.user!;
  }

  Future<void> resetPassword(String email) =>
      firebase.sendPasswordResetEmail(email: email.trim());

  Future<void> signOut() => firebase.signOut();

  UserRole? registrationRole(User user) {
    if (user.phoneNumber != null) return UserRole.farmer;
    if (user.providerData.any(
      (provider) => provider.providerId == 'password',
    )) {
      return UserRole.customer;
    }
    return null;
  }

  Future<bool> finishRegistration(
    User user, {
    required String fullName,
    required String phone,
    required String email,
    required String district,
  }) {
    _requireCurrentUser(user);
    final role = registrationRole(user);
    if (role == null) throw StateError('Unsupported registration provider');
    return _profiles.createIfMissing(
      UserProfile(
        uid: user.uid,
        role: role,
        fullName: fullName.trim(),
        phone: role == UserRole.farmer ? user.phoneNumber : phone.trim(),
        email: role == UserRole.customer
            ? user.email
            : (email.trim().isEmpty ? null : email.trim()),
        district: district.trim().isEmpty ? null : district.trim(),
      ),
    );
  }

  void _requireCurrentUser(User user) {
    if (currentUser?.uid != user.uid) throw StateError('Session changed');
  }
}

String? normalizeSriLankanMobile(String input) {
  final phone = input.trim().replaceAll(RegExp(r'[ ()-]'), '');
  final mobile = RegExp(r'^(?:0|\+94|0094|94)?(7[0-9]{8})$').firstMatch(phone);
  return mobile == null ? null : '+94${mobile.group(1)}';
}

bool isValidEmail(String email) =>
    RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$').hasMatch(email.trim());
