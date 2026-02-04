import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  static const String allowedEmailSuffix = 'lus.ac.bd';

  final emailController = TextEditingController(text: '@lus.ac.bd');
  final passwordController = TextEditingController();

  bool obscurePassword = true;
  bool submitted = false;
  bool loading = false;

  @override
  void dispose() {
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  bool isValidEmail(String email) {
    email = email.trim().toLowerCase();
    return RegExp(r'^[^@]+@[^@]+\.[^@]+$').hasMatch(email) &&
        email.endsWith(allowedEmailSuffix);
  }

  bool isValidPassword(String pass) => pass.trim().length >= 6;

  Future<void> onLogin() async {
    setState(() => submitted = true);

    final email = emailController.text.trim().toLowerCase();
    final password = passwordController.text;

    if (!isValidEmail(email) || !isValidPassword(password)) return;

    setState(() => loading = true);

    final supabase = Supabase.instance.client;

    try {
      await supabase.auth.signInWithPassword(email: email, password: password);

      final user = supabase.auth.currentUser;
      final verified = user?.emailConfirmedAt != null;

      if (!mounted) return;

      if (verified) {
        context.go('/home');
      } else {
        context.go('/verify-email?email=$email');
      }
    } on AuthException catch (e) {
      if (!mounted) return;

      final msg = e.message.toLowerCase();

      // unverified user login case
      if (msg.contains('not confirmed') || msg.contains('not verified')) {
        context.go('/verify-email?email=$email');
      } else {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Login failed: ${e.message}')));
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Login failed: $e')));
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    const primary = Color(0xFF2A0A8B);
    const hintColor = Color(0xFF6C63A5);

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 32, 24, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: 40),

              Center(
                child: Container(
                  width: 72,
                  height: 72,
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    color: Color(0xFFEDEAF7),
                  ),
                  child: const Icon(
                    Icons.school_rounded,
                    size: 36,
                    color: primary,
                  ),
                ),
              ),

              const SizedBox(height: 18),

              const Center(
                child: Text(
                  'QuickHelp',
                  style: TextStyle(
                    fontSize: 40,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.6,
                  ),
                ),
              ),

              const SizedBox(height: 8),

              const Center(
                child: Text(
                  'Log in to start swapping skills.',
                  style: TextStyle(fontSize: 18, color: hintColor),
                ),
              ),

              const SizedBox(height: 42),

              const Text(
                'Email',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 10),

              TextField(
                controller: emailController,
                keyboardType: TextInputType.emailAddress,
                onChanged: (_) => setState(() {}),
                decoration: InputDecoration(
                  hintText: 'student@lus.ac.bd',
                  errorText: submitted && !isValidEmail(emailController.text)
                      ? 'Use your varsity email (lus.ac.bd)'
                      : null,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),

              const SizedBox(height: 10),
              const Text(
                'Use your university email',
                style: TextStyle(fontSize: 16, color: hintColor),
              ),

              const SizedBox(height: 26),

              const Text(
                'Password',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 10),

              TextField(
                controller: passwordController,
                obscureText: obscurePassword,
                onChanged: (_) => setState(() {}),
                decoration: InputDecoration(
                  errorText:
                      submitted && !isValidPassword(passwordController.text)
                      ? 'Password must be at least 6 characters'
                      : null,
                  suffixIcon: IconButton(
                    icon: Icon(
                      obscurePassword ? Icons.visibility_off : Icons.visibility,
                    ),
                    onPressed: () =>
                        setState(() => obscurePassword = !obscurePassword),
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),

              const SizedBox(height: 10),

              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  onPressed: () => context.go('/forgot'),
                  child: const Text(
                    'Forgot Password?',
                    style: TextStyle(
                      fontSize: 18,
                      color: primary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 16),

              SizedBox(
                height: 64,
                child: ElevatedButton(
                  onPressed: loading ? null : onLogin,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: primary,
                    disabledBackgroundColor: primary.withValues(alpha: 0.55),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  child: loading
                      ? const SizedBox(
                          width: 24,
                          height: 24,
                          child: CircularProgressIndicator(strokeWidth: 3),
                        )
                      : const Text(
                          'Log in',
                          style: TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.w800,
                            color: Colors.white,
                          ),
                        ),
                ),
              ),

              const SizedBox(height: 26),

              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    "Don't have an account? ",
                    style: TextStyle(
                      fontSize: 18,
                      color: Colors.black.withValues(alpha: 0.55),
                    ),
                  ),
                  GestureDetector(
                    onTap: () => context.go('/signup'),
                    child: const Text(
                      'Sign up',
                      style: TextStyle(
                        fontSize: 18,
                        color: primary,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
