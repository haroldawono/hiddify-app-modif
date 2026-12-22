// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'auto_start_notifier.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(AutoStartNotifier)
final autoStartNotifierProvider = AutoStartNotifierProvider._();

final class AutoStartNotifierProvider
    extends $AsyncNotifierProvider<AutoStartNotifier, bool> {
  AutoStartNotifierProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'autoStartNotifierProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$autoStartNotifierHash();

  @$internal
  @override
  AutoStartNotifier create() => AutoStartNotifier();
}

String _$autoStartNotifierHash() => r'3a3bf2ee1d004afbb0691f85747cf5ec825b57cd';

abstract class _$AutoStartNotifier extends $AsyncNotifier<bool> {
  FutureOr<bool> build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<AsyncValue<bool>, bool>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AsyncValue<bool>, bool>,
              AsyncValue<bool>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
