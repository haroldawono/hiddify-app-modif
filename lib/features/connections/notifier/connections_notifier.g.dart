// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'connections_notifier.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// The connections the core carries, as the core lists them every second: null while not
/// connected. Only while the connections page watches it.

@ProviderFor(ConnectionsNotifier)
final connectionsNotifierProvider = ConnectionsNotifierProvider._();

/// The connections the core carries, as the core lists them every second: null while not
/// connected. Only while the connections page watches it.
final class ConnectionsNotifierProvider
    extends $StreamNotifierProvider<ConnectionsNotifier, ConnectionList?> {
  /// The connections the core carries, as the core lists them every second: null while not
  /// connected. Only while the connections page watches it.
  ConnectionsNotifierProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'connectionsNotifierProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$connectionsNotifierHash();

  @$internal
  @override
  ConnectionsNotifier create() => ConnectionsNotifier();
}

String _$connectionsNotifierHash() =>
    r'9e8212679089108fcfe1d81f66c1ee93e30d394c';

/// The connections the core carries, as the core lists them every second: null while not
/// connected. Only while the connections page watches it.

abstract class _$ConnectionsNotifier extends $StreamNotifier<ConnectionList?> {
  Stream<ConnectionList?> build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<AsyncValue<ConnectionList?>, ConnectionList?>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AsyncValue<ConnectionList?>, ConnectionList?>,
              AsyncValue<ConnectionList?>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

/// The last route test: null before the first, loading while it runs.

@ProviderFor(RouteTestNotifier)
final routeTestNotifierProvider = RouteTestNotifierProvider._();

/// The last route test: null before the first, loading while it runs.
final class RouteTestNotifierProvider
    extends
        $NotifierProvider<RouteTestNotifier, AsyncValue<RouteTestResponse>?> {
  /// The last route test: null before the first, loading while it runs.
  RouteTestNotifierProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'routeTestNotifierProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$routeTestNotifierHash();

  @$internal
  @override
  RouteTestNotifier create() => RouteTestNotifier();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AsyncValue<RouteTestResponse>? value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AsyncValue<RouteTestResponse>?>(
        value,
      ),
    );
  }
}

String _$routeTestNotifierHash() => r'04239505c2e417b973628cf2d626ecb76c6dc715';

/// The last route test: null before the first, loading while it runs.

abstract class _$RouteTestNotifier
    extends $Notifier<AsyncValue<RouteTestResponse>?> {
  AsyncValue<RouteTestResponse>? build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref =
        this.ref
            as $Ref<
              AsyncValue<RouteTestResponse>?,
              AsyncValue<RouteTestResponse>?
            >;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<
                AsyncValue<RouteTestResponse>?,
                AsyncValue<RouteTestResponse>?
              >,
              AsyncValue<RouteTestResponse>?,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
