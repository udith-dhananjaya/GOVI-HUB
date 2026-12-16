import 'package:firebase_auth/firebase_auth.dart';
import 'package:material_ui/material_ui.dart';

import '../l10n/app_localizations.dart';
import '../services/auth_service.dart';
import 'auth_feedback.dart';
import 'phone_verification_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({
    super.key,
    required this.auth,
    required this.onRegister,
    required this.onAuthenticated,
  });

  final AuthService auth;
  final VoidCallback onRegister;
  final ValueChanged<User> onAuthenticated;

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _form = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _phone = TextEditingController();
  bool _phoneLogin = false;
  bool _hidePassword = true;
  bool _busy = false;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    _phone.dispose();
    super.dispose();
  }

  void _message(String message) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _submit() async {
    if (_busy || !_form.currentState!.validate()) return;
    setState(() => _busy = true);
    try {
      final User? user;
      if (_phoneLogin) {
        user = await Navigator.of(context).push<User>(
          MaterialPageRoute(
            builder: (_) => PhoneVerificationScreen(
              auth: widget.auth,
              phone: normalizeSriLankanMobile(_phone.text)!,
              color: Colors.green,
            ),
          ),
        );
      } else {
        user = await widget.auth.signInWithEmail(_email.text, _password.text);
      }
      if (mounted && user != null) widget.onAuthenticated(user);
    } catch (error) {
      if (mounted) {
        _message(authErrorMessage(AppLocalizations.of(context)!, error));
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _reset() async {
    final l10n = AppLocalizations.of(context)!;
    final email = _email.text.trim();
    if (_busy) return;
    if (!isValidEmail(email)) {
      _message(l10n.validEmail);
      return;
    }

    setState(() => _busy = true);
    try {
      await widget.auth.resetPassword(email);
      if (mounted) _message(l10n.resetSent);
    } on FirebaseAuthException catch (error) {
      if (mounted) {
        _message(
          error.code == 'user-not-found'
              ? l10n.resetSent
              : authErrorMessage(l10n, error),
        );
      }
    } catch (error) {
      if (mounted) _message(authErrorMessage(l10n, error));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  InputDecoration _decoration(String label, IconData icon, {Widget? suffix}) =>
      InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon),
        suffixIcon: suffix,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
      );

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return PopScope(
      canPop: !_busy,
      child: Scaffold(
        backgroundColor: const Color(0xFFF5F8F3),
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          foregroundColor: Colors.green,
        ),
        body: SafeArea(
          child: Form(
            key: _form,
            child: ListView(
              padding: const EdgeInsets.all(25),
              children: [
                const Icon(Icons.eco, color: Colors.green, size: 75),
                const SizedBox(height: 15),
                Text(
                  l10n.appTitle,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 30,
                    fontWeight: FontWeight.bold,
                    color: Colors.green,
                  ),
                ),
                const SizedBox(height: 35),
                Text(
                  l10n.login,
                  style: const TextStyle(
                    fontSize: 27,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 10),
                Text(l10n.welcome),
                const SizedBox(height: 24),
                Wrap(
                  spacing: 8,
                  children: [
                    ChoiceChip(
                      label: Text(l10n.emailSignIn),
                      selected: !_phoneLogin,
                      onSelected: _busy
                          ? null
                          : (_) => setState(() => _phoneLogin = false),
                    ),
                    ChoiceChip(
                      label: Text(l10n.phoneSignIn),
                      selected: _phoneLogin,
                      onSelected: _busy
                          ? null
                          : (_) => setState(() => _phoneLogin = true),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                if (_phoneLogin)
                  TextFormField(
                    key: const ValueKey('phone-login'),
                    controller: _phone,
                    enabled: !_busy,
                    keyboardType: TextInputType.phone,
                    decoration: _decoration(
                      l10n.phoneNumber,
                      Icons.phone_outlined,
                    ),
                    validator: (value) =>
                        normalizeSriLankanMobile(value ?? '') == null
                        ? l10n.validMobile
                        : null,
                  )
                else ...[
                  TextFormField(
                    key: const ValueKey('email-login'),
                    controller: _email,
                    enabled: !_busy,
                    keyboardType: TextInputType.emailAddress,
                    autofillHints: const [AutofillHints.email],
                    decoration: _decoration(l10n.email, Icons.email_outlined),
                    validator: (value) =>
                        isValidEmail(value ?? '') ? null : l10n.validEmail,
                  ),
                  const SizedBox(height: 20),
                  TextFormField(
                    controller: _password,
                    enabled: !_busy,
                    obscureText: _hidePassword,
                    autofillHints: const [AutofillHints.password],
                    decoration: _decoration(
                      l10n.password,
                      Icons.lock_outline,
                      suffix: IconButton(
                        onPressed: () =>
                            setState(() => _hidePassword = !_hidePassword),
                        icon: Icon(
                          _hidePassword
                              ? Icons.visibility_off
                              : Icons.visibility,
                        ),
                      ),
                    ),
                    validator: (value) => value == null || value.isEmpty
                        ? l10n.fillAllFields
                        : null,
                  ),
                  Align(
                    alignment: AlignmentDirectional.centerEnd,
                    child: TextButton(
                      onPressed: _busy ? null : _reset,
                      child: Text(l10n.forgotPassword),
                    ),
                  ),
                ],
                const SizedBox(height: 18),
                SizedBox(
                  height: 52,
                  child: ElevatedButton(
                    onPressed: _busy ? null : _submit,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: _busy
                        ? const SizedBox.square(
                            dimension: 22,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : Text(
                            l10n.login,
                            style: const TextStyle(fontSize: 17),
                          ),
                  ),
                ),
                const SizedBox(height: 20),
                Center(
                  child: TextButton(
                    onPressed: _busy ? null : widget.onRegister,
                    child: Text(l10n.register),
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
