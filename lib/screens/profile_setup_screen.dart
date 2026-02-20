// ✅ CHANGED: Removed ref.listen (unnecessary, was causing extra rebuilds)
// ✅ CHANGED: Removed SubmitButton import and replaced with inline ElevatedButton
// ✅ CHANGED: submitState and isLoading now used directly in the same build tree as the Form

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_demo/models/user_profile.dart';
import 'package:riverpod_demo/providers/auth_provider.dart';
import 'package:riverpod_demo/providers/profile_submit_provider.dart';
import 'package:riverpod_demo/widgets/country_dropdown.dart';
import 'package:riverpod_demo/widgets/username_field.dart';

class ProfileSetupScreen extends ConsumerStatefulWidget {
  const ProfileSetupScreen({super.key});

  @override
  ConsumerState<ProfileSetupScreen> createState() => _ProfileSetupScreenState();
}

class _ProfileSetupScreenState extends ConsumerState<ProfileSetupScreen> {
  final _formKey = GlobalKey<FormState>();

  final _fullNameController = TextEditingController();
  final _emailController = TextEditingController();
  final _usernameController = TextEditingController();
  final _ageController = TextEditingController();

  String? _selectedCountry;

  @override
  void initState() {
    super.initState();
    _usernameController.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _fullNameController.dispose();
    _emailController.dispose();
    _usernameController.dispose();
    _ageController.dispose();
    super.dispose();
  }

  // ─── Submit Handler ───────────────────────────────────────────────────────

  Future<void> _handleSubmit(String uid) async {
    debugPrint('--- Submit tapped ---');
    debugPrint('Form key currentState: ${_formKey.currentState}');
    debugPrint('Selected country: $_selectedCountry');
    debugPrint('UID: $uid');

    if (_formKey.currentState == null) {
      debugPrint('❌ currentState is null — form key not attached');
      return;
    }

    final isValid = _formKey.currentState!.validate();
    debugPrint('Form isValid: $isValid');
    if (!isValid) return;

    if (_selectedCountry == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('❌ Please select a country.'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    final profile = UserProfile(
      uid: uid,
      fullName: _fullNameController.text.trim(),
      email: _emailController.text.trim(),
      username: _usernameController.text.trim().toLowerCase(),
      age: int.tryParse(_ageController.text.trim()) ?? 0,
      country: _selectedCountry!,
    );

    await ref.read(profileSubmitProvider.notifier).submitProfile(profile);

    final submitState = ref.read(profileSubmitProvider);
    debugPrint('Submit status: ${submitState.status}');

    if (!mounted) return;

    if (submitState.status == SubmitStatus.success) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('✅ Profile saved successfully!'),
          backgroundColor: Colors.green,
        ),
      );
      _resetForm();
    } else if (submitState.status == SubmitStatus.error) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('❌ ${submitState.errorMessage ?? 'Something went wrong. Try again.'}'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  // ─── Reset Form ───────────────────────────────────────────────────────────

  void _resetForm() {
    _formKey.currentState!.reset();
    _fullNameController.clear();
    _emailController.clear();
    _usernameController.clear();
    _ageController.clear();
    setState(() => _selectedCountry = null);
    ref.read(profileSubmitProvider.notifier).reset();
  }

  // ─── Build ────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    final authAsync = ref.watch(authProvider);
    // ✅ CHANGED: Watch submitState here in the main build so it's in the same tree as Form
    final submitState = ref.watch(profileSubmitProvider);
    final isLoading = submitState.status == SubmitStatus.loading;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Complete Your Profile'),
        backgroundColor: Colors.deepPurple,
        foregroundColor: Colors.white,
      ),
      body: authAsync.when(
        loading: () => const Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              CircularProgressIndicator(),
              SizedBox(height: 16),
              Text('Authenticating...'),
            ],
          ),
        ),
        error: (e, _) => Center(
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.error_outline, color: Colors.red, size: 48),
                const SizedBox(height: 16),
                const Text(
                  'Authentication Failed',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                Text(
                  e.toString(),
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: Colors.grey),
                ),
              ],
            ),
          ),
        ),
        data: (user) => SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // ── Header ──────────────────────────────────────────────────
                const Text(
                  'Tell us about yourself',
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: Colors.deepPurple,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Signed in as: ${user.uid}',
                  style: const TextStyle(fontSize: 11, color: Colors.grey),
                ),
                const SizedBox(height: 28),

                // ── Full Name ────────────────────────────────────────────────
                TextFormField(
                  controller: _fullNameController,
                  enabled: !isLoading,
                  decoration: const InputDecoration(
                    labelText: 'Full Name',
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.person_outline),
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Full name is required';
                    }
                    if (value.trim().length < 3) {
                      return 'Name must be at least 3 characters';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),

                // ── Email ────────────────────────────────────────────────────
                TextFormField(
                  controller: _emailController,
                  enabled: !isLoading,
                  keyboardType: TextInputType.emailAddress,
                  decoration: const InputDecoration(
                    labelText: 'Email',
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.email_outlined),
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Email is required';
                    }
                    if (!value.contains('@') || !value.contains('.')) {
                      return 'Enter a valid email address';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),

                // ── Username ─────────────────────────────────────────────────
                UsernameField(
                  controller: _usernameController,
                  enabled: !isLoading,
                ),
                const SizedBox(height: 16),

                // ── Age ──────────────────────────────────────────────────────
                TextFormField(
                  controller: _ageController,
                  enabled: !isLoading,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'Age',
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.cake_outlined),
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Age is required';
                    }
                    final age = int.tryParse(value.trim());
                    if (age == null) {
                      return 'Age must be a number';
                    }
                    if (age < 18 || age > 99) {
                      return 'Age must be between 18 and 99';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),

                // ── Country Dropdown ─────────────────────────────────────────
                CountryDropdown(
                  selectedCountry: _selectedCountry,
                  onChanged: (value) => setState(() => _selectedCountry = value),
                  enabled: !isLoading,
                ),
                const SizedBox(height: 32),

                // ✅ CHANGED: Inlined submit button — no longer a separate ConsumerWidget
                // This keeps the button in the same Form tree so _formKey stays attached
                SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: ElevatedButton(
                    onPressed: isLoading ? null : () => _handleSubmit(user.uid),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.deepPurple,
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
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
              ],
            ),
          ),
        ),
      ),
    );
  }
}