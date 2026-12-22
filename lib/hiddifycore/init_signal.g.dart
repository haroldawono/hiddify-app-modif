// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'init_signal.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(CoreRestartSignal)
final coreRestartSignalProvider = CoreRestartSignalProvider._();

final class CoreRestartSignalProvider
    extends $NotifierProvider<CoreRestartSignal, int> {
  CoreRestartSignalProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'coreRestartSignalProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$coreRestartSignalHash();

  @$internal
  @override
  CoreRestartSignal create() => CoreRestartSignal();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(int value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<int>(value),
    );
  }
}

String _$coreRestartSignalHash() => r'4d6fd5e5cd5e41bcde9ad3ab4499e96c2fee1372';

abstract class _$CoreRestartSignal extends $Notifier<int> {
  int build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<int, int>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<int, int>,
              int,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
