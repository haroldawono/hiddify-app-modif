import 'package:hiddify/zephyr/features/support/support_ui.dart';
import 'package:material_ui/material_ui.dart';

/// Page de texte légal Zéphyr : titre, sections numérotées et texte
/// sélectionnable pour pouvoir copier un passage avant un échange support.
/// Porté depuis `feature/zephyr-business-app`, inchangé dans son fond :
/// aucun engagement chiffré (prix, remboursement) n'est affirmé ici, car
/// ces décisions commerciales appartiennent à l'équipe Zéphyr.
class ZephyrLegalPage extends StatelessWidget {
  const ZephyrLegalPage({required this.title, required this.sections, super.key});
  final String title;
  final List<(String, String)> sections;

  @override
  Widget build(BuildContext context) => SupportScaffold(
    title: title,
    children: [
      for (final section in sections)
        Section(
          title: section.$1.toUpperCase(),
          children: [
            Padding(padding: const EdgeInsets.all(16), child: SelectableText(section.$2, style: const TextStyle(height: 1.55))),
          ],
        ),
    ],
  );
}

/// Conditions d'utilisation affichées depuis l'écran « À propos ».
class TermsPage extends StatelessWidget {
  const TermsPage({super.key});
  @override
  Widget build(BuildContext context) => const ZephyrLegalPage(
    title: 'Conditions d’utilisation',
    sections: [
      ('1. Dépendance au réseau', 'Zéphyr fonctionne au moyen d’une connexion internet mobile ou Wi-Fi. La qualité du service dépend notamment de la couverture, de la congestion et des conditions techniques de l’opérateur utilisé, notamment MTN ou Orange.'),
      ('2. Interruptions et maintenance', 'Une interruption peut survenir en cas de maintenance, de panne, d’incident réseau ou de mesure de sécurité. L’équipe Zéphyr s’efforce de rétablir le service dans les meilleurs délais et informe les utilisateurs lorsqu’un canal d’annonce est disponible.'),
      ('3. Portée du service', 'Zéphyr fournit un accès réseau sécurisé selon le quota, la durée et les limites affichés pour le forfait actif. Les performances ne sont pas garanties de manière identique sur tous les appareils, lieux et réseaux.'),
      ('4. Devoir des revendeurs', 'Le revendeur doit communiquer clairement le prix, le quota, la durée, les modalités de renouvellement et les coordonnées de contact avant la vente. Il ne doit pas promettre une couverture ou un débit qui ne sont pas garantis.'),
      ('5. Engagement de Zéphyr', 'L’équipe protège les accès et les données de compte selon les mesures techniques en place, traite les demandes de support et corrige les incidents identifiés dans la mesure de ses moyens.'),
      ('6. Utilisation équitable', 'L’utilisateur s’engage à ne pas détourner le service, compromettre les systèmes, partager massivement l’accès à des fins abusives ou contourner les limites du forfait.'),
      ('7. Commandes et remboursements', 'Les prix, le contenu du forfait et les conditions de vente doivent être affichés avant paiement. La politique détaillée de remboursement et de traitement des commandes annulées doit être publiée par Zéphyr avant toute commercialisation à grande échelle ; aucun droit au remboursement ou refus de remboursement ne doit être déduit d’un simple message de l’application.'),
      ('Acceptation', 'Toute commande vaut acceptation des présentes conditions d’utilisation. — Équipe Zéphyr'),
    ],
  );
}

/// Politique de confidentialité affichée depuis l'écran « À propos ».
class PrivacyPage extends StatelessWidget {
  const PrivacyPage({super.key});
  @override
  Widget build(BuildContext context) => const ZephyrLegalPage(
    title: 'Politique de confidentialité',
    sections: [
      ('Données collectées', 'Zéphyr traite les informations nécessaires à l’activation et à la gestion du compte : code appareil, identifiant de session, état du forfait, quota et date d’expiration, ainsi que les informations nécessaires au support et à la sécurité.'),
      ('Ce que nous ne collectons pas', 'Zéphyr ne cherche pas à collecter le contenu des communications de l’utilisateur. La configuration technique de connexion et les secrets d’accès ne doivent pas être affichés dans les écrans ou les journaux utilisateur.'),
      ('Durée de conservation', 'Les données sont conservées pendant la durée nécessaire à la gestion du compte, à la sécurité, à la comptabilité et au traitement des demandes, sous réserve des obligations légales applicables.'),
      ('Vos droits', 'Pour demander l’accès, la correction ou la suppression des données qui peuvent l’être, contactez le support Zéphyr depuis l’application ou par le canal officiel publié.'),
      ('Avis et signalements', 'Les demandes relatives à la confidentialité peuvent être transmises au support Zéphyr. Ne communique jamais ton mot de passe ni ta clé d’activation complète dans un message public.'),
    ],
  );
}
