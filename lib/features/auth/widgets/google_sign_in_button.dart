import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:repwise/core/widgets/tile_button.dart';
import 'package:repwise/features/auth/services/auth_service.dart';

// Continue with Google, shared by login and signup
class GoogleSignInButton extends StatefulWidget {
  const GoogleSignInButton({super.key, this.onSignedIn, this.onLoading});

  // Signup uses this to pop back to AuthGate
  final VoidCallback? onSignedIn;

  // Lets the page turn its logo while signing in
  final ValueChanged<bool>? onLoading;

  @override
  State<GoogleSignInButton> createState() => _GoogleSignInButtonState();
}

class _GoogleSignInButtonState extends State<GoogleSignInButton> {
  final _authService = AuthService();

  bool _isLoading = false;

  void _setLoading(bool value) {
    setState(() => _isLoading = value);
    widget.onLoading?.call(value);
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _signIn() async {
    if (_isLoading) return;
    FocusScope.of(context).unfocus();

    _setLoading(true);

    try {
      final user = await _authService.signInWithGoogle();
      // Null means the picker was closed, so stay put
      if (user != null && mounted) widget.onSignedIn?.call();
    } on FirebaseAuthException catch (e) {
      if (mounted) _showMessage(AuthService.messageFor(e));
    } on GoogleSignInException catch (e) {
      if (mounted) _showMessage(AuthService.googleMessageFor(e));
    } finally {
      if (mounted) _setLoading(false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return TileButton(
      label: 'Continue with Google',
      onTap: _signIn,
      loading: _isLoading,
      loadingLabel: 'Signing in',
      leading: SvgPicture.asset('assets/icons/google_g.svg', height: 18),
    );
  }
}
