// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'rules_notifier.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(RulesNotifier)
final rulesNotifierProvider = RulesNotifierProvider._();

final class RulesNotifierProvider
    extends $NotifierProvider<RulesNotifier, List<Rule>> {
  RulesNotifierProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'rulesNotifierProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$rulesNotifierHash();

  @$internal
  @override
  RulesNotifier create() => RulesNotifier();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(List<Rule> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<List<Rule>>(value),
    );
  }
}

String _$rulesNotifierHash() => r'c445900f4a12ffcdac301b27683d2b43eea8780a';

abstract class _$RulesNotifier extends $Notifier<List<Rule>> {
  List<Rule> build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<List<Rule>, List<Rule>>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<List<Rule>, List<Rule>>,
              List<Rule>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
