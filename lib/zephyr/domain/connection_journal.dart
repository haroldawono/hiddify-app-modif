/// Type d'événement journalisé dans le journal de connexion.
enum ConnectionJournalEvent { connectDemande, connecte, deconnecte, reseauPerdu, reconnecte, forfaitTermine, erreur }

/// Une entrée du journal de connexion.
class ConnectionJournalEntry {
  const ConnectionJournalEntry({
    required this.at,
    required this.kind,
    required this.title,
    required this.detail,
    this.duration,
    this.planStatus,
    this.cause,
  });

  /// Moment de l'événement.
  final DateTime at;

  /// Type d'événement.
  final ConnectionJournalEvent kind;

  /// Titre court affiché.
  final String title;

  /// Détail de l'événement.
  final String detail;

  /// Durée associée (ex. « reconnecté en 4 s »).
  final Duration? duration;

  /// Statut du forfait au moment de l'événement (ex. « quota épuisé »).
  final String? planStatus;

  /// Cause probable quand l'événement est une erreur.
  final String? cause;

  static String formatAt(DateTime at) {
    final h = at.hour.toString().padLeft(2, '0');
    final m = at.minute.toString().padLeft(2, '0');
    final s = at.second.toString().padLeft(2, '0');
    return '$h:$m:$s';
  }
}
