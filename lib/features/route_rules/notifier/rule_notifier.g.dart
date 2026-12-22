// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'rule_notifier.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(RuleNotifier)
final ruleNotifierProvider = RuleNotifierFamily._();

final class RuleNotifierProvider extends $NotifierProvider<RuleNotifier, Rule> {
  RuleNotifierProvider._({
    required RuleNotifierFamily super.from,
    required int? super.argument,
  }) : super(
         retry: null,
         name: r'ruleNotifierProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$ruleNotifierHash();

  @override
  String toString() {
    return r'ruleNotifierProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  RuleNotifier create() => RuleNotifier();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(Rule value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<Rule>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is RuleNotifierProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$ruleNotifierHash() => r'6e9498502a0fadb84572b248f507f25b1a93d3ab';

final class RuleNotifierFamily extends $Family
    with $ClassFamilyOverride<RuleNotifier, Rule, Rule, Rule, int?> {
  RuleNotifierFamily._()
    : super(
        retry: null,
        name: r'ruleNotifierProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  RuleNotifierProvider call(int? listOrder) =>
      RuleNotifierProvider._(argument: listOrder, from: this);

  @override
  String toString() => r'ruleNotifierProvider';
}

abstract class _$RuleNotifier extends $Notifier<Rule> {
  late final _$args = ref.$arg as int?;
  int? get listOrder => _$args;

  Rule build(int? listOrder);
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<Rule, Rule>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<Rule, Rule>,
              Rule,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, () => build(_$args));
  }
}

@ProviderFor(isRuleEdited)
final isRuleEditedProvider = IsRuleEditedFamily._();

final class IsRuleEditedProvider extends $FunctionalProvider<bool, bool, bool>
    with $Provider<bool> {
  IsRuleEditedProvider._({
    required IsRuleEditedFamily super.from,
    required int? super.argument,
  }) : super(
         retry: null,
         name: r'isRuleEditedProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$isRuleEditedHash();

  @override
  String toString() {
    return r'isRuleEditedProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $ProviderElement<bool> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  bool create(Ref ref) {
    final argument = this.argument as int?;
    return isRuleEdited(ref, argument);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(bool value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<bool>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is IsRuleEditedProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$isRuleEditedHash() => r'756b29e2a826d9cf0a10457c05469af3eb578302';

final class IsRuleEditedFamily extends $Family
    with $FunctionalFamilyOverride<bool, int?> {
  IsRuleEditedFamily._()
    : super(
        retry: null,
        name: r'isRuleEditedProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  IsRuleEditedProvider call(int? listOrder) =>
      IsRuleEditedProvider._(argument: listOrder, from: this);

  @override
  String toString() => r'isRuleEditedProvider';
}

@ProviderFor(DialogCheckboxNotifier)
final dialogCheckboxNotifierProvider = DialogCheckboxNotifierFamily._();

final class DialogCheckboxNotifierProvider
    extends $NotifierProvider<DialogCheckboxNotifier, List<ProtobufEnum>> {
  DialogCheckboxNotifierProvider._({
    required DialogCheckboxNotifierFamily super.from,
    required List<ProtobufEnum> super.argument,
  }) : super(
         retry: null,
         name: r'dialogCheckboxNotifierProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$dialogCheckboxNotifierHash();

  @override
  String toString() {
    return r'dialogCheckboxNotifierProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  DialogCheckboxNotifier create() => DialogCheckboxNotifier();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(List<ProtobufEnum> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<List<ProtobufEnum>>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is DialogCheckboxNotifierProvider &&
        other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$dialogCheckboxNotifierHash() =>
    r'e09b75fca88ad575ad764f46eddfc1ef548547e2';

final class DialogCheckboxNotifierFamily extends $Family
    with
        $ClassFamilyOverride<
          DialogCheckboxNotifier,
          List<ProtobufEnum>,
          List<ProtobufEnum>,
          List<ProtobufEnum>,
          List<ProtobufEnum>
        > {
  DialogCheckboxNotifierFamily._()
    : super(
        retry: null,
        name: r'dialogCheckboxNotifierProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  DialogCheckboxNotifierProvider call(List<ProtobufEnum> selected) =>
      DialogCheckboxNotifierProvider._(argument: selected, from: this);

  @override
  String toString() => r'dialogCheckboxNotifierProvider';
}

abstract class _$DialogCheckboxNotifier extends $Notifier<List<ProtobufEnum>> {
  late final _$args = ref.$arg as List<ProtobufEnum>;
  List<ProtobufEnum> get selected => _$args;

  List<ProtobufEnum> build(List<ProtobufEnum> selected);
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<List<ProtobufEnum>, List<ProtobufEnum>>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<List<ProtobufEnum>, List<ProtobufEnum>>,
              List<ProtobufEnum>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, () => build(_$args));
  }
}
