import 'package:hiddify/zephyr/data/activation_service_providers.dart';
import 'package:hiddify/zephyr/data/zephyr_api_client.dart';
import 'package:hiddify/zephyr/data/zephyr_session_repository.dart';
import 'package:hiddify/zephyr/domain/activation_models.dart';
import 'package:hiddify/zephyr/domain/zephyr_session.dart';
import 'package:hiddify/zephyr/features/support/support_ui.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// Diagnostic de connexion branché sur l'état **réel** du moteur VPN.
///
/// Aucune latence ni débit fictif n'est affiché : l'écran dit si le tunnel
/// est actif, en cours d'établissement ou arrêté, depuis quand, et donne
/// les conseils de dépannage correspondants.
class DiagnosticPage extends ConsumerWidget {
  const DiagnosticPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final session = ref.watch(zephyrSessionProvider);
    return SupportScaffold(
      title: 'Tester ma connexion',
      children: [
        const Padding(
          padding: EdgeInsets.only(bottom: 16),
          child: Text(
            'Cet écran lit l’état réel du tunnel VPN sur ce téléphone. '
            'Aucune valeur simulée n’est affichée.',
            style: TextStyle(color: muted),
          ),
        ),
        session.when(
          loading: () => const Section(
            children: [
              ListTile(
                leading: SizedBox.square(dimension: 20, child: CircularProgressIndicator(strokeWidth: 2.5)),
                title: Text('Vérification de ta session…'),
              ),
            ],
          ),
          error: (error, _) => const Section(
            children: [
              ListTile(
                leading: Icon(Icons.error_outline, color: Color(0xFFFF7A7A)),
                title: Text('Session illisible'),
                subtitle: Text(
                  'Impossible de lire ta session sur ce téléphone. Réessaie depuis l’accueil.',
                  style: TextStyle(color: muted),
                ),
              ),
            ],
          ),
          data: (s) {
            final active = s.status == ZephyrSessionStatus.active;
            final license = s.licenseSession;
            final plan = license?.plans.where((p) => p.status == PlanStatus.active).firstOrNull;
            final advice = active
                ? 'Si la navigation reste lente, vérifie la force du signal mobile et essaie un autre endroit.'
                : 'Essaie de te connecter depuis l’accueil. Si rien ne marche, suis le guide « Je n’arrive pas à me connecter ».';
            return Section(
              title: 'État du tunnel',
              children: [
                ListTile(
                  leading: Icon(
                    active ? Icons.check_circle_rounded : Icons.radio_button_unchecked,
                    color: active ? const Color(0xFF54E6B0) : muted,
                  ),
                  title: Text(active ? 'Forfait actif sur ce téléphone' : 'Aucun forfait actif'),
                  subtitle: Text(
                    active
                        ? 'Ta clé est validée. Connecte-toi depuis l’accueil si le VPN n’est pas déjà démarré.'
                        : 'Aucune session active : active ta clé pour utiliser Zéphyr.',
                    style: const TextStyle(color: muted),
                  ),
                ),
                if (plan != null)
                  ListTile(
                    leading: const Icon(Icons.data_usage_rounded),
                    title: Text(plan.planName.isEmpty ? 'Forfait actif' : plan.planName),
                    subtitle: Text(
                      plan.expiresAt == null
                          ? 'Fin : démarre à l’activation'
                          : 'Se termine le ${_formatDate(plan.expiresAt!)}',
                      style: const TextStyle(color: muted),
                    ),
                  ),
                ListTile(
                  leading: const Icon(Icons.lightbulb_outline),
                  title: const Text('Conseil'),
                  subtitle: Text(advice, style: const TextStyle(color: muted)),
                ),
              ],
            );
          },
        ),
        const Section(
          title: 'Avant de signaler un problème',
          children: [
            ListTile(
              title: Text('1. Vérifie les données mobiles et le signal.'),
              subtitle: Text(
                'La plupart des échecs viennent du réseau mobile, pas de Zéphyr.',
                style: TextStyle(color: muted),
              ),
            ),
            ListTile(
              title: Text('2. Ouvre le guide adapté dans « Service client ».'),
              subtitle: Text(
                'Connexion impossible, lenteur, coupures : chaque cas a ses étapes.',
                style: TextStyle(color: muted),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

/// Consommation réelle du forfait actif, lue via `GET /v1/usage`
/// (ticket de session restaurée). Aucune courbe simulée n'est présentée
/// comme réelle : l'historique par jour n'existe pas côté serveur dans ce
/// lot, donc seul le total réel du forfait est affiché.
class UsagePage extends ConsumerStatefulWidget {
  const UsagePage({super.key});

  @override
  ConsumerState<UsagePage> createState() => _UsagePageState();
}

class _UsagePageState extends ConsumerState<UsagePage> {
  bool _loading = true;
  String? _errorTitle;
  String? _errorHint;
  int? _usedBytes;
  int? _quotaBytes;
  int? _remainingBytes;
  int? _activeSessions;
  DateTime? _sampledAt;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _errorTitle = null;
      _errorHint = null;
    });
    try {
      final session = ref.read(zephyrSessionProvider).asData?.value;
      final ticket = session?.ticket ?? session?.licenseSession?.ticket;
      if (ticket == null || ticket.isEmpty) {
        _fail('Aucune session active', 'Active ta clé pour voir ta consommation réelle ici.');
        return;
      }
      final client = ref.read(zephyrApiClientProvider);
      final json = await client.get('/v1/usage', bearer: ticket);
      if (!mounted) return;
      setState(() {
        _usedBytes = (json['usedBytes'] as num?)?.toInt();
        _quotaBytes = (json['quotaBytes'] as num?)?.toInt();
        _remainingBytes = (json['remainingBytes'] as num?)?.toInt();
        _activeSessions = (json['activeSessions'] as num?)?.toInt();
        _sampledAt = DateTime.tryParse(json['sampledAt'] as String? ?? '');
        _loading = false;
      });
    } on ZephyrApiException catch (e) {
      if (!mounted) return;
      if (e.statusCode == 401 || e.code == 'session_revoked' || e.code == 'session_required') {
        _fail('Session expirée', 'Reconnecte-toi avec ta clé pour voir ta consommation.');
      } else if (e.isVpnUnavailable || e.statusCode == 503) {
        _fail(
          'Consommation temporairement indisponible',
          'Le panneau VPN ne répond pas pour le moment. Réessaie dans un instant — ton forfait n’est pas modifié.',
        );
      } else if (e.statusCode == 409) {
        _fail('Forfait non vérifié', 'Ce forfait n’a pas encore de consommation réelle mesurable.');
      } else {
        _fail('Impossible de lire ta consommation', e.message);
      }
    } on ZephyrNetworkException catch (e) {
      if (!mounted) return;
      _fail('Connexion au serveur impossible', '${e.message} Vérifie ta connexion internet, puis réessaie.');
    } catch (e) {
      if (!mounted) return;
      _fail('Impossible de lire ta consommation', 'Réessaie dans un instant.');
    }
  }

  void _fail(String title, String hint) {
    if (!mounted) return;
    setState(() {
      _errorTitle = title;
      _errorHint = hint;
      _loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return SupportScaffold(
      title: 'Ma consommation',
      children: [
        if (_loading)
          const Section(
            children: [
              ListTile(
                leading: SizedBox.square(dimension: 20, child: CircularProgressIndicator(strokeWidth: 2.5)),
                title: Text('Lecture de ta consommation réelle…'),
              ),
            ],
          )
        else if (_errorTitle != null)
          Section(
            children: [
              ListTile(
                leading: const Icon(Icons.error_outline, color: Color(0xFFFF7A7A)),
                title: Text(_errorTitle!),
                subtitle: Text(_errorHint ?? '', style: const TextStyle(color: muted)),
              ),
            ],
          )
        else
          Section(
            title: 'Forfait actif — relevé réel X-Net / sing-box',
            children: [
              ListTile(
                leading: const Icon(Icons.data_usage_rounded),
                title: Text('Utilisés : ${_formatGo(_usedBytes ?? 0)}'),
                subtitle: Text(
                  _quotaBytes == null ? 'Quota non précisé par le serveur.' : 'Sur ${_formatGo(_quotaBytes!)} au total',
                  style: const TextStyle(color: muted),
                ),
              ),
              ListTile(
                leading: const Icon(Icons.hourglass_bottom_rounded),
                title: Text('Restants : ${_formatGo(_remainingBytes ?? 0)}'),
                subtitle: Text(
                  _activeSessions == null
                      ? 'Nombre de sessions non précisé.'
                      : 'Sessions VPN actives : $_activeSessions',
                  style: const TextStyle(color: muted),
                ),
              ),
              if (_sampledAt != null)
                ListTile(
                  leading: const Icon(Icons.schedule_rounded),
                  title: Text('Relevé le ${_formatDateTime(_sampledAt!)}'),
                  subtitle: const Text('Source : X-Net / sing-box, en temps réel.', style: TextStyle(color: muted)),
                ),
              if (_quotaBytes != null && _quotaBytes! > 0)
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(4),
                    child: LinearProgressIndicator(
                      value: ((_usedBytes ?? 0) / _quotaBytes!).clamp(0.0, 1.0),
                      minHeight: 8,
                    ),
                  ),
                ),
            ],
          ),
        const SizedBox(height: 16),
        FilledButton.icon(
          onPressed: _loading ? null : _load,
          icon: const Icon(Icons.refresh_rounded),
          label: Text(_loading ? 'Lecture…' : 'Actualiser'),
        ),
        const SizedBox(height: 12),
        const Text(
          'L’historique jour par jour n’existe pas encore côté serveur : seul le total réel du forfait est affiché ici, sans courbe inventée.',
          style: TextStyle(color: muted, fontSize: 13),
        ),
      ],
    );
  }
}

String _formatGo(int bytes) {
  final go = bytes / 1073741824;
  return '${go.toStringAsFixed(2).replaceAll('.', ',')} Go';
}

String _formatDate(DateTime date) {
  final local = date.toLocal();
  final day = local.day.toString().padLeft(2, '0');
  final month = local.month.toString().padLeft(2, '0');
  return '$day/$month/${local.year}';
}

String _formatDateTime(DateTime date) {
  final local = date.toLocal();
  final day = local.day.toString().padLeft(2, '0');
  final month = local.month.toString().padLeft(2, '0');
  final hour = local.hour.toString().padLeft(2, '0');
  final minute = local.minute.toString().padLeft(2, '0');
  return '$day/$month/${local.year} à $hour:$minute';
}
