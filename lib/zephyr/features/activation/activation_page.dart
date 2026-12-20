import 'dart:io';

import 'package:flutter/services.dart' show SystemNavigator;
import 'package:go_router/go_router.dart';
import 'package:hiddify/core/localization/translations.dart';
import 'package:hiddify/zephyr/core/zephyr_theme.dart';
import 'package:hiddify/zephyr/data/zephyr_session_repository.dart';
import 'package:hiddify/zephyr/domain/zephyr_session.dart';
import 'package:hiddify/zephyr/widgets/z_logo_mark.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// Écran d'activation Zéphyr (debug uniquement en P2).
/// Un seul bouton qui passe la session à active.
class ActivationPage extends ConsumerStatefulWidget {
  const ActivationPage({super.key});

  @override
  ConsumerState<ActivationPage> createState() => _ActivationPageState();
}

class _ActivationPageState extends ConsumerState<ActivationPage> {
  @override
  Widget build(BuildContext context) {
    final t = ref.watch(translationsProvider).requireValue;
    return PopScope(
      canPop: false,
      onPopInvoked: (didPop) {
        if (!didPop) SystemNavigator.pop();
      },
      child: Scaffold(
        body: ZGradientBackground(
          child: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const ZLogoMark(size: 80),
                const SizedBox(height: 32),
                Text(
                  t.pages.activation.title,
                  style: Theme.of(context).textTheme.displayMedium?.copyWith(
                        color: ZColors.text,
                        fontWeight: FontWeight.w600,
                      ),
                ),
                const SizedBox(height: 16),
                Text(
                  t.pages.activation.subtitle,
                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                        color: ZColors.textSecondary,
                      ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 40),
                FilledButton(
                  onPressed: () async {
                    await ref.read(zephyrSessionRepositoryProvider).setActive(
                          userId: 'debug_user',
                          sessionId: 'debug_session',
                          ticket: 'debug_ticket',
                          ticketExpiresAt: DateTime.now().add(const Duration(days: 30)),
                        );
                    if (mounted) context.go('/home');
                  },
                  child: Text(t.pages.activation.activateButton),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
