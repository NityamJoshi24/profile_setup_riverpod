import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_demo/models/user_profile.dart';
import 'package:riverpod_demo/services/firebase_service.dart';

enum SubmitStatus {idle, loading, success, error}

class ProfileSubmitState {
  final SubmitStatus status;
  final String? errorMessage;

  const ProfileSubmitState({this.status = SubmitStatus.idle, this.errorMessage});

  ProfileSubmitState copyWith({
    SubmitStatus? status,
    String? errorMessage,
}) {
    return ProfileSubmitState(
      status: status ?? this.status,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }
}

class ProfileSubmitNotifier extends StateNotifier<ProfileSubmitState> {
  ProfileSubmitNotifier() : super(const ProfileSubmitState());

  Future<void> submitProfile(UserProfile profile) async {
    state = state.copyWith(status: SubmitStatus.loading);

    try{
      await FirebaseService.saveUserPofile(profile);
      state = state.copyWith(status: SubmitStatus.success);
    } catch (e) {
      state = state.copyWith(
        status: SubmitStatus.error,
        errorMessage: e.toString()
      );
    }
  }

  void reset() {
    state = const ProfileSubmitState();
  }
}

final profileSubmitProvider = StateNotifierProvider<ProfileSubmitNotifier, ProfileSubmitState>((ref) {
  return ProfileSubmitNotifier();
});