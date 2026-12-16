import 'package:firebase_auth/firebase_auth.dart';
import 'package:material_ui/material_ui.dart';

import '../l10n/app_localizations.dart';
import '../services/auth_service.dart';
import '../services/user_profile_service.dart';
import 'auth_feedback.dart';
import 'register_screen.dart';

class AuthSessionScreen extends StatefulWidget {
  const AuthSessionScreen({
    super.key,
    required this.auth,
    required this.onSignedOut,
    required this.onProfile,
    required this.onLogout,
    this.restore = false,
  });

  final AuthService auth;
  final VoidCallback onSignedOut;
  final ValueChanged<UserProfile> onProfile;
  final Future<void> Function() onLogout;
  final bool restore;

  @override
  State<AuthSessionScreen> createState() => _AuthSessionScreenState();
}

class _AuthSessionScreenState extends State<AuthSessionScreen> {
  bool _loading = true;
  User? _incompleteUser;
  UserRole? _registrationRole;
  Object? _error;

  @override
  void initState() {
    super.initState();
    _load(restore: widget.restore);
  }

  Future<void> _load({bool restore = false}) async {
    setState(() {
      _loading = true;
      _error = null;
      _incompleteUser = null;
    });

    try {
      final user = restore
          ? await widget.auth.restoreUser()
          : widget.auth.currentUser;
      if (!mounted) return;
      if (user == null) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) widget.onSignedOut();
        });
        return;
      }

      final profile = await widget.auth.profileFor(user);
      if (!mounted) return;
      if (profile != null) {
        widget.onProfile(profile);
        return;
      }

      final role = widget.auth.registrationRole(user);
      if (role == null) throw StateError('Unsupported registration provider');
      setState(() {
        _incompleteUser = user;
        _registrationRole = role;
        _loading = false;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = error;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final incompleteUser = _incompleteUser;
    if (incompleteUser != null) {
      return RegisterScreen(
        role: _registrationRole!.name,
        auth: widget.auth,
        recoveryUser: incompleteUser,
        onAuthenticated: (_) => _load(),
        onLogout: widget.onLogout,
      );
    }

    return Scaffold(
      backgroundColor: const Color(0xFFF5F8F3),
      body: SafeArea(
        child: Center(
          child: _loading
              ? const CircularProgressIndicator(color: Colors.green)
              : Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(l10n.profileLoadFailed),
                      if (_error != null) Text(authErrorMessage(l10n, _error!)),
                      const SizedBox(height: 12),
                      FilledButton(
                        onPressed: _load,
                        child: Text(l10n.tryAgain),
                      ),
                      TextButton(
                        onPressed: widget.onLogout,
                        child: Text(l10n.logout),
                      ),
                    ],
                  ),
                ),
        ),
      ),
    );
  }
}
