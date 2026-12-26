class Guide {
  const Guide(this.title, this.steps);
  final String title;
  final List<(String cause, String action)> steps;
}

const guides = [
  Guide("Je n'arrive pas à me connecter", [
    ('Le réseau mobile est peut-être coupé.', 'Vérifie que les données mobiles sont actives et que tu captes.'),
    ('Ton forfait est peut-être terminé.', "Regarde les Go restants et la date sur l'accueil."),
    ('Le serveur ne répond peut-être pas.', 'Essaie un autre serveur, puis signale le problème si rien ne marche.'),
  ]),
  Guide('Connexion lente', [
    ("L'économie de données limite la vitesse.", 'Désactive-la dans « Ma consommation ».'),
    ('Le réseau est faible à cet endroit.', "Change de place, près d'une fenêtre, ou essaie un autre serveur."),
  ]),
  Guide('Coupures fréquentes', [
    ('Le signal mobile varie.', "Consulte le journal des coupures sur l'accueil."),
    ('La batterie peut freiner Zéphyr.', 'Paramètres › Batterie › Zéphyr › « Aucune restriction ».'),
  ]),
  Guide('Mes gigas ont disparu', [
    ('Le partage de connexion compte dans ton forfait.', 'Vérifie les appareils reliés à ton point d’accès.'),
    ('Une application consomme en arrière-plan.', 'Ouvre « Ma consommation ».'),
  ]),
  Guide('Partage de connexion', [
    ('Les données partagées sont décomptées.', "L'écran Partage arrive dans une prochaine étape."),
  ]),
];

String speedVerdict(double mbps) => mbps >= 5
    ? 'bon'
    : mbps >= 1.5
    ? 'moyen : vidéo en qualité basse'
    : 'faible : réseau saturé ou serveur chargé';

String? latencyAdvice(int ms) => ms > 250
    ? "Le réseau mobile est saturé ici : change de place (près d'une fenêtre) ou essaie un autre serveur."
    : null;
