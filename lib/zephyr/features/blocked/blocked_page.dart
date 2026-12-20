import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:hiddify/core/localization/translations.dart';
import 'package:hiddify/zephyr/core/zephyr_config.dart';
import 'package:hiddify/zephyr/core/zephyr_theme.dart';
import 'package:hiddify/zephyr/data/zephyr_session_repository.dart';
import 'package:hiddify/zephyr/domain/activation_models.dart';
import 'package:hiddify/zephyr/widgets/z_logo_mark.dart';
import 'package:hiddify/zephyr/widgets/z_primary_button.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

class BlockedPage extends ConsumerWidget {
  const BlockedPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final translations = ref.watch(translationsProvider);
    if (!translations.hasValue) return const Scaffold(body: SizedBox.shrink());
    final t = translations.requireValue;
    final sessionState = ref.watch(zephyrSessionStateProvider);
    if (!sessionState.hasValue) return const Scaffold(body: SizedBox.shrink());
    final session = sessionState.requireValue;
    final reason = session.reason ?? BlockReason.sessionRequired;
    final copy = switch (reason) {
      BlockReason.expired => (t.pages.blocked.expiredTitle, t.pages.blocked.expiredMessage, true),
      BlockReason.quotaExhausted => (t.pages.blocked.quotaTitle, t.pages.blocked.quotaMessage, true),
      BlockReason.suspended => (t.pages.blocked.suspendedTitle, t.pages.blocked.suspendedMessage, false),
      BlockReason.sessionRevoked => (t.pages.blocked.revokedTitle, t.pages.blocked.revokedMessage, false),
      BlockReason.deviceMismatch ||
      BlockReason.sessionChanged => (t.pages.blocked.deviceTitle, t.pages.blocked.deviceMessage, true),
      _ => (t.pages.blocked.defaultTitle, t.pages.blocked.defaultMessage, false),
    };
    final tone = copy.$3 ? ZColors.warning : ZColors.error;
    final canContact = reason == BlockReason.suspended && ZephyrConfig.supportWhatsApp.isNotEmpty;
    return Scaffold(
      body: ZGradientBackground(
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              children: [
                const Spacer(),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 40),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.06),
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(color: Colors.white.withValues(alpha: 0.1)),
                    boxShadow: [BoxShadow(color: tone.withValues(alpha: 0.14), blurRadius: 60)],
                  ),
                  child: Column(
                    children: [
                      Container(
                        width: 156,
                        height: 156,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(color: tone, width: 3),
                          boxShadow: [BoxShadow(color: tone.withValues(alpha: 0.35), blurRadius: 32)],
                        ),
                        child: const ZLogoMark(size: 96),
                      ),
                      const SizedBox(height: 24),
                      Text(
                        copy.$1,
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontFamily: 'Sora',
                          fontSize: 24,
                          fontWeight: FontWeight.w700,
                          color: ZColors.text,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        copy.$2,
                        textAlign: TextAlign.center,
                        style: Theme.of(
                          context,
                        ).textTheme.bodyLarge?.copyWith(color: ZColors.textSecondary, height: 1.5),
                      ),
                    ],
                  ),
                ),
                const Spacer(),
                if (canContact) ...[
                  SizedBox(
                    width: double.infinity,
                    height: 56,
                    child: OutlinedButton(
                      onPressed: () async {
                        final uri = Uri.tryParse(ZephyrConfig.supportWhatsApp);
                        if (uri != null) await launchUrl(uri, mode: LaunchMode.externalApplication);
                      },
                      style: OutlinedButton.styleFrom(
                        foregroundColor: ZColors.accent2,
                        side: BorderSide(color: ZColors.accent2.withValues(alpha: 0.5)),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                      ),
                      child: Text(t.pages.blocked.contactSupport),
                    ),
                  ),
                  const SizedBox(height: 12),
                ],
                ZPrimaryButton(
                  label: t.pages.blocked.newKey,
                  onPressed: () {
                    ref.read(zephyrSessionRepositoryProvider).setSignedOut();
                    context.go('/activation');
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
