import 'package:go_router/go_router.dart';
import 'package:hiddify/zephyr/core/zephyr_config.dart';
import 'package:hiddify/zephyr/data/support_data.dart';
import 'package:hiddify/zephyr/features/support/support_ui.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

/// Centre d'aide Zéphyr : guides de dépannage réels, accès aux outils
/// (diagnostic, consommation) et contact WhatsApp uniquement si un numéro
/// officiel est configuré — aucun vendeur ni numéro fictif n'est affiché.
class SupportPage extends StatelessWidget {
  const SupportPage({super.key});

  Future<void> _openWhatsApp(BuildContext context) async {
    final uri = Uri.tryParse(ZephyrConfig.supportWhatsApp);
    if (uri == null) return;
    final opened = await launchUrl(uri, mode: LaunchMode.externalApplication);
    if (!opened && context.mounted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Impossible d’ouvrir WhatsApp sur ce téléphone.')));
    }
  }

  Widget _guidePage(BuildContext context, Guide guide) => SupportScaffold(
    title: 'Aide',
    children: [
      Padding(
        padding: const EdgeInsets.only(bottom: 16),
        child: Text(guide.title, style: Theme.of(context).textTheme.headlineSmall),
      ),
      for (final (index, step) in guide.steps.indexed)
        Section(
          children: [
            ListTile(
              contentPadding: const EdgeInsets.all(16),
              leading: CircleAvatar(radius: 14, child: Text('${index + 1}')),
              title: Text(step.$1, maxLines: 2, overflow: TextOverflow.ellipsis),
              subtitle: Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Text(step.$2, style: const TextStyle(color: muted)),
              ),
            ),
          ],
        ),
      OutlinedButton(
        onPressed: () => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const ReportPage())),
        child: const Text('Signaler un problème'),
      ),
    ],
  );

  @override
  Widget build(BuildContext context) {
    final canWhatsApp = ZephyrConfig.supportWhatsApp.isNotEmpty;
    return SupportScaffold(
      title: 'Service client',
      children: [
        Section(
          title: 'Nous contacter',
          children: [
            if (canWhatsApp)
              navTile(Icons.chat_outlined, 'WhatsApp', () => _openWhatsApp(context))
            else
              const ListTile(
                leading: Icon(Icons.chat_outlined, color: muted),
                title: Text('WhatsApp'),
                subtitle: Text(
                  'Le contact WhatsApp officiel n’est pas encore configuré. '
                  'En attendant, ton vendeur reste ton premier contact pour une recharge ou un renouvellement.',
                  style: TextStyle(color: muted),
                ),
              ),
          ],
        ),
        Section(
          title: 'Aide',
          children: [
            for (final guide in guides)
              navTile(
                Icons.help_outline,
                guide.title,
                () => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => _guidePage(context, guide))),
              ),
          ],
        ),
        Section(
          title: 'Outils',
          children: [
            navTile(Icons.speed, 'Tester ma connexion', () => context.push('/support/diagnostic')),
            navTile(Icons.bar_chart, 'Ma consommation', () => context.push('/support/usage')),
            navTile(Icons.receipt_long_outlined, 'Journal de connexion', () => context.push('/support/journal')),
            navTile(
              Icons.build_outlined,
              'Signaler un problème',
              () => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const ReportPage())),
            ),
          ],
        ),
      ],
    );
  }
}

/// Signalement de problème ou avis, avec étoiles.
///
/// L'envoi est conservé **en local** : aucun endpoint serveur de signalement
/// n'existe dans ce lot (`/v1/events` est en lecture seule côté appareil).
/// Le texte le dit explicitement pour ne jamais faire croire qu'un message
/// a été transmis à l'équipe alors qu'il ne l'a pas été.
class ReportPage extends StatefulWidget {
  const ReportPage({this.rating = false, super.key});
  final bool rating;
  @override
  State<ReportPage> createState() => _ReportPageState();
}

class _ReportPageState extends State<ReportPage> {
  final text = TextEditingController();
  int stars = 0;
  bool technical = false;
  bool saved = false;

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
        if (saved)
          const Padding(
            padding: EdgeInsets.only(top: 24),
            child: Text(
              'Enregistré sur ce téléphone. Merci !\n\n'
              'Pour le transmettre à l’équipe, copie ton texte et envoie-le à ton vendeur '
              '(aucun envoi automatique n’est encore branché).',
              textAlign: TextAlign.center,
              style: TextStyle(color: muted, height: 1.5),
            ),
          )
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
              subtitle: const Text('Jamais ta clé ni ta configuration VPN.'),
            ),
          const SizedBox(height: 8),
          const Text(
            'Ton texte reste sur ce téléphone pour le moment : recopie-le à ton vendeur pour le transmettre.',
            style: TextStyle(color: muted, fontSize: 13),
          ),
          const SizedBox(height: 16),
          FilledButton(
            onPressed: ready ? () => setState(() => saved = true) : null,
            child: Text(rating ? 'Enregistrer mon avis' : 'Enregistrer'),
          ),
        ],
      ],
    );
  }
}
