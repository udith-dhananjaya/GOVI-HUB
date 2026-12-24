import 'package:firebase_auth/firebase_auth.dart';
import 'package:material_ui/material_ui.dart';

import '../widgets/govihub_theme.dart';

import '../l10n/app_localizations.dart';
import '../services/auth_service.dart';
import '../widgets/govihub_ui.dart';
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
              color: context.accentColor,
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

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return PopScope(
      canPop: !_busy,
      child: GoviHubScaffold(
        title: l10n.login,
        body: Form(
          key: _form,
          child: AutofillGroup(
            child: GoviHubScroll(
              children: [
                const GoviHubBrand(),
                GoviHubCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    spacing: 13,
                    children: [
                      GoviHubHeading(l10n.welcomeBack, large: true),
                      Text(
                        l10n.continueToAccount,
                        style: TextStyle(
                          fontSize: 16,
                          color: context.mutedColor,
                        ),
                      ),
                      Wrap(
                        spacing: 8,
                        children: [
                          for (final (phone, label) in [
                            (false, l10n.emailSignIn),
                            (true, l10n.phoneSignIn),
                          ])
                            ChoiceChip(
                              label: Text(label),
                              selected: _phoneLogin == phone,
                              selectedColor: context.selectedColor,
                              onSelected: _busy
                                  ? null
                                  : (_) => setState(() => _phoneLogin = phone),
                            ),
                        ],
                      ),
                      if (_phoneLogin)
                        TextFormField(
                          key: const ValueKey('phone-login'),
                          controller: _phone,
                          enabled: !_busy,
                          keyboardType: TextInputType.phone,
                          autofillHints: const [AutofillHints.telephoneNumber],
                          decoration: goviField(
                            context,
                            l10n.phoneNumber,
                            icon: Icons.phone_outlined,
                            hint: '+94 7X XXX XXXX',
                            required: true,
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
                          decoration: goviField(
                            context,
                            l10n.email,
                            icon: Icons.email_outlined,
                            required: true,
                          ),
                          validator: (value) => isValidEmail(value ?? '')
                              ? null
                              : l10n.validEmail,
                        ),
                        TextFormField(
                          controller: _password,
                          enabled: !_busy,
                          obscureText: _hidePassword,
                          autofillHints: const [AutofillHints.password],
                          decoration: goviField(
                            context,
                            l10n.password,
                            icon: Icons.lock_outline,
                            required: true,
                            suffix: IconButton(
                              tooltip: _hidePassword
                                  ? l10n.showPassword
                                  : l10n.hidePassword,
                              onPressed: _busy
                                  ? null
                                  : () => setState(
                                      () => _hidePassword = !_hidePassword,
                                    ),
                              icon: Icon(
                                _hidePassword
                                    ? Icons.visibility_outlined
                                    : Icons.visibility_off_outlined,
                              ),
                            ),
                          ),
                          validator: (value) => (value?.isEmpty ?? true)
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
                      GoviHubButton(
                        onPressed: _submit,
                        busy: _busy,
                        label: _phoneLogin ? l10n.verifyPhone : l10n.login,
                        icon: Icons.arrow_forward,
                      ),
                    ],
                  ),
                ),
                GoviHubButton(
                  label: l10n.register,
                  secondary: true,
                  onPressed: _busy ? null : widget.onRegister,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
