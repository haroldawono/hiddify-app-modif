// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'auto_selection_notifier.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(AutoSelectionLoading)
final autoSelectionLoadingProvider = AutoSelectionLoadingProvider._();

final class AutoSelectionLoadingProvider
    extends $NotifierProvider<AutoSelectionLoading, bool> {
  AutoSelectionLoadingProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'autoSelectionLoadingProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$autoSelectionLoadingHash();

  @$internal
  @override
  AutoSelectionLoading create() => AutoSelectionLoading();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(bool value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<bool>(value),
    );
  }
}

String _$autoSelectionLoadingHash() =>
    r'5ada153adafdab9430cc4d24432c710a6532c18c';

abstract class _$AutoSelectionLoading extends $Notifier<bool> {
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

/// Why the last auto selection did not give a list. Null when it worked or was not tried.

@ProviderFor(AutoSelectionIssue)
final autoSelectionIssueProvider = AutoSelectionIssueProvider._();

/// Why the last auto selection did not give a list. Null when it worked or was not tried.
final class AutoSelectionIssueProvider
    extends $NotifierProvider<AutoSelectionIssue, AutoSelectionResult?> {
  /// Why the last auto selection did not give a list. Null when it worked or was not tried.
  AutoSelectionIssueProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'autoSelectionIssueProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$autoSelectionIssueHash();

  @$internal
  @override
  AutoSelectionIssue create() => AutoSelectionIssue();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AutoSelectionResult? value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AutoSelectionResult?>(value),
    );
  }
}

String _$autoSelectionIssueHash() =>
    r'76af321d1d51c3d9479c60f97d930f22abb4c150';

/// Why the last auto selection did not give a list. Null when it worked or was not tried.

abstract class _$AutoSelectionIssue extends $Notifier<AutoSelectionResult?> {
  AutoSelectionResult? build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<AutoSelectionResult?, AutoSelectionResult?>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AutoSelectionResult?, AutoSelectionResult?>,
              AutoSelectionResult?,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
