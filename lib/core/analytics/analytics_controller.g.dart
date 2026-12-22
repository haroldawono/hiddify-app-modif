// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'analytics_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(AnalyticsController)
final analyticsControllerProvider = AnalyticsControllerProvider._();

final class AnalyticsControllerProvider
    extends $AsyncNotifierProvider<AnalyticsController, bool> {
  AnalyticsControllerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'analyticsControllerProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$analyticsControllerHash();

  @$internal
  @override
  AnalyticsController create() => AnalyticsController();
}

String _$analyticsControllerHash() =>
    r'0c5217b1be1f2b82f937b956312120070085543a';

abstract class _$AnalyticsController extends $AsyncNotifier<bool> {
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
