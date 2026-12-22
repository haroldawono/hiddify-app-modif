// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'reset_tunnel_notifier.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(ResetTunnelNotifier)
final resetTunnelNotifierProvider = ResetTunnelNotifierProvider._();

final class ResetTunnelNotifierProvider
    extends $AsyncNotifierProvider<ResetTunnelNotifier, void> {
  ResetTunnelNotifierProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'resetTunnelNotifierProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$resetTunnelNotifierHash();

  @$internal
  @override
  ResetTunnelNotifier create() => ResetTunnelNotifier();
}

String _$resetTunnelNotifierHash() =>
    r'ab13958ae708b581fdb5c90bb7930515ffead807';

abstract class _$ResetTunnelNotifier extends $AsyncNotifier<void> {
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
