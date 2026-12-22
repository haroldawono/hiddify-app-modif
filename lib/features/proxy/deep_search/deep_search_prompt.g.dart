// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'deep_search_prompt.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Offers a deep search when a proxy's search for a way through found nothing in its time (see
/// [deepSearchCandidate]). It asks once for each proxy in a connection: after "Not now" it asks
/// again only once the service has stopped and started again.

@ProviderFor(DeepSearchPrompt)
final deepSearchPromptProvider = DeepSearchPromptProvider._();

/// Offers a deep search when a proxy's search for a way through found nothing in its time (see
/// [deepSearchCandidate]). It asks once for each proxy in a connection: after "Not now" it asks
/// again only once the service has stopped and started again.
final class DeepSearchPromptProvider
    extends $NotifierProvider<DeepSearchPrompt, void> {
  /// Offers a deep search when a proxy's search for a way through found nothing in its time (see
  /// [deepSearchCandidate]). It asks once for each proxy in a connection: after "Not now" it asks
  /// again only once the service has stopped and started again.
  DeepSearchPromptProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'deepSearchPromptProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$deepSearchPromptHash();

  @$internal
  @override
  DeepSearchPrompt create() => DeepSearchPrompt();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(void value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<void>(value),
    );
  }
}

String _$deepSearchPromptHash() => r'c4327116ebd024db35c5342040b1b23f4a86d177';

/// Offers a deep search when a proxy's search for a way through found nothing in its time (see
/// [deepSearchCandidate]). It asks once for each proxy in a connection: after "Not now" it asks
/// again only once the service has stopped and started again.

abstract class _$DeepSearchPrompt extends $Notifier<void> {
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
