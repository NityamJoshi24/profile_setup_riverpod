import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_demo/services/firebase_service.dart';

final authProvider = FutureProvider<User>((ref) async {
  return await FirebaseService.signInAnonymously();
});