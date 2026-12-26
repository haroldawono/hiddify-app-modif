import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:hiddify/core/localization/translations.dart';
import 'package:hiddify/zephyr/core/zephyr_config.dart';
import 'package:hiddify/zephyr/core/zephyr_responsive.dart';
import 'package:hiddify/zephyr/core/zephyr_theme.dart';
import 'package:hiddify/zephyr/data/activation_service_providers.dart';
import 'package:hiddify/zephyr/data/zephyr_access_controller.dart';
import 'package:hiddify/zephyr/data/zephyr_session_repository.dart';
import 'package:hiddify/zephyr/domain/activation_models.dart';
import 'package:hiddify/zephyr/features/activation/license_key_formatter.dart';
import 'package:hiddify/zephyr/widgets/z_key_field.dart';
import 'package:hiddify/zephyr/widgets/z_logo_mark.dart';
import 'package:hiddify/zephyr/widgets/z_primary_button.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

enum _ActivationState { idle, loading, error, success }

class ActivationPage extends ConsumerStatefulWidget {
  const ActivationPage({super.key});

  @override
  ConsumerState<ActivationPage> createState() => _ActivationPageState();
}

class _ActivationPageState extends ConsumerState<ActivationPage> with TickerProviderStateMixin {
  final _keyController = TextEditingController();
  final _keyFocusNode = FocusNode();
  late final AnimationController _shakeController;
  late final AnimationController _successController;
  _ActivationState _state = _ActivationState.idle;
  ActivationError? _activationError;

  bool get _isComplete => LicenseKeyFormatter.isComplete(_keyController.text);

  @override
  void initState() {
    super.initState();
    _shakeController = AnimationController(vsync: this, duration: const Duration(milliseconds: 240));
    _successController = AnimationController(vsync: this, duration: const Duration(milliseconds: 500));
  }

