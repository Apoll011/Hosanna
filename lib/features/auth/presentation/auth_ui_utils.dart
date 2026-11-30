import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/providers.dart';
import '../../../core/auth/captcha_required_exception.dart';
import '../../../core/auth/social_auth_exception.dart';
import '../../../core/network/api_exception.dart';
import '../../../l10n/generated/app_localizations.dart';
import 'turnstile_captcha_page.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

/// Maps an auth error to a user-facing string, using server messages when
/// available and localized fallbacks otherwise.
///
/// Returns an empty string for errors that must not be surfaced at all —
/// currently only a cancelled social sign-in, which is a normal user action and
/// not a failure.
String authErrorMessage(Object error, AppLocalizations l10n) {
  if (error is CaptchaRequiredException) {
    return error.cancelled
        ? l10n.authCaptchaCancelled
        : l10n.authCaptchaNotConfigured;
  }
  if (error is SocialAuthException) {
    return error.isCancellation ? '' : socialAuthErrorMessage(error, l10n);
  }
  if (error is ApiException) {
    return error.message.isNotEmpty ? error.message : l10n.commonError;
  }
  return l10n.commonError;
}

/// Maps a social sign-in failure to a localized message.
///
/// Server-provided text is deliberately *not* echoed here: social failures are
/// an internal handshake between the native provider and Better Auth, so the
/// user gets an actionable, translated explanation of the failure mode instead
/// of a raw API error.
String socialAuthErrorMessage(SocialAuthException error, AppLocalizations l10n) {
  return switch (error.code) {
    SocialAuthErrorCode.canceled => '',
    SocialAuthErrorCode.noAccount => l10n.authSocialNoAccount,
    SocialAuthErrorCode.unavailable => l10n.authSocialUnavailable,
    SocialAuthErrorCode.notConfigured => l10n.authSocialNotConfigured,
    SocialAuthErrorCode.rejected => l10n.authSocialRejected,
    SocialAuthErrorCode.network => l10n.authSocialNetworkError,
    SocialAuthErrorCode.server => l10n.authSocialServerError,
    SocialAuthErrorCode.unknown => l10n.authSocialError,
  };
}

typedef AuthVerification = ({String? captchaToken, String? appCheckToken});

/// Resolves human/device verification for auth forms:
/// - On Android/iOS with Firebase App Check available, mints an App Check token
///   so the Turnstile WebView challenge is skipped.
/// - Otherwise falls back to the hosted Turnstile WebView when configured.
Future<AuthVerification> obtainAuthVerification(
  WidgetRef ref,
  BuildContext context,
) async {
  final appCheckToken = await ref.read(appCheckServiceProvider).getToken();
  if (appCheckToken != null && appCheckToken.isNotEmpty) {
    return (captchaToken: null, appCheckToken: appCheckToken);
  }
  if (!context.mounted) {
    return (captchaToken: null, appCheckToken: null);
  }
  final captchaToken = await resolveCaptchaToken(
    context,
    ref.read(appConfigProvider),
  );
  return (captchaToken: captchaToken, appCheckToken: null);
}

/// Resolves a captcha token (navigating to the Turnstile WebView when the site
/// key is configured), or `null` otherwise.
Future<String?> obtainCaptchaToken(WidgetRef ref, BuildContext context) {
  return resolveCaptchaToken(context, ref.read(appConfigProvider));
}

/// Inline error banner used across the auth forms.
class AuthErrorBanner extends StatelessWidget {
  const AuthErrorBanner({super.key, required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: theme.colorScheme.errorContainer,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Icon(
            LucideIcons.alertCircle,
            color: theme.colorScheme.onErrorContainer,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              message,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onErrorContainer,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
