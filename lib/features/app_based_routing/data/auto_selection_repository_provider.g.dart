// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'auto_selection_repository_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(autoSelectionRepo)
final autoSelectionRepoProvider = AutoSelectionRepoProvider._();

final class AutoSelectionRepoProvider
    extends
        $FunctionalProvider<
          AutoSelectionRepository,
          AutoSelectionRepository,
          AutoSelectionRepository
        >
    with $Provider<AutoSelectionRepository> {
  AutoSelectionRepoProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'autoSelectionRepoProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$autoSelectionRepoHash();

  @$internal
  @override
  $ProviderElement<AutoSelectionRepository> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  AutoSelectionRepository create(Ref ref) {
    return autoSelectionRepo(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AutoSelectionRepository value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AutoSelectionRepository>(value),
    );
  }
}

String _$autoSelectionRepoHash() => r'a3fb90b35edc234ac958250aa579657b54a6bdac';
