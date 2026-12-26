import 'package:hiddify/zephyr/core/zephyr_theme.dart';
import 'package:material_ui/material_ui.dart';

class ZPrimaryButton extends StatelessWidget {
  const ZPrimaryButton({
    required this.label,
    required this.onPressed,
    this.loadingLabel,
    this.successLabel,
    this.isLoading = false,
    this.isSuccess = false,
    super.key,
  });

  final String label;
  final String? loadingLabel;
  final String? successLabel;
  final VoidCallback? onPressed;
  final bool isLoading;
  final bool isSuccess;

  @override
  Widget build(BuildContext context) {
    final enabled = onPressed != null && !isLoading && !isSuccess;
    final opacity = enabled || isLoading || isSuccess ? 1.0 : 0.4;
    final semanticLabel = isLoading ? (loadingLabel ?? label) : (isSuccess ? (successLabel ?? label) : label);
    return Semantics(
      button: true,
      enabled: enabled,
      label: semanticLabel,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: enabled ? onPressed : null,
          borderRadius: BorderRadius.circular(16),
          child: Ink(
            height: 56,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              gradient: LinearGradient(
                colors: [
                  ZColors.accent.withValues(alpha: opacity),
                  ZColors.accent2.withValues(alpha: opacity),
                ],
              ),
              boxShadow: enabled
                  ? [
                      BoxShadow(
                        color: ZColors.accent.withValues(alpha: 0.35),
                        blurRadius: 24,
                        offset: const Offset(0, 8),
                      ),
                    ]
                  : null,
            ),
            child: Center(
              child: isLoading
                  ? const SizedBox.square(
                      dimension: 26,
                      child: CircularProgressIndicator(strokeWidth: 2.5, color: ZColors.bg0),
                    )
                  : isSuccess
                  ? Icon(Icons.check_rounded, size: 28, color: ZColors.bg0, semanticLabel: successLabel)
                  : Text(
                      label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontFamily: 'Sora',
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: ZColors.bg0,
                      ),
                    ),
            ),
          ),
        ),
      ),
    );
  }
}
