import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:hiddify/core/localization/translations.dart';
import 'package:hiddify/zephyr/core/zephyr_config.dart';
import 'package:hiddify/zephyr/core/zephyr_theme.dart';
import 'package:hiddify/zephyr/data/activation_service_providers.dart';
import 'package:hiddify/zephyr/data/zephyr_access_controller.dart';
import 'package:hiddify/zephyr/data/zephyr_session_repository.dart';
import 'package:hiddify/zephyr/domain/activation_models.dart';
import 'package:hiddify/zephyr/features/activation/license_key_formatter.dart';
import 'package:hiddify/zephyr/widgets/z_key_field.dart';
import 'package:hiddify/zephyr/widgets/z_primary_button.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

enum _DialogState { idle, loading, error, success }

/// Dialogue « Ajouter une clé », porté depuis `feature/zephyr-business-app`
/// et adapté aux contrats réels de `dev` :
/// - même champ formaté (`ZKeyField` + `LicenseKeyFormatter`) et mêmes
///   textes d'erreur que l'écran d'activation principal ;
/// - succès : la nouvelle session remplace l'ancienne dans le repository,
///   le dialogue se ferme et l'écran Profils se recharge sur les vrais
///   forfaits — aucun VPN n'est relancé ici, l'utilisateur garde la main ;
/// - forfait non actif après activation : même bascule bloquée que
///   l'écran principal (`blockAccess` + `/blocked`) ;
/// - lien « Besoin d'une clé ? » vers le WhatsApp officiel quand il est
///   configuré, comme sur l'écran d'activation.
Future<void> showActivationKeyDialog(BuildContext context, WidgetRef ref) {
  return showDialog<void>(
    context: context,
    barrierDismissible: false,
    builder: (_) => const _ActivationKeyDialog(),
  );
}

class _ActivationKeyDialog extends ConsumerStatefulWidget {
  const _ActivationKeyDialog();

  @override
  ConsumerState<_ActivationKeyDialog> createState() => _ActivationKeyDialogState();
}

class _ActivationKeyDialogState extends ConsumerState<_ActivationKeyDialog> {
  final _keyController = TextEditingController();
  final _keyFocusNode = FocusNode();
  _DialogState _state = _DialogState.idle;
  ActivationError? _activationError;

  bool get _isComplete => LicenseKeyFormatter.isComplete(_keyController.text);
  bool get _isLoading => _state == _DialogState.loading;
  bool get _isSuccess => _state == _DialogState.success;

  @override
  void dispose() {
    _keyController.dispose();
    _keyFocusNode.dispose();
    super.dispose();
  }

