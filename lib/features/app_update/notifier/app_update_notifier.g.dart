// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_update_notifier.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// The store's own update prompt, where a store lookup works: Google Play, and the App Store on
/// iOS. Null elsewhere: outside a store the app checks its releases itself (AppUpdateNotifier),
/// the Mac App Store and the Microsoft Store update their apps on their own, and a Mac App Store
/// lookup by bundle id would find the iOS app, which has the same one.

@ProviderFor(upgrader)
final upgraderProvider = UpgraderProvider._();

/// The store's own update prompt, where a store lookup works: Google Play, and the App Store on
/// iOS. Null elsewhere: outside a store the app checks its releases itself (AppUpdateNotifier),
/// the Mac App Store and the Microsoft Store update their apps on their own, and a Mac App Store
/// lookup by bundle id would find the iOS app, which has the same one.

final class UpgraderProvider
    extends $FunctionalProvider<Upgrader?, Upgrader?, Upgrader?>
    with $Provider<Upgrader?> {
  /// The store's own update prompt, where a store lookup works: Google Play, and the App Store on
  /// iOS. Null elsewhere: outside a store the app checks its releases itself (AppUpdateNotifier),
  /// the Mac App Store and the Microsoft Store update their apps on their own, and a Mac App Store
  /// lookup by bundle id would find the iOS app, which has the same one.
  UpgraderProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'upgraderProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$upgraderHash();

  @$internal
  @override
  $ProviderElement<Upgrader?> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  Upgrader? create(Ref ref) {
    return upgrader(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(Upgrader? value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<Upgrader?>(value),
    );
  }
}

String _$upgraderHash() => r'9ce5b6486d3f35d7f9ca1b51d046ca46b2446ab3';

@ProviderFor(AppUpdateNotifier)
final appUpdateNotifierProvider = AppUpdateNotifierProvider._();

final class AppUpdateNotifierProvider
    extends $NotifierProvider<AppUpdateNotifier, AppUpdateState> {
  AppUpdateNotifierProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'appUpdateNotifierProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$appUpdateNotifierHash();

  @$internal
  @override
  AppUpdateNotifier create() => AppUpdateNotifier();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AppUpdateState value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AppUpdateState>(value),
    );
  }
}

String _$appUpdateNotifierHash() => r'cb026be460e03fb96a303cfd39b8695c7a4ae18b';

abstract class _$AppUpdateNotifier extends $Notifier<AppUpdateState> {
  AppUpdateState build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<AppUpdateState, AppUpdateState>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AppUpdateState, AppUpdateState>,
              AppUpdateState,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
