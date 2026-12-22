// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_control_notifier.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Control of the running app from the command line: `HiddifyCli app status|connect|...`
/// (hiddify-core cmd/cmd_app.go). The core relays each request (AppControl) to this listener,
/// which does what the app's own buttons do and answers with a text for the terminal.
///
/// Desktop only. The listener lives on the front core's channel, which is replaced whenever the core
/// is set up again; it subscribes again on [coreRestartSignalProvider] and when its stream ends.

@ProviderFor(AppControlNotifier)
final appControlNotifierProvider = AppControlNotifierProvider._();

/// Control of the running app from the command line: `HiddifyCli app status|connect|...`
/// (hiddify-core cmd/cmd_app.go). The core relays each request (AppControl) to this listener,
/// which does what the app's own buttons do and answers with a text for the terminal.
///
/// Desktop only. The listener lives on the front core's channel, which is replaced whenever the core
/// is set up again; it subscribes again on [coreRestartSignalProvider] and when its stream ends.
final class AppControlNotifierProvider
    extends $AsyncNotifierProvider<AppControlNotifier, void> {
  /// Control of the running app from the command line: `HiddifyCli app status|connect|...`
  /// (hiddify-core cmd/cmd_app.go). The core relays each request (AppControl) to this listener,
  /// which does what the app's own buttons do and answers with a text for the terminal.
  ///
  /// Desktop only. The listener lives on the front core's channel, which is replaced whenever the core
  /// is set up again; it subscribes again on [coreRestartSignalProvider] and when its stream ends.
  AppControlNotifierProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'appControlNotifierProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$appControlNotifierHash();

  @$internal
  @override
  AppControlNotifier create() => AppControlNotifier();
}

String _$appControlNotifierHash() =>
    r'283fe13441b7e8ff9fe0dffbf276bba4f0928435';

/// Control of the running app from the command line: `HiddifyCli app status|connect|...`
/// (hiddify-core cmd/cmd_app.go). The core relays each request (AppControl) to this listener,
/// which does what the app's own buttons do and answers with a text for the terminal.
///
/// Desktop only. The listener lives on the front core's channel, which is replaced whenever the core
/// is set up again; it subscribes again on [coreRestartSignalProvider] and when its stream ends.

abstract class _$AppControlNotifier extends $AsyncNotifier<void> {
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
