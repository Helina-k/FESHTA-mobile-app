import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/config/supabase_config.dart';
import '../../core/providers/app_providers.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';
import '../../core/widgets/feshta_text_field.dart';
import '../../data/mock/mock_data.dart';
import '../../data/models/user_model.dart';
import '../../data/repositories/supabase_repository.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController(text: 'selam@feshta.et');
  final _passwordController = TextEditingController(text: '••••••••');
  bool _obscure = true;
  UserRole _selectedRole = UserRole.customer;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _signIn([UserRole? overrideRole]) async {
    if (overrideRole == null && !(_formKey.currentState?.validate() ?? false)) {
      return;
    }

    if (SupabaseConfig.isConfigured) {
      try {
        final repo = SupabaseRepository();
        final res = await repo.signIn(
          email: _emailController.text.trim(),
          password: _passwordController.text,
        );
        final uid = res.user?.id;
        if (uid != null) {
          final profile = await repo.fetchProfileWithRole(uid);
          if (profile != null && mounted) {
            final roleStr = profile['role'] as String? ?? 'customer';
            final role = UserRole.values.firstWhere(
              (r) => r.name == roleStr,
              orElse: () => UserRole.customer,
            );
            ref.read(currentUserProvider.notifier).state = AppUser(
              id: uid,
              fullName: profile['full_name'] as String? ?? 'FESHTA User',
              email: profile['email'] as String? ?? _emailController.text.trim(),
              phone: profile['phone'] as String? ?? '',
              role: role,
              isActive: (profile['status'] as String? ?? 'active') == 'active',
            );
            return;
          }
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Sign in failed: $e')),
          );
        }
        return;
      }
    }

    final role = overrideRole ?? _selectedRole;
    final user = MockData.users.firstWhere(
      (u) => u.role == role,
      orElse: () => MockData.users.first,
    );
    ref.read(currentUserProvider.notifier).state = user;

    if (!mounted) return;
    switch (role) {
      case UserRole.customer:
        context.go('/customer/home');
      case UserRole.admin:
        context.go('/admin/dashboard');
      case UserRole.operations:
        context.go('/ops/dashboard');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: AppColors.white,
                        shape: BoxShape.circle,
                        border: Border.all(color: AppColors.softBeige),
                      ),
                      child: IconButton(
                        icon: const Icon(Icons.arrow_back, size: 18),
                        onPressed: () => context.go('/onboarding'),
                      ),
                    ),
                    Text(
                      'FESHTA',
                      style: AppTypography.label(color: AppColors.mutedOlive)
                          .copyWith(letterSpacing: 2.5),
                    ),
                    const SizedBox(width: 40),
                  ],
                ),
                const SizedBox(height: 16),
                Text('Welcome Back.', style: AppTypography.heading1()),
                const SizedBox(height: 6),
                Text(
                  'Sign in to continue planning your celebrations.',
                  style: AppTypography.bodyMedium(color: AppColors.warmGray),
                ),
                const SizedBox(height: 32),
                FeshtaTextField(
                  label: 'Email Address',
                  controller: _emailController,
                  hint: 'you@example.com',
                  keyboardType: TextInputType.emailAddress,
                  validator: (v) {
                    if (v == null || !v.contains('@')) {
                      return 'Enter a valid email address';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 20),
                FeshtaTextField(
                  label: 'Password',
                  controller: _passwordController,
                  obscureText: _obscure,
                  suffixIcon: IconButton(
                    icon: Icon(
                      _obscure
                          ? Icons.visibility_outlined
                          : Icons.visibility_off_outlined,
                      color: AppColors.warmGray,
                    ),
                    onPressed: () => setState(() => _obscure = !_obscure),
                  ),
                  validator: (v) {
                    if (v == null || v.length < 6) {
                      return 'Password must be at least 6 characters';
                    }
                    return null;
                  },
                ),
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton(
                    onPressed: () => context.push('/forgot-password'),
                    child: Text(
                      'Forgot Password?',
                      style: AppTypography.label(color: AppColors.champagneGold),
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Text('Sign in as (Stage 1 Mock Role)',
                    style: AppTypography.label()),
                const SizedBox(height: 8),
                SegmentedButton<UserRole>(
                  segments: const [
                    ButtonSegment(
                      value: UserRole.customer,
                      label: Text('Customer'),
                    ),
                    ButtonSegment(
                      value: UserRole.operations,
                      label: Text('Ops Staff'),
                    ),
                    ButtonSegment(
                      value: UserRole.admin,
                      label: Text('Admin'),
                    ),
                  ],
                  selected: {_selectedRole},
                  onSelectionChanged: (s) =>
                      setState(() => _selectedRole = s.first),
                ),
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () => _signIn(),
                    child: const Text('Sign In'),
                  ),
                ),
                const SizedBox(height: 20),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      'New to FESHTA? ',
                      style: AppTypography.bodyMedium(color: AppColors.warmGray),
                    ),
                    TextButton(
                      onPressed: () => context.push('/register'),
                      child: Text(
                        'Create Account',
                        style: AppTypography.label(
                          color: AppColors.deepCharcoal,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
