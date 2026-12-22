// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_updater.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// How this copy of the app was installed (InstallKind.detect).

@ProviderFor(installKind)
final installKindProvider = InstallKindProvider._();

/// How this copy of the app was installed (InstallKind.detect).

final class InstallKindProvider
    extends $FunctionalProvider<InstallKind, InstallKind, InstallKind>
    with $Provider<InstallKind> {
  /// How this copy of the app was installed (InstallKind.detect).
  InstallKindProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'installKindProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$installKindHash();

  @$internal
  @override
  $ProviderElement<InstallKind> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  InstallKind create(Ref ref) {
    return installKind(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(InstallKind value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<InstallKind>(value),
    );
  }
}

String _$installKindHash() => r'506b2ed64b9ae8ff84f4f288097945f95e392850';

/// Downloads the update for this install and starts its installer: the APK for the device, the
/// Windows setup, the AppImage (which takes the running one's place), the Debian package or the
/// macOS disk image. Other installs, and a release without the file, open the release page.

@ProviderFor(AppUpdater)
final appUpdaterProvider = AppUpdaterProvider._();

/// Downloads the update for this install and starts its installer: the APK for the device, the
/// Windows setup, the AppImage (which takes the running one's place), the Debian package or the
/// macOS disk image. Other installs, and a release without the file, open the release page.
final class AppUpdaterProvider
    extends $NotifierProvider<AppUpdater, AppUpdaterState> {
  /// Downloads the update for this install and starts its installer: the APK for the device, the
  /// Windows setup, the AppImage (which takes the running one's place), the Debian package or the
  /// macOS disk image. Other installs, and a release without the file, open the release page.
  AppUpdaterProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'appUpdaterProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$appUpdaterHash();

  @$internal
  @override
  AppUpdater create() => AppUpdater();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AppUpdaterState value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AppUpdaterState>(value),
    );
  }
}

String _$appUpdaterHash() => r'9d53308890fcfdd8002cdce2638bd7844d897b20';

/// Downloads the update for this install and starts its installer: the APK for the device, the
/// Windows setup, the AppImage (which takes the running one's place), the Debian package or the
/// macOS disk image. Other installs, and a release without the file, open the release page.

abstract class _$AppUpdater extends $Notifier<AppUpdaterState> {
  AppUpdaterState build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<AppUpdaterState, AppUpdaterState>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AppUpdaterState, AppUpdaterState>,
              AppUpdaterState,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
