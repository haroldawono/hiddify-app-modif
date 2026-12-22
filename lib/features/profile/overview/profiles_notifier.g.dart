// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'profiles_notifier.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(ProfilesSortNotifier)
final profilesSortNotifierProvider = ProfilesSortNotifierProvider._();

final class ProfilesSortNotifierProvider
    extends
        $NotifierProvider<
          ProfilesSortNotifier,
          ({ProfilesSort by, SortMode mode})
        > {
  ProfilesSortNotifierProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'profilesSortNotifierProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$profilesSortNotifierHash();

  @$internal
  @override
  ProfilesSortNotifier create() => ProfilesSortNotifier();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(({ProfilesSort by, SortMode mode}) value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<({ProfilesSort by, SortMode mode})>(
        value,
      ),
    );
  }
}

String _$profilesSortNotifierHash() =>
    r'5b5f1fdffe9625f476fa6fe87b1b9e9ceacbce47';

abstract class _$ProfilesSortNotifier
    extends $Notifier<({ProfilesSort by, SortMode mode})> {
  ({ProfilesSort by, SortMode mode}) build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref =
        this.ref
            as $Ref<
              ({ProfilesSort by, SortMode mode}),
              ({ProfilesSort by, SortMode mode})
            >;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<
                ({ProfilesSort by, SortMode mode}),
                ({ProfilesSort by, SortMode mode})
              >,
              ({ProfilesSort by, SortMode mode}),
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

@ProviderFor(ProfilesNotifier)
final profilesNotifierProvider = ProfilesNotifierProvider._();

final class ProfilesNotifierProvider
    extends $StreamNotifierProvider<ProfilesNotifier, List<ProfileEntity>> {
  ProfilesNotifierProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'profilesNotifierProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$profilesNotifierHash();

  @$internal
  @override
  ProfilesNotifier create() => ProfilesNotifier();
}

String _$profilesNotifierHash() => r'5992ebea8d27de7ac0f72e7467cbad332a82d71f';

abstract class _$ProfilesNotifier extends $StreamNotifier<List<ProfileEntity>> {
  Stream<List<ProfileEntity>> build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref =
        this.ref as $Ref<AsyncValue<List<ProfileEntity>>, List<ProfileEntity>>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AsyncValue<List<ProfileEntity>>, List<ProfileEntity>>,
              AsyncValue<List<ProfileEntity>>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
