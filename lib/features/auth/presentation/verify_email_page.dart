import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class VerifyEmailPage extends StatelessWidget {
  final String email;
  const VerifyEmailPage({super.key, required this.email});

  Future<void> _resendEmail(BuildContext context) async {
    final supabase = Supabase.instance.client;

    try {
      await supabase.auth.resend(type: OtpType.signup, email: email);

      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Verification email sent. Please check your inbox (and Spam/Promotions).',
          ),
        ),
      );
    } on AuthException catch (e) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to send email: ${e.message}')),
      );
    } catch (e) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Failed to send email: $e')));
    }
  }

  Future<void> _checkVerified(BuildContext context) async {
    final supabase = Supabase.instance.client;

    try {
      // ✅ If deep-link session hasn't been created yet, getUser() will fail.
      final session = supabase.auth.currentSession;

      if (session == null) {
        if (!context.mounted) return;

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Session not found. Please open the verification email on your PHONE and tap the link.\n'
              'When asked, choose "Open with QuickHelp". Then come back and tap Continue.',
            ),
            duration: Duration(seconds: 6),
          ),
        );
        return;
      }

      // ✅ Refresh user info from server
      await supabase.auth.getUser();
      final user = supabase.auth.currentUser;

      final verified = user?.emailConfirmedAt != null;

      if (!context.mounted) return;

      if (verified) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Email verified successfully. Continuing...'),
          ),
        );

        context.go('/create-profile');
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Not verified yet. Please click the verification link in your email first.',
            ),
          ),
        );
      }
    } on AuthException catch (e) {
      if (!context.mounted) return;

      // ✅ Provide a clearer message for common deep-link issues
      final msg = e.message.toLowerCase().contains('session')
          ? 'Auth session missing. Please tap the verification link from your PHONE email and open it in QuickHelp.'
          : 'Verification check failed: ${e.message}';

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(msg), duration: const Duration(seconds: 6)),
      );
    } catch (e) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Verification check failed: $e')));
    }
  }

  @override
  Widget build(BuildContext context) {
    const primary = Color(0xFF2A0A8B);
    const hintColor = Color(0xFF6C63A5);
    const accent = Color(0xFF3A13D8);

    return Scaffold(
      backgroundColor: const Color(0xFFF7F7F9),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Top warning banner
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 12,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFF6D9),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: const Color(0xFFF2D38B)),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.warning_amber_rounded,
                      color: Color(0xFFB86B00),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'You cannot continue until your email is verified.',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: Colors.black.withValues(alpha: 0.75),
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 96),

              // Icon circle
              Center(
                child: Container(
                  width: 92,
                  height: 92,
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    color: Color(0xFFEDEAF7),
                  ),
                  child: const Center(
                    child: Icon(Icons.mail_rounded, size: 44, color: primary),
                  ),
                ),
              ),

              const SizedBox(height: 26),

              // Title
              const Center(
                child: Text(
                  'Verify your university email',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 34,
                    fontWeight: FontWeight.w900,
                    height: 1.15,
                    letterSpacing: -0.6,
                    color: Colors.black,
                  ),
                ),
              ),

              const SizedBox(height: 14),

              // Description
              Center(
                child: Text(
                  "We sent a verification link to your university email.\n"
                  "Open your inbox (and Spam/Promotions), then click the link.\n\n"
                  "Email: $email",
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 18,
                    height: 1.55,
                    color: hintColor,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),

              const SizedBox(height: 18),

              // Helpful steps
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: const Color(0xFFE6E3F3)),
                ),
                child: const Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Steps',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                        color: Colors.black,
                      ),
                    ),
                    SizedBox(height: 10),
                    _StepRow(text: '1) Open your email inbox (on your PHONE).'),
                    _StepRow(
                      text: '2) Find the verification email from Supabase.',
                    ),
                    _StepRow(text: '3) Tap the verification link.'),
                    _StepRow(
                      text: '4) If asked, choose “Open with QuickHelp”.',
                    ),
                    _StepRow(text: '5) Come back here and tap Continue.'),
                  ],
                ),
              ),

              const SizedBox(height: 28),

              SizedBox(
                height: 62,
                child: ElevatedButton(
                  onPressed: () => _resendEmail(context),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: accent,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                    elevation: 0,
                  ),
                  child: const Text(
                    'Resend verification email',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 14),

              SizedBox(
                height: 62,
                child: OutlinedButton(
                  onPressed: () => _checkVerified(context),
                  style: OutlinedButton.styleFrom(
                    side: const BorderSide(color: Color(0xFFD9D9E5)),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                    backgroundColor: Colors.white,
                  ),
                  child: const Text(
                    'Continue',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                      color: Colors.black,
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 36),

              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    'Wrong email? ',
                    style: TextStyle(
                      fontSize: 16,
                      color: Colors.black.withValues(alpha: 0.55),
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  GestureDetector(
                    onTap: () => context.go('/signup'),
                    child: const Text(
                      'Change address',
                      style: TextStyle(
                        fontSize: 16,
                        color: accent,
                        fontWeight: FontWeight.w900,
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

class _StepRow extends StatelessWidget {
  final String text;
  const _StepRow({required this.text});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.check_circle, size: 18, color: Color(0xFF2E7D32)),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              text,
              style: TextStyle(
                fontSize: 15,
                height: 1.35,
                color: Colors.black.withValues(alpha: 0.75),
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
