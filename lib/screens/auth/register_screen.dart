import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../core/theme.dart';
import '../../core/constants.dart';
import '../../widgets/custom_button.dart';
import '../../widgets/custom_text_field.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _usernameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _passCtrl = TextEditingController();
  final _confirmPassCtrl = TextEditingController();
  bool _obscurePass = true;
  List<String> _selectedInterests = [];

  @override
  void dispose() {
    _nameCtrl.dispose();
    _usernameCtrl.dispose();
    _emailCtrl.dispose();
    _passCtrl.dispose();
    _confirmPassCtrl.dispose();
    super.dispose();
  }

  Future<void> _register() async {
    if (!_formKey.currentState!.validate()) return;
    final auth = context.read<AuthProvider>();
    final ok = await auth.signUp(
      email: _emailCtrl.text.trim(),
      password: _passCtrl.text.trim(),
      displayName: _nameCtrl.text.trim(),
      username: _usernameCtrl.text.trim(),
    );
    if (ok && mounted) context.go('/home');
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(gradient: AppColors.bgGrad),
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 24),

                  // Back
                  IconButton(
                    icon: const Icon(Icons.arrow_back_ios_new_rounded,
                        color: AppColors.textSecond, size: 20),
                    onPressed: () => context.go('/auth/login'),
                    padding: EdgeInsets.zero,
                  ),

                  const SizedBox(height: 16),

                  Text(
                    'Create Account ✨',
                    style: Theme.of(context).textTheme.displayMedium,
                  ).animate().fadeIn(),

                  const SizedBox(height: 6),
                  Text(
                    'Join your local community today',
                    style: Theme.of(context).textTheme.bodyMedium,
                  ).animate().fadeIn(delay: 100.ms),

                  const SizedBox(height: 28),

                  if (auth.errorMsg != null)
                    Container(
                      margin: const EdgeInsets.only(bottom: 16),
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: AppColors.error.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                            color: AppColors.error.withOpacity(0.3)),
                      ),
                      child: Text(auth.errorMsg!,
                          style: const TextStyle(
                              color: AppColors.error, fontSize: 13)),
                    ).animate().fadeIn(),

                  NexTextField(
                    controller: _nameCtrl,
                    label: 'Full Name',
                    hint: 'Alex Johnson',
                    icon: Icons.person_outline_rounded,
                    validator: (v) {
                      if (v == null || v.trim().isEmpty)
                        return 'Name required';
                      if (v.trim().length < 2) return 'Name too short';
                      return null;
                    },
                  ).animate().fadeIn(delay: 100.ms),

                  const SizedBox(height: 14),

                  NexTextField(
                    controller: _usernameCtrl,
                    label: 'Username',
                    hint: 'alex_j',
                    icon: Icons.alternate_email_rounded,
                    validator: (v) {
                      if (v == null || v.trim().isEmpty)
                        return 'Username required';
                      if (v.length < 3) return 'Min 3 characters';
                      if (!RegExp(r'^[a-zA-Z0-9_]+$').hasMatch(v))
                        return 'Only letters, numbers, underscores';
                      return null;
                    },
                  ).animate().fadeIn(delay: 150.ms),

                  const SizedBox(height: 14),

                  NexTextField(
                    controller: _emailCtrl,
                    label: 'Email',
                    hint: 'you@example.com',
                    icon: Icons.email_outlined,
                    keyboardType: TextInputType.emailAddress,
                    validator: (v) {
                      if (v == null || v.isEmpty) return 'Email required';
                      if (!v.contains('@')) return 'Invalid email';
                      return null;
                    },
                  ).animate().fadeIn(delay: 200.ms),

                  const SizedBox(height: 14),

                  NexTextField(
                    controller: _passCtrl,
                    label: 'Password',
                    hint: '••••••••',
                    icon: Icons.lock_outline,
                    obscureText: _obscurePass,
                    suffixIcon: IconButton(
                      icon: Icon(
                        _obscurePass
                            ? Icons.visibility_outlined
                            : Icons.visibility_off_outlined,
                        color: AppColors.textMuted, size: 20,
                      ),
                      onPressed: () =>
                          setState(() => _obscurePass = !_obscurePass),
                    ),
                    validator: (v) {
                      if (v == null || v.isEmpty) return 'Password required';
                      if (v.length < 6) return 'Min 6 characters';
                      return null;
                    },
                  ).animate().fadeIn(delay: 250.ms),

                  const SizedBox(height: 14),

                  NexTextField(
                    controller: _confirmPassCtrl,
                    label: 'Confirm Password',
                    hint: '••••••••',
                    icon: Icons.lock_outline,
                    obscureText: true,
                    validator: (v) {
                      if (v != _passCtrl.text) return 'Passwords do not match';
                      return null;
                    },
                  ).animate().fadeIn(delay: 300.ms),

                  const SizedBox(height: 24),

                  // Interests
                  Text(
                    'Pick your interests',
                    style: Theme.of(context).textTheme.titleMedium,
                  ).animate().fadeIn(delay: 350.ms),
                  const SizedBox(height: 10),

                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: AppConstants.interestTags
                        .take(12)
                        .map((tag) {
                      final selected = _selectedInterests.contains(tag);
                      return GestureDetector(
                        onTap: () => setState(() {
                          if (selected) {
                            _selectedInterests.remove(tag);
                          } else {
                            _selectedInterests.add(tag);
                          }
                        }),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          padding: const EdgeInsets.symmetric(
                              horizontal: 14, vertical: 8),
                          decoration: BoxDecoration(
                            gradient: selected ? AppColors.violetGrad : null,
                            color: selected ? null : AppColors.surface,
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                              color: selected
                                  ? AppColors.violet
                                  : AppColors.divider,
                              width: 0.5,
                            ),
                          ),
                          child: Text(
                            tag,
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w500,
                              color: selected
                                  ? Colors.white
                                  : AppColors.textSecond,
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ).animate().fadeIn(delay: 400.ms),

                  const SizedBox(height: 28),

                  NexButton(
                    label: 'Create Account',
                    onPressed: _register,
                    loading: auth.loading,
                    gradient: AppColors.violetGrad,
                  ).animate().fadeIn(delay: 450.ms),

                  const SizedBox(height: 20),

                  Center(
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text('Already have an account? ',
                            style: Theme.of(context).textTheme.bodyMedium),
                        GestureDetector(
                          onTap: () => context.go('/auth/login'),
                          child: const Text(
                            'Sign In',
                            style: TextStyle(
                              color: AppColors.violetLight,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ).animate().fadeIn(delay: 500.ms),

                  const SizedBox(height: 32),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
