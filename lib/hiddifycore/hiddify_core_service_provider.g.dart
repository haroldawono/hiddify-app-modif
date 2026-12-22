// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'hiddify_core_service_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(hiddifyCoreService)
final hiddifyCoreServiceProvider = HiddifyCoreServiceProvider._();

final class HiddifyCoreServiceProvider
    extends
        $FunctionalProvider<
          HiddifyCoreService,
          HiddifyCoreService,
          HiddifyCoreService
        >
    with $Provider<HiddifyCoreService> {
  HiddifyCoreServiceProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'hiddifyCoreServiceProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$hiddifyCoreServiceHash();

  @$internal
  @override
  $ProviderElement<HiddifyCoreService> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  HiddifyCoreService create(Ref ref) {
    return hiddifyCoreService(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(HiddifyCoreService value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<HiddifyCoreService>(value),
    );
  }
}

String _$hiddifyCoreServiceHash() =>
    r'7904f192b2e05d98b81adcedd54bcbf42bc9a784';
