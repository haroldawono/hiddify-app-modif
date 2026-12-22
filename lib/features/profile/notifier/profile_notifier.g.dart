// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'profile_notifier.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(AddProfileRetry)
final addProfileRetryProvider = AddProfileRetryProvider._();

final class AddProfileRetryProvider
    extends $NotifierProvider<AddProfileRetry, ProfileDownloadRetry?> {
  AddProfileRetryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'addProfileRetryProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$addProfileRetryHash();

  @$internal
  @override
  AddProfileRetry create() => AddProfileRetry();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(ProfileDownloadRetry? value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<ProfileDownloadRetry?>(value),
    );
  }
}

String _$addProfileRetryHash() => r'4fcbd36cf79c53e1a3809c8f35bf0cd159a475fe';

abstract class _$AddProfileRetry extends $Notifier<ProfileDownloadRetry?> {
  ProfileDownloadRetry? build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<ProfileDownloadRetry?, ProfileDownloadRetry?>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<ProfileDownloadRetry?, ProfileDownloadRetry?>,
              ProfileDownloadRetry?,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

@ProviderFor(AddProfileNotifier)
final addProfileNotifierProvider = AddProfileNotifierProvider._();

final class AddProfileNotifierProvider
    extends $NotifierProvider<AddProfileNotifier, AsyncValue<Unit?>> {
  AddProfileNotifierProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'addProfileNotifierProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$addProfileNotifierHash();

  @$internal
  @override
  AddProfileNotifier create() => AddProfileNotifier();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AsyncValue<Unit?> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AsyncValue<Unit?>>(value),
    );
  }
}

String _$addProfileNotifierHash() =>
    r'ff7ac0ba487fdb202a0c9c8afae4d2645981423a';

abstract class _$AddProfileNotifier extends $Notifier<AsyncValue<Unit?>> {
  AsyncValue<Unit?> build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<AsyncValue<Unit?>, AsyncValue<Unit?>>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AsyncValue<Unit?>, AsyncValue<Unit?>>,
              AsyncValue<Unit?>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

@ProviderFor(UpdateProfileNotifier)
final updateProfileNotifierProvider = UpdateProfileNotifierFamily._();

final class UpdateProfileNotifierProvider
    extends $NotifierProvider<UpdateProfileNotifier, AsyncValue<Unit?>> {
  UpdateProfileNotifierProvider._({
    required UpdateProfileNotifierFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'updateProfileNotifierProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$updateProfileNotifierHash();

  @override
  String toString() {
    return r'updateProfileNotifierProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  UpdateProfileNotifier create() => UpdateProfileNotifier();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AsyncValue<Unit?> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AsyncValue<Unit?>>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is UpdateProfileNotifierProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$updateProfileNotifierHash() =>
    r'c32db88469915748eca3fd0f114bd6258b35bc68';

final class UpdateProfileNotifierFamily extends $Family
    with
        $ClassFamilyOverride<
          UpdateProfileNotifier,
          AsyncValue<Unit?>,
          AsyncValue<Unit?>,
          AsyncValue<Unit?>,
          String
        > {
  UpdateProfileNotifierFamily._()
    : super(
        retry: null,
        name: r'updateProfileNotifierProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  UpdateProfileNotifierProvider call(String id) =>
      UpdateProfileNotifierProvider._(argument: id, from: this);

  @override
  String toString() => r'updateProfileNotifierProvider';
}

abstract class _$UpdateProfileNotifier extends $Notifier<AsyncValue<Unit?>> {
  late final _$args = ref.$arg as String;
  String get id => _$args;

  AsyncValue<Unit?> build(String id);
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<AsyncValue<Unit?>, AsyncValue<Unit?>>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AsyncValue<Unit?>, AsyncValue<Unit?>>,
              AsyncValue<Unit?>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, () => build(_$args));
  }
}

@ProviderFor(FreeSwitchNotifier)
final freeSwitchNotifierProvider = FreeSwitchNotifierProvider._();

final class FreeSwitchNotifierProvider
    extends $NotifierProvider<FreeSwitchNotifier, bool> {
  FreeSwitchNotifierProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'freeSwitchNotifierProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$freeSwitchNotifierHash();

  @$internal
  @override
  FreeSwitchNotifier create() => FreeSwitchNotifier();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(bool value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<bool>(value),
    );
  }
}

String _$freeSwitchNotifierHash() =>
    r'95156d72387e7d2728ae6e0b103b0ae69da63db6';

abstract class _$FreeSwitchNotifier extends $Notifier<bool> {
  bool build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<bool, bool>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<bool, bool>,
              bool,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

@ProviderFor(AddProfilePageNotifier)
final addProfilePageNotifierProvider = AddProfilePageNotifierProvider._();

final class AddProfilePageNotifierProvider
    extends $NotifierProvider<AddProfilePageNotifier, AddProfilePages> {
  AddProfilePageNotifierProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'addProfilePageNotifierProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$addProfilePageNotifierHash();

  @$internal
  @override
  AddProfilePageNotifier create() => AddProfilePageNotifier();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AddProfilePages value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AddProfilePages>(value),
    );
  }
}

String _$addProfilePageNotifierHash() =>
    r'74024165d77a1249e9b831c38fdc68a63fff731f';

abstract class _$AddProfilePageNotifier extends $Notifier<AddProfilePages> {
  AddProfilePages build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<AddProfilePages, AddProfilePages>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AddProfilePages, AddProfilePages>,
              AddProfilePages,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

@ProviderFor(FreeProfilesNotifier)
final freeProfilesNotifierProvider = FreeProfilesNotifierProvider._();

final class FreeProfilesNotifierProvider
    extends $AsyncNotifierProvider<FreeProfilesNotifier, List<FreeProfile>> {
  FreeProfilesNotifierProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'freeProfilesNotifierProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$freeProfilesNotifierHash();

  @$internal
  @override
  FreeProfilesNotifier create() => FreeProfilesNotifier();
}

String _$freeProfilesNotifierHash() =>
    r'89b337146067188dcb7f57a4b0c51973536d3cd1';

abstract class _$FreeProfilesNotifier
    extends $AsyncNotifier<List<FreeProfile>> {
  FutureOr<List<FreeProfile>> build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref =
        this.ref as $Ref<AsyncValue<List<FreeProfile>>, List<FreeProfile>>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AsyncValue<List<FreeProfile>>, List<FreeProfile>>,
              AsyncValue<List<FreeProfile>>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

@ProviderFor(freeProfilesFilteredByRegion)
final freeProfilesFilteredByRegionProvider =
    FreeProfilesFilteredByRegionProvider._();

final class FreeProfilesFilteredByRegionProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<FreeProfile>>,
          List<FreeProfile>,
          FutureOr<List<FreeProfile>>
        >
    with
        $FutureModifier<List<FreeProfile>>,
        $FutureProvider<List<FreeProfile>> {
  FreeProfilesFilteredByRegionProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'freeProfilesFilteredByRegionProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$freeProfilesFilteredByRegionHash();

  @$internal
  @override
  $FutureProviderElement<List<FreeProfile>> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<List<FreeProfile>> create(Ref ref) {
    return freeProfilesFilteredByRegion(ref);
  }
}

String _$freeProfilesFilteredByRegionHash() =>
    r'4bc934eeed32cef8d2269714e5b21f109277a923';
