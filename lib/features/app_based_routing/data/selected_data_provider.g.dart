// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'selected_data_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(appProxyDataSource)
final appProxyDataSourceProvider = AppProxyDataSourceProvider._();

final class AppProxyDataSourceProvider
    extends
        $FunctionalProvider<
          AppProxyDataSource,
          AppProxyDataSource,
          AppProxyDataSource
        >
    with $Provider<AppProxyDataSource> {
  AppProxyDataSourceProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'appProxyDataSourceProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$appProxyDataSourceHash();

  @$internal
  @override
  $ProviderElement<AppProxyDataSource> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  AppProxyDataSource create(Ref ref) {
    return appProxyDataSource(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AppProxyDataSource value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AppProxyDataSource>(value),
    );
  }
}

String _$appProxyDataSourceHash() =>
    r'14ca4642aaa483d2638aef63e377a2b3a0ec3c6f';
