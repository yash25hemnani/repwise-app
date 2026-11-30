import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:repwise/core/theme/app_colors.dart';
import 'package:repwise/core/widgets/app_tile.dart';
import 'package:repwise/core/widgets/tile_button.dart';
import 'package:repwise/features/auth/services/auth_service.dart';
import 'package:repwise/features/auth/widgets/auth_field.dart';
import 'package:repwise/features/auth/widgets/auth_header.dart';
import 'package:repwise/features/auth/widgets/auth_link.dart';
import 'package:repwise/features/auth/widgets/google_sign_in_button.dart';
import 'package:repwise/features/auth/widgets/password_field.dart';

class SignupScreen extends StatefulWidget {
  const SignupScreen({super.key});

  @override
  State<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends State<SignupScreen> {
  static const _minPasswordLength = 8;

  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _authService = AuthService();

  bool _isLoading = false;
  bool _googleLoading = false;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  String? _validateName(String? value) {
    if ((value ?? '').trim().isEmpty) return 'Enter your name';
    return null;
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
    final password = value ?? '';
    if (password.isEmpty) return 'Enter a password';
    if (password.length < _minPasswordLength) {
      return 'Use at least $_minPasswordLength characters';
    }
    return null;
  }

  Future<void> _signUp() async {
    if (_isLoading || _googleLoading) return;
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      await _authService.signUp(
        _nameController.text.trim(),
        _emailController.text.trim(),
        _passwordController.text,
      );
      // Pops back to AuthGate, which now shows the home screen
      if (mounted) Navigator.pop(context);
    } on FirebaseAuthException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(AuthService.messageFor(e))));
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    // Read here because Scaffold hides the inset from its body
    final keyboardOpen = MediaQuery.viewInsetsOf(context).bottom > 0;

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          color: context.colors.ink,
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SafeArea(
        top: false,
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
                      title: 'Create account',
                      subtitle: 'Plan your week and log every set.',
                      // Smaller than login, so three fields fit below
                      logoSize: 120,
                      showLogo: !keyboardOpen,
                      loading: _isLoading || _googleLoading,
                    ),
                    const SizedBox(height: 20),
                    AuthField(
                      controller: _nameController,
                      hintText: 'Name',
                      icon: Icons.person_outline_rounded,
                      validator: _validateName,
                      keyboardType: TextInputType.name,
                      textCapitalization: TextCapitalization.words,
                      autofillHints: const [AutofillHints.name],
                    ),
                    const SizedBox(height: AppTile.gap),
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
                      minLength: _minPasswordLength,
                      validator: _validatePassword,
                      autofillHints: const [AutofillHints.newPassword],
                      onSubmitted: _signUp,
                    ),
                    const SizedBox(height: 24),
                    TileButton(
                      label: 'Create account',
                      inked: true,
                      loading: _isLoading,
                      loadingLabel: 'Creating account',
                      onTap: _signUp,
                    ),
                    const SizedBox(height: AppTile.gap),
                    GoogleSignInButton(
                      onSignedIn: () => Navigator.pop(context),
                      onLoading: (value) =>
                          setState(() => _googleLoading = value),
                    ),
                    const SizedBox(height: AppTile.gap),
                    AuthLink(
                      question: 'Already have an account?',
                      label: 'Log in',
                      onTap: () => Navigator.pop(context),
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
