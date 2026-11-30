import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:repwise/core/widgets/app_tile.dart';
import 'package:repwise/core/widgets/tile_button.dart';
import 'package:repwise/features/auth/screens/signup_screen.dart';
import 'package:repwise/features/auth/services/auth_service.dart';
import 'package:repwise/features/auth/widgets/auth_field.dart';
import 'package:repwise/features/auth/widgets/auth_header.dart';
import 'package:repwise/features/auth/widgets/auth_link.dart';
import 'package:repwise/features/auth/widgets/google_sign_in_button.dart';
import 'package:repwise/features/auth/widgets/password_field.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _authService = AuthService();

  bool _isLoading = false;
  bool _googleLoading = false;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  String? _validateEmail(String? value) {
    final email = value?.trim() ?? '';
    if (email.isEmpty) return 'Enter your email';
    if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(email)) {
      return "That email doesn't look right";
    }
    return null;
  }

  String? _validatePassword(String? value) {
    if ((value ?? '').isEmpty) return 'Enter your password';
    return null;
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _signIn() async {
    if (_isLoading || _googleLoading) return;
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      await _authService.signIn(
        _emailController.text.trim(),
        _passwordController.text,
      );
      // AuthGate sees the signed-in user and switches screens
    } on FirebaseAuthException catch (e) {
      if (mounted) _showMessage(AuthService.messageFor(e));
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  // Sends a reset link to whatever is in the email field
  Future<void> _resetPassword() async {
    final email = _emailController.text.trim();
    final error = _validateEmail(email);
    if (error != null) {
      _showMessage('$error, then tap Forgot password again');
      return;
    }

    try {
      await _authService.sendPasswordReset(email);
      if (mounted)
        _showMessage('If $email has an account, a reset link is on its way');
    } on FirebaseAuthException catch (e) {
      if (mounted) _showMessage(AuthService.messageFor(e));
    }
  }

  @override
  Widget build(BuildContext context) {
    // Read here because Scaffold hides the inset from its body
    final keyboardOpen = MediaQuery.viewInsetsOf(context).bottom > 0;

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            // Scrolls so the keyboard doesn't cause overflow
            padding: const EdgeInsets.all(16),
            child: Form(
              key: _formKey,
              child: AutofillGroup(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    AuthHeader(
                      title: 'Welcome back',
                      subtitle: 'Log in to pick up your training.',
                      showLogo: !keyboardOpen,
                      loading: _isLoading || _googleLoading,
                    ),
                    const SizedBox(height: 28),
                    AuthField(
                      controller: _emailController,
                      hintText: 'Email',
                      icon: Icons.mail_outline_rounded,
                      validator: _validateEmail,
                      keyboardType: TextInputType.emailAddress,
                      autofillHints: const [AutofillHints.email],
                    ),
                    const SizedBox(height: AppTile.gap),
                    PasswordField(
                      controller: _passwordController,
                      validator: _validatePassword,
                      autofillHints: const [AutofillHints.password],
                      onSubmitted: _signIn,
                    ),
                    Align(
                      alignment: Alignment.centerRight,
                      child: AuthLink(
                        label: 'Forgot password?',
                        onTap: _resetPassword,
                      ),
                    ),
                    const SizedBox(height: AppTile.gap),
                    TileButton(
                      label: 'Log in',
                      inked: true,
                      loading: _isLoading,
                      loadingLabel: 'Logging in',
                      onTap: _signIn,
                    ),
                    const SizedBox(height: AppTile.gap),
                    // AuthGate switches screens once signed in
                    GoogleSignInButton(
                      onLoading: (value) =>
                          setState(() => _googleLoading = value),
                    ),
                    const SizedBox(height: AppTile.gap),
                    AuthLink(
                      question: "Don't have an account?",
                      label: 'Sign up',
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const SignupScreen()),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
