import 'package:firebase_auth/firebase_auth.dart';

import '../l10n/app_localizations.dart';

String authErrorMessage(AppLocalizations labels, Object error) {
  if (error is! FirebaseException) return labels.authFailed;

  return switch (error.code) {
    'invalid-email' => labels.validEmail,
    'invalid-phone-number' => labels.validMobile,
    'invalid-credential' ||
    'wrong-password' ||
    'user-not-found' => labels.incorrectCredentials,
    'invalid-verification-code' => labels.invalidSms,
    'session-expired' ||
    'code-expired' ||
    'invalid-verification-id' => labels.expiredSms,
    'email-already-in-use' => labels.emailRegistered,
    'credential-already-in-use' ||
    'account-exists-with-different-credential' => labels.authFailed,
    'weak-password' => labels.passwordLength,
    'network-request-failed' ||
    'unavailable' ||
    'deadline-exceeded' => labels.checkConnection,
    'too-many-requests' || 'quota-exceeded' => labels.tooManyAttempts,
    'operation-not-allowed' ||
    'app-not-authorized' ||
    'missing-client-identifier' => labels.phoneUnavailable,
    _ => labels.authFailed,
  };
}
