import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import '../l10n/app_localizations.dart';
import '../services/auth_service.dart';
import 'auth_feedback.dart';

class PhoneVerificationScreen extends StatefulWidget {
  const PhoneVerificationScreen({
    super.key,
    required this.auth,
    required this.phone,
    required this.color,
  });

  final AuthService auth;
  final String phone;
  final Color color;

  @override
  State<PhoneVerificationScreen> createState() =>
      _PhoneVerificationScreenState();
}

class _PhoneVerificationScreenState extends State<PhoneVerificationScreen> {
  final _code = TextEditingController();
  Timer? _timer;
  DateTime? _resendAt;
  String? _verificationId;
  int? _resendToken;
  int _attempt = 0;
  bool _consent = false;
  bool _sending = false;
  bool _verifying = false;
  String? _error;

  int get _remaining {
    final seconds =
        (_resendAt?.difference(DateTime.now()).inMilliseconds ?? 0) / 1000;
    return seconds > 0 ? seconds.ceil() : 0;
  }

  bool _isCurrent(int attempt) => mounted && attempt == _attempt;

  @override
  void dispose() {
    _timer?.cancel();
    _code.dispose();
    super.dispose();
  }

  void _fail(Object error) {
    if (!mounted) return;
    final code = error is FirebaseAuthException ? error.code : null;
    setState(() {
      _sending = false;
      _verifying = false;
      _error = authErrorMessage(AppLocalizations.of(context)!, error);
      if (code == 'session-expired' ||
          code == 'code-expired' ||
          code == 'invalid-verification-id') {
        _attempt++;
        _verificationId = null;
        _code.clear();
      }
    });
  }

  Future<void> _send() async {
    if (_sending || _verifying || !_consent || _remaining > 0) return;
    final attempt = ++_attempt;
    setState(() {
      _sending = true;
      _error = null;
      _resendAt = DateTime.now().add(const Duration(seconds: 60));
    });
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_remaining == 0) timer.cancel();
      setState(() {});
    });

    try {
      await widget.auth.firebase.verifyPhoneNumber(
        phoneNumber: widget.phone,
        forceResendingToken: _resendToken,
        verificationCompleted: (credential) {
          if (_isCurrent(attempt)) unawaited(_verify(credential));
        },
        verificationFailed: (error) {
          if (_isCurrent(attempt) && !_verifying) _fail(error);
        },
        codeSent: (id, token) {
          if (!_isCurrent(attempt) || _verifying) return;
          setState(() {
            _verificationId = id;
            _resendToken = token;
            _sending = false;
            _code.clear();
          });
        },
        codeAutoRetrievalTimeout: (id) {
          if (!_isCurrent(attempt) || _verifying) return;
          setState(() {
            _verificationId = id;
            _sending = false;
          });
        },
      );
    } catch (error) {
      if (_isCurrent(attempt) && !_verifying) _fail(error);
    }
  }

  Future<void> _verify(PhoneAuthCredential credential) async {
    if (_verifying) return;
    setState(() {
      _sending = false;
      _verifying = true;
      _error = null;
    });
    try {
      final user = await widget.auth.signInWithPhone(credential);
      if (!mounted) return;
      Navigator.of(context).pop(user);
    } catch (error) {
      _fail(error);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final canVerify = _verificationId != null && !_sending && !_verifying;
    final sendLabel = _verificationId == null ? l10n.sendSms : l10n.resendSms;

    return PopScope(
      canPop: !_verifying,
      child: Scaffold(
        backgroundColor: const Color(0xFFF5F8F3),
        appBar: AppBar(title: Text(l10n.verifyPhone)),
        body: SafeArea(
          child: ListView(
            padding: const EdgeInsets.all(24),
            children: [
              Text(widget.phone, style: Theme.of(context).textTheme.titleLarge),
              CheckboxListTile(
                contentPadding: EdgeInsets.zero,
                value: _consent,
                onChanged: _sending || _verifying || _verificationId != null
                    ? null
                    : (value) => setState(() => _consent = value ?? false),
                title: Text(l10n.smsConsent),
              ),
              if (_verificationId != null) ...[
                TextField(
                  controller: _code,
                  enabled: canVerify,
                  onChanged: (_) => setState(() {}),
                  keyboardType: TextInputType.number,
                  autofillHints: const [AutofillHints.oneTimeCode],
                  inputFormatters: [
                    FilteringTextInputFormatter.digitsOnly,
                    LengthLimitingTextInputFormatter(6),
                  ],
                  decoration: InputDecoration(
                    labelText: l10n.smsCode,
                    border: const OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 12),
                FilledButton(
                  style: FilledButton.styleFrom(backgroundColor: widget.color),
                  onPressed: canVerify && _code.text.length == 6
                      ? () => _verify(
                          PhoneAuthProvider.credential(
                            verificationId: _verificationId!,
                            smsCode: _code.text,
                          ),
                        )
                      : null,
                  child: Text(l10n.verifyPhone),
                ),
              ],
              TextButton(
                onPressed:
                    _consent && !_sending && !_verifying && _remaining == 0
                    ? _send
                    : null,
                child: Text(
                  _remaining > 0 ? '$sendLabel (${_remaining}s)' : sendLabel,
                ),
              ),
              if (_sending || _verifying) const LinearProgressIndicator(),
              if (_error != null)
                Text(
                  _error!,
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
