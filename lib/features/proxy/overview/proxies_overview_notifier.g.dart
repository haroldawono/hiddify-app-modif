// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'proxies_overview_notifier.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(ProxiesSortNotifier)
final proxiesSortNotifierProvider = ProxiesSortNotifierProvider._();

final class ProxiesSortNotifierProvider
    extends $NotifierProvider<ProxiesSortNotifier, ProxiesSort> {
  ProxiesSortNotifierProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'proxiesSortNotifierProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$proxiesSortNotifierHash();

  @$internal
  @override
  ProxiesSortNotifier create() => ProxiesSortNotifier();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(ProxiesSort value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<ProxiesSort>(value),
    );
  }
}

String _$proxiesSortNotifierHash() =>
    r'cf279518d5aa1b2d039853ef1bc0fe8c21238fd0';

abstract class _$ProxiesSortNotifier extends $Notifier<ProxiesSort> {
  ProxiesSort build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<ProxiesSort, ProxiesSort>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<ProxiesSort, ProxiesSort>,
              ProxiesSort,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

@ProviderFor(ProxyPingStyleNotifier)
final proxyPingStyleNotifierProvider = ProxyPingStyleNotifierProvider._();

final class ProxyPingStyleNotifierProvider
    extends $NotifierProvider<ProxyPingStyleNotifier, ProxyPingStyle> {
  ProxyPingStyleNotifierProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'proxyPingStyleNotifierProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$proxyPingStyleNotifierHash();

  @$internal
  @override
  ProxyPingStyleNotifier create() => ProxyPingStyleNotifier();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(ProxyPingStyle value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<ProxyPingStyle>(value),
    );
  }
}

String _$proxyPingStyleNotifierHash() =>
    r'7971a982870fe32be17478b68c104a27a0705b55';

abstract class _$ProxyPingStyleNotifier extends $Notifier<ProxyPingStyle> {
  ProxyPingStyle build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<ProxyPingStyle, ProxyPingStyle>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<ProxyPingStyle, ProxyPingStyle>,
              ProxyPingStyle,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

/// What the flag of a proxy shows (the "Flag shows" menu): by default its exit's country, with its
/// server's in a bubble over it when they differ.

@ProviderFor(ProxyFlagNotifier)
final proxyFlagNotifierProvider = ProxyFlagNotifierProvider._();

/// What the flag of a proxy shows (the "Flag shows" menu): by default its exit's country, with its
/// server's in a bubble over it when they differ.
final class ProxyFlagNotifierProvider
    extends $NotifierProvider<ProxyFlagNotifier, ProxyFlag> {
  /// What the flag of a proxy shows (the "Flag shows" menu): by default its exit's country, with its
  /// server's in a bubble over it when they differ.
  ProxyFlagNotifierProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'proxyFlagNotifierProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$proxyFlagNotifierHash();

  @$internal
  @override
  ProxyFlagNotifier create() => ProxyFlagNotifier();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(ProxyFlag value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<ProxyFlag>(value),
    );
  }
}

String _$proxyFlagNotifierHash() => r'9fb79689330af3a44c66e872df605d583068e6f8';

/// What the flag of a proxy shows (the "Flag shows" menu): by default its exit's country, with its
/// server's in a bubble over it when they differ.

abstract class _$ProxyFlagNotifier extends $Notifier<ProxyFlag> {
  ProxyFlag build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<ProxyFlag, ProxyFlag>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<ProxyFlag, ProxyFlag>,
              ProxyFlag,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

@ProviderFor(ProxiesOverviewNotifier)
final proxiesOverviewNotifierProvider = ProxiesOverviewNotifierProvider._();

final class ProxiesOverviewNotifierProvider
    extends $StreamNotifierProvider<ProxiesOverviewNotifier, OutboundGroup?> {
  ProxiesOverviewNotifierProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'proxiesOverviewNotifierProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$proxiesOverviewNotifierHash();

  @$internal
  @override
  ProxiesOverviewNotifier create() => ProxiesOverviewNotifier();
}

String _$proxiesOverviewNotifierHash() =>
    r'c3d63705e9c4e6cf33967c268dee3415c22ee3af';

abstract class _$ProxiesOverviewNotifier
    extends $StreamNotifier<OutboundGroup?> {
  Stream<OutboundGroup?> build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<AsyncValue<OutboundGroup?>, OutboundGroup?>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AsyncValue<OutboundGroup?>, OutboundGroup?>,
              AsyncValue<OutboundGroup?>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
