// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'routing_config_notifier.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(RoutingConfigNotifier)
final routingConfigNotifierProvider = RoutingConfigNotifierProvider._();

final class RoutingConfigNotifierProvider
    extends $NotifierProvider<RoutingConfigNotifier, RoutingConfig> {
  RoutingConfigNotifierProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'routingConfigNotifierProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$routingConfigNotifierHash();

  @$internal
  @override
  RoutingConfigNotifier create() => RoutingConfigNotifier();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(RoutingConfig value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<RoutingConfig>(value),
    );
  }
}

String _$routingConfigNotifierHash() =>
    r'0f441c301d225f9929279c4869f57096f1cc0afa';

abstract class _$RoutingConfigNotifier extends $Notifier<RoutingConfig> {
  RoutingConfig build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<RoutingConfig, RoutingConfig>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<RoutingConfig, RoutingConfig>,
              RoutingConfig,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
