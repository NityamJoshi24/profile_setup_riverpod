import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_demo/providers/username_provider.dart';

class UsernameField extends ConsumerWidget{
  final TextEditingController controller;
  final bool enabled;

  const UsernameField({
    super.key,
    required this.enabled,
    required this.controller,
});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final username = controller.text;
    final usernameAsync = username.length > 4
    ? ref.watch(usernameAvailabilityProvider(username))
        : null;

    Widget? suffixIcon;
    String? statusMessage;
    Color? statusColor;

    if(username.length > 4 && usernameAsync != null) {
      usernameAsync.when(
          data: (status) {
            if(status == UsernameStatus.available) {
              suffixIcon = const Icon(Icons.check_circle, color: Colors.green,);
              statusMessage = '✅ Available';
              statusColor = Colors.green;
            } else {
              suffixIcon = const Icon(Icons.cancel, color: Colors.red,);
              statusMessage = '❌ Taken';
              statusColor = Colors.red;
            }
          },
          error: (e, _) {
            suffixIcon = const Icon(Icons.error, color: Colors.orange,);
            statusMessage = '❌ Error';
            statusColor = Colors.orange;
          },
          loading: () {
            suffixIcon = const SizedBox(
              width: 20,
              height: 20,
              child: Padding(
                padding: EdgeInsets.all(12),
                child: CircularProgressIndicator(strokeWidth: 2,),
              ),
            );
            statusMessage = '⏳ Checking...';
            statusColor = Colors.grey;
          },
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TextFormField(
          controller: controller,
          enabled: enabled,
          decoration: InputDecoration(
            labelText: 'Username',
            border: const OutlineInputBorder(),
            suffixIcon: suffixIcon,
          ),
          validator:  (value) {
            if(value == null || value.trim().isEmpty) {
              return 'Username is required';
            }
            if(value.trim().length < 4) {
              return 'Username must be at least 4 characters';
            }
            if(usernameAsync?.value == UsernameStatus.taken) {
              return 'This username is taken';
            }
            return null;
          },
        ),

        if(statusMessage != null)
          Padding(padding: EdgeInsets.only(top: 6, left: 12),
          child: Text(
            statusMessage!,
            style: TextStyle(fontSize: 12, color: statusColor),
          ),
          ),
      ],
    );
  }
}