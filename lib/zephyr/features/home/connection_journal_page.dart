import 'dart:async';

import 'package:hiddify/core/logger/logger_setup.dart';
import 'package:hiddify/zephyr/core/zephyr_theme.dart';
import 'package:hiddify/zephyr/features/support/support_ui.dart';
import 'package:hiddify/zephyr/widgets/z_glass_card.dart';
import 'package:logging/logging.dart';
import 'package:material_ui/material_ui.dart';

class ConnectionJournalPage extends StatefulWidget {
  const ConnectionJournalPage({super.key});
  @override
  State<ConnectionJournalPage> createState() => _ConnectionJournalPageState();
}

class _ConnectionJournalPageState extends State<ConnectionJournalPage> {
  Timer? _timer;
  @override
  void initState() { super.initState(); _timer = Timer.periodic(const Duration(seconds: 1), (_) { if (mounted) setState(() {}); }); }
  @override
  void dispose() { _timer?.cancel(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    final entries = logRing.records.where(_isRelevantVpnEntry).toList().reversed.take(100).toList();
    return SupportScaffold(title: 'Journal de connexion', children: [
      const SizedBox(height: 8),
      const ZGlassCard(child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [Icon(Icons.shield_outlined, color: ZColors.connected), SizedBox(width: 12), Expanded(child: Text('Ce journal affiche les changements de connexion VPN. Il ne montre ni clé, ni adresse de serveur, ni configuration.', style: TextStyle(color: ZColors.textSecondary, height: 1.45)))])),
      const SizedBox(height: 14),
      if (entries.isEmpty) const ZGlassCard(child: Column(children: [Icon(Icons.receipt_long_outlined, size: 34, color: ZColors.textSecondary), SizedBox(height: 10), Text('Aucun événement de connexion pour le moment.', textAlign: TextAlign.center, style: TextStyle(color: ZColors.textSecondary))]))
      else ...[for (final entry in entries) ZGlassCard(padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12), child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [Icon(entry.level.value >= 900 ? Icons.error_outline : Icons.circle, size: 16, color: entry.level.value >= 900 ? ZColors.error : Theme.of(context).colorScheme.secondary), const SizedBox(width: 12), Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(_friendly(entry.message), style: const TextStyle(fontWeight: FontWeight.w600)), const SizedBox(height: 4), Text(_time(entry.time), style: const TextStyle(color: ZColors.textSecondary, fontSize: 12))]))]))],
    ]);
  }

  bool _isRelevantVpnEntry(LogRecord record) {
    final message = record.message.toLowerCase();
    if (message.contains('connection status:')) return true;
    final vpnContext = RegExp('vpn|tunnel|proxy|core|connection|network|handshake').hasMatch(message);
    return vpnContext && record.level.value >= 900;
  }

  String _friendly(String message) {
    final normalized = message.toLowerCase();
    if (normalized.contains('permission') || normalized.contains('authoriz')) return 'Autorisation VPN refusée';
    if (normalized.contains('quota') || normalized.contains('traffic limit')) return 'Le quota de données est épuisé';
    if (normalized.contains('certificate') || normalized.contains('tls')) return 'La vérification sécurisée du serveur a échoué';
    if (normalized.contains('handshake')) return 'Impossible d’établir le tunnel sécurisé';
    if (normalized.contains('timeout') || normalized.contains('timed out')) return 'Le serveur VPN ne répond pas';
    if (normalized.contains('network is unreachable') || normalized.contains('no internet') || normalized.contains('network unavailable')) return 'Réseau indisponible';
    if (normalized.contains('connection refused')) return 'Le serveur VPN refuse la connexion';
    if (normalized.contains('service lost') || normalized.contains('service stopped')) return 'Le service VPN a été interrompu';
    if (normalized.contains('configuration') || normalized.contains('invalid config') || normalized.contains('profile')) return 'La configuration VPN doit être vérifiée';
    if (normalized.contains('connection status:')) {
      final value = normalized.split('connection status:').last.trim();
      if (value.contains('disconnected')) return 'Connexion arrêtée';
      if (value.contains('connection failure')) return 'Interruption de la connexion';
      if (value.contains('disconnecting')) return 'Déconnexion en cours';
      if (value.contains('connecting')) return 'Connexion en cours';
      if (value.contains('connected')) return 'Connexion établie';
    }
    if (normalized.contains('failed') || normalized.contains('error') || normalized.contains('exception')) {
      return 'Une erreur technique a interrompu la connexion VPN';
    }
    return 'État de connexion mis à jour';
  }
  String _time(DateTime value) { final d = value.toLocal(); return '${d.day.toString().padLeft(2,'0')}/${d.month.toString().padLeft(2,'0')} ${d.hour.toString().padLeft(2,'0')}:${d.minute.toString().padLeft(2,'0')}:${d.second.toString().padLeft(2,'0')}'; }
}
