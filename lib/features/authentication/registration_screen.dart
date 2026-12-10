import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/config/supabase_config.dart';
import '../../core/providers/app_providers.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';
import '../../core/widgets/feshta_text_field.dart';
import '../../data/models/user_model.dart';
import '../../data/repositories/supabase_repository.dart';

class RegistrationScreen extends ConsumerStatefulWidget {
  const RegistrationScreen({super.key});

  @override
  ConsumerState<RegistrationScreen> createState() => _RegistrationScreenState();
}

class _RegistrationScreenState extends ConsumerState<RegistrationScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _passwordController = TextEditingController();

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _register() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    if (SupabaseConfig.isConfigured) {
      try {
        final res = await SupabaseRepository().signUpCustomer(
          email: _emailController.text.trim(),
          password: _passwordController.text,
          fullName: _nameController.text.trim(),
          phone: _phoneController.text.trim(),
        );
        if (res.user != null && mounted) {
          ref.read(currentUserProvider.notifier).state = AppUser(
            id: res.user!.id,
            fullName: _nameController.text.trim(),
            email: _emailController.text.trim(),
            phone: _phoneController.text.trim(),
            role: UserRole.customer,
          );
          context.go('/customer/home');
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Registration failed: $e')),
          );
        }
      }
      return;
    }

    ref.read(currentUserProvider.notifier).state = AppUser(
      id: 'cust-${DateTime.now().millisecondsSinceEpoch}',
      fullName: _nameController.text.trim(),
      email: _emailController.text.trim(),
      phone: _phoneController.text.trim(),
      role: UserRole.customer,
    );
    context.go('/customer/home');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Create Account')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Join FESHTA', style: AppTypography.heading2()),
                const SizedBox(height: 8),
                Text(
                  'Create your customer account to start planning your next celebration.',
                  style: AppTypography.bodyMedium(color: AppColors.warmGray),
                ),
                const SizedBox(height: 24),
                FeshtaTextField(
                  label: 'Full Name',
                  controller: _nameController,
                  hint: 'e.g. Selamawit Tadesse',
                  validator: (v) =>
                      (v == null || v.trim().isEmpty) ? 'Name is required' : null,
                ),
                const SizedBox(height: 16),
                FeshtaTextField(
                  label: 'Email Address',
                  controller: _emailController,
                  hint: 'you@example.com',
                  keyboardType: TextInputType.emailAddress,
                  validator: (v) => (v == null || !v.contains('@'))
                      ? 'Enter a valid email'
                      : null,
                ),
                const SizedBox(height: 16),
                FeshtaTextField(
                  label: 'Phone Number',
                  controller: _phoneController,
                  hint: '+251 911 000 000',
                  keyboardType: TextInputType.phone,
                  validator: (v) => (v == null || v.trim().length < 9)
                      ? 'Enter a valid phone number'
                      : null,
                ),
                const SizedBox(height: 16),
                FeshtaTextField(
                  label: 'Password',
                  controller: _passwordController,
                  obscureText: true,
                  validator: (v) => (v == null || v.length < 6)
                      ? 'Minimum 6 characters'
                      : null,
                ),
                const SizedBox(height: 28),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: _register,
                    child: const Text('Create Account'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
