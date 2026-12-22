// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'logs_overview_notifier.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Reads the in-memory ring rather than the engine's gRPC stream.
///
/// The ring holds every category — core, sing-box, app, boot — so the page shows the
/// whole picture instead of only what the engine said, and it has history the
/// moment it opens.
///
/// Nothing is pushed here. The ring bumps a revision counter as records
/// arrive and this polls it, so one log line never costs one rebuild.

@ProviderFor(LogsOverviewNotifier)
final logsOverviewNotifierProvider = LogsOverviewNotifierProvider._();

/// Reads the in-memory ring rather than the engine's gRPC stream.
///
/// The ring holds every category — core, sing-box, app, boot — so the page shows the
/// whole picture instead of only what the engine said, and it has history the
/// moment it opens.
///
/// Nothing is pushed here. The ring bumps a revision counter as records
/// arrive and this polls it, so one log line never costs one rebuild.
final class LogsOverviewNotifierProvider
    extends $NotifierProvider<LogsOverviewNotifier, LogsOverviewState> {
  /// Reads the in-memory ring rather than the engine's gRPC stream.
  ///
  /// The ring holds every category — core, sing-box, app, boot — so the page shows the
  /// whole picture instead of only what the engine said, and it has history the
  /// moment it opens.
  ///
  /// Nothing is pushed here. The ring bumps a revision counter as records
  /// arrive and this polls it, so one log line never costs one rebuild.
  LogsOverviewNotifierProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'logsOverviewNotifierProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$logsOverviewNotifierHash();

  @$internal
  @override
  LogsOverviewNotifier create() => LogsOverviewNotifier();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(LogsOverviewState value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<LogsOverviewState>(value),
    );
  }
}

String _$logsOverviewNotifierHash() =>
    r'618fe9262f7a9cfa63040de92f602fda85446c7c';

/// Reads the in-memory ring rather than the engine's gRPC stream.
///
/// The ring holds every category — core, sing-box, app, boot — so the page shows the
/// whole picture instead of only what the engine said, and it has history the
/// moment it opens.
///
/// Nothing is pushed here. The ring bumps a revision counter as records
/// arrive and this polls it, so one log line never costs one rebuild.

abstract class _$LogsOverviewNotifier extends $Notifier<LogsOverviewState> {
  LogsOverviewState build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<LogsOverviewState, LogsOverviewState>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<LogsOverviewState, LogsOverviewState>,
              LogsOverviewState,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
