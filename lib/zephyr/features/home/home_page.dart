import 'dart:async';

import 'package:go_router/go_router.dart';
import 'package:hiddify/features/stats/notifier/stats_notifier.dart';
import 'package:hiddify/zephyr/core/connection_controller.dart';
import 'package:hiddify/zephyr/core/format.dart';
import 'package:hiddify/zephyr/core/zephyr_config.dart';
import 'package:hiddify/zephyr/core/zephyr_theme.dart';
import 'package:hiddify/zephyr/data/activation_service_providers.dart';
import 'package:hiddify/zephyr/data/connection_controller_providers.dart';
import 'package:hiddify/zephyr/data/seller_session_store.dart';
import 'package:hiddify/zephyr/data/zephyr_session_repository.dart';
import 'package:hiddify/zephyr/domain/activation_models.dart';
import 'package:hiddify/zephyr/features/activation/activation_key_dialog.dart';
import 'package:hiddify/zephyr/features/settings/settings_page.dart';
import 'package:hiddify/zephyr/features/support/connection_journal_page.dart';
import 'package:hiddify/zephyr/widgets/z_logo_mark.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';

const _green = Color(0xFF34C77B);
const _grey = Color(0xFF6B7A99);
const _card = Color(0xFF111A33);

/// Accueil, Journaux et Paramètres : on glisse du doigt de l'un à l'autre.
class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final _pages = PageController();
  int _index = 0;

  @override
  void dispose() {
    _pages.dispose();
    super.dispose();
  }

  void _go(int i) => _pages.animateToPage(i, duration: const Duration(milliseconds: 250), curve: Curves.easeOut);

  @override
  Widget build(BuildContext context) => PopScope(
    canPop: _index == 0,
    onPopInvokedWithResult: (didPop, _) {
      if (!didPop) _go(0);
    },
    child: Scaffold(
      backgroundColor: ZColors.bg0,
      body: PageView(
        controller: _pages,
        onPageChanged: (i) => setState(() => _index = i),
        children: const [_HomeTab(), ConnectionJournalPage(), SettingsPage()],
      ),
      bottomNavigationBar: NavigationBar(
        backgroundColor: ZColors.bg1,
        selectedIndex: _index,
        onDestinationSelected: _go,
        destinations: const [
          NavigationDestination(icon: Icon(Icons.home_outlined), selectedIcon: Icon(Icons.home), label: 'Accueil'),
          NavigationDestination(icon: Icon(Icons.article_outlined), label: 'Journaux'),
          NavigationDestination(icon: Icon(Icons.settings_outlined), label: 'Paramètres'),
        ],
      ),
    ),
  );
}

class _HomeTab extends ConsumerStatefulWidget {
  const _HomeTab();

  @override
  ConsumerState<_HomeTab> createState() => _HomeTabState();
}

class _HomeTabState extends ConsumerState<_HomeTab> with AutomaticKeepAliveClientMixin {
  Timer? _tick;
  int _seconds = 0;
  String _customer = '';
  // Trafic de la session pas encore compté par le serveur.
  int? _serverUsed;
  int _baseline = 0;

  @override
  bool get wantKeepAlive => true;

