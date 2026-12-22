import 'package:hiddify/core/preferences/preferences_provider.dart';
import 'package:hiddify/zephyr/core/zephyr_theme.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

class ZephyrAccentNotifier extends Notifier<String> {
  @override
  String build() {
    final preferences = ref.watch(sharedPreferencesProvider).requireValue;
    final saved = preferences.getString('zephyr_accent') ?? 'ocean';
    return ZephyrTheme.accents.containsKey(saved) ? saved : 'ocean';
  }

  Future<void> select(String name) async {
    if (!ZephyrTheme.accents.containsKey(name)) return;
    state = name;
    final preferences = await ref.read(sharedPreferencesProvider.future);
    await preferences.setString('zephyr_accent', name);
  }
}

final zephyrAccentProvider = NotifierProvider<ZephyrAccentNotifier, String>(ZephyrAccentNotifier.new);
