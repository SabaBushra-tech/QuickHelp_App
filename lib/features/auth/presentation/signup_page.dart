import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class SignupPage extends StatefulWidget {
  const SignupPage({super.key});

  @override
  State<SignupPage> createState() => _SignupPageState();
}

class _SignupPageState extends State<SignupPage> {
  static const String allowedEmailSuffix = '@lus.ac.bd';

  final fullNameController = TextEditingController();
  final emailController = TextEditingController();
  final passwordController = TextEditingController();

  bool obscurePassword = true;
  bool submitted = false;
  bool loading = false;

  @override
  void dispose() {
    fullNameController.dispose();
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  bool isValidName(String v) => v.trim().length >= 3;

  bool isValidEmail(String email) {
    email = email.trim().toLowerCase();
    final basicOk = RegExp(r'^[^@]+@[^@]+\.[^@]+$').hasMatch(email);
    if (!basicOk) return false;
    return email.endsWith(allowedEmailSuffix);
  }

  String? strongPasswordError(String pass) {
    final p = pass.trim();

    if (p.isEmpty) return 'Password is required';
    if (p.length < 8) return 'At least 8 characters required';
    if (!RegExp(r'[A-Z]').hasMatch(p)) return 'Add 1 uppercase letter (A-Z)';
    if (!RegExp(r'[a-z]').hasMatch(p)) return 'Add 1 lowercase letter (a-z)';
    if (!RegExp(r'[0-9]').hasMatch(p)) return 'Add 1 number (0-9)';
    if (!RegExp(r'[!@#$%^&*(),.?":{}|<>]').hasMatch(p)) {
      return 'Add 1 special character (!@#...)';
    }

    const weakList = {
      '12345678',
      '123456789',
      'password',
      'password123',
      'qwerty123',
      'qwertyuiop',
      '11111111',
      '00000000',
      'asdfghjk',
    };
    if (weakList.contains(p.toLowerCase())) {
      return 'Password is too common/weak';
    }

    if (RegExp(
      r'1234|0000|1111|2222|3333|4444|5555|6666|7777|8888|9999',
    ).hasMatch(p)) {
      return 'Avoid easy patterns like 1234 or 0000';
    }

    return null;
  }

  Future<void> onCreateAccount() async {
    setState(() => submitted = true);

    final nameOk = isValidName(fullNameController.text);
    final emailOk = isValidEmail(emailController.text);
    final passErr = strongPasswordError(passwordController.text);
    if (!nameOk || !emailOk || passErr != null) return;

    final email = emailController.text.trim().toLowerCase();
    final password = passwordController.text;

    setState(() => loading = true);

    final supabase = Supabase.instance.client;

    try {
      await supabase.auth.signUp(
        email: email,
        password: password,
        emailRedirectTo: 'quickhelp://login',
      );

      if (!mounted) return;
      context.go('/verify-email?email=$email');
    } on AuthException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Signup failed: ${e.message}')));
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Signup failed: $e')));
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    const primary = Color(0xFF2A0A8B);
    const hintColor = Color(0xFF6C63A5);

    final nameError = submitted && !isValidName(fullNameController.text)
        ? 'Enter your full name'
        : null;

    final emailError = submitted && !isValidEmail(emailController.text)
        ? 'Use your varsity email (@lus.ac.bd)'
        : null;

    final passError = submitted
        ? strongPasswordError(passwordController.text)
        : null;

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 28, 24, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: 24),

              Center(
                child: Container(
                  width: 84,
                  height: 84,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(22),
                    gradient: const LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [Color(0xFF3F7BFF), Color(0xFF2A2B9B)],
                    ),
                    boxShadow: const [
                      BoxShadow(
                        blurRadius: 28,
                        offset: Offset(0, 16),
                        color: Color(0x22000000),
                      ),
                    ],
                  ),
                  child: const Center(
                    child: Icon(
                      Icons.school_rounded,
                      size: 42,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 18),

              const Center(
                child: Text(
                  'Create Account',
                  style: TextStyle(
                    fontSize: 40,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.6,
                  ),
                ),
              ),

              const SizedBox(height: 10),

              const Center(
                child: Text(
                  'Exchange skills with students on campus.',
                  style: TextStyle(fontSize: 18, color: hintColor),
                  textAlign: TextAlign.center,
                ),
              ),

              const SizedBox(height: 42),

              const Text(
                'Full Name',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 10),

              TextField(
                controller: fullNameController,
                onChanged: (_) => setState(() {}),
                decoration: InputDecoration(
                  hintText: 'Name',
                  errorText: nameError,
                  suffixIcon: const Icon(
                    Icons.person_rounded,
                    color: hintColor,
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),

              const SizedBox(height: 26),

              const Text(
                'University Email',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 10),

              TextField(
                controller: emailController,
                keyboardType: TextInputType.emailAddress,
                onChanged: (_) => setState(() {}),
                decoration: InputDecoration(
                  hintText: 'cse_id@lus.ac.bd',
                  errorText: emailError,
                  suffixIcon: const Icon(Icons.mail_rounded, color: hintColor),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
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
                  errorText: passError,
                  suffixIcon: IconButton(
                    onPressed: () =>
                        setState(() => obscurePassword = !obscurePassword),
                    icon: Icon(
                      obscurePassword
                          ? Icons.visibility_off_rounded
                          : Icons.visibility_rounded,
                      color: hintColor,
                    ),
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),

              const SizedBox(height: 14),

              Text(
                'Password must be strong: 8+ chars, A-Z, a-z, 0-9, special (!@#).',
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.black.withValues(alpha: 0.55),
                ),
              ),

              const SizedBox(height: 34),

              SizedBox(
                height: 64,
                child: ElevatedButton(
                  onPressed: loading ? null : onCreateAccount,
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
                          'Create Account',
                          style: TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.w800,
                            color: Colors.white,
                          ),
                        ),
                ),
              ),

              const SizedBox(height: 28),

              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    'Already have an account? ',
                    style: TextStyle(
                      fontSize: 18,
                      color: Colors.black.withValues(alpha: 0.55),
                    ),
                  ),
                  GestureDetector(
                    onTap: () => context.go('/login'),
                    child: const Text(
                      'Log in',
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
