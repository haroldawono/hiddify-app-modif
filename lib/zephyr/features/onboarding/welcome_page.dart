import 'dart:async';

import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:hiddify/core/preferences/preferences_provider.dart';
import 'package:hiddify/zephyr/core/zephyr_theme.dart';
import 'package:hiddify/zephyr/data/device_activation_service.dart';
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
    DeviceActivationResult? result;
    try {
      final service = await ref.read(deviceActivationServiceProvider.future);
      result = await service.refresh();
    } catch (_) {
      // Une erreur locale de stockage ou d'initialisation ne doit pas laisser
      // le bouton bloqué en chargement. Le dernier statut affiché est conservé.
    } finally {
      if (mounted) {
        setState(() {
          if (result != null) _result = result;
          _loading = false;
        });
      }
    }
    // A device code is not an activation credential. Never route to /home
    // from this unauthenticated lookup; only a verified license ticket can do that.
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
              const Text('Active ton forfait avec la clé remise lors de ton achat.', textAlign: TextAlign.center, style: TextStyle(color: ZColors.textSecondary)),
              const SizedBox(height: 26),
              const ZGlassCard(padding: EdgeInsets.all(18), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('1  Saisis la clé fournie par ton vendeur'),
                SizedBox(height: 10),
                Text('2  L’application associe automatiquement ton appareil'),
                SizedBox(height: 10),
                Text('3  Ton nom, tes Go et ton expiration apparaissent'),
              ])),
              const SizedBox(height: 14),
              ZGlassCard(padding: const EdgeInsets.all(18), child: Column(children: [
                const Text('Code appareil', style: TextStyle(color: ZColors.textSecondary)),
                const SizedBox(height: 8),
                Text(code, style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontFamily: 'Sora', letterSpacing: 2, fontWeight: FontWeight.w700, color: Theme.of(context).colorScheme.secondary)),
                const SizedBox(height: 14),
                Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                  TextButton.icon(onPressed: _copy, icon: const Icon(Icons.copy), label: const Text('Copier')),
                  TextButton.icon(onPressed: _refresh, icon: const Icon(Icons.refresh), label: const Text('Actualiser')),
                ]),
                if (_result?.status == 'associated') const Text('Code enregistré par le revendeur. Il identifie cet appareil, mais ne donne pas accès au VPN : saisis la clé d’activation pour vérifier ton forfait.', textAlign: TextAlign.center, style: TextStyle(color: ZColors.textSecondary)),
                if (_result?.status == 'pending') const Text('Code en attente d’association par le revendeur. Ce code identifie l’appareil ; il ne remplace pas la clé d’activation et ne crée pas un abonnement.', textAlign: TextAlign.center, style: TextStyle(color: ZColors.textSecondary)),
                if (offline) const Text('Serveur injoignable. Le statut de cet appareil n’a pas pu être vérifié.', textAlign: TextAlign.center, style: TextStyle(color: ZColors.warning)),
              ])),
              const SizedBox(height: 18),
              ZPrimaryButton(label: 'Saisir ma clé d’activation', onPressed: () => context.push('/activation')),
              const SizedBox(height: 8),
              TextButton(onPressed: _loading ? null : _refresh, child: const Text('Vérifier le statut du code appareil')),
              TextButton(onPressed: () => context.push('/iphone'), child: const Text('Je suis sur iPhone : copier ma configuration web')),
              TextButton.icon(onPressed: () => context.push('/business'), icon: const Icon(Icons.storefront_outlined), label: const Text('Espace administrateur / revendeur')) ,
            ]),
          )),
        ),
      ),
    );
  }
}
