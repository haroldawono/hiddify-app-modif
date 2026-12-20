import 'dart:io';

import 'package:flutter/services.dart' show SystemNavigator;
import 'package:hiddify/core/localization/translations.dart';
import 'package:hiddify/zephyr/core/zephyr_theme.dart';
import 'package:hiddify/zephyr/widgets/z_logo_mark.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// Gabarit provisoire de l'écran d'accueil Zéphyr.
class HomePage extends ConsumerStatefulWidget {
  const HomePage({super.key});

  @override
  ConsumerState<HomePage> createState() => _HomePageState();
}

class _HomePageState extends ConsumerState<HomePage> {
  @override
  Widget build(BuildContext context) {
    final t = ref.watch(translationsProvider).requireValue;
    return PopScope(
      canPop: false,
      onPopInvoked: (didPop) {
        if (!didPop && Platform.isAndroid) SystemNavigator.pop();
      },
      child: Scaffold(
        body: ZGradientBackground(
          child: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const ZLogoMark(size: 80),
                const SizedBox(height: 24),
                Text(
                  t.pages.home.title,
                  style: Theme.of(context).textTheme.displayMedium?.copyWith(
                        color: ZColors.text,
                        fontWeight: FontWeight.w600,
                      ),
                ),
                const SizedBox(height: 16),
                Text(
                  'À venir',
                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                        color: ZColors.textSecondary,
                      ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
