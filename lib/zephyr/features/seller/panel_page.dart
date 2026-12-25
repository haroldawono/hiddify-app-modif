import 'package:hiddify/zephyr/core/zephyr_theme.dart';
import 'package:hiddify/zephyr/data/activation_service_providers.dart';
import 'package:hiddify/zephyr/data/zephyr_api_client.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:material_ui/material_ui.dart';

typedef Row_ = Map<String, dynamic>;

String _go(Object? v) => '${(((v as num?) ?? 0) / 1073741824).toStringAsFixed(2)} Go';

/// Revendeurs et clients du panel. [reseller] non nul : fiche d'un revendeur.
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

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final d = await ref.read(zephyrApiClientProvider).get('/v1/panel/data', bearer: widget.token);
      if (mounted)
        setState(() {
          _data = d;
          _error = null;
        });
    } catch (e) {
      if (mounted) setState(() => _error = e is ZephyrApiException ? e.message : '$e');
    }
  }

  Future<void> _send(String path, Row_ body) async {
    try {
      await ref.read(zephyrApiClientProvider).post(path, bearer: widget.token, body: body);
      await _load();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e is ZephyrApiException ? e.message : '$e')));
    }
  }

  /// Confirmation, avec saisie des Go si [askGo].
  Future<String?> _ask(String title, {bool askGo = false}) {
    final input = TextEditingController();
    return showDialog<String>(
      context: context,
      builder: (d) => AlertDialog(
        title: Text(title),
        content: askGo
            ? TextField(
                controller: input,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'Nouvelle limite en Go'),
              )
            : null,
        actions: [
          TextButton(onPressed: () => Navigator.pop(d), child: const Text('Annuler')),
          FilledButton(onPressed: () => Navigator.pop(d, input.text.trim()), child: const Text('Confirmer')),
        ],
      ),
    );
  }

  Future<void> _act(String path, Row_ target, String action, String label) async {
    final needsGo = action == 'limit' || action == 'quota';
    final answer = await _ask('$label : ${target['name']} ?', askGo: needsGo);
    if (answer == null) return;
    await _send(path, {
      'id': target['id'],
      'inbound': target['inbound'],
      'action': action,
      if (needsGo) 'gigabytes': answer.replaceAll(',', '.'),
    });
  }

  Widget _menu(String path, Row_ target, Map<String, String> actions) => PopupMenuButton<String>(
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
  }) {
    final total = (r[limitKey] as num?) ?? 0;
    final used = (r['used'] as num?) ?? 0;
    return Card(
      color: ZColors.bg1,
      child: ListTile(
        onTap: onTap,
        title: Text(title),
        trailing: trailing,
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 6),
            LinearProgressIndicator(value: total > 0 ? (used / total).clamp(0, 1).toDouble() : 0, minHeight: 6),
            const SizedBox(height: 6),
            Text('${_go(used)} sur ${total > 0 ? _go(total) : 'illimité'} · $detail'),
          ],
        ),
      ),
    );
  }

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
      appBar: AppBar(title: Text(widget.reseller ?? (boss ? 'Gestion des revendeurs' : 'Mes clients'))),
      body: data == null
          ? Center(child: _error == null ? const CircularProgressIndicator() : Text(_error!))
          : RefreshIndicator(
              onRefresh: _load,
              child: ListView(
                padding: const EdgeInsets.all(12),
                children: [
                  if (widget.reseller == null && boss) ...[
                    Text('Revendeurs (${resellers.length})', style: Theme.of(context).textTheme.titleLarge),
                    for (final r in resellers)
                      _card(
                        r,
                        title: '${r['name']}${r['active'] == true ? '' : ' (inactif)'}',
                        limitKey: 'limit',
                        detail: '${r['clients']} client(s)',
                        onTap: () => Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => PanelPage(token: widget.token, reseller: '${r['name']}'),
                          ),
                        ),
                        trailing: _menu('/v1/panel/reseller', r, const {
                          'limit': 'Augmenter ou diminuer la limite',
                          'delete': 'Supprimer le revendeur',
                        }),
                      ),
                    const SizedBox(height: 16),
                  ],
                  Text('Clients (${clients.length})', style: Theme.of(context).textTheme.titleLarge),
                  for (final c in clients)
                    _card(
                      c,
                      title: '${c['name']}',
                      limitKey: 'quota',
                      detail:
                          '${c['status']} · expire ${'${c['expires'] ?? 'jamais'}'.split('T').first}'
                          '${boss && '${c['owner']}'.isNotEmpty ? ' · ${c['owner']}' : ''}',
                      trailing: _menu('/v1/panel/client', c, {
                        if (boss) 'quota': 'Modifier le quota',
                        'toggle': 'Suspendre ou réactiver',
                        'renew': 'Renouveler 30 jours',
                        'delete': 'Supprimer',
                      }),
                    ),
                  if (boss && (data['clientFields'] as List).isNotEmpty)
                    Text(
                      'Champs : ${(data['clientFields'] as List).join(', ')}',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                ],
              ),
            ),
    );
  }
}
