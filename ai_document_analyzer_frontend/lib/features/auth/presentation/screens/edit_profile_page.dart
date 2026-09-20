import 'package:ai_document_analyzer/features/auth/provider/auth_provider.dart';
import 'package:ai_document_analyzer/features/auth/provider/user_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ai_document_analyzer/core/theme/theme.dart';
import '../../data/models/user_model.dart';


class EditProfilePage extends ConsumerStatefulWidget {
  const EditProfilePage({super.key});

  @override
  ConsumerState<EditProfilePage> createState() => _EditProfilePageState();
}

class _EditProfilePageState extends ConsumerState<EditProfilePage> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _usernameController;
  late final TextEditingController _emailController;
  late final TextEditingController _fullNameController;
  final _passwordController = TextEditingController();

  bool _obscurePassword = true;
  bool _isSaving = false;
  String? _errorMessage;

  User? get _currentUser => ref.read(authControllerProvider).user;

  @override
  void initState() {
    super.initState();
    final user = _currentUser;
    _usernameController = TextEditingController(text: user?.username ?? '');
    _emailController = TextEditingController(text: user?.email ?? '');
    _fullNameController = TextEditingController(text: user?.fullName ?? '');
  }

  @override
  void dispose() {
    _usernameController.dispose();
    _emailController.dispose();
    _fullNameController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _handleSave() async {
    final user = _currentUser;
    if (user == null) return;
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isSaving = true;
      _errorMessage = null;
    });

    try {
      // Only send fields that actually changed — mirrors the backend's
      // "partial update" semantics for UserUpdate.
      final newUsername = _usernameController.text.trim();
      final newEmail = _emailController.text.trim();
      final newFullName = _fullNameController.text.trim();
      final newPassword = _passwordController.text;

      await ref.read(userRepositoryProvider).updateUser(
        user.id,
        username: newUsername != user.username ? newUsername : null,
        email: newEmail != user.email ? newEmail : null,
        fullName: newFullName != (user.fullName ?? '') ? newFullName : null,
        password: newPassword.isNotEmpty ? newPassword : null,
      );

      // Re-sync AuthController's state.user with the server's response.
      await ref.read(authControllerProvider.notifier).refreshCurrentUser();
      if (mounted) Navigator.of(context).pop();
    } catch (e) {
      setState(() {
        _errorMessage = e.toString();
      });
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = _currentUser;

    if (user == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Edit profile')),
        body: Center(
          child: Text('No user loaded', style: AppTextStyles.body),
        ),
      );
    }

    return Scaffold(
      backgroundColor: AppColors.slate50,
      appBar: AppBar(
        title: const Text('Edit profile'),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (_errorMessage != null) ...[
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppColors.dangerSurface,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      _errorMessage!,
                      style: AppTextStyles.bodySm.copyWith(color: AppColors.danger),
                    ),
                  ),
                  const SizedBox(height: 16),
                ],

                // ---------- username ----------
                Text('Username', style: AppTextStyles.label),
                const SizedBox(height: 8),
                TextFormField(
                  controller: _usernameController,
                  style: AppTextStyles.bodyLg,
                  decoration: const InputDecoration(
                    hintText: 'Username',
                    prefixIcon: Icon(Icons.person_outline),
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Username is required';
                    }
                    if (value.trim().length < 3) {
                      return 'Username must be at least 3 characters';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),

                // ---------- email ----------
                Text('Email', style: AppTextStyles.label),
                const SizedBox(height: 8),
                TextFormField(
                  controller: _emailController,
                  style: AppTextStyles.bodyLg,
                  keyboardType: TextInputType.emailAddress,
                  decoration: const InputDecoration(
                    hintText: 'Email',
                    prefixIcon: Icon(Icons.email_outlined),
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Email is required';
                    }
                    if (!value.contains('@')) {
                      return 'Enter a valid email';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),

                // ---------- full name ----------
                Text('Full name', style: AppTextStyles.label),
                const SizedBox(height: 8),
                TextFormField(
                  controller: _fullNameController,
                  style: AppTextStyles.bodyLg,
                  decoration: const InputDecoration(
                    hintText: 'Full name (optional)',
                    prefixIcon: Icon(Icons.badge_outlined),
                  ),
                ),
                const SizedBox(height: 16),

                // ---------- password ----------
                Text('New password', style: AppTextStyles.label),
                const SizedBox(height: 8),
                TextFormField(
                  controller: _passwordController,
                  obscureText: _obscurePassword,
                  style: AppTextStyles.bodyLg,
                  decoration: InputDecoration(
                    hintText: 'Leave blank to keep current password',
                    prefixIcon: const Icon(Icons.lock_outline),
                    suffixIcon: IconButton(
                      icon: Icon(
                        _obscurePassword
                            ? Icons.visibility_outlined
                            : Icons.visibility_off_outlined,
                      ),
                      onPressed: () {
                        setState(() {
                          _obscurePassword = !_obscurePassword;
                        });
                      },
                    ),
                  ),
                  validator: (value) {
                    if (value != null && value.isNotEmpty && value.length < 8) {
                      return 'Password must be at least 8 characters';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 32),

                // ---------- save button ----------
                ElevatedButton(
                  onPressed: _isSaving ? null : _handleSave,
                  child: _isSaving
                      ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: AppColors.white,
                    ),
                  )
                      : const Text('Save changes'),
                ),
                const SizedBox(height: 12),

                // ---------- cancel button ----------
                OutlinedButton(
                  onPressed: _isSaving ? null : () => Navigator.of(context).pop(),
                  child: const Text('Cancel'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}