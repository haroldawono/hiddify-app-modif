import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:hiddify/core/localization/translations.dart';
import 'package:hiddify/zephyr/core/zephyr_config.dart';
import 'package:hiddify/zephyr/core/zephyr_responsive.dart';
import 'package:hiddify/zephyr/core/zephyr_theme.dart';
import 'package:hiddify/zephyr/data/activation_service_providers.dart';
import 'package:hiddify/zephyr/data/zephyr_api_client.dart';
import 'package:hiddify/zephyr/features/seller/iphone_file_page.dart';
import 'package:hiddify/zephyr/features/seller/panel_page.dart';
import 'package:hiddify/zephyr/widgets/z_logo_mark.dart';
import 'package:hiddify/zephyr/widgets/z_password_field.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

typedef Json = Map<String, dynamic>;

/// Répare à l'affichage les textes mal encodés par le serveur (« AccÃ¨s »).
String sellerFixText(Object? value) {
  final text = '${value ?? ''}';
  try {
    return text.contains('Ã') || text.contains('â') ? utf8.decode(latin1.encode(text)) : text;
  } catch (_) {
    return text;
  }
}

String sellerGo(Object? bytes) {
  final value = (bytes as num?) ?? 0;
  final go = value / 1073741824;
  return '${go.toStringAsFixed(go >= 100 ? 0 : 2)} Go';
}

const _statusLabels = {
  'available': 'Prêt à activer',
  'selected': 'Sélectionné',
  'active': 'Actif',
  'suspended': 'Suspendu',
  'expired': 'Expiré',
  'revoked': 'Révoqué',
  'quotaExhausted': 'Quota épuisé',
  'quota_exhausted': 'Quota épuisé',
  'legacy_unverified': 'Forfait historique non vérifié',
};

String sellerStatusLabel(Object? status) => _statusLabels['$status'] ?? '$status';

/// Carte arrondie commune à tout l'espace vendeur.
Widget sellerPanel({required Widget child}) => Container(
  margin: const EdgeInsets.only(top: 12),
  decoration: BoxDecoration(
    color: ZColors.bg1,
    borderRadius: BorderRadius.circular(20),
    border: Border.all(color: ZColors.accent.withValues(alpha: 0.25)),
  ),
  clipBehavior: Clip.antiAlias,
  child: Material(type: MaterialType.transparency, child: child),
);

