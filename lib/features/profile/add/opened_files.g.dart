// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'opened_files.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Takes the files the system opened with the app and offers to add them as profiles, after the
/// user confirms: another app can open a file with Hiddify without the user's tap in Hiddify. The
/// files wait in native code until the intro is done and the app's pages are up.

@ProviderFor(OpenedProfileFiles)
final openedProfileFilesProvider = OpenedProfileFilesProvider._();

/// Takes the files the system opened with the app and offers to add them as profiles, after the
/// user confirms: another app can open a file with Hiddify without the user's tap in Hiddify. The
/// files wait in native code until the intro is done and the app's pages are up.
final class OpenedProfileFilesProvider
    extends $NotifierProvider<OpenedProfileFiles, void> {
  /// Takes the files the system opened with the app and offers to add them as profiles, after the
  /// user confirms: another app can open a file with Hiddify without the user's tap in Hiddify. The
  /// files wait in native code until the intro is done and the app's pages are up.
  OpenedProfileFilesProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'openedProfileFilesProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$openedProfileFilesHash();

  @$internal
  @override
  OpenedProfileFiles create() => OpenedProfileFiles();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(void value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<void>(value),
    );
  }
}

String _$openedProfileFilesHash() =>
    r'c2db1a12bdcf08a27ad9cff43ec6d95c86705956';

/// Takes the files the system opened with the app and offers to add them as profiles, after the
/// user confirms: another app can open a file with Hiddify without the user's tap in Hiddify. The
/// files wait in native code until the intro is done and the app's pages are up.

abstract class _$OpenedProfileFiles extends $Notifier<void> {
  void build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<void, void>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<void, void>,
              void,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
