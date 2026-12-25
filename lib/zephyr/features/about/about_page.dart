import 'package:hiddify/zephyr/core/zephyr_responsive.dart';
import 'package:hiddify/zephyr/core/zephyr_theme.dart';
import 'package:hiddify/zephyr/core/zephyr_translations.dart';
import 'package:hiddify/zephyr/widgets/z_logo_mark.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// Gabarit provisoire de l'écran À propos Zéphyr.
class AboutPage extends ConsumerWidget {
  const AboutPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = ref.watch(translationsProvider);
    return Scaffold(
      body: ZGradientBackground(
        child: Center(
          child: SingleChildScrollView(
            padding: EdgeInsets.symmetric(horizontal: ZephyrResponsive.horizontalPadding(context), vertical: 24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: ZephyrResponsive.maxContentWidth),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const ZLogoMark(size: 80),
                  const SizedBox(height: 24),
                  Text(
                    t.pages.about.title,
                    textAlign: TextAlign.center,
                    style: Theme.of(
                      context,
                    ).textTheme.displayMedium?.copyWith(color: ZColors.text, fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    t.pages.about.createdBy,
                    style: Theme.of(context).textTheme.bodyLarge?.copyWith(color: ZColors.textSecondary),
                  ),
                  const SizedBox(height: 32),
                  Text(
                    t.pages.about.comingSoon,
                    style: Theme.of(context).textTheme.bodyLarge?.copyWith(color: ZColors.textSecondary),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