/// Jauge de consommation (0 si le total est inconnu).
Widget sellerGauge(num used, num total) => ClipRRect(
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
  String _username = '';
  bool _boss = false;
  bool _busy = false;
  bool _loaded = false;
  String? _loadError;
  Json _stats = {};
  List<Json> _clients = [];
  List<Json> _resellers = [];

  TextEditingController _c(String id) => _fields.putIfAbsent(id, TextEditingController.new);
  String _v(String id) => _c(id).text.trim();
  ZephyrApiClient get _api => ref.read(zephyrApiClientProvider);

  @override
  void dispose() {
    for (final controller in _fields.values) {
      controller.dispose();
    }
    super.dispose();
  }

  void _say(String text) {
    if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(sellerFixText(text))));
  }

  /// Exécute une action en gérant busy, 401 (retour connexion) et erreurs typées.
  Future<bool> _run(Future<void> Function() action) async {
    if (_busy) return false;
    setState(() => _busy = true);
    try {
      await action();
      return true;
    } on ZephyrApiException catch (e) {
      if (e.isAuthError) {
        setState(() {
          _token = null;
          _loaded = false;
          _loadError = null;
        });
        _say('Votre session a expiré. Reconnectez-vous pour continuer.');
      } else {
        _say(e.message);
      }
      return false;
    } on ZephyrNetworkException catch (e) {
      _say(e.message);
      return false;
    } catch (_) {
      _say('Réponse inattendue du serveur. Réessayez dans un instant.');
      return false;
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _load() async {
    final base = _boss ? '/v1/admin' : '/v1/reseller';
    _stats = await _api.get('$base/${_boss ? 'overview' : 'dashboard'}', bearer: _token);
    final clients = await _api.getList('$base/customers', bearer: _token, query: {'q': _v('q')});
    _clients = clients.cast<Json>();
    if (_boss) {
      _resellers = (await _api.getList('$base/resellers', bearer: _token)).cast<Json>();
    }
    if (mounted) {
      setState(() {
        _loaded = true;
        _loadError = null;
      });
    }
  }

  Future<void> _loadWithState() async {
    setState(() => _loadError = null);
    final ok = await _run(_load);
    if (!ok && mounted && _token != null) {
      setState(() => _loadError = 'Impossible de charger vos données. Vérifiez votre connexion puis réessayez.');
    }
  }

  Future<void> _post(String path, Json body, String done) async {
    final ok = await _run(() async {
      await _api.post(path, bearer: _token, body: body);
    });
    if (!ok) return;
    _say(done);
    await _loadWithState();
  }

  Future<void> _login() async {
    final ok = await _run(() async {
      final json = await _api.post(
        '/v1/reseller/login',
        body: {'username': _v('user'), 'password': _c('password').text},
      );
      final token = json['token'] as String?;
      if (token == null || token.isEmpty) {
        throw const ZephyrApiException(
          statusCode: 500,
          code: 'bad_response',
          message: 'Réponse de connexion invalide.',
        );
      }
      _token = token;
      _boss = json['boss'] == true;
      _username = '${json['username'] ?? _v('user')}';
      _c('password').clear();
    });
    if (!ok || _token == null) return;
    await _loadWithState();
  }

  Future<void> _logout() async {
    final token = _token;
    setState(() {
      _token = null;
      _boss = false;
      _username = '';
      _loaded = false;
      _loadError = null;
      _stats = {};
      _clients = [];
      _resellers = [];
    });
    if (token != null && token.isNotEmpty) {
      try {
        await _api.post('/v1/logout', bearer: token, body: {});
      } catch (_) {
        // La session locale est déjà fermée ; l'échec réseau ne bloque pas la sortie.
      }
    }
  }

  void _openIphoneFile({String? clientName}) {
    final token = _token;
    if (token == null || token.isEmpty) {
      _say('Connectez-vous à votre compte vendeur pour générer un fichier iPhone.');
      return;
    }
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => IphoneFilePage(token: token, creatorName: _username, clientName: clientName ?? ''),
      ),
    );
  }

  Future<void> _openPanel() async {
    final token = _token;
    if (token == null || token.isEmpty) return;
    await Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => PanelPage(token: token)));
    if (mounted && _token != null) await _loadWithState();
  }

  Future<void> _create() async {
    final device = _v('device').toUpperCase();
    final name = _v('name');
    final go = double.tryParse(_v('go').replaceAll(',', '.'));
    final days = int.tryParse(_v('days'));
    if (device.isEmpty || name.isEmpty) {
      _say('Code appareil et nom du client sont obligatoires.');
      return;
    }
    if (go == null || go <= 0 || go > 1000) {
      _say('Quota invalide : entre 0 et 1000 Go.');
      return;
    }
    if (days == null || days < 1 || days > 3650) {
      _say('Durée invalide : entre 1 et 3650 jours.');
      return;
    }
    String? key;
    final ok = await _run(() async {
      final json = await _api.post(
        '/v1/reseller/customers',
        bearer: _token,
        body: {
          'deviceCode': device,
          'customerName': name,
          'planName': _v('plan').isEmpty
              ? 'Pack ${go.toStringAsFixed(go.truncateToDouble() == go ? 0 : 2)} Go · $days jours'
              : _v('plan'),
          'gigabytes': go,
          'days': days,
        },
      );
      key = '${json['activationKey'] ?? ''}';
    });
    if (!ok || key == null || key!.isEmpty) return;
    await _loadWithState();
    if (!mounted) return;
    final activationKey = key!;
    await showDialog<void>(
      context: context,
      builder: (d) => AlertDialog(
        title: const Text('Forfait créé'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Donnez cette clé au client pour activer son accès :'),
            const SizedBox(height: 8),
            SelectableText(activationKey, style: const TextStyle(fontWeight: FontWeight.w700)),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              Clipboard.setData(ClipboardData(text: activationKey));
              Navigator.pop(d);
            },
            child: const Text('Copier la clé'),
          ),
          TextButton(onPressed: () => Navigator.pop(d), child: const Text('Fermer')),
        ],
      ),
    );
  }

  Future<bool> _confirm(String title, {String? message, String confirmLabel = 'Confirmer'}) async =>
      await showDialog<bool>(
        context: context,
        builder: (d) => AlertDialog(
          title: Text(title),
          content: message == null ? null : Text(message),
          actions: [
            TextButton(onPressed: () => Navigator.pop(d, false), child: const Text('Annuler')),
            FilledButton(onPressed: () => Navigator.pop(d, true), child: Text(confirmLabel)),
          ],
        ),
      ) ??
      false;

  Future<void> _openWhatsAppSupport() async {
    final uri = Uri.tryParse(ZephyrConfig.supportWhatsApp);
    if (uri == null) return;
    try {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } catch (_) {
      _say('Impossible d’ouvrir WhatsApp sur ce téléphone.');
    }
  }

  Widget _field(String id, String label, {bool secret = false, TextInputType? type, String? hint}) => Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: secret
        ? ZPasswordField(controller: _c(id), labelText: label, hintText: hint)
        : TextField(
            controller: _c(id),
            autocorrect: false,
            keyboardType: type,
            decoration: InputDecoration(labelText: label, hintText: hint, border: const OutlineInputBorder()),
          ),
  );

  Widget _page(List<Widget> children) => RefreshIndicator(
    onRefresh: _loadWithState,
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

  Widget _emptyState(IconData icon, String title, String message) => sellerPanel(
    child: Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        children: [
          Icon(icon, size: 40, color: ZColors.accent2),
          const SizedBox(height: 12),
          Text(title, textAlign: TextAlign.center, style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 8),
          Text(
            message,
            textAlign: TextAlign.center,
            style: const TextStyle(color: ZColors.textSecondary),
          ),
        ],
      ),
    ),
  );

  Widget _stat(IconData icon, String label, String value) => sellerPanel(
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

  Widget _dashboard(Translations translations) {
    final roleLabel = _boss ? 'Super administrateur Zéphyr' : 'Revendeur Zéphyr';
    return _page([
      sellerPanel(
        child: ListTile(
          contentPadding: const EdgeInsets.all(16),
          leading: const ZLogoMark(size: 48),
          title: Text('Bonjour $_username'),
          subtitle: Text(roleLabel),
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
          if (!_boss) _stat(Icons.data_usage, 'Stock disponible', sellerGo(_stats['stockBytes'])),
          if (!_boss) _stat(Icons.inventory_2_outlined, 'Limite reçue', sellerGo(_stats['receivedBytes'])),
          if (_boss) _stat(Icons.storefront, 'Revendeurs actifs', '${_stats['resellers'] ?? 0}'),
          if (_boss)
            _stat(
              Icons.data_usage,
              'Go distribués',
              '${(_stats['gigabytesDistributed'] as num?)?.toStringAsFixed(1) ?? '0'} Go',
            ),
          _stat(Icons.people_alt_outlined, 'Clients Zéphyr', '${_stats['customers'] ?? 0}'),
          _stat(Icons.verified_outlined, 'Forfaits activés', '${_stats['activePlans'] ?? 0}'),
          if (_boss) _stat(Icons.phone_iphone, 'Forfaits iPhone', '${_stats['iphonePlans'] ?? 0}'),
        ],
      ),
      const SizedBox(height: 12),
      sellerPanel(
        child: ListTile(
          leading: const CircleAvatar(
            backgroundColor: ZColors.bg2,
            child: Icon(Icons.phone_iphone, color: ZColors.accent2),
          ),
          title: Text(translations.pages.zephyrIphoneFile.title),
          subtitle: Text(translations.pages.zephyrIphoneFile.entrySubtitle),
          trailing: const Icon(Icons.chevron_right),
          onTap: _busy ? null : () => _openIphoneFile(),
        ),
      ),
      sellerPanel(
        child: ListTile(
          leading: const CircleAvatar(
            backgroundColor: ZColors.bg2,
            child: Icon(Icons.manage_accounts, color: ZColors.accent2),
          ),
          title: Text(_boss ? 'Gestion des revendeurs et clients' : 'Mes clients sur le panel VPN'),
          subtitle: Text(_boss ? 'Limites, quotas et renouvellements côté X-Net.' : 'Voir vos clients côté panel VPN.'),
          trailing: const Icon(Icons.chevron_right),
          onTap: _busy ? null : _openPanel,
        ),
      ),
      if (!_boss) ...[
        const SizedBox(height: 12),
        sellerPanel(
          child: ListTile(
            leading: const CircleAvatar(
              backgroundColor: ZColors.bg2,
              child: Icon(Icons.chat_outlined, color: ZColors.accent2),
            ),
            title: const Text('Besoin d’une clé ou d’aide ?'),
            subtitle: const Text('Contactez le support officiel sur WhatsApp.'),
            trailing: const Icon(Icons.open_in_new),
            onTap: _busy ? null : _openWhatsAppSupport,
          ),
        ),
      ],
    ]);
  }

  Widget _clientList(Translations translations) => _page([
    TextField(
      controller: _c('q'),
      textInputAction: TextInputAction.search,
      onSubmitted: (_) => _loadWithState(),
      decoration: const InputDecoration(prefixIcon: Icon(Icons.search), labelText: 'Nom, code, forfait'),
    ),
    if (_clients.isEmpty)
      _emptyState(
        Icons.people_outline,
        'Aucun client pour le moment',
        _v('q').isEmpty
            ? 'Créez votre premier forfait avec le bouton ci-dessous, puis donnez la clé au client.'
            : 'Aucun résultat pour cette recherche. Essayez un autre nom, code ou forfait.',
      ),
    for (final p in _clients)
      sellerPanel(
        child: ExpansionTile(
          leading: CircleAvatar(
            backgroundColor: ZColors.bg2,
            child: Icon(p['platform'] == 'iphone' ? Icons.phone_iphone : Icons.phone_android, color: ZColors.accent2),
          ),
          title: Text(sellerFixText(p['customerName'])),
          subtitle: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '${sellerFixText(p['planName'])} · ${sellerStatusLabel(p['status'])}',
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 6),
              sellerGauge((p['usedBytes'] as num?) ?? 0, (p['quotaBytes'] as num?) ?? 0),
              const SizedBox(height: 4),
              Text(
                '${sellerGo(p['remainingBytes'])} restants sur ${sellerGo(p['quotaBytes'])}',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
          childrenPadding: const EdgeInsets.all(12),
          children: [
            Text(
              'Code appareil : ${p['deviceCode']}\n'
              'Clé : ${p['keyTail'] ?? '—'}\n'
              'Quota : ${sellerGo(p['quotaBytes'])}\n'
              'Expire : ${p['expiresAt'] ?? 'après activation'}',
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                TextButton(
                  onPressed: _busy
                      ? null
                      : () {
                          _c('device').text = '${p['deviceCode']}';
                          _c('name').text = sellerFixText(p['customerName']);
                          _newPlan();
                        },
                  child: const Text('Recharger ce client'),
                ),
                TextButton(
                  onPressed: _busy ? null : () => _openIphoneFile(clientName: sellerFixText(p['customerName'])),
                  child: Text(translations.pages.zephyrIphoneFile.title),
                ),
                TextButton(
                  onPressed: _busy
                      ? null
                      : () => _post('/v1/reseller/action', {
                          'id': p['id'],
                          'action': p['status'] == 'suspended' ? 'resume' : 'suspend',
                        }, p['status'] == 'suspended' ? 'Accès rétabli.' : 'Accès suspendu.'),
                  child: Text(p['status'] == 'suspended' ? 'Réactiver' : 'Suspendre'),
                ),
                TextButton(
                  onPressed: _busy
                      ? null
                      : () async {
                          final confirmed = await _confirm(
                            'Supprimer ce forfait ?',
                            message:
                                'Le forfait de ${sellerFixText(p['customerName'])} sera supprimé côté Zéphyr et X-Net. '
                                'Les Go non consommés vérifiés seront rendus à votre stock. Cette action est définitive.',
                            confirmLabel: 'Supprimer',
                          );
                          if (!confirmed) return;
                          await _post('/v1/reseller/action', {'id': p['id'], 'action': 'delete'}, 'Forfait supprimé.');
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
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('Nouveau forfait', style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 4),
            const Text(
              'Le client active ensuite sa clé sur son téléphone. La durée commence à l’activation.',
              style: TextStyle(color: ZColors.textSecondary),
            ),
            const SizedBox(height: 16),
            _field('device', 'Code appareil (ZP-XXXXXX)'),
            _field('name', 'Nom du client'),
            _field('plan', 'Nom du forfait (optionnel)'),
            Row(
              children: [
                Expanded(child: _field('go', 'Go', type: TextInputType.number)),
                const SizedBox(width: 12),
                Expanded(child: _field('days', 'Jours', type: TextInputType.number)),
              ],
            ),
            FilledButton(
              onPressed: _busy
                  ? null
                  : () {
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
    FilledButton.icon(
      onPressed: _busy
          ? null
          : () async {
              final ok = await _confirm('Nouveau revendeur', confirmLabel: 'Créer');
              if (!ok) return;
              if (!mounted) return;
              await _createResellerDialog();
            },
      icon: const Icon(Icons.person_add_outlined),
      label: const Text('Nouveau revendeur'),
    ),
    if (_resellers.isEmpty)
      _emptyState(
        Icons.storefront_outlined,
        'Aucun revendeur',
        'Créez votre premier compte revendeur avec le bouton ci-dessus.',
      ),
    for (final r in _resellers)
      sellerPanel(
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
              sellerGauge(
                ((r['receivedBytes'] as num?) ?? 0) - ((r['stockBytes'] as num?) ?? 0),
                (r['receivedBytes'] as num?) ?? 0,
              ),
              const SizedBox(height: 4),
              Text('${sellerGo(r['stockBytes'])} disponibles sur ${sellerGo(r['receivedBytes'])}'),
            ],
          ),
          trailing: const Icon(Icons.chevron_right),
          onTap: _busy ? null : () => _resellerSheet(r),
        ),
      ),
  ]);

  Future<void> _createResellerDialog() async {
    final user = TextEditingController();
    final password = TextEditingController();
    final stock = TextEditingController();
    try {
      final created = await showDialog<bool>(
        context: context,
        builder: (d) => AlertDialog(
          title: const Text('Nouveau revendeur'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: user,
                  autocorrect: false,
                  decoration: const InputDecoration(labelText: 'Identifiant'),
                ),
                const SizedBox(height: 12),
                ZPasswordField(controller: password, labelText: 'Mot de passe (12 caractères minimum)'),
                const SizedBox(height: 12),
                TextField(
                  controller: stock,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: 'Stock initial en Go'),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(d, false), child: const Text('Annuler')),
            FilledButton(onPressed: () => Navigator.pop(d, true), child: const Text('Créer')),
          ],
        ),
      );
      if (created != true) return;
      final username = user.text.trim();
      final pass = password.text;
      final gigabytes = double.tryParse(stock.text.trim().replaceAll(',', '.'));
      if (username.length < 3 || pass.length < 12 || gigabytes == null || gigabytes < 0 || gigabytes > 100000) {
        _say('Identifiant (3 caractères minimum), mot de passe de 12 caractères minimum et stock valide requis.');
        return;
      }
      await _post('/v1/admin/resellers', {
        'username': username,
        'password': pass,
        'gigabytes': gigabytes,
      }, 'Revendeur créé.');
    } finally {
      user.dispose();
      password.dispose();
      stock.dispose();
    }
  }

  void _resellerSheet(Json r) => showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    builder: (s) => SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Text('${r['username']}', style: Theme.of(context).textTheme.headlineSmall),
          ),
          ListTile(title: const Text('Limite totale'), trailing: Text(sellerGo(r['receivedBytes']))),
          ListTile(title: const Text('Disponible'), trailing: Text(sellerGo(r['stockBytes']))),
          ListTile(
            title: const Text('Utilisé ou vendu'),
            trailing: Text(sellerGo(((r['receivedBytes'] as num?) ?? 0) - ((r['stockBytes'] as num?) ?? 0))),
          ),
          ListTile(title: const Text('État'), trailing: Text(r['active'] == 1 ? 'Actif' : 'Suspendu')),
          ListTile(title: const Text('Créé le'), trailing: Text('${r['createdAt'] ?? '—'}')),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
            child: Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                OutlinedButton(
                  onPressed: _busy
                      ? null
                      : () {
                          Navigator.pop(s);
                          _allocateStock(r);
                        },
                  child: const Text('Attribuer du stock'),
                ),
                OutlinedButton(
                  onPressed: _busy
                      ? null
                      : () {
                          Navigator.pop(s);
                          _toggleReseller(r);
                        },
                  child: Text(r['active'] == 1 ? 'Suspendre le compte' : 'Réactiver le compte'),
                ),
              ],
            ),
          ),
        ],
      ),
    ),
  );

  Future<void> _allocateStock(Json r) async {
    final input = TextEditingController();
    try {
      final answer = await showDialog<String>(
        context: context,
        builder: (d) => AlertDialog(
          title: Text('Stock pour ${r['username']}'),
          content: TextField(
            controller: input,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(labelText: 'Quantité en Go'),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(d), child: const Text('Annuler')),
            FilledButton(onPressed: () => Navigator.pop(d, input.text.trim()), child: const Text('Attribuer')),
          ],
        ),
      );
      if (answer == null || answer.isEmpty) return;
      final gb = double.tryParse(answer.replaceAll(',', '.'));
      if (gb == null || gb <= 0 || gb > 100000) {
        _say('Quantité invalide : indiquez un nombre de Go positif.');
        return;
      }
      await _post('/v1/admin/stock', {'username': '${r['username']}', 'gigabytes': gb}, 'Stock attribué.');
    } finally {
      input.dispose();
    }
  }

  Future<void> _toggleReseller(Json r) async {
    final suspend = r['active'] == 1;
    final confirmed = await _confirm(
      suspend ? 'Suspendre ce revendeur ?' : 'Réactiver ce revendeur ?',
      message: suspend
          ? 'Les sessions de ${r['username']} seront fermées immédiatement.'
          : '${r['username']} pourra de nouveau se connecter à son espace.',
      confirmLabel: suspend ? 'Suspendre' : 'Réactiver',
    );
    if (!confirmed) return;
    await _post('/v1/admin/resellers/action', {
      'id': r['id'],
      'action': suspend ? 'suspend' : 'activate',
    }, suspend ? 'Revendeur suspendu.' : 'Revendeur réactivé.');
  }

  Widget _loginForm() => ZGradientBackground(
    child: Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(backgroundColor: Colors.transparent),
      body: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: ZephyrResponsive.maxContentWidth),
          child: ListView(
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
              const SizedBox(height: 12),
              const Text(
                'Revendeurs : gérez vos clients, votre stock et vos fichiers iPhone.\n'
                'Super administrateur : suivez les revendeurs et l’activité.',
                textAlign: TextAlign.center,
                style: TextStyle(color: ZColors.textSecondary),
              ),
              const SizedBox(height: 32),
              _field('user', 'Identifiant'),
              _field('password', 'Mot de passe', secret: true),
              FilledButton(onPressed: _busy ? null : _login, child: Text(_busy ? 'Connexion…' : 'Se connecter')),
              const SizedBox(height: 16),
              TextButton.icon(
                onPressed: _busy ? null : _openWhatsAppSupport,
                icon: const Icon(Icons.chat_outlined),
                label: const Text('Pas encore de compte ? Obtenir ma clé sur WhatsApp'),
              ),
            ],
          ),
        ),
      ),
    ),
  );

  Widget _loadingOrError() {
    if (_token == null) return _loginForm();
    if (_loadError != null) {
      return ZGradientBackground(
        child: Scaffold(
          backgroundColor: Colors.transparent,
          appBar: AppBar(backgroundColor: Colors.transparent, title: const Text('Espace vendeur')),
          body: Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.cloud_off_outlined, size: 48, color: ZColors.accent2),
                  const SizedBox(height: 16),
                  Text(_loadError!, textAlign: TextAlign.center),
                  const SizedBox(height: 16),
                  FilledButton(onPressed: _busy ? null : _loadWithState, child: const Text('Réessayer')),
                  TextButton(onPressed: _busy ? null : _logout, child: const Text('Se déconnecter')),
                ],
              ),
            ),
          ),
        ),
      );
    }
    return const ZGradientBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: Center(child: CircularProgressIndicator()),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_token == null || !_loaded) return _loadingOrError();
    final translations = ref.watch(translationsProvider).requireValue;
    final tabs = <(String, Widget Function())>[
      ('Accueil', () => _dashboard(translations)),
      ('Clients', () => _clientList(translations)),
      if (_boss) ('Revendeurs', _resellerList),
    ];
    return DefaultTabController(
      key: ValueKey(_boss),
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
                  Flexible(child: Text(_boss ? 'Zéphyr Admin' : 'Zéphyr Vente', overflow: TextOverflow.ellipsis)),
                ],
              ),
              actions: [
                IconButton(
                  tooltip: _boss ? 'Gestion des revendeurs et clients' : 'Mes clients sur le panel VPN',
                  icon: const Icon(Icons.manage_accounts),
                  onPressed: _busy ? null : _openPanel,
                ),
                IconButton(
                  tooltip: 'Actualiser',
                  icon: const Icon(Icons.refresh),
                  onPressed: _busy ? null : _loadWithState,
                ),
                IconButton(
                  tooltip: 'Se déconnecter',
                  icon: const Icon(Icons.logout),
                  onPressed: _busy ? null : _logout,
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
