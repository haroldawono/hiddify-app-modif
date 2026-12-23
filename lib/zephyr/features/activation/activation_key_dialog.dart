import 'dart:async';

import 'package:flutter/services.dart';
import 'package:hiddify/core/localization/translations.dart';
import 'package:hiddify/features/connection/notifier/connection_notifier.dart';
import 'package:hiddify/zephyr/core/zephyr_config.dart';
import 'package:hiddify/zephyr/core/zephyr_theme.dart';
import 'package:hiddify/zephyr/data/activation_service_providers.dart';
import 'package:hiddify/zephyr/data/zephyr_access_controller.dart';
import 'package:hiddify/zephyr/data/zephyr_session_repository.dart';
import 'package:hiddify/zephyr/domain/activation_models.dart';
import 'package:hiddify/zephyr/features/activation/license_key_formatter.dart';
import 'package:hiddify/zephyr/widgets/z_key_field.dart';
import 'package:hiddify/zephyr/widgets/z_logo_mark.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

/// Fenêtre de saisie de clé d'activation, ouverte depuis l'accueil quand
/// l'utilisateur n'a pas encore de forfait actif.
class ActivationKeyDialog extends ConsumerStatefulWidget {
  const ActivationKeyDialog({super.key});

  @override
  ConsumerState<ActivationKeyDialog> createState() => _ActivationKeyDialogState();
}

class _ActivationKeyDialogState extends ConsumerState<ActivationKeyDialog> with SingleTickerProviderStateMixin {
  final _keyController = TextEditingController();
  final _keyFocusNode = FocusNode();
  late final AnimationController _shakeController;
  _ActivationState _state = _ActivationState.idle;
  ActivationError? _activationError;
  DateTime? _lockedUntil;
  Timer? _lockTimer;

  bool get _isComplete => LicenseKeyFormatter.isComplete(_keyController.text);

  bool get _isLocked => _lockedUntil?.isAfter(DateTime.now()) ?? false;

  bool get _canSubmit =>
      _isComplete && !_isLocked && _state != _ActivationState.loading && _state != _ActivationState.success;

  @override
  void initState() {
    super.initState();
    _shakeController = AnimationController(vsync: this, duration: const Duration(milliseconds: 240));
  }

  @override
  void dispose() {
    _lockTimer?.cancel();
    _keyController.dispose();
    _keyFocusNode.dispose();
    _shakeController.dispose();
    super.dispose();
  }

  void _onKeyChanged(String value) {
    if (_state == _ActivationState.error) {
      setState(() {
        _state = _ActivationState.idle;
        _activationError = null;
      });
    } else {
      setState(() {});
    }
  }

  Future<void> _pasteKey() async {
    final clipboard = await Clipboard.getData(Clipboard.kTextPlain);
    final text = clipboard?.text;
    if (text == null || !mounted) return;
    final formatted = LicenseKeyFormatter.normalize(text);
    _keyController.value = TextEditingValue(
      text: formatted,
      selection: TextSelection.collapsed(offset: formatted.length),
    );
    _onKeyChanged(formatted);
  }

  Future<void> _submit() async {
    if (!_canSubmit) return;
    FocusScope.of(context).unfocus();
    setState(() {
      _state = _ActivationState.loading;
      _activationError = null;
    });

    try {
      final service = await ref.read(licenseServiceProvider.future);
      final licenseSession = await service.activate(_keyController.text);
      if (!mounted) return;
      final selectedPlan = licenseSession.plans
          .where((plan) => plan.subscriptionKey == licenseSession.activeKey)
          .firstOrNull;
      final status = selectedPlan?.status ?? PlanStatus.active;
      if (status != PlanStatus.active) {
        final reason = switch (status) {
          PlanStatus.expired => BlockReason.expired,
          PlanStatus.quotaExhausted => BlockReason.quotaExhausted,
          PlanStatus.suspended => BlockReason.suspended,
          PlanStatus.revoked => BlockReason.sessionRevoked,
          PlanStatus.available || PlanStatus.selected => BlockReason.sessionRequired,
          PlanStatus.active => BlockReason.sessionRequired,
        };
        await ref.read(zephyrSessionRepositoryProvider).setActive(licenseSession: licenseSession);
        if (mounted) {
          Navigator.of(context).pop();
          await blockAccess(ref, reason);
        }
        return;
      }
      setState(() => _state = _ActivationState.success);
      if (!mounted) return;
      await ref.read(zephyrSessionRepositoryProvider).setActive(licenseSession: licenseSession);
      if (mounted) {
        Navigator.of(context).pop();
        ref.read(connectionNotifierProvider.notifier).toggleConnection();
      }
    } on ActivationException catch (error) {
      await _showError(error.error);
    } catch (_) {
      await _showError(ActivationError.server);
    }
  }

