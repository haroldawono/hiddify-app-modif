import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:hiddify/zephyr/data/zephyr_session_repository.dart';
import 'package:hiddify/zephyr/domain/activation_models.dart';

class ZephyrConnectionNotifier extends Notifier<bool> {
  final List<String> events = <String>[];

  @override
  bool build() => false;

  bool get isConnected => state;

  Future<void> connect() async {
    events.add('connecting');
    await Future<void>.delayed(const Duration(milliseconds: 250));
    state = true;
    events.add('connected');
  }

  Future<void> disconnect() async {
    if (!state) return;
    events.add('disconnecting');
    await Future<void>.delayed(const Duration(milliseconds: 150));
    state = false;
    events.add('disconnected');
  }
}

final zephyrConnectionControllerProvider = NotifierProvider<ZephyrConnectionNotifier, bool>(
  ZephyrConnectionNotifier.new,
);

/// L'état bloqué n'est publié qu'après confirmation de déconnexion du tunnel.
Future<void> blockAccess(WidgetRef ref, BlockReason reason) async {
  final connection = ref.read(zephyrConnectionControllerProvider.notifier);
  await connection.disconnect();
  await ref.read(zephyrSessionRepositoryProvider).setBlocked(reason);
}
