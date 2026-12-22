// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'connection_notifier.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(ConnectionNotifier)
final connectionNotifierProvider = ConnectionNotifierProvider._();

final class ConnectionNotifierProvider
    extends $StreamNotifierProvider<ConnectionNotifier, ConnectionStatus> {
  ConnectionNotifierProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'connectionNotifierProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$connectionNotifierHash();

  @$internal
  @override
  ConnectionNotifier create() => ConnectionNotifier();
}

String _$connectionNotifierHash() =>
    r'b80b33453794317134323b847cead7d4affbf294';

abstract class _$ConnectionNotifier extends $StreamNotifier<ConnectionStatus> {
  Stream<ConnectionStatus> build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref =
        this.ref as $Ref<AsyncValue<ConnectionStatus>, ConnectionStatus>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AsyncValue<ConnectionStatus>, ConnectionStatus>,
              AsyncValue<ConnectionStatus>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

@ProviderFor(serviceRunning)
final serviceRunningProvider = ServiceRunningProvider._();

final class ServiceRunningProvider extends $FunctionalProvider<bool, bool, bool>
    with $Provider<bool> {
  ServiceRunningProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'serviceRunningProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$serviceRunningHash();

  @$internal
  @override
  $ProviderElement<bool> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  bool create(Ref ref) {
    return serviceRunning(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(bool value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<bool>(value),
    );
  }
}

String _$serviceRunningHash() => r'2f779b543c201004633a280b7da1a1cec8baa226';