  @override
  void initState() {
    super.initState();
    _tick = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      if (++_seconds % 30 == 0) unawaited(_refresh());
      setState(() {});
    });
    unawaited(_refresh());
  }

  @override
  void dispose() {
    _tick?.cancel();
    super.dispose();
  }

  Future<void> _refresh() async {
    try {
      final service = await ref.read(licenseServiceProvider.future);
      await service.refresh();
    } catch (_) {
      // Hors ligne : on garde les dernières valeurs.
    }
    try {
      final name = (await SharedPreferences.getInstance()).getString('zephyr_customer_name') ?? '';
      if (mounted) setState(() => _customer = name);
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final session = ref.watch(zephyrSessionStateProvider).value?.licenseSession;
    final plan = session == null || session.plans.isEmpty
        ? null
        : session.plans.firstWhere((p) => p.subscriptionKey == session.activeKey, orElse: () => session.plans.first);
    final controller = ref.watch(connectionControllerProvider);
    final status = ref.watch(connectionStatusProvider).value ?? controller.status;
    final stats = ref.watch(statsNotifierProvider).value;
    final connected = status == ConnectionStatus.connected;
    final off = status == ConnectionStatus.disconnected;
    final failed = status == ConnectionStatus.error;
    final stopping = status == ConnectionStatus.disconnecting;
    final busy = !connected && !off && !failed;

    final down = connected ? stats?.downlink.toInt() ?? 0 : 0;
    final up = connected ? stats?.uplink.toInt() ?? 0 : 0;
    final total = connected ? (stats?.downlinkTotal.toInt() ?? 0) + (stats?.uplinkTotal.toInt() ?? 0) : 0;
    if (plan != null && (plan.quotaUsedBytes != _serverUsed || total < _baseline)) {
      _baseline = total;
      _serverUsed = plan.quotaUsedBytes;
    }
    final live = total > _baseline ? total - _baseline : 0;

    final color = failed
        ? ZColors.error
        : connected
        ? _green
        : busy
        ? ZColors.warning
        : _grey;
    final label = failed
        ? 'Connexion impossible. Touche pour réessayer'
        : stopping
        ? 'Déconnexion…'
        : busy
        ? 'Connexion en cours… touche pour annuler'
        : connected
        ? 'Connecté'
        : 'Touche pour te connecter';
    final since = controller.connectedAt;

    return SafeArea(
      child: RefreshIndicator(
        onRefresh: _refresh,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
          children: [
            const Row(
              children: [
                ZLogoMark(size: 32),
                SizedBox(width: 10),
                Text(
                  'Zéphyr',
                  style: TextStyle(fontFamily: 'Sora', fontSize: 20, fontWeight: FontWeight.w700),
                ),
              ],
            ),
            const SizedBox(height: 28),
            Center(
              child: Semantics(
                button: true,
                label: off || failed ? 'Se connecter' : 'Se déconnecter',
                child: Material(
                  color: connected ? const Color(0xFF10301F) : _card,
                  shape: CircleBorder(side: BorderSide(color: color, width: 3)),
                  child: InkWell(
                    customBorder: const CircleBorder(),
                    onTap: stopping
                        ? null
                        : () => unawaited(off || failed ? controller.connect() : controller.disconnect()),
                    child: SizedBox.square(
                      dimension: 148,
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          if (busy)
                            SizedBox.square(
                              dimension: 132,
                              child: CircularProgressIndicator(strokeWidth: 3, color: color),
                            ),
                          Icon(Icons.power_settings_new, size: 56, color: color),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 14),
            Text(
              label,
              textAlign: TextAlign.center,
              style: TextStyle(color: color, fontWeight: FontWeight.w600),
            ),
            SizedBox(
              height: 34,
              child: connected && since != null
                  ? Center(child: Text(_clock(DateTime.now().difference(since)), style: const TextStyle(fontSize: 22)))
                  : null,
            ),
            const SizedBox(height: 12),
            if (plan != null) _planCard(plan, live),
            const SizedBox(height: 12),
            _box(
              Row(
                children: [
                  _traffic(Icons.arrow_downward, 'Réception', down),
                  _traffic(Icons.arrow_upward, 'Envoi', up),
                ],
              ),
            ),
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: () => showActivationKeyDialog(context, ref),
              icon: const Icon(Icons.key),
              label: const Text('Ajouter un forfait'),
            ),
            const SizedBox(height: 8),
            OutlinedButton.icon(
              onPressed: () => _offers(context, reseller: false),
              icon: const Icon(Icons.shopping_bag_outlined),
              label: const Text('Acheter un forfait'),
            ),
            TextButton.icon(
              onPressed: _resellerZone,
              icon: const Icon(Icons.storefront_outlined),
              label: const Text('Revendeur : ma zone ou devenir revendeur'),
            ),
          ],
        ),
      ),
    );
  }

  String _clock(Duration d) =>
      [d.inHours, d.inMinutes.remainder(60), d.inSeconds.remainder(60)].map((v) => '$v'.padLeft(2, '0')).join(':');

  String _size(int bytes) {
    if (bytes >= 1 << 30) return '${(bytes / (1 << 30)).toStringAsFixed(2).replaceAll('.', ',')} Go';
    if (bytes >= 1 << 20) return '${(bytes / (1 << 20)).toStringAsFixed(1).replaceAll('.', ',')} Mo';
    return '${(bytes / 1024).toStringAsFixed(0)} Ko';
  }

  Widget _box(Widget child) => Container(
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(
      color: _card,
      borderRadius: BorderRadius.circular(18),
      border: Border.all(color: const Color(0x14FFFFFF)),
    ),
    child: child,
  );

  Widget _traffic(IconData icon, String title, int rate) => Expanded(
    child: Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 16, color: _grey),
            const SizedBox(width: 4),
            Text(title, style: const TextStyle(color: ZColors.textSecondary)),
          ],
        ),
        const SizedBox(height: 4),
        Text('${_size(rate)}/s', style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700)),
      ],
    ),
  );

  Widget _planCard(PlanSnapshot plan, int live) {
    const muted = TextStyle(color: ZColors.textSecondary, fontSize: 13);
    final quota = plan.quotaTotalBytes ?? 0;
    final unlimited = quota == 0;
    final used = plan.quotaUsedBytes + live;
    final days = RegExp(r'(\d+)\s*(jours?|semaines?|mois)').firstMatch(plan.planName)?.group(0);
    final network = plan.networkName;
    final networkColor = switch (network.toLowerCase()) {
      'orange' => const Color(0xFFFF7900),
      'mtn' => const Color(0xFFFFCC00),
      _ => ZColors.accent,
    };
    return _box(
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  _customer.isEmpty ? 'Mon forfait' : _customer,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
                ),
              ),
              if (network.isNotEmpty)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: networkColor),
                  ),
                  child: Text(
                    network,
                    style: TextStyle(color: networkColor, fontWeight: FontWeight.w700),
                  ),
                ),
            ],
          ),
          if (days != null) Text('Forfait de $days', style: muted),
          const SizedBox(height: 12),
          Text(
            unlimited ? 'Illimité' : _size((quota - used).clamp(0, quota)),
            style: const TextStyle(fontFamily: 'Sora', fontSize: 30, fontWeight: FontWeight.w700),
          ),
          if (!unlimited) ...[
            Text('restants sur ${formatBytes(quota)}', style: muted),
            const SizedBox(height: 8),
            LinearProgressIndicator(
              value: (used / quota).clamp(0.0, 1.0),
              minHeight: 6,
              borderRadius: BorderRadius.circular(6),
              color: _green,
              backgroundColor: const Color(0x22FFFFFF),
            ),
          ],
          const SizedBox(height: 10),
          Text('${formatRemaining(plan.expiresAt)} — ${formatExpiry(plan.expiresAt)}', style: muted),
        ],
      ),
    );
  }

  Future<void> _resellerZone() async {
    SellerSession? seller;
    try {
      seller = await ref.read(sellerSessionStoreProvider).read();
    } catch (_) {}
    if (!mounted) return;
    if (seller != null) {
      unawaited(context.push('/seller'));
    } else {
      _offers(context, reseller: true);
    }
  }

  Future<void> _contact(String message) async {
    final uri = Uri.parse('${ZephyrConfig.supportWhatsApp}?text=${Uri.encodeComponent(message)}');
    var opened = false;
    try {
      opened = await launchUrl(uri, mode: LaunchMode.externalApplication);
    } catch (_) {}
    if (!opened && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Impossible d’ouvrir WhatsApp.')));
    }
  }

  // Mêmes prix que PACKS et RESELLER_PACKS dans serveur/zephyr_api.py.
  static const _clientPacks = [
    ('5 Go', '10 jours', 500),
    ('10 Go', '20 jours', 1000),
    ('20 Go', '30 jours', 1500),
    ('25 Go', '30 jours', 2000),
    ('35 Go', '30 jours', 2500),
    ('50 Go', '30 jours', 3500),
    ('55 Go', '30 jours', 4000),
    ('75 Go', '30 jours', 5000),
    ('90 Go', '30 jours', 6500),
    ('Illimité', '1 semaine', 2000),
    ('Illimité', '2 semaines', 4000),
    ('Illimité', '1 mois', 7000),
  ];
  static const _resellerPacks = [
    ('150 Go', 'Stock revendeur', 5000),
    ('250 Go', 'Stock revendeur', 8000),
    ('350 Go', 'Stock revendeur', 11000),
    ('500 Go', 'Stock revendeur', 15000),
    ('750 Go', 'Stock revendeur', 21000),
    ('1 To', 'Stock revendeur', 28000),
  ];

  void _offers(BuildContext context, {required bool reseller}) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      backgroundColor: ZColors.bg1,
      builder: (sheet) => SafeArea(
        child: ConstrainedBox(
          constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(sheet).height * .75),
          child: ListView(
            shrinkWrap: true,
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            children: [
              Text(
                reseller ? 'Devenir revendeur' : 'Choisis ton forfait',
                style: const TextStyle(fontFamily: 'Sora', fontSize: 20, fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 8),
              for (final (name, detail, price) in reseller ? _resellerPacks : _clientPacks)
                ListTile(
                  title: Text(name, style: const TextStyle(fontWeight: FontWeight.w700)),
                  subtitle: Text(detail),
                  trailing: Text('$price FCFA'),
                  onTap: () {
                    Navigator.pop(sheet);
                    unawaited(
                      _contact(
                        reseller
                            ? 'Bonjour, je veux devenir revendeur Zéphyr : $name à $price FCFA.'
                            : 'Bonjour, je veux payer le forfait Zéphyr $name ($detail) à $price FCFA.',
                      ),
                    );
                  },
                ),
              if (reseller)
                TextButton(
                  onPressed: () {
                    Navigator.pop(sheet);
                    context.push('/seller');
                  },
                  child: const Text('J’ai déjà un compte revendeur'),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
