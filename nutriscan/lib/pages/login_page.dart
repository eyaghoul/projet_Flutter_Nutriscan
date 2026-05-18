import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:iconsax/iconsax.dart';
import '../provider/auth_provider.dart';
import '../provider/user_provider.dart';
import '../core/app_theme.dart';
import '../core/api_client.dart';
import '../widgets/custom_text_field.dart';
import '../widgets/branding_side.dart';

class LoginPage extends ConsumerStatefulWidget {
  const LoginPage({super.key});

  @override
  ConsumerState<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends ConsumerState<LoginPage> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _isPasswordVisible = false;
  bool _isLoading = false;

  Future<void> _handleLogin() async {
    if (_emailController.text.isEmpty || _passwordController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please enter both email and password")),
      );
      return;
    }
    setState(() => _isLoading = true);
    
    try {
      final api = ApiClient();
      final response = await api.login(_emailController.text.trim(), _passwordController.text);
      
      if (response.isNotEmpty && response['user_id'] != null) {
        ref.read(authProvider.notifier).login(_emailController.text.trim(), _passwordController.text);
        ref.read(userProvider.notifier).setUser(
          response['user_id'],
          response['name'] ?? 'User',
          response['email'] ?? '',
        );
        if (!mounted) return;
        context.go('/home');
      } else {
        if (!mounted) return;
        final errorMsg = response['detail'] ?? 'Invalid email or password. Please create an account first.';
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(errorMsg)),
        );
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Login failed: $e")),
      );
    }
    setState(() => _isLoading = false);
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    return Scaffold(
      backgroundColor: AppTheme.beigeBg,
      body: Row(
        children: [
          if (size.width > 800) const BrandingSide(),
          Expanded(
            flex: 1,
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: size.width * 0.1),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      "Welcome Back",
                      style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 8),
                    const Text("Login to track your food safety."),
                    const SizedBox(height: 48),
                    CustomTextField(
                      label: "Email Address",
                      icon: Iconsax.direct,
                      controller: _emailController,
                    ),
                    const SizedBox(height: 24),
                    CustomTextField(
                      label: "Password",
                      icon: Iconsax.lock,
                      controller: _passwordController,
                      isPassword: true,
                      isVisible: _isPasswordVisible,
                      onToggleVisibility: () => setState(() => _isPasswordVisible = !_isPasswordVisible),
                    ),
                    const SizedBox(height: 48),
                    ElevatedButton(
                      onPressed: _isLoading ? null : _handleLogin,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppTheme.primaryGreen,
                        foregroundColor: Colors.white,
                        minimumSize: const Size(double.infinity, 56),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                      ),
                      child: _isLoading
                          ? const CircularProgressIndicator(color: Colors.white)
                          : const Text("Sign In", style: TextStyle(fontSize: 18)),
                    ),
                    const SizedBox(height: 24),
                    Center(
                      child: TextButton(
                        onPressed: () => context.go('/register'),
                        child: const Text("Don't have an account? Create one"),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
