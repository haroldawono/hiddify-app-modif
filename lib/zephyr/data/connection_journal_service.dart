import 'dart:async';
import 'dart:convert';

import 'package:hiddify/zephyr/data/zephyr_session_repository.dart';
import 'package:hiddify/zephyr/domain/activation_models.dart';
import 'package:hiddify/zephyr/domain/connection_journal.dart';
import 'package:hiddify/zephyr/domain/zephyr_session.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:hooks_riverpod/legacy.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Historique structuré des événements de connexion et de forfait.
///
/// Porté depuis `feature/zephyr-business-app` et adapté aux providers réels
/// de `dev` : le cycle VPN vient de `connectionNotifierProvider` (moteur réel)
/// et la session de `zephyrSessionProvider` (StreamProvider de session).
/// Journal conservé en mémoire (200 dernières entrées) : aucun envoi réseau.
class ConnectionJournalNotifier extends StateNotifier<List<ConnectionJournalEntry>> {
  ConnectionJournalNotifier() : super(const []) {
    unawaited(_load());
  }

  static const _key = 'zephyr_journal_v1';
  PlanStatus? _lastPlanStatus;

  Future<void> _load() async {
    try {
      final raw = (await SharedPreferences.getInstance()).getString(_key);
      if (raw == null || !mounted) return;
      final old = [
        for (final m in (jsonDecode(raw) as List).cast<Map<String, dynamic>>())
          ConnectionJournalEntry(
            at: DateTime.parse(m['at'] as String),
            kind: ConnectionJournalEvent.values.byName(m['kind'] as String),
            title: m['title'] as String,
            detail: m['detail'] as String,
          ),
      ];
      state = [...state, ...old].take(200).toList();
    } catch (_) {}
  }

  void _add(ConnectionJournalEntry entry) {
    state = [entry, ...state].take(200).toList();
    final data = [
      for (final e in state) {'at': e.at.toIso8601String(), 'kind': e.kind.name, 'title': e.title, 'detail': e.detail},
    ];
    unawaited(SharedPreferences.getInstance().then((p) => p.setString(_key, jsonEncode(data))));
  }

  /// Événement de connexion, sans serveur ni identifiant.
  void log(ConnectionJournalEvent kind, String title, String detail) =>
      _add(ConnectionJournalEntry(at: DateTime.now(), kind: kind, title: title, detail: detail));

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
  ref.listen(zephyrSessionProvider, notifier.onSessionChanged);
  return notifier;
});
