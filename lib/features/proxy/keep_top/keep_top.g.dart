// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'keep_top.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// How many proxies the profile has; 0 when its config can not be read.

@ProviderFor(profileProxyCount)
final profileProxyCountProvider = ProfileProxyCountFamily._();

/// How many proxies the profile has; 0 when its config can not be read.

final class ProfileProxyCountProvider
    extends $FunctionalProvider<AsyncValue<int>, int, FutureOr<int>>
    with $FutureModifier<int>, $FutureProvider<int> {
  /// How many proxies the profile has; 0 when its config can not be read.
  ProfileProxyCountProvider._({
    required ProfileProxyCountFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'profileProxyCountProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$profileProxyCountHash();

  @override
  String toString() {
    return r'profileProxyCountProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $FutureProviderElement<int> $createElement($ProviderPointer pointer) =>
      $FutureProviderElement(pointer);

  @override
  FutureOr<int> create(Ref ref) {
    final argument = this.argument as String;
    return profileProxyCount(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is ProfileProxyCountProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$profileProxyCountHash() => r'49183cbaeb5ed48c363ffa8476af3385f4730f4a';

/// How many proxies the profile has; 0 when its config can not be read.

final class ProfileProxyCountFamily extends $Family
    with $FunctionalFamilyOverride<FutureOr<int>, String> {
  ProfileProxyCountFamily._()
    : super(
        retry: null,
        name: r'profileProxyCountProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// How many proxies the profile has; 0 when its config can not be read.

  ProfileProxyCountProvider call(String profileId) =>
      ProfileProxyCountProvider._(argument: profileId, from: this);

  @override
  String toString() => r'profileProxyCountProvider';
}

/// The proxies the profile has; none when its config can not be read.

@ProviderFor(profileProxyList)
final profileProxyListProvider = ProfileProxyListFamily._();

/// The proxies the profile has; none when its config can not be read.

final class ProfileProxyListProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<ProfileProxy>>,
          List<ProfileProxy>,
          FutureOr<List<ProfileProxy>>
        >
    with
        $FutureModifier<List<ProfileProxy>>,
        $FutureProvider<List<ProfileProxy>> {
  /// The proxies the profile has; none when its config can not be read.
  ProfileProxyListProvider._({
    required ProfileProxyListFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'profileProxyListProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$profileProxyListHash();

  @override
  String toString() {
    return r'profileProxyListProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $FutureProviderElement<List<ProfileProxy>> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<List<ProfileProxy>> create(Ref ref) {
    final argument = this.argument as String;
    return profileProxyList(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is ProfileProxyListProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$profileProxyListHash() => r'25dcf3ad50b07ede42e55a6b08a656984aa0e755';

/// The proxies the profile has; none when its config can not be read.

final class ProfileProxyListFamily extends $Family
    with $FunctionalFamilyOverride<FutureOr<List<ProfileProxy>>, String> {
  ProfileProxyListFamily._()
    : super(
        retry: null,
        name: r'profileProxyListProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// The proxies the profile has; none when its config can not be read.

  ProfileProxyListProvider call(String profileId) =>
      ProfileProxyListProvider._(argument: profileId, from: this);

  @override
  String toString() => r'profileProxyListProvider';
}

@ProviderFor(KeepTopNotifier)
final keepTopNotifierProvider = KeepTopNotifierProvider._();

final class KeepTopNotifierProvider
    extends $NotifierProvider<KeepTopNotifier, void> {
  KeepTopNotifierProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'keepTopNotifierProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$keepTopNotifierHash();

  @$internal
  @override
  KeepTopNotifier create() => KeepTopNotifier();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(void value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<void>(value),
    );
  }
}

String _$keepTopNotifierHash() => r'293fd86315db670f159257760d23e7e4450cfadc';

abstract class _$KeepTopNotifier extends $Notifier<void> {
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