  Future<void> _showError(ActivationError error) async {
    if (!mounted) return;
    if (error == ActivationError.tooManyAttempts) {
      _lockedUntil = DateTime.now().add(const Duration(minutes: 10));
      _lockTimer?.cancel();
      _lockTimer = Timer(_lockedUntil!.difference(DateTime.now()), () {
        if (mounted) setState(() {});
      });
    }
    setState(() {
      _state = _ActivationState.error;
      _activationError = error;
    });
    _shakeController.forward(from: 0);
    await HapticFeedback.lightImpact();
  }

  String _errorText(Translations t, ActivationError error) => switch (error) {
    ActivationError.invalidKey => t.pages.activation.errors.invalidKey,
    ActivationError.expiredKey => t.pages.activation.errors.expiredKey,
    ActivationError.alreadyBoundToAnotherDevice => t.pages.activation.errors.alreadyBoundToAnotherDevice,
    ActivationError.suspendedKey => t.pages.activation.errors.suspendedKey,
    ActivationError.quotaExhausted => t.pages.activation.errors.quotaExhausted,
    ActivationError.tooManyAttempts => t.pages.activation.errors.tooManyAttempts,
    ActivationError.network => t.pages.activation.errors.network,
    ActivationError.server => t.pages.activation.errors.server,
  };

  Future<void> _openSupport() async {
    final uri = Uri.tryParse(ZephyrConfig.supportWhatsAppUrl);
    if (uri == null) return;
    await launchUrl(uri, mode: LaunchMode.externalApplication);
  }

  @override
  Widget build(BuildContext context) {
    final translations = ref.watch(translationsProvider);
    if (!translations.hasValue) return const SizedBox.shrink();
    final t = translations.requireValue;
    final isLoading = _state == _ActivationState.loading;
    final hasError = _state == _ActivationState.error && _activationError != null;

    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.all(24),
      child: Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: ZColors.bg1,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: ZColors.border),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                const ZLogoMark(size: 28, isSpinning: false),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    t.pages.activation.title,
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontFamily: 'Sora',
                      fontWeight: FontWeight.w700,
                      color: ZColors.text,
                    ),
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.close_rounded, color: ZColors.textSecondary),
                  onPressed: () => Navigator.of(context).pop(),
                ),
              ],
            ),
            const SizedBox(height: 20),
            Text(
              t.pages.activation.fieldLabel,
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(color: ZColors.textSecondary),
            ),
            const SizedBox(height: 8),
            ZKeyField(
              controller: _keyController,
              focusNode: _keyFocusNode,
              hintText: t.pages.activation.placeholder,
              hasError: hasError,
              onChanged: _onKeyChanged,
              onSubmitted: (_) => _submit(),
            ),
            if (hasError) ...[
              const SizedBox(height: 8),
              Text(
                _errorText(t, _activationError!),
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: ZColors.error),
                textAlign: TextAlign.start,
              ),
            ],
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: TextButton.icon(
                    onPressed: isLoading ? null : _pasteKey,
                    icon: const Icon(Icons.paste_rounded, size: 20),
                    label: Text(t.pages.activation.paste, style: const TextStyle(fontSize: 14)),
                  ),
                ),
                if (ZephyrConfig.supportWhatsAppUrl.isNotEmpty)
                  Expanded(
                    child: TextButton.icon(
                      onPressed: isLoading ? null : _openSupport,
                      icon: const Icon(Icons.contact_support_rounded, size: 20),
                      label: Text(t.pages.activation.contactSeller, style: const TextStyle(fontSize: 14)),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 16),
            SizedBox(
              height: 48,
              child: ElevatedButton(
                onPressed: _canSubmit ? _submit : null,
                style: ElevatedButton.styleFrom(
                  backgroundColor: isLoading ? ZColors.textSecondary : ZColors.accentBlue,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                ),
                child: isLoading
                    ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2))
                    : Text(
                        t.pages.activation.activateButton,
                        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

enum _ActivationState { idle, loading, error, success }

/// Affiche la fenêtre de clé depuis l'accueil. Retourne true si une clé a été activée avec succès.
Future<bool> showActivationKeyDialog(BuildContext context, WidgetRef ref) async {
  final result = await showDialog<bool>(
    context: context,
    builder: (context) => const ActivationKeyDialog(),
  );
  return result == true;
}
