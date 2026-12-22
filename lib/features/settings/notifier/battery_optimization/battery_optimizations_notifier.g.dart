// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'battery_optimizations_notifier.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(BatteryOptimizationNotifier)
final batteryOptimizationNotifierProvider =
    BatteryOptimizationNotifierProvider._();

final class BatteryOptimizationNotifierProvider
    extends $AsyncNotifierProvider<BatteryOptimizationNotifier, bool> {
  BatteryOptimizationNotifierProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'batteryOptimizationNotifierProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$batteryOptimizationNotifierHash();

  @$internal
  @override
  BatteryOptimizationNotifier create() => BatteryOptimizationNotifier();
}

String _$batteryOptimizationNotifierHash() =>
    r'caae6aed289fc849a7e4307c05ce289443815ff2';

abstract class _$BatteryOptimizationNotifier extends $AsyncNotifier<bool> {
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
