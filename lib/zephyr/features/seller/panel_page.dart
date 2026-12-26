import 'package:hiddify/zephyr/core/zephyr_responsive.dart';
import 'package:hiddify/zephyr/core/zephyr_theme.dart';
import 'package:hiddify/zephyr/data/activation_service_providers.dart';
import 'package:hiddify/zephyr/data/zephyr_api_client.dart';
import 'package:hiddify/zephyr/features/seller/seller_page.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:material_ui/material_ui.dart';

typedef Row_ = Map<String, dynamic>;

/// Revendeurs et clients du panel, via l'API Zéphyr.
/// [reseller] non nul : fiche des clients d'un revendeur (super admin uniquement).
class PanelPage extends ConsumerStatefulWidget {
  const PanelPage({super.key, required this.token, this.reseller});
  final String token;
  final String? reseller;

  @override
  ConsumerState<PanelPage> createState() => _PanelPageState();
}

class _PanelPageState extends ConsumerState<PanelPage> {
  Row_? _data;
  String? _error;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  void _say(String text) {
    if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(sellerFixText(text))));
  }

  Future<void> _load() async {
    if (_busy) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final d = await ref.read(zephyrApiClientProvider).get('/v1/panel/data', bearer: widget.token);
      if (mounted) setState(() => _data = d);
    } on ZephyrApiException catch (e) {
      if (mounted) {
        setState(() => _error = e.isAuthError ? 'Votre session a expiré. Retournez à l’espace vendeur et reconnectez-vous.' : e.message);
      }
    } on ZephyrNetworkException catch (e) {
      if (mounted) setState(() => _error = e.message);
    } catch (_) {
      if (mounted) setState(() => _error = 'Réponse inattendue du serveur. Réessayez dans un instant.');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _send(String path, Row_ body, String done) async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      await ref.read(zephyrApiClientProvider).post(path, bearer: widget.token, body: body);
      _say(done);
      await _load();
    } on ZephyrApiException catch (e) {
      _say(e.isAuthError ? 'Votre session a expiré. Reconnectez-vous puis réessayez.' : e.message);
    } on ZephyrNetworkException catch (e) {
      _say(e.message);
    } catch (_) {
      _say('Réponse inattendue du serveur. Réessayez dans un instant.');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  /// Confirmation, avec saisie des Go si [askGo]. Renvoie null si annulé.
  Future<String?> _ask(String title, {String? message, bool askGo = false}) {
    final input = TextEditingController();
    return showDialog<String>(
      context: context,
      builder: (d) => AlertDialog(
        title: Text(title),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (message != null) Text(message),
            if (askGo) ...[
              if (message != null) const SizedBox(height: 12),
              TextField(
                controller: input,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'Nouvelle valeur en Go'),
              ),
            ],
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(d), child: const Text('Annuler')),
          FilledButton(onPressed: () => Navigator.pop(d, input.text.trim()), child: const Text('Confirmer')),
        ],
      ),
    );
  }

  Future<void> _act(String path, Row_ target, String action, String label) async {
    final needsGo = action == 'limit' || action == 'quota';
    final name = '${target['name'] ?? 'cet élément'}';
    final messages = <String, String>{
      'limit': 'Nouvelle limite totale pour $name (en Go). Le stock déjà vendu reste inchangé.',
      'quota': 'Nouveau quota pour le client $name (en Go).',
      'toggle': 'L’accès de $name sera suspendu ou réactivé.',
      'renew': 'L’accès de $name sera prolongé de 30 jours, sans réinitialiser sa consommation.',
      'delete': 'Supprimer définitivement $name ? Cette action est irréversible.',
    };
    final answer = await _ask('$label : $name ?', message: messages[action], askGo: needsGo);
    if (answer == null) return;
    if (needsGo) {
      final gb = double.tryParse(answer.replaceAll(',', '.'));
      if (gb == null || gb <= 0) {
        _say('Indiquez un nombre de Go supérieur à 0.');
        return;
      }
    }
    await _send(path, {
      'id': target['id'],
      'inbound': target['inbound'],
      'action': action,
      if (needsGo) 'gigabytes': answer.replaceAll(',', '.'),
    }, '$label appliqué à $name.');
  }

  Widget _menu(String path, Row_ target, Map<String, String> actions) => PopupMenuButton<String>(
    enabled: !_busy,
    onSelected: (a) => _act(path, target, a, actions[a]!),
    itemBuilder: (_) => [for (final a in actions.entries) PopupMenuItem(value: a.key, child: Text(a.value))],
  );

  Widget _card(
    Row_ r, {
    required String title,
    required String limitKey,
    required String detail,
    Widget? trailing,
    VoidCallback? onTap,
    String? creator,
  }) {
    final total = (r[limitKey] as num?) ?? 0;
    final used = (r['used'] as num?) ?? 0;
    final unlimited = total <= 0 || r['unlimited'] == true;
    return sellerPanel(
      child: ListTile(
        onTap: _busy ? null : onTap,
        title: Text(sellerFixText(title)),
        trailing: trailing,
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (creator != null && creator.isNotEmpty)
              Text(
                'Créateur : ${sellerFixText(creator)}',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(color: ZColors.textSecondary, fontSize: 12),
              ),
            const SizedBox(height: 6),
            sellerQuotaBar(used, total, unlimited: unlimited),
            const SizedBox(height: 6),
            Text(detail, maxLines: 2, overflow: TextOverflow.ellipsis),
          ],
        ),
      ),
    );
  }

  Widget _sectionTitle(String text) => Padding(
    padding: const EdgeInsets.only(top: 20, bottom: 4),
    child: Text(text, style: Theme.of(context).textTheme.titleLarge),
  );

  Widget _emptyBox(String text) => sellerPanel(
    child: Padding(
      padding: const EdgeInsets.all(20),
      child: Text(text, textAlign: TextAlign.center, style: const TextStyle(color: ZColors.textSecondary)),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final data = _data;
    final boss = data?['boss'] == true;
    final resellers = (data?['resellers'] as List?)?.cast<Row_>() ?? [];
    final clients = ((data?['clients'] as List?)?.cast<Row_>() ?? [])
        .where((c) => widget.reseller == null || c['owner'] == widget.reseller)
        .toList();
    return Scaffold(
      backgroundColor: ZColors.bg0,
      appBar: AppBar(
        title: Text(widget.reseller ?? (boss ? 'Gestion des revendeurs' : 'Mes clients')),
        actions: [
          IconButton(tooltip: 'Actualiser', icon: const Icon(Icons.refresh), onPressed: _busy ? null : _load),
        ],
      ),
      body: Column(
        children: [
          if (_busy) const LinearProgressIndicator(),
          Expanded(
            child: data == null
                ? Center(
                    child: _error == null
                        ? const CircularProgressIndicator()
                        : Padding(
                            padding: const EdgeInsets.all(24),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(Icons.cloud_off_outlined, size: 48, color: ZColors.accent2),
                                const SizedBox(height: 16),
                                Text(_error!, textAlign: TextAlign.center),
                                const SizedBox(height: 16),
                                FilledButton(onPressed: _busy ? null : _load, child: const Text('Réessayer')),
                              ],
                            ),
                          ),
                  )
                : RefreshIndicator(
                    onRefresh: _load,
                    child: Align(
                      alignment: Alignment.topCenter,
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: ZephyrResponsive.maxContentWidth),
                        child: ListView(
                          padding: EdgeInsets.fromLTRB(
                            ZephyrResponsive.horizontalPadding(context),
                            8,
                            ZephyrResponsive.horizontalPadding(context),
                            32,
                          ),
                          children: [
                            if (widget.reseller == null && boss) ...[
                              _sectionTitle('Comptes panel (${resellers.length})'),
                              if (resellers.isEmpty) _emptyBox('Aucun compte panel pour le moment.'),
                              for (final r in resellers)
                                _card(
                                  r,
                                  title: '${r['name']}${r['active'] == true ? '' : ' · Suspendu'}',
                                  limitKey: 'limit',
                                  creator: '${r['creator'] ?? r['owner'] ?? ''}',
                                  detail:
                                      '${sellerFixText(r['role'] ?? '')} · ${r['clients'] ?? 0} client(s) · ${r['active'] == true ? 'Actif' : 'Suspendu'}',
                                  onTap: () => Navigator.of(context).push(
                                    MaterialPageRoute<void>(
                                      builder: (_) => PanelPage(token: widget.token, reseller: '${r['name']}'),
                                    ),
                                  ),
                                  trailing: _menu('/v1/panel/reseller', r, const {
                                    'limit': 'Modifier la limite totale',
                                    'delete': 'Supprimer le revendeur',
                                  }),
                                ),
                            ],
                            _sectionTitle('Clients (${clients.length})'),
                            if (clients.isEmpty)
                              _emptyBox(
                                widget.reseller == null
                                    ? 'Aucun client rattaché pour le moment.'
                                    : 'Aucun client pour ${widget.reseller}.',
                              ),
                            for (final c in clients)
                              _card(
                                c,
                                title: '${c['name']}',
                                limitKey: 'quota',
                                creator: '${c['creator'] ?? c['createdBy'] ?? c['owner'] ?? ''}',
                                detail:
                                    '${sellerFixText(c['status'] ?? '')} · Expiration : ${'${c['expires'] ?? '—'}'.split('T').first}'
                                    '${boss && '${c['owner'] ?? c['creator'] ?? ''}'.isNotEmpty ? ' · Créateur : ${c['creator'] ?? c['owner']}' : ''}',
                                trailing: _menu('/v1/panel/client', c, {
                                  if (boss) 'quota': 'Modifier le quota',
                                  'toggle': 'Suspendre ou réactiver',
                                  'renew': 'Renouveler 30 jours',
                                  'delete': 'Supprimer',
                                }),
                              ),
                            const SizedBox(height: 16),
                            const Text(
                              'Données synchronisées depuis le panel. '
                              'Un quota illimité signifie qu’aucune limite n’est définie.',
                              style: TextStyle(color: ZColors.textSecondary),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}
