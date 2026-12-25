import 'dart:async';
import 'package:flutter/services.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:hiddify/zephyr/data/mock_account_service.dart';
import 'package:hiddify/zephyr/data/zephyr_session_repository.dart';
import 'package:hiddify/zephyr/features/support/support_ui.dart';
import 'package:material_ui/material_ui.dart';

Future<bool> confirm(BuildContext context, String question, String action) async =>
    await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        content: Text(question),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c, false), child: const Text('Annuler')),
          TextButton(
            onPressed: () => Navigator.pop(c, true),
            child: Text(action, style: const TextStyle(color: Color(0xFFFF7A7A))),
          ),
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
  final service = MockAccountService.instance;
  final input = TextEditingController();
  String code = '';
  List<String> devices = [];
  Timer? timer;

  @override
  void initState() {
    super.initState();
    load();
    timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (service.cloneCode != null && mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    timer?.cancel();
    input.dispose();
    super.dispose();
  }

  Future<void> load() async {
    final c = await service.code();
    final d = await service.devices();
    if (mounted)
      setState(() {
        code = c;
        devices = d;
      });
  }

  void say(String m) {
    if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(m)));
  }

  Widget copy(String value) => IconButton(
    icon: const Icon(Icons.copy),
    tooltip: 'Copier',
    onPressed: () {
      Clipboard.setData(ClipboardData(text: value));
      say('Code copié');
    },
  );

  String remaining() {
    final s = service.cloneEnd!.difference(service.now()).inSeconds;
    return s <= 0
        ? 'Code expiré.'
        : 'Valable encore ${s ~/ 60}:${(s % 60).toString().padLeft(2, "0")}, une seule fois.';
  }

  @override
  Widget build(BuildContext context) => SupportScaffold(
    title: 'Mon compte',
    children: [
      ListTile(
        title: Text(code, maxLines: 1, overflow: TextOverflow.ellipsis),
        subtitle: const Text(
          "Garde ce code : en cas de changement de téléphone, ton vendeur s'en sert pour récupérer ton forfait.",
        ),
        trailing: copy(code),
      ),
      const Divider(),
      Text('Mes appareils', style: Theme.of(context).textTheme.titleLarge),
      const ListTile(leading: Icon(Icons.phone_android), title: Text('Ce téléphone (principal)')),
      for (final d in devices)
        ListTile(
          leading: const Icon(Icons.devices),
          title: Text(d.split('|').first, maxLines: 1, overflow: TextOverflow.ellipsis),
          subtitle: Text('lié le ${d.split("|").last.substring(0, 10).split("-").reversed.join("/")}'),
          trailing: TextButton(
            child: const Text('Retirer'),
            onPressed: () async {
              if (!await confirm(context, 'Retirer cet appareil ?', 'Retirer')) return;
              await service.remove(d);
              await load();
              say('Appareil retiré : la place est libre');
            },
          ),
        ),
      const Text('1 appareil supplémentaire inclus. Pour en ajouter d’autres, demande à ton vendeur.'),
      OutlinedButton(onPressed: () => setState(service.newClone), child: const Text('➕ Cloner sur un autre téléphone')),
      if (service.cloneCode != null)
        ListTile(
          title: Text(service.cloneCode!, maxLines: 1, overflow: TextOverflow.ellipsis),
          subtitle: Text(remaining()),
          trailing: copy(service.cloneCode!),
        ),
      const Divider(),
      TextField(
        controller: input,
        decoration: const InputDecoration(labelText: 'Code de clonage (CL-…) ou de parrainage (ZP-…)'),
      ),
      TextButton(
        onPressed: () async {
          final isClone = input.text.trim().toUpperCase().startsWith('CL-');
          final error = isClone ? await service.useClone(input.text) : await service.referral(input.text);
          await load();
          say(error ?? (isClone ? "C'est cloné : mêmes Go, même date." : '🎁 Bonus parrainage reçu !'));
        },
        child: const Text('Valider le code'),
      ),
      ListTile(
        title: const Text('🎁 Parraine un ami : chacun reçoit un bonus.'),
        subtitle: Text('Ton code : $code', maxLines: 1, overflow: TextOverflow.ellipsis),
        trailing: copy(code),
      ),
      TextButton(
        onPressed: () async {
          if (await confirm(context, 'Es-tu sûr ? Tu devras ressaisir un code.', 'Changer')) {
            await ref.read(zephyrSessionRepositoryProvider).signOut();
          }
        },
        child: const Text('Changer de clé / code'),
      ),
    ],
  );
}
