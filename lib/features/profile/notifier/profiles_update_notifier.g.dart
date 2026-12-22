// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'profiles_update_notifier.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(ForegroundProfilesUpdateNotifier)
final foregroundProfilesUpdateNotifierProvider =
    ForegroundProfilesUpdateNotifierProvider._();

final class ForegroundProfilesUpdateNotifierProvider
    extends
        $StreamNotifierProvider<
          ForegroundProfilesUpdateNotifier,
          ProfileUpdateStatus?
        > {
  ForegroundProfilesUpdateNotifierProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'foregroundProfilesUpdateNotifierProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$foregroundProfilesUpdateNotifierHash();

  @$internal
  @override
  ForegroundProfilesUpdateNotifier create() =>
      ForegroundProfilesUpdateNotifier();
}

String _$foregroundProfilesUpdateNotifierHash() =>
    r'433311d02cdff81de3d8c632580767af50766660';

abstract class _$ForegroundProfilesUpdateNotifier
    extends $StreamNotifier<ProfileUpdateStatus?> {
  Stream<ProfileUpdateStatus?> build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref =
        this.ref
            as $Ref<AsyncValue<ProfileUpdateStatus?>, ProfileUpdateStatus?>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<
                AsyncValue<ProfileUpdateStatus?>,
                ProfileUpdateStatus?
              >,
              AsyncValue<ProfileUpdateStatus?>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
