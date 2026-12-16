import 'package:firebase_auth/firebase_auth.dart';
import 'package:material_ui/material_ui.dart';

import '../l10n/app_localizations.dart';
import '../services/auth_service.dart';
import 'auth_feedback.dart';
import 'phone_verification_screen.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({
    super.key,
    required this.role,
    required this.auth,
    required this.onAuthenticated,
    this.onLogin,
    this.onLogout,
    this.recoveryUser,
  });

  final String role;
  final AuthService auth;
  final ValueChanged<User> onAuthenticated;
  final VoidCallback? onLogin;
  final Future<void> Function()? onLogout;
  final User? recoveryUser;

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _form = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _phone = TextEditingController();
  final _district = TextEditingController();
  final _password = TextEditingController();
  final _confirmPassword = TextEditingController();
  User? _verifiedUser;
  bool _busy = false;
  bool _hidePassword = true;
  bool _hideConfirmation = true;

  bool get _farmer => widget.role == 'farmer';
  Color get _color => _farmer ? Colors.green.shade700 : Colors.orange.shade700;

  @override
  void initState() {
    super.initState();
    _verifiedUser = widget.recoveryUser;
    _name.text = _verifiedUser?.displayName ?? '';
    _phone.text = _verifiedUser?.phoneNumber ?? '';
    _email.text = _verifiedUser?.email ?? '';
  }

  @override
  void dispose() {
    for (final controller in [
      _name,
      _email,
      _phone,
      _district,
      _password,
      _confirmPassword,
    ]) {
      controller.dispose();
    }
    super.dispose();
  }

  Future<void> _submit() async {
    if (_busy || !_form.currentState!.validate()) return;
    final l10n = AppLocalizations.of(context)!;
    setState(() => _busy = true);

    try {
      var user = _verifiedUser;
      if (user == null && _farmer) {
        user = await Navigator.of(context).push<User>(
          MaterialPageRoute(
            builder: (_) => PhoneVerificationScreen(
              auth: widget.auth,
              phone: normalizeSriLankanMobile(_phone.text)!,
              color: _color,
            ),
          ),
        );
      } else {
        user ??= await widget.auth.registerEmail(_email.text, _password.text);
      }

      if (!mounted || user == null) return;
      setState(() {
        _verifiedUser = user;
        _password.clear();
        _confirmPassword.clear();
      });
      final created = await widget.auth.finishRegistration(
        user,
        fullName: _name.text,
        phone: _phone.text,
        email: _email.text,
        district: _district.text,
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            created ? l10n.registrationSuccess : l10n.phoneRegistered,
          ),
        ),
      );
      widget.onAuthenticated(user);
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(authErrorMessage(l10n, error))));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Widget _field(
    TextEditingController controller,
    String label,
    IconData icon, {
    TextInputType? keyboard,
    String? Function(String?)? validator,
    bool locked = false,
    bool obscure = false,
    Widget? toggle,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 18),
      child: TextFormField(
        controller: controller,
        readOnly: locked,
        enabled: !_busy,
        obscureText: obscure,
        keyboardType: keyboard,
        validator: validator,
        decoration: InputDecoration(
          labelText: label,
          prefixIcon: Icon(icon),
          suffixIcon: toggle,
          filled: true,
          fillColor: Colors.white,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(color: _color, width: 1.5),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final recovering = widget.recoveryUser != null;
    final verified = _verifiedUser != null;
    final roleLabel = _farmer ? l10n.farmer : l10n.customer;
    return PopScope(
      canPop: !_busy && !verified,
      child: Scaffold(
        backgroundColor: Colors.grey.shade50,
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          foregroundColor: Colors.black,
          title: Text(recovering ? l10n.completeProfile : l10n.register),
        ),
        body: SafeArea(
          child: Form(
            key: _form,
            child: ListView(
              padding: const EdgeInsets.all(24),
              children: [
                Center(
                  child: CircleAvatar(
                    radius: 38,
                    backgroundColor: _color.withValues(alpha: 0.12),
                    child: Icon(
                      _farmer ? Icons.agriculture : Icons.shopping_bag,
                      size: 42,
                      color: _color,
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                Text(
                  roleLabel,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                if (recovering) ...[
                  const SizedBox(height: 8),
                  Text(l10n.missingProfile, textAlign: TextAlign.center),
                ],
                const SizedBox(height: 26),
                _field(
                  _name,
                  l10n.fullName,
                  Icons.person_outline,
                  validator: (value) => value == null || value.trim().isEmpty
                      ? l10n.fillAllFields
                      : null,
                ),
                _field(
                  _email,
                  _farmer ? l10n.optionalEmail : l10n.email,
                  Icons.email_outlined,
                  keyboard: TextInputType.emailAddress,
                  locked: !_farmer && verified,
                  validator: (value) {
                    final email = value?.trim() ?? '';
                    return (_farmer && email.isEmpty) || isValidEmail(email)
                        ? null
                        : l10n.validEmail;
                  },
                ),
                _field(
                  _phone,
                  l10n.phoneNumber,
                  Icons.phone_outlined,
                  keyboard: TextInputType.phone,
                  locked: _farmer && verified,
                  validator: (value) {
                    final phone = value?.trim() ?? '';
                    final valid = _farmer
                        ? normalizeSriLankanMobile(phone) != null
                        : RegExp(r'^[0-9]{10}$').hasMatch(phone);
                    return valid ? null : l10n.validMobile;
                  },
                ),
                _field(
                  _district,
                  l10n.optionalDistrict,
                  Icons.location_on_outlined,
                ),
                if (!_farmer && !verified) ...[
                  _field(
                    _password,
                    l10n.password,
                    Icons.lock_outline,
                    obscure: _hidePassword,
                    toggle: IconButton(
                      icon: Icon(
                        _hidePassword ? Icons.visibility_off : Icons.visibility,
                      ),
                      onPressed: () =>
                          setState(() => _hidePassword = !_hidePassword),
                    ),
                    validator: (value) =>
                        (value?.length ?? 0) < 6 ? l10n.passwordLength : null,
                  ),
                  _field(
                    _confirmPassword,
                    l10n.confirmPassword,
                    Icons.lock_outline,
                    obscure: _hideConfirmation,
                    toggle: IconButton(
                      icon: Icon(
                        _hideConfirmation
                            ? Icons.visibility_off
                            : Icons.visibility,
                      ),
                      onPressed: () => setState(
                        () => _hideConfirmation = !_hideConfirmation,
                      ),
                    ),
                    validator: (value) =>
                        value != _password.text ? l10n.passwordMismatch : null,
                  ),
                ],
                SizedBox(
                  height: 54,
                  child: ElevatedButton(
                    onPressed: _busy ? null : _submit,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _color,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: _busy
                        ? const SizedBox.square(
                            dimension: 24,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : Text(
                            verified
                                ? l10n.completeProfile
                                : _farmer
                                ? l10n.verifyPhone
                                : l10n.register,
                          ),
                  ),
                ),
                const SizedBox(height: 12),
                if (verified)
                  TextButton(
                    onPressed: _busy ? null : widget.onLogout,
                    child: Text(l10n.logout),
                  )
                else
                  TextButton(
                    onPressed: _busy ? null : widget.onLogin,
                    child: Text(l10n.login),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
