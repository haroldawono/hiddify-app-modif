import 'package:dio/dio.dart';
import 'package:hiddify/features/stats/notifier/stats_notifier.dart';
import 'package:hiddify/zephyr/core/zephyr_config.dart';
import 'package:hiddify/zephyr/core/zephyr_theme.dart';
import 'package:hiddify/zephyr/features/support/support_ui.dart';
import 'package:hiddify/zephyr/widgets/z_glass_card.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:material_ui/material_ui.dart';

class DiagnosticPage extends StatefulWidget {
  const DiagnosticPage({super.key});
  @override
  State<DiagnosticPage> createState() => _DiagnosticPageState();
}

class _DiagnosticPageState extends State<DiagnosticPage> {
  final Dio _dio = Dio(BaseOptions(connectTimeout: const Duration(seconds: 5), receiveTimeout: const Duration(seconds: 5)));
  bool running = false;
  int? latencyMs;
  String? result;

  Future<void> start() async {
    if (running) return;
    setState(() { running = true; latencyMs = null; result = null; });
    final watch = Stopwatch()..start();
    try {
      final response = await _dio.get<dynamic>(
        '${ZephyrConfig.apiBaseUrl}/health',
        options: Options(responseType: ResponseType.json),
      );
      watch.stop();
      if (response.statusCode == 200) {
        setState(() { latencyMs = watch.elapsedMilliseconds; result = 'Le serveur Zéphyr répond. Ce test mesure le temps de réponse de l’API, pas le débit du tunnel VPN.'; });
      } else {
        setState(() => result = 'Le serveur a répondu avec un état inattendu.');
      }
    } catch (_) {
      watch.stop();
      setState(() => result = 'Le serveur Zéphyr est injoignable depuis ce téléphone. Vérifie ta connexion internet.');
    } finally {
      if (mounted) setState(() => running = false);
    }
  }

  @override
  void dispose() { _dio.close(); super.dispose(); }

  @override
  Widget build(BuildContext context) => SupportScaffold(title: 'Tester ma connexion', children: [
    const ZGlassCard(child: Text('Le test vérifie réellement la disponibilité de l’API Zéphyr. Il ne prétend pas mesurer le débit du tunnel VPN.', style: TextStyle(color: muted))),
    const SizedBox(height: 16),
    if (latencyMs != null || result != null)
      Section(title: 'RÉSULTAT', children: [
        if (latencyMs != null) ListTile(title: const Text('Temps de réponse API'), trailing: Text('$latencyMs ms')),
        ListTile(title: const Text('État du service'), subtitle: Text(result ?? '')),
      ]),
    FilledButton.icon(onPressed: running ? null : start, icon: const Icon(Icons.network_check), label: Text(running ? 'Vérification…' : 'Tester le serveur')),
  ]);
}

class UsagePage extends ConsumerWidget {
  const UsagePage({super.key});

  String _format(int bytes) {
    const units = ['o', 'Ko', 'Mo', 'Go', 'To'];
    var value = bytes.toDouble();
    var index = 0;
    while (value >= 1024 && index < units.length - 1) { value /= 1024; index++; }
    return '${value.toStringAsFixed(index < 2 ? 0 : 1).replaceAll('.', ',')} ${units[index]}';
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final stats = ref.watch(statsNotifierProvider);
    final current = stats.asData?.value;
    final received = current?.downlinkTotal.toInt() ?? 0;
    final sent = current?.uplinkTotal.toInt() ?? 0;
    return SupportScaffold(title: 'Ma consommation', children: [
      Section(title: 'SESSION VPN EN COURS', children: [
        ListTile(leading: const Icon(Icons.south_rounded), title: const Text('Données reçues'), trailing: Text(_format(received))),
        ListTile(leading: const Icon(Icons.north_rounded), title: const Text('Données envoyées'), trailing: Text(_format(sent))),
        ListTile(leading: const Icon(Icons.data_usage_rounded), title: const Text('Total de la session'), trailing: Text(_format(received + sent))),
      ]),
      const ZGlassCard(child: Text('L’historique par jour et la consommation par application ne sont pas encore fournis par le serveur. Aucun chiffre fictif n’est affiché ici.', style: TextStyle(color: muted, height: 1.45))),
      if (stats.hasError) const ZGlassCard(child: Text('Les statistiques du tunnel ne sont pas disponibles pour le moment.', style: TextStyle(color: ZColors.warning))),
    ]);
  }
}
