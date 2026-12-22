// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'generic_list_notifier.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(GenericListNotifier)
final genericListNotifierProvider = GenericListNotifierFamily._();

final class GenericListNotifierProvider
    extends $NotifierProvider<GenericListNotifier, List<dynamic>> {
  GenericListNotifierProvider._({
    required GenericListNotifierFamily super.from,
    required (int?, RuleEnum) super.argument,
  }) : super(
         retry: null,
         name: r'genericListNotifierProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$genericListNotifierHash();

  @override
  String toString() {
    return r'genericListNotifierProvider'
        ''
        '$argument';
  }

  @$internal
  @override
  GenericListNotifier create() => GenericListNotifier();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(List<dynamic> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<List<dynamic>>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is GenericListNotifierProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$genericListNotifierHash() =>
    r'486436f064c5b8c2507e9c87610aeb715953515e';

final class GenericListNotifierFamily extends $Family
    with
        $ClassFamilyOverride<
          GenericListNotifier,
          List<dynamic>,
          List<dynamic>,
          List<dynamic>,
          (int?, RuleEnum)
        > {
  GenericListNotifierFamily._()
    : super(
        retry: null,
        name: r'genericListNotifierProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  GenericListNotifierProvider call(int? ruleListOrder, RuleEnum ruleEnum) =>
      GenericListNotifierProvider._(
        argument: (ruleListOrder, ruleEnum),
        from: this,
      );

  @override
  String toString() => r'genericListNotifierProvider';
}

abstract class _$GenericListNotifier extends $Notifier<List<dynamic>> {
  late final _$args = ref.$arg as (int?, RuleEnum);
  int? get ruleListOrder => _$args.$1;
  RuleEnum get ruleEnum => _$args.$2;

  List<dynamic> build(int? ruleListOrder, RuleEnum ruleEnum);
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<List<dynamic>, List<dynamic>>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<List<dynamic>, List<dynamic>>,
              List<dynamic>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, () => build(_$args.$1, _$args.$2));
  }
}
