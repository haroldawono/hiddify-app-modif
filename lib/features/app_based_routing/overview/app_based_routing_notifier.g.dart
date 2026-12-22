// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_based_routing_notifier.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(AppBasedRouting)
final appBasedRoutingProvider = AppBasedRoutingProvider._();

final class AppBasedRoutingProvider
    extends $AsyncNotifierProvider<AppBasedRouting, void> {
  AppBasedRoutingProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'appBasedRoutingProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$appBasedRoutingHash();

  @$internal
  @override
  AppBasedRouting create() => AppBasedRouting();
}

String _$appBasedRoutingHash() => r'310ef14a3e0dee669f98b9ff4c6d892c6be1445e';

abstract class _$AppBasedRouting extends $AsyncNotifier<void> {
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
