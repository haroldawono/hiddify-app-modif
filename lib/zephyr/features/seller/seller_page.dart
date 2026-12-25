import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:hiddify/core/localization/translations.dart';
import 'package:hiddify/zephyr/core/zephyr_responsive.dart';
import 'package:hiddify/zephyr/core/zephyr_theme.dart';
import 'package:hiddify/zephyr/data/activation_service_providers.dart';
import 'package:hiddify/zephyr/data/zephyr_api_client.dart';
import 'package:hiddify/zephyr/features/seller/iphone_file_page.dart';
import 'package:hiddify/zephyr/features/seller/panel_page.dart';
import 'package:hiddify/zephyr/widgets/z_logo_mark.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:material_ui/material_ui.dart';

typedef Json = Map<String, dynamic>;

// Le serveur envoie certains textes mal encodés (« AccÃ¨s ») : on les répare à l'affichage.
String _fix(Object? v) {
  final s = '${v ?? ''}';
  try {
    return s.contains('Ã') || s.contains('â') ? utf8.decode(latin1.encode(s)) : s;
  } catch (_) {
    return s;
  }
}

String _go(Object? bytes) => '${(((bytes as num?) ?? 0) / 1073741824).toStringAsFixed(2)} Go';

const _statusLabels = {
  'available': 'Disponible',
  'selected': 'Sélectionné',
  'active': 'Actif',
  'suspended': 'Suspendu',
  'expired': 'Expiré',
  'revoked': 'Révoqué',
  'quota_exhausted': 'Quota épuisé',
};

/// Carte arrondie commune à tout l'espace vendeur.
Widget _panel({required Widget child}) => Container(
  margin: const EdgeInsets.only(top: 12),
  decoration: BoxDecoration(
    color: ZColors.bg1,
    borderRadius: BorderRadius.circular(20),
    border: Border.all(color: ZColors.accent.withValues(alpha: 0.25)),
  ),
  clipBehavior: Clip.antiAlias,
  child: Material(type: MaterialType.transparency, child: child),
);

/// Jauge de consommation.
Widget _gauge(num used, num total) => ClipRRect(
  borderRadius: BorderRadius.circular(8),
  child: LinearProgressIndicator(
    minHeight: 8,
    value: total > 0 ? (used / total).clamp(0, 1).toDouble() : 0,
    backgroundColor: ZColors.bg2,
    color: ZColors.accent2,
  ),
);

class SellerPage extends ConsumerStatefulWidget {
  const SellerPage({super.key});

  @override
  ConsumerState<SellerPage> createState() => _SellerPageState();
}

class _SellerPageState extends ConsumerState<SellerPage> {
  final _fields = <String, TextEditingController>{};
  String? _token;
  bool _admin = false;
  bool _busy = false;
  Json _stats = {};
  List<Json> _clients = [];
  List<Json> _resellers = [];

  TextEditingController _c(String id) => _fields.putIfAbsent(id, TextEditingController.new);
  String _v(String id) => _c(id).text.trim();
  ZephyrApiClient get _api => ref.read(zephyrApiClientProvider);

  @override
  void dispose() {
    for (final c in _fields.values) {
      c.dispose();
    }
    super.dispose();
  }

