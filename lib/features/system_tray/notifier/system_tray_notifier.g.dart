// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'system_tray_notifier.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(SystemTrayNotifier)
final systemTrayNotifierProvider = SystemTrayNotifierProvider._();

final class SystemTrayNotifierProvider
    extends $AsyncNotifierProvider<SystemTrayNotifier, void> {
  SystemTrayNotifierProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'systemTrayNotifierProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$systemTrayNotifierHash();

  @$internal
  @override
  SystemTrayNotifier create() => SystemTrayNotifier();
}

String _$systemTrayNotifierHash() =>
    r'24ddcda6b4d82690abd92518f4d66ea10952017a';

abstract class _$SystemTrayNotifier extends $AsyncNotifier<void> {
  FutureOr<void> build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<AsyncValue<void>, void>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AsyncValue<void>, void>,
              AsyncValue<void>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
