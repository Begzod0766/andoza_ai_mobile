import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../config/design_tokens.dart';
import '../../l10n/app_localizations.dart';

/// Opens [uri] outside the app (Telegram, mail, browser).
typedef SupportLauncher = Future<bool> Function(Uri uri);

Future<bool> _launchExternally(Uri uri) async {
  try {
    return await launchUrl(uri, mode: LaunchMode.externalApplication);
  } catch (e) {
    debugPrint('ForgotPasswordSheet: could not open the support link ($e)');
    return false;
  }
}

/// "Forgot password?" sheet. The backend has no password reset yet, so it
/// says so and offers what does work: signing in with Google / Apple (for
/// accounts made that way) and, when a support address is configured
/// (`--dart-define=SUPPORT_URL`), writing to support.
class ForgotPasswordSheet extends StatelessWidget {
  const ForgotPasswordSheet({
    super.key,
    required this.signInButtons,
    this.supportUri,
    this.launcher = _launchExternally,
  });

  /// The login screen's own Apple / Google buttons, already wired to close
  /// this sheet and start that sign-in. Empty where neither is available.
  final List<Widget> signInButtons;

  /// Where "Yordamga yozish" leads; null hides the button.
  final Uri? supportUri;

  final SupportLauncher launcher;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final support = supportUri;
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(
            DesignTokens.spacing24, DesignTokens.spacing8, DesignTokens.spacing24, DesignTokens.spacing24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(l10n.loginForgotPassword, style: DesignTokens.headingMedium),
            const SizedBox(height: DesignTokens.spacing8),
            Text(
              l10n.forgotPasswordUnavailable,
              style: DesignTokens.bodyMedium.copyWith(color: DesignTokens.textGray),
            ),
            if (signInButtons.isNotEmpty) ...[
              const SizedBox(height: DesignTokens.spacing8),
              Text(
                l10n.forgotPasswordUseSocial,
                style: DesignTokens.bodyMedium.copyWith(color: DesignTokens.textGray),
              ),
              const SizedBox(height: DesignTokens.spacing16),
              for (var i = 0; i < signInButtons.length; i++) ...[
                if (i > 0) const SizedBox(height: DesignTokens.spacing12),
                signInButtons[i],
              ],
            ],
            if (support != null) ...[
              const SizedBox(height: DesignTokens.spacing16),
              OutlinedButton.icon(
                onPressed: () => launcher(support),
                icon: const Icon(Icons.support_agent_outlined, size: 20, color: DesignTokens.textDark),
                label: Text(
                  l10n.forgotPasswordContactSupport,
                  style: DesignTokens.bodyMedium.copyWith(
                      color: DesignTokens.textDark, fontWeight: FontWeight.w600),
                ),
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size.fromHeight(48),
                  side: const BorderSide(color: DesignTokens.border),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(DesignTokens.radiusMedium)),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
