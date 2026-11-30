/// Thrown when an auth operation requires a Turnstile token that was not
/// obtained (for example, the user cancelled or the challenge failed/expired).
class CaptchaRequiredException implements Exception {
  const CaptchaRequiredException({this.cancelled = true});

  /// True when Turnstile is configured and the user cancelled or failed the
  /// challenge; false when Turnstile itself is misconfigured.
  final bool cancelled;
}
