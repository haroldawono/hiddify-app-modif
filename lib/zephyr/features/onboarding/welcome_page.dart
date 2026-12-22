import 'dart:async';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:hiddify/core/preferences/preferences_provider.dart';
import 'package:hiddify/zephyr/data/device_activation_service.dart';
import 'package:hiddify/zephyr/core/zephyr_theme.dart';
import 'package:hiddify/zephyr/widgets/z_glass_card.dart';
import 'package:hiddify/zephyr/widgets/z_logo_mark.dart';
import 'package:hiddify/zephyr/widgets/z_primary_button.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:material_ui/material_ui.dart';

final deviceActivationServiceProvider = FutureProvider<DeviceActivationService>((ref) async {
  return DeviceActivationService(await ref.watch(sharedPreferencesProvider.future));
});

class WelcomePage extends ConsumerStatefulWidget {
  const WelcomePage({super.key});
  @override
  ConsumerState<WelcomePage> createState() => _WelcomePageState();
}

class _WelcomePageState extends ConsumerState<WelcomePage> with WidgetsBindingObserver {
  Timer? _timer;
  DeviceActivationResult? _result;
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _refresh();
    _timer = Timer.periodic(const Duration(seconds: 15), (_) => _refresh());
  }

  @override
  void dispose() {
    _timer?.cancel();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) _refresh();
  }

  Future<void> _refresh() async {
    if (_loading) return;
    setState(() => _loading = true);
    final service = await ref.read(deviceActivationServiceProvider.future);
    final result = await service.refresh();
    if (!mounted) return;
    setState(() { _result = result; _loading = false; });
    if (result.isActive) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Forfait activé.')));
      if (mounted) context.go('/home');
    }
  }

  Future<void> _copy() async {
    final code = _result?.code;
    if (code == null) return;
    await Clipboard.setData(ClipboardData(text: code));
    if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Code copié')));
  }

  @override
  Widget build(BuildContext context) {
    final code = _result?.code ?? 'ZP-······';
    final offline = _result?.status == 'offline';
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) { if (!didPop) SystemNavigator.pop(); },
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: ZGradientBackground(
          child: SafeArea(child: RefreshIndicator(
            onRefresh: _refresh,
            child: ListView(padding: const EdgeInsets.fromLTRB(22, 24, 22, 28), children: [
              const Center(child: ZLogoMark(size: 76)),
              const SizedBox(height: 18),
              Text('Bienvenue sur Zéphyr', textAlign: TextAlign.center, style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontFamily: 'Sora', fontWeight: FontWeight.w700)),
              const SizedBox(height: 8),
              Text('Active ton forfait avec la clé remise lors de ton achat.', textAlign: TextAlign.center, style: TextStyle(color: ZColors.textSecondary)),
              const SizedBox(height: 26),
              ZGlassCard(padding: const EdgeInsets.all(18), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                const Text('1  Saisis la clé fournie par ton vendeur'),
                const SizedBox(height: 10),
                const Text('2  L’application associe automatiquement ton appareil'),
                const SizedBox(height: 10),
                const Text('3  Ton nom, tes Go et ton expiration apparaissent'),
              ])),
              const SizedBox(height: 14),
              ZGlassCard(padding: const EdgeInsets.all(18), child: Column(children: [
                Text('Association automatique de l’appareil', style: TextStyle(color: ZColors.textSecondary)),
                const SizedBox(height: 8),
                Text(code, style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontFamily: 'Sora', letterSpacing: 2, fontWeight: FontWeight.w700, color: ZColors.accent2)),
                const SizedBox(height: 14),
                Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                  TextButton.icon(onPressed: _copy, icon: const Icon(Icons.copy), label: const Text('Copier')),
                  TextButton.icon(onPressed: _refresh, icon: const Icon(Icons.refresh), label: const Text('Actualiser')),
                ]),
                if (_result?.status == 'pending') const Text('Après l’achat, saisis ta clé. Le code peut aussi être transmis au vendeur pour préparer l’association.', textAlign: TextAlign.center, style: TextStyle(color: ZColors.textSecondary)),
                if (offline) const Text('Hors ligne. Dernier état connu conservé.', textAlign: TextAlign.center, style: TextStyle(color: ZColors.warning)),
              ])),
              const SizedBox(height: 18),
              ZPrimaryButton(label: 'Saisir ma clé d’activation', onPressed: _loading ? null : () => context.push('/activation'), isLoading: _loading),
              const SizedBox(height: 8),
              TextButton(onPressed: _loading ? null : _refresh, child: const Text('Vérifier une association par code appareil')),
              TextButton(onPressed: () => context.push('/iphone'), child: const Text('Je suis sur iPhone : copier ma configuration web')),
              TextButton.icon(onPressed: () => context.push('/business'), icon: const Icon(Icons.storefront_outlined), label: const Text('Espace administrateur / revendeur')) ,
            ]),
          )),
        ),
      ),
    );
  }
}
