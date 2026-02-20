import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:riverpod_demo/models/user_profile.dart';

class FirebaseService {
  static final FirebaseAuth _auth = FirebaseAuth.instance;
  static final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  static const String _userCollection = 'users';

  static Future<User> signInAnonymously() async {
    try{
      final userCredentials = await _auth.signInAnonymously();
      final user = userCredentials.user;

      if(user == null) {
        throw Exception('Anonymous sign-in returned a null user.');
      }

      return user;
    } catch (e) {
      throw Exception('Failed to sign in anonymously: $e');
    }
  }

  static Future<bool> isUsernameTaken(String username) async {
    try{
      final query = await _firestore.collection(_userCollection).where('username', isEqualTo: username.trim().toLowerCase()).limit(1).get();

      return query.docs.isNotEmpty;
    } catch (e) {
      throw Exception('Failed to check username availability: $e');
    }
  }

  static Future<void> saveUserPofile(UserProfile profile) async {
    try{
      await _firestore.collection(_userCollection).doc(profile.uid).set(profile.toJson());
    } catch (e) {
      throw Exception('Failed to save user profile: $e');
    }
  }
}