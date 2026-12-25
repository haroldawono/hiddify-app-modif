import 'package:hiddify/features/connection/model/connection_failure.dart';
import 'package:hiddify/features/connection/model/connection_status.dart' as vpn;
import 'package:hiddify/features/connection/notifier/connection_notifier.dart';
import 'package:hiddify/zephyr/data/zephyr_session_repository.dart';
import 'package:hiddify/zephyr/domain/activation_models.dart';
import 'package:hiddify/zephyr/domain/connection_journal.dart';
import 'package:hiddify/zephyr/domain/zephyr_session.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:hooks_riverpod/legacy.dart';

/// Historique structuré des événements de connexion et de forfait.
///
/// Porté depuis `feature/zephyr-business-app` et adapté aux providers réels
/// de `dev` : le cycle VPN vient de `connectionNotifierProvider` (moteur réel)
/// et la session de `zephyrSessionProvider` (StreamProvider de session).
/// Journal conservé en mémoire (200 dernières entrées) : aucun envoi réseau.
class ConnectionJournalNotifier extends StateNotifier<List<ConnectionJournalEntry>> {
  ConnectionJournalNotifier() : super(const []);

  DateTime? _disconnectedAt;
  bool _userDisconnecting = false;
  PlanStatus? _lastPlanStatus;

  void _add(ConnectionJournalEntry entry) {
    state = [entry, ...state].take(200).toList();
  }

  /// Appelé à chaque changement d'état de connexion.
  void onStatusChanged(AsyncValue<vpn.ConnectionStatus>? previous, AsyncValue<vpn.ConnectionStatus> next) {
    final value = next.value;
    if (value == null) return;

    switch (value) {
      case vpn.Connecting():
        _add(
          ConnectionJournalEntry(
            at: DateTime.now(),
            kind: ConnectionJournalEvent.connectDemande,
            title: 'Connexion demandée',
            detail: 'Tentative d’établissement du tunnel VPN.',
          ),
        );
      case vpn.Connected():
        final reconnectDelay = _disconnectedAt != null ? DateTime.now().difference(_disconnectedAt!) : null;
        _disconnectedAt = null;
        _userDisconnecting = false;
        _add(
          ConnectionJournalEntry(
            at: DateTime.now(),
            kind: ConnectionJournalEvent.connecte,
            title: 'Connecté',
            detail: 'Tunnel VPN établi.',
            duration: reconnectDelay,
          ),
        );
      case vpn.Disconnecting():
        _userDisconnecting = true;
        _add(
          ConnectionJournalEntry(
            at: DateTime.now(),
            kind: ConnectionJournalEvent.deconnecte,
            title: 'Déconnexion',
            detail: 'Arrêt du tunnel demandé par l’utilisateur.',
          ),
        );
      case vpn.Disconnected(:final connectionFailure):
        _disconnectedAt = DateTime.now();
        final cause = connectionFailure != null ? _causeText(connectionFailure) : 'Aucune cause détaillée.';
        if (connectionFailure != null) {
          _add(
            ConnectionJournalEntry(
              at: DateTime.now(),
              kind: ConnectionJournalEvent.erreur,
              title: 'Connexion interrompue',
              detail: 'Le tunnel est tombé. Cause : $cause',
              cause: cause,
              planStatus: _lastPlanStatus != null ? _planStatusLabel(_lastPlanStatus!) : null,
            ),
          );
        } else if (!_userDisconnecting) {
          _add(
            ConnectionJournalEntry(
              at: DateTime.now(),
              kind: ConnectionJournalEvent.deconnecte,
              title: 'Déconnecté',
              detail: 'Tunnel arrêté.',
              planStatus: _lastPlanStatus != null ? _planStatusLabel(_lastPlanStatus!) : null,
            ),
          );
        }
        _userDisconnecting = false;
      case vpn.Waiting() || vpn.NoAvailableProxies() || vpn.HotReloading():
        break;
    }
  }

  /// Appelé à chaque changement de session (forfait).
  void onSessionChanged(AsyncValue<ZephyrSession>? previous, AsyncValue<ZephyrSession> next) {
    final session = next.value?.licenseSession;
    if (session == null) return;
    final activePlan = session.plans.firstWhere(
      (p) => p.subscriptionKey == session.activeKey,
      orElse: () => session.plans.first,
    );
    final status = activePlan.status;
    if (status != _lastPlanStatus) {
      _lastPlanStatus = status;
      final ended =
          status == PlanStatus.expired ||
          status == PlanStatus.quotaExhausted ||
          status == PlanStatus.suspended ||
          status == PlanStatus.revoked;
      if (ended) {
        _add(
          ConnectionJournalEntry(
            at: DateTime.now(),
            kind: ConnectionJournalEvent.forfaitTermine,
            title: 'Forfait ${_planStatusLabel(status)}',
            detail: '${_reason(status)}Connexion coupée si le tunnel était actif.',
            planStatus: _planStatusLabel(status),
          ),
        );
      }
    }
  }

  String _causeText(ConnectionFailure failure) {
    if (failure is MissingVpnPermission) return 'Autorisation VPN manquante.';
    if (failure is ServiceLost) return 'Service VPN interrompu.';
    if (failure is InvalidConfig) return 'Configuration invalide.';
    if (failure is UnexpectedConnectionFailure) return 'Erreur technique inattendue.';
    return 'Cause indéterminée.';
  }

  String _planStatusLabel(PlanStatus status) => switch (status) {
    PlanStatus.active => 'actif',
    PlanStatus.available => 'disponible',
    PlanStatus.selected => 'sélectionné',
    PlanStatus.expired => 'expiré',
    PlanStatus.quotaExhausted => 'quota épuisé',
    PlanStatus.suspended => 'suspendu',
    PlanStatus.revoked => 'révoqué',
    PlanStatus.legacyUnverified => 'non vérifié',
  };

  String _reason(PlanStatus status) => switch (status) {
    PlanStatus.expired => 'Le forfait est terminé. ',
    PlanStatus.quotaExhausted => 'Les Go du forfait sont épuisés. ',
    PlanStatus.suspended => 'Le forfait est suspendu. ',
    PlanStatus.revoked => 'Le forfait a été révoqué. ',
    _ => '',
  };
}

final connectionJournalProvider = StateNotifierProvider<ConnectionJournalNotifier, List<ConnectionJournalEntry>>((ref) {
  final notifier = ConnectionJournalNotifier();
  ref.listen(connectionNotifierProvider, notifier.onStatusChanged);
  ref.listen(zephyrSessionProvider, notifier.onSessionChanged);
  return notifier;
});
