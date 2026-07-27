import 'package:firebase_auth/firebase_auth.dart' as firebase_auth;
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/app_user_model.dart';

abstract class AuthRemoteDataSource {
  Stream<AppUserModel?> get authStateChanges;

  Future<AppUserModel> signIn({required String email, required String password});

  Future<AppUserModel> signUp({required String name, required String email, required String password});

  Future<void> signOut();

  Future<AppUserModel?> getCurrentUser();
}

class AuthRemoteDataSourceImpl implements AuthRemoteDataSource {
  final firebase_auth.FirebaseAuth firebaseAuth;
  final FirebaseFirestore firestore;

  AuthRemoteDataSourceImpl({required this.firebaseAuth, required this.firestore});

  @override
  Stream<AppUserModel?> get authStateChanges {
    return firebaseAuth.authStateChanges().asyncMap((user) async {
      if (user == null) return null;
      
      // When a user signs up, there's a slight delay between the Auth account 
      // creation and the Firestore document creation. We retry the profile 
      // fetch a few times to handle this race condition.
      for (int i = 0; i < 3; i++) {
        final profile = await _fetchUserProfile(user.uid);
        if (profile != null) return profile;
        if (i < 2) await Future.delayed(const Duration(milliseconds: 500));
      }
      
      return null;
    });
  }

  @override
  Future<AppUserModel> signIn({required String email, required String password}) async {
    final credential = await firebaseAuth.signInWithEmailAndPassword(email: email, password: password);
    final uid = credential.user!.uid;
    final profile = await _fetchUserProfile(uid);
    if (profile == null) {
      throw firebase_auth.FirebaseAuthException(code: 'profile-missing', message: 'User profile could not be found.');
    }
    return profile;
  }

  @override
  Future<AppUserModel> signUp({required String name, required String email, required String password}) async {
    final credential = await firebaseAuth.createUserWithEmailAndPassword(email: email, password: password);
    final uid = credential.user!.uid;
    final newUser = AppUserModel(uid: uid, name: name, email: email, createdAt: DateTime.now());
    await firestore.collection('users').doc(uid).set(newUser.toMap());
    await credential.user!.updateDisplayName(name);
    return newUser;
  }

  @override
  Future<void> signOut() {
    return firebaseAuth.signOut();
  }

  @override
  Future<AppUserModel?> getCurrentUser() async {
    final user = firebaseAuth.currentUser;
    if (user == null) return null;
    return _fetchUserProfile(user.uid);
  }

  Future<AppUserModel?> _fetchUserProfile(String uid) async {
    final snapshot = await firestore.collection('users').doc(uid).get();
    if (!snapshot.exists) return null;
    return AppUserModel.fromMap(snapshot.data()!, snapshot.id);
  }
}