  void _say(String text) {
    if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(_fix(text))));
  }

  Future<void> _run(Future<void> Function() action) async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      await action();
    } on ZephyrApiException catch (e) {
      if (e.isAuthError) _token = null;
      _say(e.message);
    } on ZephyrNetworkException catch (e) {
      _say(e.message);
    } catch (_) {
      _say('Réponse inattendue du serveur.');
    }
    if (mounted) setState(() => _busy = false);
  }

  Future<void> _load() async {
    final base = _admin ? '/v1/admin' : '/v1/reseller';
    _stats = await _api.get('$base/${_admin ? 'overview' : 'dashboard'}', bearer: _token);
    final clients = await _api.getList('$base/customers', bearer: _token, query: {'q': _v('q')});
    _clients = clients.cast<Json>();
    if (_admin) _resellers = (await _api.getList('$base/resellers', bearer: _token)).cast<Json>();
  }

  Future<void> _post(String path, Json body, String done) => _run(() async {
    await _api.post(path, bearer: _token, body: body);
    _say(done);
    await _load();
  });

  Future<void> _login() => _run(() async {
    final json = await _api.post('/v1/reseller/login', body: {'username': _v('user'), 'password': _c('password').text});
    _token = json['token'] as String;
    _admin = json['admin'] == true;
    _c('password').clear();
    await _load();
  });

  void _openIphoneFile({String? clientName}) {
    final token = _token;
    if (token == null || token.isEmpty) {
      _say('Connectez-vous à votre compte vendeur pour générer un fichier iPhone.');
      return;
    }
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => IphoneFilePage(token: token, creatorName: _v('user'), clientName: clientName ?? ''),
      ),
    );
  }

  Future<void> _create() => _run(() async {
    final json = await _api.post(
      '/v1/reseller/customers',
      bearer: _token,
      body: {
        'deviceCode': _v('device').toUpperCase(),
        'customerName': _v('name'),
        'planName': _v('plan'),
        'gigabytes': double.tryParse(_v('go').replaceAll(',', '.')),
        'days': int.tryParse(_v('days')),
      },
    );
    final key = '${json['activationKey'] ?? ''}';
    await _load();
    if (!mounted) return;
    await showDialog<void>(
      context: context,
      builder: (d) => AlertDialog(
        title: const Text('Forfait créé'),
        content: SelectableText(key),
        actions: [
          TextButton(
            onPressed: () {
              Clipboard.setData(ClipboardData(text: key));
              Navigator.pop(d);
            },
            child: const Text('Copier la clé'),
          ),
        ],
      ),
    );
  });

  Future<bool> _confirm(String title, {Widget? content}) async =>
      await showDialog<bool>(
        context: context,
        builder: (d) => AlertDialog(
          title: Text(title),
          content: content,
          actions: [
            TextButton(onPressed: () => Navigator.pop(d, false), child: const Text('Annuler')),
            FilledButton(onPressed: () => Navigator.pop(d, true), child: const Text('Confirmer')),
          ],
        ),
      ) ??
      false;

  Widget _field(String id, String label, {bool secret = false, TextInputType? type}) => Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: TextField(
      controller: _c(id),
      obscureText: secret,
      autocorrect: false,
      keyboardType: type,
      decoration: InputDecoration(labelText: label, border: const OutlineInputBorder()),
    ),
  );

  Widget _page(List<Widget> children) => RefreshIndicator(
    onRefresh: () => _run(_load),
    child: Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: ZephyrResponsive.maxContentWidth),
        child: ListView(
          padding: EdgeInsets.fromLTRB(
            ZephyrResponsive.horizontalPadding(context),
            16,
            ZephyrResponsive.horizontalPadding(context),
            96,
          ),
          children: children,
        ),
      ),
    ),
  );

  Widget _stat(IconData icon, String label, String value) => _panel(
    child: Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, color: ZColors.accent2),
          const SizedBox(height: 8),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(value, maxLines: 1, style: Theme.of(context).textTheme.headlineSmall),
          ),
          Text(
            label,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(color: ZColors.textSecondary),
          ),
        ],
      ),
    ),
  );

  Widget _dashboard(Translations translations) => _page([
    _panel(
      child: ListTile(
        contentPadding: const EdgeInsets.all(16),
        leading: const ZLogoMark(size: 48),
        title: Text('Bonjour ${_v('user')}'),
        subtitle: Text(_admin ? 'Administrateur Zéphyr' : 'Revendeur Zéphyr'),
      ),
    ),
    GridView.count(
      crossAxisCount: ZephyrResponsive.gridColumns(context),
      crossAxisSpacing: 12,
      mainAxisSpacing: 12,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      childAspectRatio: ZephyrResponsive.gridColumns(context) == 1 ? 2.4 : 1.15,
      children: [
        if (!_admin) _stat(Icons.data_usage, 'Stock disponible', _go(_stats['stockBytes'])),
        if (!_admin) _stat(Icons.inventory_2_outlined, 'Limite reçue', _go(_stats['receivedBytes'])),
        if (_admin) _stat(Icons.storefront, 'Revendeurs actifs', '${_stats['resellers'] ?? 0}'),
        _stat(Icons.people_alt_outlined, 'Clients Zéphyr', '${_stats['customers'] ?? 0}'),
        _stat(Icons.verified_outlined, 'Forfaits activés', '${_stats['activePlans'] ?? 0}'),
      ],
    ),
    const SizedBox(height: 12),
    _panel(
      child: ListTile(
        leading: const CircleAvatar(
          backgroundColor: ZColors.bg2,
          child: Icon(Icons.phone_iphone, color: ZColors.accent2),
        ),
        title: Text(translations.pages.zephyrIphoneFile.title),
        subtitle: Text(translations.pages.zephyrIphoneFile.entrySubtitle),
        trailing: const Icon(Icons.chevron_right),
        onTap: () => _openIphoneFile(),
      ),
    ),
  ]);

  Widget _clientList(Translations translations) => _page([
    TextField(
      controller: _c('q'),
      textInputAction: TextInputAction.search,
      onSubmitted: (_) => _run(_load),
      decoration: const InputDecoration(prefixIcon: Icon(Icons.search), labelText: 'Nom, code, forfait'),
    ),
    if (_clients.isEmpty) const Padding(padding: EdgeInsets.all(24), child: Text('Aucun client.')),
    for (final p in _clients)
      _panel(
        child: ExpansionTile(
          leading: const CircleAvatar(
            backgroundColor: ZColors.bg2,
            child: Icon(Icons.phone_android, color: ZColors.accent2),
          ),
          title: Text(_fix(p['customerName'])),
          subtitle: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '${_fix(p['planName'])} · ${_statusLabels[p['status']] ?? p['status']}',
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 6),
              _gauge((p['usedBytes'] as num?) ?? 0, (p['quotaBytes'] as num?) ?? 0),
              const SizedBox(height: 4),
              Text(
                '${_go(p['remainingBytes'])} restants sur ${_go(p['quotaBytes'])}',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
          childrenPadding: const EdgeInsets.all(12),
          children: [
            Text(
              'Appareil : ${p['deviceCode']}\nQuota : ${_go(p['quotaBytes'])}\nExpire : ${p['expiresAt'] ?? 'après activation'}',
            ),
            Wrap(
              spacing: 8,
              children: [
                TextButton(
                  onPressed: () {
                    _c('device').text = '${p['deviceCode']}';
                    _c('name').text = _fix(p['customerName']);
                    _newPlan();
                  },
                  child: const Text('Recharger'),
                ),
                TextButton(
                  onPressed: () => _openIphoneFile(clientName: _fix(p['customerName'])),
                  child: Text(translations.pages.zephyrIphoneFile.title),
                ),
                TextButton(
                  onPressed: () => _post('/v1/reseller/action', {
                    'id': p['id'],
                    'action': p['status'] == 'suspended' ? 'resume' : 'suspend',
                  }, 'Statut modifié.'),
                  child: Text(p['status'] == 'suspended' ? 'Réactiver' : 'Suspendre'),
                ),
                TextButton(
                  onPressed: () async {
                    if (await _confirm('Supprimer ce forfait ?')) {
                      await _post('/v1/reseller/action', {'id': p['id'], 'action': 'delete'}, 'Forfait supprimé.');
                    }
                  },
                  child: const Text('Supprimer'),
                ),
              ],
            ),
          ],
        ),
      ),
  ]);

  void _newPlan() => showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    builder: (s) => Padding(
      padding: EdgeInsets.fromLTRB(16, 16, 16, MediaQuery.viewInsetsOf(s).bottom + 16),
      child: SingleChildScrollView(
        child: Column(
          children: [
            _field('device', 'Code appareil (ZP-XXXXXX)'),
            _field('name', 'Nom du client'),
            _field('plan', 'Nom du forfait'),
            _field('go', 'Go', type: TextInputType.number),
            _field('days', 'Jours', type: TextInputType.number),
            FilledButton(
              onPressed: () {
                Navigator.pop(s);
                _create();
              },
              child: const Text('Créer le forfait'),
            ),
          ],
        ),
      ),
    ),
  );

  Widget _resellerList() => _page([
    FilledButton(
      onPressed: () async {
        final ok = await _confirm(
          'Nouveau revendeur',
          content: SingleChildScrollView(
            child: Column(
              children: [
                _field('newUser', 'Identifiant'),
                _field('newPassword', 'Mot de passe (12 min.)', secret: true),
                _field('stock', 'Stock en Go', type: TextInputType.number),
              ],
            ),
          ),
        );
        if (!ok) return;
        await _post('/v1/admin/resellers', {
          'username': _v('newUser'),
          'password': _c('newPassword').text,
          'gigabytes': double.tryParse(_v('stock')) ?? 0,
        }, 'Revendeur créé.');
        _c('newPassword').clear();
      },
      child: const Text('Nouveau revendeur'),
    ),
    for (final r in _resellers)
      _panel(
        child: ListTile(
          contentPadding: const EdgeInsets.all(12),
          leading: CircleAvatar(
            backgroundColor: r['active'] == 1 ? ZColors.accent : ZColors.error,
            child: Text('${r['username']}'.substring(0, 1).toUpperCase()),
          ),
          title: Text('${r['username']}${r['active'] == 1 ? '' : ' (suspendu)'}'),
          subtitle: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 6),
              _gauge(
                ((r['receivedBytes'] as num?) ?? 0) - ((r['stockBytes'] as num?) ?? 0),
                (r['receivedBytes'] as num?) ?? 0,
              ),
              const SizedBox(height: 4),
              Text('${_go(r['stockBytes'])} disponibles sur ${_go(r['receivedBytes'])}'),
            ],
          ),
          trailing: const Icon(Icons.chevron_right),
          onTap: () => _resellerSheet(r),
        ),
      ),
  ]);

  void _resellerSheet(Json r) => showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    builder: (s) {
      final limit = (r['receivedBytes'] as num?) ?? 0;
      final stock = (r['stockBytes'] as num?) ?? 0;
      return SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('${r['username']}', style: Theme.of(context).textTheme.headlineSmall),
            ListTile(title: const Text('Limite totale'), trailing: Text(_go(limit))),
            ListTile(title: const Text('Disponible'), trailing: Text(_go(stock))),
            ListTile(title: const Text('Utilisé ou vendu'), trailing: Text(_go(limit - stock))),
            ListTile(title: const Text('État'), trailing: Text(r['active'] == 1 ? 'Actif' : 'Suspendu')),
            const Padding(padding: EdgeInsets.all(16), child: Text('La limite se modifie dans le panel.')),
          ],
        ),
      );
    },
  );

  @override
  Widget build(BuildContext context) {
    if (_token == null) {
      return ZGradientBackground(
        child: Scaffold(
          backgroundColor: Colors.transparent,
          appBar: AppBar(backgroundColor: Colors.transparent),
          body: ListView(
            padding: EdgeInsets.fromLTRB(
              ZephyrResponsive.horizontalPadding(context),
              24,
              ZephyrResponsive.horizontalPadding(context),
              24,
            ),
            children: [
              const Center(child: ZLogoMark(size: 96)),
              const SizedBox(height: 12),
              Text('ZÉPHYR', textAlign: TextAlign.center, style: Theme.of(context).textTheme.headlineMedium),
              const Text('Espace vendeur', textAlign: TextAlign.center),
              const SizedBox(height: 32),
              _field('user', 'Identifiant'),
              _field('password', 'Mot de passe', secret: true),
              FilledButton(onPressed: _busy ? null : _login, child: Text(_busy ? 'Connexion…' : 'Se connecter')),
            ],
          ),
        ),
      );
    }
    final translations = ref.watch(translationsProvider).requireValue;
    final tabs = <(String, Widget Function())>[
      ('Accueil', () => _dashboard(translations)),
      ('Clients', () => _clientList(translations)),
      if (_admin) ('Revendeurs', _resellerList),
    ];
    return DefaultTabController(
      key: ValueKey(_admin),
      length: tabs.length,
      child: ZGradientBackground(
        child: Builder(
          builder: (context) => Scaffold(
            backgroundColor: Colors.transparent,
            appBar: AppBar(
              backgroundColor: Colors.transparent,
              title: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const ZLogoMark(size: 32),
                  const SizedBox(width: 8),
                  Flexible(child: Text(_admin ? 'Zéphyr Admin' : 'Zéphyr Vente', overflow: TextOverflow.ellipsis)),
                ],
              ),
              actions: [
                IconButton(
                  tooltip: _admin ? 'Gestion des revendeurs' : 'Mes clients',
                  icon: const Icon(Icons.manage_accounts),
                  onPressed: () =>
                      Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => PanelPage(token: _token!))),
                ),
                IconButton(tooltip: 'Actualiser', icon: const Icon(Icons.refresh), onPressed: () => _run(_load)),
                IconButton(
                  tooltip: 'Se déconnecter',
                  icon: const Icon(Icons.logout),
                  onPressed: () => setState(() => _token = null),
                ),
              ],
              bottom: TabBar(tabs: [for (final t in tabs) Tab(text: t.$1)]),
            ),
            floatingActionButton: FloatingActionButton.extended(
              onPressed: _busy ? null : _newPlan,
              icon: const Icon(Icons.add),
              label: const Text('Forfait'),
            ),
            body: Column(
              children: [
                if (_busy) const LinearProgressIndicator(),
                Expanded(child: TabBarView(children: [for (final t in tabs) t.$2()])),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
