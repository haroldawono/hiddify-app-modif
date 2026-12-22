// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'global_hotkeys_notifier.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(hotkeysChannel)
final hotkeysChannelProvider = HotkeysChannelProvider._();

final class HotkeysChannelProvider
    extends $FunctionalProvider<HotkeysChannel, HotkeysChannel, HotkeysChannel>
    with $Provider<HotkeysChannel> {
  HotkeysChannelProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'hotkeysChannelProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$hotkeysChannelHash();

  @$internal
  @override
  $ProviderElement<HotkeysChannel> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  HotkeysChannel create(Ref ref) {
    return hotkeysChannel(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(HotkeysChannel value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<HotkeysChannel>(value),
    );
  }
}

String _$hotkeysChannelHash() => r'433ed7b3b0aa54d85a54ca3ec32b9a5256fc407e';

@ProviderFor(hotkeyActions)
final hotkeyActionsProvider = HotkeyActionsProvider._();

final class HotkeyActionsProvider
    extends $FunctionalProvider<HotkeyActions, HotkeyActions, HotkeyActions>
    with $Provider<HotkeyActions> {
  HotkeyActionsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'hotkeyActionsProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$hotkeyActionsHash();

  @$internal
  @override
  $ProviderElement<HotkeyActions> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  HotkeyActions create(Ref ref) {
    return hotkeyActions(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(HotkeyActions value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<HotkeyActions>(value),
    );
  }
}

String _$hotkeyActionsHash() => r'8febeca7756d467c1af7d524b422b1e4b92db4c6';

/// Registers the global hotkeys the user set ([HotkeyPreferences]) with the system, again whenever
/// one changes, and runs an action when its hotkey is pressed, whichever app has the focus.
///
/// The state is the actions whose hotkey could not be registered: taken by another app, set for
/// both actions, or not supported on this desktop (Wayland). Desktop only.

@ProviderFor(GlobalHotkeysNotifier)
final globalHotkeysNotifierProvider = GlobalHotkeysNotifierProvider._();

/// Registers the global hotkeys the user set ([HotkeyPreferences]) with the system, again whenever
/// one changes, and runs an action when its hotkey is pressed, whichever app has the focus.
///
/// The state is the actions whose hotkey could not be registered: taken by another app, set for
/// both actions, or not supported on this desktop (Wayland). Desktop only.
final class GlobalHotkeysNotifierProvider
    extends $NotifierProvider<GlobalHotkeysNotifier, Set<HotkeyAction>> {
  /// Registers the global hotkeys the user set ([HotkeyPreferences]) with the system, again whenever
  /// one changes, and runs an action when its hotkey is pressed, whichever app has the focus.
  ///
  /// The state is the actions whose hotkey could not be registered: taken by another app, set for
  /// both actions, or not supported on this desktop (Wayland). Desktop only.
  GlobalHotkeysNotifierProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'globalHotkeysNotifierProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$globalHotkeysNotifierHash();

  @$internal
  @override
  GlobalHotkeysNotifier create() => GlobalHotkeysNotifier();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(Set<HotkeyAction> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<Set<HotkeyAction>>(value),
    );
  }
}

String _$globalHotkeysNotifierHash() =>
    r'1fc0e5cc183b94f76f4d9610963298ce0d2af4c4';

/// Registers the global hotkeys the user set ([HotkeyPreferences]) with the system, again whenever
/// one changes, and runs an action when its hotkey is pressed, whichever app has the focus.
///
/// The state is the actions whose hotkey could not be registered: taken by another app, set for
/// both actions, or not supported on this desktop (Wayland). Desktop only.

abstract class _$GlobalHotkeysNotifier extends $Notifier<Set<HotkeyAction>> {
  Set<HotkeyAction> build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<Set<HotkeyAction>, Set<HotkeyAction>>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<Set<HotkeyAction>, Set<HotkeyAction>>,
              Set<HotkeyAction>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
