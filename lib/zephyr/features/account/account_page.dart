import 'package:dio/dio.dart';
import 'package:flutter/services.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:hiddify/features/connection/model/connection_status.dart';
import 'package:hiddify/features/connection/notifier/connection_notifier.dart';
import 'package:hiddify/zephyr/core/zephyr_config.dart';
import 'package:hiddify/zephyr/data/activation_service_providers.dart';
import 'package:hiddify/zephyr/data/zephyr_session_repository.dart';
import 'package:hiddify/zephyr/domain/activation_models.dart';
import 'package:hiddify/zephyr/features/support/support_ui.dart';
import 'package:material_ui/material_ui.dart';

Future<bool> confirm(BuildContext context, String question, String action) async =>
    await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        content: Text(question),
        actions: [
          TextButton(onPressed: () => Navigator.pop(dialogContext, false), child: const Text('Annuler')),
          TextButton(onPressed: () => Navigator.pop(dialogContext, true), child: Text(action)),
        ],
      ),
    ) ??
    false;

class AccountPage extends ConsumerStatefulWidget {
  const AccountPage({super.key});

  @override
  ConsumerState<AccountPage> createState() => _AccountPageState();
}

class _AccountPageState extends ConsumerState<AccountPage> {
  String? _deviceCode;
  List<Map<String, dynamic>> _events = const [];
  String? _loadError;
  bool _loading = true;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _loadError = null;
    });
    try {
      final activation = await ref.read(deviceActivationServiceProvider.future);
      final code = await activation.deviceCode();
      final service = await ref.read(licenseServiceProvider.future);
      final refreshed = await service.refresh();
      if (refreshed != null) {
        await ref.read(zephyrSessionRepositoryProvider).setActive(licenseSession: refreshed);
      }
      final session = ref.read(zephyrSessionRepositoryProvider).session.licenseSession;
      if (session == null) {
        throw const ActivationException(ActivationError.server);
      }
      final response = await Dio().get<List<dynamic>>(
        '${ZephyrConfig.apiBaseUrl}/v1/events',
        options: Options(headers: {'Authorization': 'Bearer ${session.ticket}'}),
      );
      final raw = response.data ?? const [];
      if (!mounted) return;
      setState(() {
        _deviceCode = code;
        _events = [for (final item in raw) if (item is Map) Map<String, dynamic>.from(item)];
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _loadError = 'Les données du compte ou le journal ne sont pas accessibles : $error';
      });
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  void _say(String message) {
    if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _selectPlan(PlanSnapshot plan) async {
    if (_busy || plan.status != PlanStatus.available) return;
    final connected = ref.read(connectionNotifierProvider).value is Connected;
    if (connected && !await confirm(context, 'La connexion VPN sera arrêtée pour changer de forfait.', 'Continuer')) return;
    setState(() => _busy = true);
    try {
      if (connected) await ref.read(connectionNotifierProvider.notifier).abortConnection();
      final service = await ref.read(licenseServiceProvider.future);
      final session = await service.selectPlan(plan.subscriptionKey);
      await ref.read(zephyrSessionRepositoryProvider).setActive(licenseSession: session);
      _say('Forfait changé. Tu peux te reconnecter.');
    } on ActivationException {
      _say('Le serveur n’a pas pu confirmer le changement de forfait.');
    } catch (_) {
      _say('Impossible de changer de forfait pour le moment.');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _signOut() async {
    if (_busy || !await confirm(context, 'La session VPN sera révoquée sur le serveur.', 'Se déconnecter')) return;
    setState(() => _busy = true);
    try {
      final service = await ref.read(licenseServiceProvider.future);
      await service.signOut();
      await ref.read(zephyrSessionRepositoryProvider).setSignedOut();
    } on ActivationException {
      _say('Le serveur VPN n’a pas confirmé la déconnexion. Réessaie avec une connexion réseau.');
    } catch (_) {
      _say('La déconnexion n’a pas pu être confirmée.');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  String _statusLabel(PlanStatus status) => switch (status) {
        PlanStatus.active => 'Actif',
        PlanStatus.available => 'Disponible',
        PlanStatus.selected => 'Sélectionné',
        PlanStatus.expired => 'Expiré',
        PlanStatus.quotaExhausted => 'Quota épuisé',
        PlanStatus.suspended => 'Suspendu',
        PlanStatus.revoked => 'Révoqué',
      };

  String _quota(PlanSnapshot plan) {
    final total = plan.quotaTotalBytes;
    if (total == null) return 'Illimité';
    final remaining = (total - plan.quotaUsedBytes).clamp(0, total);
    final gb = remaining / (1024 * 1024 * 1024);
    return '${gb.toStringAsFixed(2).replaceAll('.', ',')} Go restants';
  }

  @override
  Widget build(BuildContext context) {
    final session = ref.watch(zephyrSessionProvider).asData?.value?.licenseSession;
    return SupportScaffold(
      title: 'Mon compte',
      children: [
        if (_loading) const LinearProgressIndicator(),
        if (_loadError != null) Card(child: Padding(padding: const EdgeInsets.all(16), child: Text(_loadError!))),
        Card(
          child: ListTile(
            leading: const Icon(Icons.phone_android),
            title: Text(_deviceCode ?? 'Code appareil indisponible'),
            subtitle: const Text('Code stable associé à tes forfaits.'),
            trailing: IconButton(
              tooltip: 'Copier le code appareil',
              onPressed: _deviceCode == null
                  ? null
                  : () async {
                      await Clipboard.setData(ClipboardData(text: _deviceCode!));
                      _say('Code appareil copié.');
                    },
              icon: const Icon(Icons.copy),
            ),
          ),
        ),
        const SizedBox(height: 12),
        Text('Mes forfaits', style: Theme.of(context).textTheme.titleLarge),
        if (session == null || session.plans.isEmpty)
          const Card(child: ListTile(title: Text('Aucun forfait reçu du serveur.')))
        else
          for (final plan in session.plans)
            Card(
              child: ListTile(
                leading: Icon(plan.status == PlanStatus.active ? Icons.check_circle : Icons.data_usage),
                title: Text(plan.planName),
                subtitle: Text('${_statusLabel(plan.status)} · ${_quota(plan)} · ${plan.networkName.isEmpty ? 'Réseau non défini' : plan.networkName}${plan.expiresAt == null ? '' : ' · ${plan.expiresAt!.toLocal().toString().split('.').first}'}'),
                trailing: plan.status == PlanStatus.available
                    ? TextButton(onPressed: _busy ? null : () => _selectPlan(plan), child: const Text('Sélectionner'))
                    : null,
              ),
            ),
        const SizedBox(height: 12),
        Text('Journal d’activité', style: Theme.of(context).textTheme.titleLarge),
        if (_events.isEmpty && _loadError == null)
          const Card(child: ListTile(title: Text('Aucun événement retourné par le serveur.')))
        else
          for (final event in _events)
            Card(
              child: ListTile(
                leading: const Icon(Icons.history),
                title: Text(event['title']?.toString() ?? 'Événement'),
                subtitle: Text('${event['message'] ?? ''}\n${event['createdAt'] ?? ''}'),
                isThreeLine: true,
              ),
            ),
        const SizedBox(height: 12),
        OutlinedButton.icon(
          onPressed: _loading || _busy ? null : _load,
          icon: const Icon(Icons.refresh),
          label: const Text('Actualiser depuis le serveur'),
        ),
        TextButton(onPressed: _busy ? null : _signOut, child: Text(_busy ? 'Opération en cours…' : 'Se déconnecter de cet appareil')),
      ],
    );
  }
}
