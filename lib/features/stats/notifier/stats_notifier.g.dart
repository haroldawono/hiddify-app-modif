// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'stats_notifier.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(StatsNotifier)
final statsNotifierProvider = StatsNotifierProvider._();

final class StatsNotifierProvider
    extends $StreamNotifierProvider<StatsNotifier, SystemInfo> {
  StatsNotifierProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'statsNotifierProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$statsNotifierHash();

  @$internal
  @override
  StatsNotifier create() => StatsNotifier();
}

String _$statsNotifierHash() => r'417d8c71fe90d88b9fc3c5b8f17ccf85dc22a8b5';

abstract class _$StatsNotifier extends $StreamNotifier<SystemInfo> {
  Stream<SystemInfo> build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<AsyncValue<SystemInfo>, SystemInfo>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AsyncValue<SystemInfo>, SystemInfo>,
              AsyncValue<SystemInfo>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
