// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'directories_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(AppDirectories)
final appDirectoriesProvider = AppDirectoriesProvider._();

final class AppDirectoriesProvider
    extends $AsyncNotifierProvider<AppDirectories, Directories> {
  AppDirectoriesProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'appDirectoriesProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$appDirectoriesHash();

  @$internal
  @override
  AppDirectories create() => AppDirectories();
}

String _$appDirectoriesHash() => r'77e807edac393f5e68938138b0794236d21ccb9c';

abstract class _$AppDirectories extends $AsyncNotifier<Directories> {
  FutureOr<Directories> build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<AsyncValue<Directories>, Directories>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AsyncValue<Directories>, Directories>,
              AsyncValue<Directories>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