  @override
  void dispose() {
    _keyController.dispose();
    _keyFocusNode.dispose();
    _shakeController.dispose();
    _successController.dispose();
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

  void _clearKey() {
    _keyController.clear();
    _onKeyChanged('');
    _keyFocusNode.requestFocus();
  }

  Future<void> _submit() async {
    if (!_isComplete || _state == _ActivationState.loading || _state == _ActivationState.success) return;
    FocusScope.of(context).unfocus();
    setState(() {
      _state = _ActivationState.loading;
      _activationError = null;
    });

    try {
      final service = await ref.read(licenseServiceProvider.future);
      final licenseSession = await service.activate(_keyController.text);
      if (!mounted) return;
      // Le forfait concerné par CETTE activation est celui dont la clé
      // correspond à activeKey — pas forcément le premier de la liste
      // (le serveur trie plans par id décroissant, donc un appareil avec
      // plusieurs forfaits pourrait avoir un plan plus récent en tête qui
      // n'est pas celui qu'on vient d'activer).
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
          // Transitoire : le forfait existe mais n'est pas (encore) celui
          // sélectionné pour cette session — redemander une activation est
          // la réponse la plus sûre tant que ce cas n'a pas été creusé.
          PlanStatus.available => BlockReason.sessionRequired,
          PlanStatus.selected => BlockReason.sessionRequired,
          // Forfait migré depuis le Lot 1, jamais lié à un vrai client
          // X-Net : le serveur refuse de toute façon de l'activer
          // (ApiError "legacy_unverified"), ce cas ne devrait donc être
          // atteint qu'en lisant /v1/device/status, pas après /v1/activate.
          PlanStatus.legacyUnverified => BlockReason.accessCancelled,
        };
        await ref.read(zephyrSessionRepositoryProvider).setActive(licenseSession: licenseSession);
        await blockAccess(ref, reason);
        if (mounted) context.go('/blocked');
        return;
      }
      setState(() => _state = _ActivationState.success);
      await _successController.forward(from: 0);
      if (!mounted) return;
      await ref.read(zephyrSessionRepositoryProvider).setActive(licenseSession: licenseSession);
      if (mounted) context.go('/home');
    } on ActivationException catch (error) {
      await _showError(error.error);
    } catch (_) {
      await _showError(ActivationError.server);
    }
  }

  Future<void> _showError(ActivationError error) async {
    if (!mounted) return;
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
    if (!translations.hasValue) return const Scaffold(body: SizedBox.shrink());
    final t = translations.requireValue;
    final isLoading = _state == _ActivationState.loading;
    final isSuccess = _state == _ActivationState.success;
    final hasError = _state == _ActivationState.error && _activationError != null;
    final deviceCode = ref.watch(deviceCodeProvider).asData?.value;

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop) SystemNavigator.pop();
      },
      child: Scaffold(
        resizeToAvoidBottomInset: true,
        backgroundColor: Colors.transparent,
        body: ZGradientBackground(
          child: SafeArea(
            child: LayoutBuilder(
              builder: (context, constraints) => SingleChildScrollView(
                padding: EdgeInsets.fromLTRB(
                  ZephyrResponsive.horizontalPadding(context),
                  24,
                  ZephyrResponsive.horizontalPadding(context),
                  16,
                ),
                child: Align(
                  alignment: Alignment.topCenter,
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      maxWidth: ZephyrResponsive.cappedWidth(context),
                      minHeight: constraints.maxHeight > 40 ? constraints.maxHeight - 40 : 0,
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const SizedBox(height: 8),
                        Column(
                          children: [
                            ZLogoMark(size: constraints.maxWidth < 360 ? 60 : 72),
                            const SizedBox(height: 24),
                            Text(
                              t.pages.activation.title,
                              textAlign: TextAlign.center,
                              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                                fontFamily: 'Sora',
                                fontSize: 24,
                                fontWeight: FontWeight.w700,
                                color: ZColors.text,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              t.pages.activation.subtitle,
                              textAlign: TextAlign.center,
                              style: Theme.of(context).textTheme.bodyLarge?.copyWith(color: ZColors.textSecondary),
                            ),
                          ],
                        ),
                        if (deviceCode != null) ...[
                          const SizedBox(height: 20),
                          TextButton.icon(
                            onPressed: () => Clipboard.setData(ClipboardData(text: deviceCode)),
                            style: TextButton.styleFrom(foregroundColor: ZColors.accent2),
                            icon: const Icon(Icons.copy_rounded, size: 18),
                            label: Text('Code appareil : $deviceCode', maxLines: 1, overflow: TextOverflow.ellipsis),
                          ),
                        ],
                        TextButton(
                          onPressed: () => context.push('/seller'),
                          child: const Text('Espace administrateur / revendeur'),
                        ),
                        const SizedBox(height: 40),
                        Text(
                          t.pages.activation.fieldLabel,
                          style: Theme.of(context).textTheme.bodyLarge?.copyWith(color: ZColors.textSecondary),
                        ),
                        const SizedBox(height: 8),
                        AnimatedBuilder(
                          animation: _shakeController,
                          builder: (context, child) {
                            final progress = _shakeController.value;
                            final offset = math.sin(progress * 6 * math.pi) * (1 - progress) * 8;
                            return Transform.translate(offset: Offset(offset, 0), child: child);
                          },
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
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
                            ],
                          ),
                        ),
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
                              onPressed: isLoading || isSuccess ? null : _pasteKey,
                              style: TextButton.styleFrom(
                                foregroundColor: ZColors.accent2,
                                minimumSize: const Size(48, 48),
                                padding: const EdgeInsets.symmetric(horizontal: 8),
                              ),
                              child: Text(t.pages.activation.paste),
                            ),
                            TextButton(
                              onPressed: isLoading || isSuccess ? null : _clearKey,
                              style: TextButton.styleFrom(
                                foregroundColor: ZColors.accent2,
                                minimumSize: const Size(48, 48),
                                padding: const EdgeInsets.symmetric(horizontal: 8),
                              ),
                              child: Text(t.pages.activation.clear),
                            ),
                          ],
                        ),
                        if (isSuccess) ...[
                          const SizedBox(height: 20),
                          Center(
                            child: SizedBox.square(
                              dimension: 88,
                              child: AnimatedBuilder(
                                animation: _successController,
                                builder: (context, _) => _ActivationSuccessMark(
                                  progress: Curves.easeOutCubic.transform(_successController.value),
                                  label: t.pages.activation.success,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
        bottomNavigationBar: SafeArea(
          top: false,
          child: Padding(
            padding: EdgeInsets.fromLTRB(
              ZephyrResponsive.horizontalPadding(context),
              8,
              ZephyrResponsive.horizontalPadding(context),
              12,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                ZPrimaryButton(
                  label: t.pages.activation.activateButton,
                  loadingLabel: t.pages.activation.loading,
                  successLabel: t.pages.activation.success,
                  onPressed: _isComplete && !isLoading && !isSuccess ? _submit : null,
                  isLoading: isLoading,
                  isSuccess: isSuccess,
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
        ),
      ),
    );
  }
}

class _ActivationSuccessMark extends StatelessWidget {
  const _ActivationSuccessMark({required this.progress, required this.label});

  final double progress;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: label,
      child: CustomPaint(
        painter: _SuccessRingPainter(progress),
        child: Center(
          child: Opacity(
            opacity: progress,
            child: Transform.scale(
              scale: 0.55 + 0.45 * progress,
              child: Icon(Icons.check_rounded, size: 42, color: ZColors.accent2),
            ),
          ),
        ),
      ),
    );
  }
}

class _SuccessRingPainter extends CustomPainter {
  const _SuccessRingPainter(this.progress);

  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = 18 + progress * 24;
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2 + (1 - progress) * 2
      ..color = ZColors.accent2.withValues(alpha: 0.28 + (1 - progress) * 0.55);
    canvas.drawCircle(center, radius, paint);
  }

  @override
  bool shouldRepaint(covariant _SuccessRingPainter oldDelegate) => oldDelegate.progress != progress;
}
