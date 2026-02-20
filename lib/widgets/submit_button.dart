import 'dart:ui';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_demo/providers/profile_submit_provider.dart';

class SubmitButton extends ConsumerWidget{
  final VoidCallback onPressed;

  const SubmitButton({
    super.key,
    required this.onPressed,
});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final submitState = ref.watch(profileSubmitProvider);
    final isLoading = submitState.status == SubmitStatus.loading;

    return SizedBox(
      width: double.infinity,
      height: 52,
      child: ElevatedButton(
          onPressed: isLoading ? null : onPressed,
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.greenAccent,
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
          ),
          child: isLoading
        ? const SizedBox(
            width: 24,
            height: 24,
            child: CircularProgressIndicator(
              color: Colors.white,
              strokeWidth: 2,
            ),
          )
        : const Text(
            'Save Profile',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
      ),
    );
  }
}