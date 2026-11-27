/// Scrubs API keys, Bearer tokens, JWTs, and emails from error messages and
/// stack traces before persisting or exporting diagnostics.
class SecretRedactor {
  const SecretRedactor._();

  static final RegExp _bearerRe = RegExp(
    r'Bearer\s+[A-Za-z0-9\-._~+/]+=*',
    caseSensitive: false,
  );
  static final RegExp _googleKeyRe = RegExp(r'AIza[0-9A-Za-z\-_]{20,}');
  static final RegExp _skKeyRe = RegExp(
    r'\b(?:sk|rk|pk)_[A-Za-z0-9_\-]{12,}|\bsk-[A-Za-z0-9_\-]{12,}',
  );
  static final RegExp _ghTokenRe = RegExp(
    r'\b(?:ghp|gho|ghu|ghs|ghr)_[A-Za-z0-9]{20,}',
  );
  static final RegExp _jwtRe = RegExp(
    r'\beyJ[A-Za-z0-9_\-]{8,}\.[A-Za-z0-9_\-]{8,}\.[A-Za-z0-9_\-]{8,}',
  );
  static final RegExp _emailRe = RegExp(
    r'\b[A-Za-z0-9._%+\-]+@[A-Za-z0-9.\-]+\.[A-Za-z]{2,}\b',
  );

  /// Redacts sensitive tokens and emails from [input].
  static String scrub(String input) {
    if (input.isEmpty) return input;
    var out = input;
    out = out.replaceAll(_bearerRe, 'Bearer [REDACTED]');
    out = out.replaceAll(_googleKeyRe, '[REDACTED_GOOGLE_KEY]');
    out = out.replaceAll(_skKeyRe, '[REDACTED_API_KEY]');
    out = out.replaceAll(_ghTokenRe, '[REDACTED_GH_TOKEN]');
    out = out.replaceAll(_jwtRe, '[REDACTED_JWT]');
    out = out.replaceAll(_emailRe, '[REDACTED_EMAIL]');
    return out;
  }
}
