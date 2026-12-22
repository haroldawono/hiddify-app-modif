// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'profile_details_notifier.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(ProfileDetailsNotifier)
final profileDetailsNotifierProvider = ProfileDetailsNotifierFamily._();

final class ProfileDetailsNotifierProvider
    extends
        $AsyncNotifierProvider<ProfileDetailsNotifier, ProfileDetailsState> {
  ProfileDetailsNotifierProvider._({
    required ProfileDetailsNotifierFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'profileDetailsNotifierProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$profileDetailsNotifierHash();

  @override
  String toString() {
    return r'profileDetailsNotifierProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  ProfileDetailsNotifier create() => ProfileDetailsNotifier();

  @override
  bool operator ==(Object other) {
    return other is ProfileDetailsNotifierProvider &&
        other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$profileDetailsNotifierHash() =>
    r'cc35b1ac9e617172f0281613d1581afa7ba1ea87';

final class ProfileDetailsNotifierFamily extends $Family
    with
        $ClassFamilyOverride<
          ProfileDetailsNotifier,
          AsyncValue<ProfileDetailsState>,
          ProfileDetailsState,
          FutureOr<ProfileDetailsState>,
          String
        > {
  ProfileDetailsNotifierFamily._()
    : super(
        retry: null,
        name: r'profileDetailsNotifierProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  ProfileDetailsNotifierProvider call(String id) =>
      ProfileDetailsNotifierProvider._(argument: id, from: this);

  @override
  String toString() => r'profileDetailsNotifierProvider';
}

abstract class _$ProfileDetailsNotifier
    extends $AsyncNotifier<ProfileDetailsState> {
  late final _$args = ref.$arg as String;
  String get id => _$args;

  FutureOr<ProfileDetailsState> build(String id);
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref =
        this.ref as $Ref<AsyncValue<ProfileDetailsState>, ProfileDetailsState>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AsyncValue<ProfileDetailsState>, ProfileDetailsState>,
              AsyncValue<ProfileDetailsState>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, () => build(_$args));
  }
}
