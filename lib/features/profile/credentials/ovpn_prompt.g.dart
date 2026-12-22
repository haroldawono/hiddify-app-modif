// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'ovpn_prompt.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Asks the user for what an OpenVPN server of the active profile needs (see [OvpnNeed]), saves it
/// in the profile and connects again. It asks once for each proxy and error in a connection, and
/// again when the answer it saved is refused too (a password typed wrong).

@ProviderFor(OvpnPrompt)
final ovpnPromptProvider = OvpnPromptProvider._();

/// Asks the user for what an OpenVPN server of the active profile needs (see [OvpnNeed]), saves it
/// in the profile and connects again. It asks once for each proxy and error in a connection, and
/// again when the answer it saved is refused too (a password typed wrong).
final class OvpnPromptProvider extends $NotifierProvider<OvpnPrompt, void> {
  /// Asks the user for what an OpenVPN server of the active profile needs (see [OvpnNeed]), saves it
  /// in the profile and connects again. It asks once for each proxy and error in a connection, and
  /// again when the answer it saved is refused too (a password typed wrong).
  OvpnPromptProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'ovpnPromptProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$ovpnPromptHash();

  @$internal
  @override
  OvpnPrompt create() => OvpnPrompt();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(void value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<void>(value),
    );
  }
}

String _$ovpnPromptHash() => r'eb76f36bcb252ca6c53282678bb012a867604069';

/// Asks the user for what an OpenVPN server of the active profile needs (see [OvpnNeed]), saves it
/// in the profile and connects again. It asks once for each proxy and error in a connection, and
/// again when the answer it saved is refused too (a password typed wrong).

abstract class _$OvpnPrompt extends $Notifier<void> {
  void build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<void, void>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<void, void>,
              void,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
