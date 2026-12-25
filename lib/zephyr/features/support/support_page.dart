import 'package:go_router/go_router.dart';
import 'package:hiddify/zephyr/data/support_data.dart';
import 'package:hiddify/zephyr/features/support/support_ui.dart';
import 'package:material_ui/material_ui.dart';

class SupportPage extends StatelessWidget {
  const SupportPage({super.key});

  void say(BuildContext context, String text) =>
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));

  void open(BuildContext context, Widget page) =>
      Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => page));

  Widget guidePage(Guide g) => Builder(
    builder: (context) => SupportScaffold(
      title: 'Aide',
      children: [
        Padding(
          padding: const EdgeInsets.only(bottom: 16),
          child: Text(g.title, style: Theme.of(context).textTheme.headlineSmall),
        ),
        for (final (i, step) in g.steps.indexed)
          Section(
            children: [
              ListTile(
                contentPadding: const EdgeInsets.all(16),
                leading: CircleAvatar(radius: 14, child: Text('${i + 1}')),
                title: Text(step.$1, maxLines: 2, overflow: TextOverflow.ellipsis),
                subtitle: Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: Text(step.$2, style: const TextStyle(color: muted)),
                ),
              ),
            ],
          ),
        OutlinedButton(onPressed: () => open(context, const ReportPage()), child: const Text('Signaler un problème')),
      ],
    ),
  );

  @override
  Widget build(BuildContext context) => SupportScaffold(
    title: 'Service client',
    children: [
      Section(
        title: 'Mon vendeur',
        children: [
          const ListTile(
            title: Text('Boutique Test', maxLines: 1, overflow: TextOverflow.ellipsis),
            subtitle: Text('✔ Vendeur agréé Zéphyr\nRecharge, renouvellement ou question : contacte-le directement.'),
          ),
          navTile(Icons.chat_outlined, 'WhatsApp', () => say(context, 'Numéro pas encore disponible.')),
          navTile(Icons.call_outlined, 'Appeler', () => say(context, 'Numéro pas encore disponible.')),
        ],
      ),
      Section(
        title: 'Support Zéphyr',
        children: [
          navTile(Icons.support_agent, 'WhatsApp général', () => say(context, 'Numéro pas encore disponible.')),
        ],
      ),
      Section(
        title: 'Aide',
        children: [for (final g in guides) navTile(Icons.help_outline, g.title, () => open(context, guidePage(g)))],
      ),
      Section(
        title: 'Outils',
        children: [
          navTile(Icons.speed, 'Tester ma connexion', () => context.push('/support/diagnostic')),
          navTile(Icons.bar_chart, 'Ma consommation', () => context.push('/support/usage')),
          navTile(Icons.build_outlined, 'Signaler un problème', () => open(context, const ReportPage())),
          navTile(Icons.star_outline, 'Donner ton avis', () => open(context, const ReportPage(rating: true))),
        ],
      ),
    ],
  );
}

/// Signalement, ou avis avec étoiles. Envoi simulé.
class ReportPage extends StatefulWidget {
  const ReportPage({this.rating = false, super.key});
  final bool rating;
  @override
  State<ReportPage> createState() => _ReportPageState();
}

class _ReportPageState extends State<ReportPage> {
  final text = TextEditingController();
  int stars = 0;
  bool technical = false, sent = false;

  @override
  void dispose() {
    text.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final rating = widget.rating;
    final ready = rating ? stars > 0 : text.text.trim().isNotEmpty;
    return SupportScaffold(
      title: rating ? 'Ton avis' : 'Signaler un problème',
      children: [
        if (sent)
          Text(rating ? 'Merci pour ton avis !' : "✔ Signalement envoyé à l'équipe.", textAlign: TextAlign.center)
        else ...[
          if (rating)
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                for (var i = 1; i <= 5; i++)
                  IconButton(
                    iconSize: 36,
                    tooltip: '$i sur 5',
                    onPressed: () => setState(() => stars = i),
                    icon: Icon(i <= stars ? Icons.star : Icons.star_border, color: const Color(0xFFFFC23D)),
                  ),
              ],
            ),
          TextField(
            controller: text,
            minLines: 4,
            maxLines: 8,
            onChanged: (_) => setState(() {}),
            decoration: InputDecoration(
              labelText: rating ? 'Commentaire (facultatif)' : 'Décris le problème',
              alignLabelWithHint: true,
              border: const OutlineInputBorder(),
            ),
          ),
          if (!rating)
            CheckboxListTile(
              value: technical,
              onChanged: (v) => setState(() => technical = v ?? false),
              title: const Text('Joindre les infos techniques (téléphone, connexion)'),
              subtitle: const Text('Jamais la clé ni la configuration.'),
            ),
          const SizedBox(height: 16),
          FilledButton(onPressed: ready ? () => setState(() => sent = true) : null, child: const Text('Envoyer')),
        ],
      ],
    );
  }
}