  void _onKeyChanged(String value) {
    if (_state == _DialogState.error) {
      setState(() {
        _state = _DialogState.idle;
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

  Future<void> _clearKey() async {
    _keyController.clear();
    _onKeyChanged('');
    _keyFocusNode.requestFocus();
  }

  Future<void> _submit() async {
    if (!_isComplete || _isLoading || _isSuccess) return;
    FocusScope.of(context).unfocus();
    setState(() {
      _state = _DialogState.loading;
      _activationError = null;
    });

    try {
      final service = await ref.read(licenseServiceProvider.future);
      final licenseSession = await service.activate(_keyController.text);
      if (!mounted) return;
      final activatedPlan = licenseSession.plans
          .where((p) => p.subscriptionKey == licenseSession.activeKey)
          .firstOrNull;
      final status = activatedPlan?.status ?? licenseSession.plans.firstOrNull?.status ?? PlanStatus.active;
      if (status != PlanStatus.active) {
        final reason = switch (status) {
          PlanStatus.expired => BlockReason.expired,
          PlanStatus.quotaExhausted => BlockReason.quotaExhausted,
          PlanStatus.suspended => BlockReason.suspended,
          PlanStatus.revoked => BlockReason.sessionRevoked,
          PlanStatus.active => BlockReason.sessionRequired,
          PlanStatus.available => BlockReason.sessionRequired,
          PlanStatus.selected => BlockReason.sessionRequired,
          PlanStatus.legacyUnverified => BlockReason.accessCancelled,
        };
        await ref.read(zephyrSessionRepositoryProvider).setActive(licenseSession: licenseSession);
        await blockAccess(ref, reason);
        if (!mounted) return;
        Navigator.of(context).pop();
        context.go('/blocked');
        return;
      }
      setState(() => _state = _DialogState.success);
      await ref.read(zephyrSessionRepositoryProvider).setActive(licenseSession: licenseSession);
      if (!mounted) return;
      Navigator.of(context).pop();
    } on ActivationException catch (error) {
      _showError(error.error);
    } catch (_) {
      _showError(ActivationError.server);
    }
  }

  void _showError(ActivationError error) {
    if (!mounted) return;
    setState(() {
      _state = _DialogState.error;
      _activationError = error;
    });
  }

  String _errorText(Translations t, ActivationError error) => switch (error) {
    ActivationError.invalidKey => t.pages.activation.errors.invalidKey,
    ActivationError.expiredKey => t.pages.activation.errors.expiredKey,
    ActivationError.alreadyBoundToAnotherDevice => t.pages.activation.errors.alreadyBoundToAnotherDevice,
    ActivationError.suspendedKey => t.pages.activation.errors.suspendedKey,
    ActivationError.quotaExhausted => t.pages.activation.errors.quotaExhausted,
    ActivationError.network => t.pages.activation.errors.network,
    ActivationError.server => t.pages.activation.errors.server,
  };

  Future<void> _openSupport() async {
    final uri = Uri.tryParse(ZephyrConfig.supportWhatsApp);
    if (uri == null) return;
    await launchUrl(uri, mode: LaunchMode.externalApplication);
  }

  @override
  Widget build(BuildContext context) {
    final translations = ref.watch(translationsProvider);
    if (!translations.hasValue) return const SizedBox.shrink();
    final t = translations.requireValue;
    final hasError = _state == _DialogState.error && _activationError != null;

    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.all(24),
      child: Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: ZColors.bg1,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: const Color(0x14FFFFFF)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Ajouter une clé',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontFamily: 'Sora',
                      fontWeight: FontWeight.w700,
                      color: ZColors.text,
                    ),
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.close_rounded, color: ZColors.textSecondary),
                  tooltip: 'Fermer',
                  onPressed: _isLoading ? null : () => Navigator.of(context).pop(),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              'Saisis la clé remise par ton vendeur. Le nouveau forfait s’ajoutera à ta liste, sans toucher à ton forfait actuel tant qu’il n’est pas actif.',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: ZColors.textSecondary),
            ),
            const SizedBox(height: 16),
            Text(
              t.pages.activation.fieldLabel,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: ZColors.textSecondary),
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
              ),
            ],
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: Text(
                    t.pages.activation.formatHint,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(fontSize: 13),
                  ),
                ),
                TextButton(
                  onPressed: _isLoading || _isSuccess ? null : _pasteKey,
                  style: TextButton.styleFrom(
                    foregroundColor: ZColors.accent2,
                    minimumSize: const Size(48, 48),
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                  ),
                  child: Text(t.pages.activation.paste),
                ),
                TextButton(
                  onPressed: _isLoading || _isSuccess ? null : _clearKey,
                  style: TextButton.styleFrom(
                    foregroundColor: ZColors.accent2,
                    minimumSize: const Size(48, 48),
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                  ),
                  child: Text(t.pages.activation.clear),
                ),
              ],
            ),
            const SizedBox(height: 16),
            ZPrimaryButton(
              label: t.pages.activation.activateButton,
              loadingLabel: t.pages.activation.loading,
              successLabel: t.pages.activation.success,
              onPressed: _isComplete && !_isLoading && !_isSuccess ? _submit : null,
              isLoading: _isLoading,
              isSuccess: _isSuccess,
            ),
            if (ZephyrConfig.supportWhatsApp.isNotEmpty) ...[
              const SizedBox(height: 12),
              Wrap(
                alignment: WrapAlignment.center,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Text(t.pages.activation.needKey, style: Theme.of(context).textTheme.bodyMedium),
                  TextButton(
                    onPressed: _openSupport,
                    style: TextButton.styleFrom(
                      foregroundColor: ZColors.accent2,
                      minimumSize: const Size(48, 48),
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                    ),
                    child: Text(t.pages.activation.contactUs),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}
