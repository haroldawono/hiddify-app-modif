import 'package:hiddify/zephyr/core/zephyr_responsive.dart';
import 'package:hiddify/zephyr/core/zephyr_theme.dart';
import 'package:hiddify/zephyr/core/zephyr_translations.dart';
import 'package:hiddify/zephyr/widgets/z_logo_mark.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// Galerie de debug Zéphyr (uniquement en mode debug ou expertMode).
class ZephyrGalleryPage extends ConsumerWidget {
  const ZephyrGalleryPage({super.key});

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
                    t.pages.home.title,
                    textAlign: TextAlign.center,
                    style: Theme.of(
                      context,
                    ).textTheme.displayMedium?.copyWith(color: ZColors.text, fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Gabarits provisoires Zéphyr',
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
