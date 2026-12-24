import 'package:firebase_auth/firebase_auth.dart';
import 'package:material_ui/material_ui.dart';

import '../widgets/govihub_theme.dart';

import '../l10n/app_localizations.dart';
import '../services/auth_service.dart';
import '../widgets/govihub_ui.dart';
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
              color: context.accentColor,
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
    FormFieldValidator<String>? validator,
    bool locked = false,
    bool obscure = false,
    bool requiredField = true,
    Widget? toggle,
    String? hint,
    Iterable<String>? autofillHints,
  }) => TextFormField(
    controller: controller,
    readOnly: locked,
    enabled: !_busy,
    obscureText: obscure,
    keyboardType: keyboard,
    autofillHints: autofillHints,
    validator: validator,
    decoration: goviField(
      context,
      label,
      icon: icon,
      suffix: toggle,
      hint: hint,
      required: requiredField,
    ),
  );

  Widget _passwordToggle(
    bool hidden,
    VoidCallback onChanged,
    AppLocalizations l10n,
  ) => IconButton(
    tooltip: hidden ? l10n.showPassword : l10n.hidePassword,
    onPressed: _busy ? null : onChanged,
    icon: Icon(
      hidden ? Icons.visibility_outlined : Icons.visibility_off_outlined,
    ),
  );

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final recovering = widget.recoveryUser != null;
    final verified = _verifiedUser != null;
    final roleLabel = _farmer ? l10n.farmer : l10n.customer;
    return PopScope(
      canPop: !_busy && !verified,
      child: GoviHubScaffold(
        title: recovering ? l10n.completeProfile : l10n.register,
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
                      GoviHubHeading(roleLabel, large: true),
                      if (recovering)
                        Text(
                          l10n.missingProfile,
                          style: TextStyle(
                            color: context.mutedColor,
                            fontSize: 16,
                          ),
                        ),
                      GoviHubHeading(l10n.contactDetails),
                      _field(
                        _name,
                        l10n.fullName,
                        Icons.person_outline,
                        autofillHints: const [AutofillHints.name],
                        validator: (value) => (value?.trim().isEmpty ?? true)
                            ? l10n.fillAllFields
                            : null,
                      ),
                      _field(
                        _email,
                        _farmer ? l10n.optionalEmail : l10n.email,
                        Icons.email_outlined,
                        keyboard: TextInputType.emailAddress,
                        autofillHints: const [AutofillHints.email],
                        locked: !_farmer && verified,
                        requiredField: !_farmer,
                        validator: (value) {
                          final email = value?.trim() ?? '';
                          return (_farmer && email.isEmpty) ||
                                  isValidEmail(email)
                              ? null
                              : l10n.validEmail;
                        },
                      ),
                      _field(
                        _phone,
                        l10n.phoneNumber,
                        Icons.phone_outlined,
                        keyboard: TextInputType.phone,
                        autofillHints: const [AutofillHints.telephoneNumber],
                        hint: _farmer ? '+94 7X XXX XXXX' : '07X XXX XXXX',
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
                        Icons.place_outlined,
                        requiredField: false,
                      ),
                    ],
                  ),
                ),
                if (!_farmer && !verified)
                  GoviHubCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      spacing: 13,
                      children: [
                        GoviHubHeading(l10n.accountSecurity),
                        _field(
                          _password,
                          l10n.password,
                          Icons.lock_outline,
                          obscure: _hidePassword,
                          autofillHints: const [AutofillHints.newPassword],
                          toggle: _passwordToggle(
                            _hidePassword,
                            () =>
                                setState(() => _hidePassword = !_hidePassword),
                            l10n,
                          ),
                          validator: (value) => (value?.length ?? 0) < 6
                              ? l10n.passwordLength
                              : null,
                        ),
                        _field(
                          _confirmPassword,
                          l10n.confirmPassword,
                          Icons.lock_outline,
                          obscure: _hideConfirmation,
                          toggle: _passwordToggle(
                            _hideConfirmation,
                            () => setState(
                              () => _hideConfirmation = !_hideConfirmation,
                            ),
                            l10n,
                          ),
                          validator: (value) => value != _password.text
                              ? l10n.passwordMismatch
                              : null,
                        ),
                      ],
                    ),
                  ),
                GoviHubButton(
                  onPressed: _submit,
                  busy: _busy,
                  label: verified
                      ? l10n.saveAndContinue
                      : _farmer
                      ? l10n.verifyPhone
                      : l10n.register,
                ),
                GoviHubButton(
                  label: verified ? l10n.logout : l10n.login,
                  secondary: true,
                  onPressed: _busy
                      ? null
                      : (verified ? widget.onLogout : widget.onLogin),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
