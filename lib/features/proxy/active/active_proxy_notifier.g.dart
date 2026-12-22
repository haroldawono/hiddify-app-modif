// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'active_proxy_notifier.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// The core's main proxy list: each group with only the item it selected, and the active chain
/// hop. The active proxy and the home proxy card share this one stream.

@ProviderFor(MainOutboundsNotifier)
final mainOutboundsNotifierProvider = MainOutboundsNotifierProvider._();

/// The core's main proxy list: each group with only the item it selected, and the active chain
/// hop. The active proxy and the home proxy card share this one stream.
final class MainOutboundsNotifierProvider
    extends $StreamNotifierProvider<MainOutboundsNotifier, OutboundGroupList> {
  /// The core's main proxy list: each group with only the item it selected, and the active chain
  /// hop. The active proxy and the home proxy card share this one stream.
  MainOutboundsNotifierProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'mainOutboundsNotifierProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$mainOutboundsNotifierHash();

  @$internal
  @override
  MainOutboundsNotifier create() => MainOutboundsNotifier();
}

String _$mainOutboundsNotifierHash() =>
    r'42b7254016a5de75c096905d50160811b639bc7f';

/// The core's main proxy list: each group with only the item it selected, and the active chain
/// hop. The active proxy and the home proxy card share this one stream.

abstract class _$MainOutboundsNotifier
    extends $StreamNotifier<OutboundGroupList> {
  Stream<OutboundGroupList> build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref =
        this.ref as $Ref<AsyncValue<OutboundGroupList>, OutboundGroupList>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AsyncValue<OutboundGroupList>, OutboundGroupList>,
              AsyncValue<OutboundGroupList>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

@ProviderFor(ActiveProxyNotifier)
final activeProxyNotifierProvider = ActiveProxyNotifierProvider._();

final class ActiveProxyNotifierProvider
    extends $NotifierProvider<ActiveProxyNotifier, AsyncValue<OutboundInfo>> {
  ActiveProxyNotifierProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'activeProxyNotifierProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$activeProxyNotifierHash();

  @$internal
  @override
  ActiveProxyNotifier create() => ActiveProxyNotifier();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AsyncValue<OutboundInfo> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AsyncValue<OutboundInfo>>(value),
    );
  }
}

String _$activeProxyNotifierHash() =>
    r'53095f266688d116795fd23dab6437cdfcd5726d';

abstract class _$ActiveProxyNotifier
    extends $Notifier<AsyncValue<OutboundInfo>> {
  AsyncValue<OutboundInfo> build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref =
        this.ref as $Ref<AsyncValue<OutboundInfo>, AsyncValue<OutboundInfo>>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AsyncValue<OutboundInfo>, AsyncValue<OutboundInfo>>,
              AsyncValue<OutboundInfo>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

/// What the home proxy card shows; null until the core has sent a message.

@ProviderFor(ActiveProxyCard)
final activeProxyCardProvider = ActiveProxyCardProvider._();

/// What the home proxy card shows; null until the core has sent a message.
final class ActiveProxyCardProvider
    extends $NotifierProvider<ActiveProxyCard, ActiveProxyCardData?> {
  /// What the home proxy card shows; null until the core has sent a message.
  ActiveProxyCardProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'activeProxyCardProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$activeProxyCardHash();

  @$internal
  @override
  ActiveProxyCard create() => ActiveProxyCard();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(ActiveProxyCardData? value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<ActiveProxyCardData?>(value),
    );
  }
}

String _$activeProxyCardHash() => r'3a92fec1373d17f7007f4401d6b0853c6560c4f7';

/// What the home proxy card shows; null until the core has sent a message.

abstract class _$ActiveProxyCard extends $Notifier<ActiveProxyCardData?> {
  ActiveProxyCardData? build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<ActiveProxyCardData?, ActiveProxyCardData?>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<ActiveProxyCardData?, ActiveProxyCardData?>,
              ActiveProxyCardData?,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

/// Each step of the path the traffic takes; null while the core is not running or has not sent
/// its list yet.

@ProviderFor(connectionHealth)
final connectionHealthProvider = ConnectionHealthProvider._();

/// Each step of the path the traffic takes; null while the core is not running or has not sent
/// its list yet.

final class ConnectionHealthProvider
    extends
        $FunctionalProvider<
          ConnectionHealth?,
          ConnectionHealth?,
          ConnectionHealth?
        >
    with $Provider<ConnectionHealth?> {
  /// Each step of the path the traffic takes; null while the core is not running or has not sent
  /// its list yet.
  ConnectionHealthProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'connectionHealthProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$connectionHealthHash();

  @$internal
  @override
  $ProviderElement<ConnectionHealth?> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  ConnectionHealth? create(Ref ref) {
    return connectionHealth(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(ConnectionHealth? value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<ConnectionHealth?>(value),
    );
  }
}

String _$connectionHealthHash() => r'ca510009e157d8934166d7b5241d70f2444a0fc2';
