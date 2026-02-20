import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_demo/services/firebase_service.dart';

enum UsernameStatus {available, taken}

final usernameAvailabilityProvider = FutureProvider.family<UsernameStatus, String>((ref, username) async {
  if(username.trim().length < 4) {
    return UsernameStatus.available;
  }

  final isTaken = await FirebaseService.isUsernameTaken(username);
  return isTaken ? UsernameStatus.taken : UsernameStatus.available;
});