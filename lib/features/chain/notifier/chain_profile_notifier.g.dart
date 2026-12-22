// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'chain_profile_notifier.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(ChainProfileNotifier)
final chainProfileNotifierProvider = ChainProfileNotifierFamily._();

final class ChainProfileNotifierProvider
    extends $AsyncNotifierProvider<ChainProfileNotifier, ProfileEntity?> {
  ChainProfileNotifierProvider._({
    required ChainProfileNotifierFamily super.from,
    required ChainType super.argument,
  }) : super(
         retry: null,
         name: r'chainProfileNotifierProvider',
         isAutoDispose: false,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$chainProfileNotifierHash();

  @override
  String toString() {
    return r'chainProfileNotifierProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  ChainProfileNotifier create() => ChainProfileNotifier();

  @override
  bool operator ==(Object other) {
    return other is ChainProfileNotifierProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$chainProfileNotifierHash() =>
    r'33e6ca80412e7b73b5b6fab7ea829949f4ec8c69';

final class ChainProfileNotifierFamily extends $Family
    with
        $ClassFamilyOverride<
          ChainProfileNotifier,
          AsyncValue<ProfileEntity?>,
          ProfileEntity?,
          FutureOr<ProfileEntity?>,
          ChainType
        > {
  ChainProfileNotifierFamily._()
    : super(
        retry: null,
        name: r'chainProfileNotifierProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: false,
      );

  ChainProfileNotifierProvider call(ChainType type) =>
      ChainProfileNotifierProvider._(argument: type, from: this);

  @override
  String toString() => r'chainProfileNotifierProvider';
}

abstract class _$ChainProfileNotifier extends $AsyncNotifier<ProfileEntity?> {
  late final _$args = ref.$arg as ChainType;
  ChainType get type => _$args;

  FutureOr<ProfileEntity?> build(ChainType type);
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<AsyncValue<ProfileEntity?>, ProfileEntity?>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AsyncValue<ProfileEntity?>, ProfileEntity?>,
              AsyncValue<ProfileEntity?>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, () => build(_$args));
  }
}
