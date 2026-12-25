import 'dart:async';
import 'package:hiddify/zephyr/data/support_data.dart';
import 'package:hiddify/zephyr/features/support/support_ui.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

class DiagnosticPage extends StatefulWidget {
  const DiagnosticPage({super.key});
  @override
  State<DiagnosticPage> createState() => _DiagnosticPageState();
}

class _DiagnosticPageState extends State<DiagnosticPage> {
  Timer? timer;
  int seconds = 0;
  bool done = false;

  void start() {
    timer?.cancel();
    setState(() {
      seconds = 0;
      done = false;
    });
    timer = Timer.periodic(const Duration(seconds: 1), (t) {
      setState(() => done = ++seconds >= 10);
      if (done) t.cancel();
    });
  }

  @override
  void dispose() {
    timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    const latency = 310, speed = 2.4; // Mesures simulées.
    final running = timer?.isActive ?? false;
    return SupportScaffold(
      title: 'Tester ma connexion',
      children: [
        const Padding(
          padding: EdgeInsets.only(bottom: 16),
          child: Text('Démonstration : les valeurs sont simulées.', style: TextStyle(color: muted)),
        ),
        if (running) LinearProgressIndicator(value: seconds / 10),
        if (done)
          Section(
            children: [
              ListTile(
                title: const Text('Latence'),
                trailing: const Text('$latency ms'),
                subtitle: Text(latencyAdvice(latency) ?? 'Correcte.', maxLines: 2, overflow: TextOverflow.ellipsis),
              ),
              ListTile(
                title: const Text('Débit'),
                trailing: const Text('$speed Mbit/s'),
                subtitle: Text(speedVerdict(speed), maxLines: 2, overflow: TextOverflow.ellipsis),
              ),
              const ListTile(title: Text('Serveur'), trailing: Text('Joignable')),
            ],
          ),
        const SizedBox(height: 16),
        FilledButton(onPressed: running ? null : start, child: Text(running ? 'Mesure en cours…' : 'Lancer le test')),
      ],
    );
  }
}

class UsagePage extends StatefulWidget {
  const UsagePage({super.key});
  @override
  State<UsagePage> createState() => _UsagePageState();
}

class _UsagePageState extends State<UsagePage> {
  static const key = 'zephyr_data_saver';
  static const days = [0.4, 0.9, 0.6, 1.3, 0.2, 0.8, 1.1]; // Go, simulés : du plus ancien à aujourd'hui.
  bool saver = false, byApp = false;

  @override
  void initState() {
    super.initState();
    SharedPreferences.getInstance().then((p) {
      if (mounted) setState(() => saver = p.getBool(key) ?? false);
    });
  }

  @override
  Widget build(BuildContext context) {
    final max = days.reduce((a, b) => a > b ? a : b);
    return SupportScaffold(
      title: 'Ma consommation',
      children: [
        LayoutBuilder(
          builder: (context, constraints) => SizedBox(
            width: constraints.maxWidth,
            child: SegmentedButton<bool>(
              segments: const [
                ButtonSegment(value: false, label: Text('Par jour', maxLines: 1, overflow: TextOverflow.ellipsis)),
                ButtonSegment(
                  value: true,
                  label: Text('Par application', maxLines: 1, overflow: TextOverflow.ellipsis),
                ),
              ],
              selected: {byApp},
              onSelectionChanged: (s) => setState(() => byApp = s.first),
            ),
          ),
        ),
        const SizedBox(height: 16),
        if (byApp)
          const Section(
            children: [
              ListTile(
                contentPadding: EdgeInsets.all(16),
                leading: Icon(Icons.apps),
                title: Text('Bientôt disponible'),
                subtitle: Text(
                  "Il faudra autoriser « Accès aux données d'utilisation » pour voir quelles applis consomment le plus.",
                ),
              ),
            ],
          )
        else
          Section(
            title: '7 derniers jours (simulé)',
            children: [
              for (final (i, gb) in days.indexed)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                  child: Row(
                    children: [
                      SizedBox(
                        width: 44,
                        child: Text(i == 6 ? 'Auj.' : 'J-${6 - i}', style: const TextStyle(color: muted)),
                      ),
                      Expanded(
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(4),
                          child: LinearProgressIndicator(value: gb / max, minHeight: 8),
                        ),
                      ),
                      SizedBox(
                        width: 60,
                        child: Text('${gb.toStringAsFixed(1).replaceAll(".", ",")} Go', textAlign: TextAlign.end),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        Section(
          children: [
            SwitchListTile(
              value: saver,
              title: const Text('🍃 Économie de données'),
              subtitle: const Text(
                'Limite la vitesse : la vidéo passe en qualité réduite et consomme beaucoup moins. (Choix enregistré, pas encore appliqué.)',
              ),
              onChanged: (v) async {
                setState(() => saver = v);
                await (await SharedPreferences.getInstance()).setBool(key, v);
              },
            ),
          ],
        ),
      ],
    );
  }
}
