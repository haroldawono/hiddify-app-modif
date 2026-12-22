import 'package:go_router/go_router.dart';
import 'package:hiddify/zephyr/core/zephyr_config.dart';
import 'package:hiddify/zephyr/data/support_data.dart';
import 'package:hiddify/zephyr/features/support/support_ui.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

class SupportPage extends StatelessWidget {
  const SupportPage({super.key});

  void open(BuildContext context, Widget page) => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => page));

  Future<void> _launch(BuildContext context, String value) async {
    final uri = Uri.tryParse(value);
    if (uri == null || !uri.hasScheme || !await launchUrl(uri, mode: LaunchMode.externalApplication)) {
      if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Impossible d’ouvrir ce lien.')));
    }
  }


  Widget guidePage(Guide g) => Builder(builder: (context) => SupportScaffold(title: 'Aide', children: [
    Padding(padding: const EdgeInsets.only(bottom: 16), child: Text(g.title, style: Theme.of(context).textTheme.headlineSmall)),
    for (final (i, step) in g.steps.indexed)
      Section(children: [ListTile(
        contentPadding: const EdgeInsets.all(16),
        leading: CircleAvatar(radius: 14, child: Text('${i + 1}')),
        title: Text(step.$1),
        subtitle: Padding(padding: const EdgeInsets.only(top: 6), child: Text(step.$2, style: const TextStyle(color: muted))),
      )]),
    OutlinedButton(onPressed: () => open(context, const ReportPage()), child: const Text('Signaler un problème')),
  ]));

  @override
  Widget build(BuildContext context) => SupportScaffold(title: 'Service client', children: [
    Section(title: 'Support Zéphyr', children: [
      if (ZephyrConfig.supportWhatsApp.isNotEmpty)
        navTile(Icons.chat_outlined, 'WhatsApp du support', () => _launch(context, ZephyrConfig.supportWhatsAppUrl)),
      if (ZephyrConfig.supportPhone.isNotEmpty)
        navTile(Icons.call_outlined, 'Appeler le support', () => _launch(context, 'tel:${ZephyrConfig.supportPhone}')),
      if (ZephyrConfig.whatsappGroupUrl.isNotEmpty)
        navTile(Icons.groups_outlined, 'Groupe WhatsApp', () => _launch(context, ZephyrConfig.whatsappGroupUrl)),
      if (ZephyrConfig.telegramGroupUrl.isNotEmpty)
        navTile(Icons.send_outlined, 'Groupe Telegram', () => _launch(context, ZephyrConfig.telegramGroupUrl)),
      if (ZephyrConfig.supportWhatsApp.isEmpty && ZephyrConfig.supportPhone.isEmpty)
        const ListTile(title: Text('Contact du support non configuré'), subtitle: Text('Les coordonnées officielles seront affichées ici dès qu’elles seront renseignées.')),
    ]),
    Section(title: 'Aide', children: [
      for (final g in guides) navTile(Icons.help_outline, g.title, () => open(context, guidePage(g))),
    ]),
    Section(title: 'Outils', children: [
      navTile(Icons.speed, 'Tester la disponibilité du service', () => context.push('/support/diagnostic')),
      navTile(Icons.bar_chart, 'Ma consommation', () => context.push('/support/usage')),
      navTile(Icons.build_outlined, 'Préparer un signalement', () => open(context, const ReportPage())),
      navTile(Icons.star_outline, 'Donner ton avis', () => open(context, const ReportPage(rating: true))),
    ]),
  ]);
}

/// Prépare un message de support que l’utilisateur envoie lui-même dans WhatsApp.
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
  bool sent = false;
  bool sending = false;

  @override
  void dispose() {
    text.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    const destination = ZephyrConfig.supportWhatsApp;
    if (destination.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Le numéro WhatsApp du support n’est pas configuré.')));
      return;
    }
    setState(() => sending = true);
    final number = destination.startsWith('http') ? destination : 'https://wa.me/${destination.replaceAll(RegExp('[^0-9]'), '')}';
    final body = widget.rating
        ? 'Avis Zéphyr : $stars/5\n${text.text.trim()}'
        : 'Signalement Zéphyr : ${text.text.trim()}\nInfos techniques autorisées : ${technical ? 'oui' : 'non'}';
    final uri = Uri.tryParse(number)?.replace(queryParameters: {'text': body});
    final opened = uri != null && await launchUrl(uri, mode: LaunchMode.externalApplication);
    if (mounted) setState(() { sending = false; sent = opened; });
  }

  @override
  Widget build(BuildContext context) {
    final rating = widget.rating;
    final ready = rating ? stars > 0 : text.text.trim().isNotEmpty;
    return SupportScaffold(title: rating ? 'Ton avis' : 'Signaler un problème', children: [
      if (sent)
        const Text('Message préparé dans WhatsApp. Appuie sur Envoyer pour le transmettre.', textAlign: TextAlign.center)
      else ...[
        if (rating)
          Row(mainAxisAlignment: MainAxisAlignment.center, children: [
            for (var i = 1; i <= 5; i++)
              IconButton(iconSize: 36, tooltip: '$i sur 5', onPressed: () => setState(() => stars = i), icon: Icon(i <= stars ? Icons.star : Icons.star_border, color: const Color(0xFFFFC23D))),
          ]),
        TextField(
          controller: text, minLines: 4, maxLines: 8, onChanged: (_) => setState(() {}),
          decoration: InputDecoration(labelText: rating ? 'Commentaire (facultatif)' : 'Décris le problème', alignLabelWithHint: true, border: const OutlineInputBorder()),
        ),
        if (!rating)
          CheckboxListTile(value: technical, onChanged: (v) => setState(() => technical = v ?? false), title: const Text('Joindre les infos techniques (téléphone, connexion)'), subtitle: const Text('Jamais la clé ni la configuration.')),
        const SizedBox(height: 16),
        FilledButton(onPressed: ready && !sending ? _submit : null, child: Text(sending ? 'Ouverture de WhatsApp…' : 'Préparer le message WhatsApp')),
      ],
    ]);
  }
}
