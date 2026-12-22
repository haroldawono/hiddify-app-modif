// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'profile_data_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(profileRepository)
final profileRepositoryProvider = ProfileRepositoryProvider._();

final class ProfileRepositoryProvider
    extends
        $FunctionalProvider<
          AsyncValue<ProfileRepository>,
          ProfileRepository,
          FutureOr<ProfileRepository>
        >
    with
        $FutureModifier<ProfileRepository>,
        $FutureProvider<ProfileRepository> {
  ProfileRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'profileRepositoryProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$profileRepositoryHash();

  @$internal
  @override
  $FutureProviderElement<ProfileRepository> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<ProfileRepository> create(Ref ref) {
    return profileRepository(ref);
  }
}

String _$profileRepositoryHash() => r'96f4f80fce8831a58192d2b50e206b3a0989b4dd';

@ProviderFor(profileDataSource)
final profileDataSourceProvider = ProfileDataSourceProvider._();

final class ProfileDataSourceProvider
    extends
        $FunctionalProvider<
          ProfileDataSource,
          ProfileDataSource,
          ProfileDataSource
        >
    with $Provider<ProfileDataSource> {
  ProfileDataSourceProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'profileDataSourceProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$profileDataSourceHash();

  @$internal
  @override
  $ProviderElement<ProfileDataSource> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  ProfileDataSource create(Ref ref) {
    return profileDataSource(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(ProfileDataSource value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<ProfileDataSource>(value),
    );
  }
}

String _$profileDataSourceHash() => r'bfcaf65f4a568407d0767d7d5b0f85edf714860b';

@ProviderFor(profilePathResolver)
final profilePathResolverProvider = ProfilePathResolverProvider._();

final class ProfilePathResolverProvider
    extends
        $FunctionalProvider<
          ProfilePathResolver,
          ProfilePathResolver,
          ProfilePathResolver
        >
    with $Provider<ProfilePathResolver> {
  ProfilePathResolverProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'profilePathResolverProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$profilePathResolverHash();

  @$internal
  @override
  $ProviderElement<ProfilePathResolver> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  ProfilePathResolver create(Ref ref) {
    return profilePathResolver(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(ProfilePathResolver value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<ProfilePathResolver>(value),
    );
  }
}

String _$profilePathResolverHash() =>
    r'c41a0408a070cb329aca4e74eb5412c599c67a3c';

@ProviderFor(profileParser)
final profileParserProvider = ProfileParserProvider._();

final class ProfileParserProvider
    extends $FunctionalProvider<ProfileParser, ProfileParser, ProfileParser>
    with $Provider<ProfileParser> {
  ProfileParserProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'profileParserProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$profileParserHash();

  @$internal
  @override
  $ProviderElement<ProfileParser> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  ProfileParser create(Ref ref) {
    return profileParser(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(ProfileParser value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<ProfileParser>(value),
    );
  }
}

String _$profileParserHash() => r'83fb621cbcd4c71048039a81d88b113365714b1c';
