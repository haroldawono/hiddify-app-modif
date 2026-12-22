// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'active_breakpoint_notifier.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(ActiveBreakpointNotifier)
final activeBreakpointNotifierProvider = ActiveBreakpointNotifierProvider._();

final class ActiveBreakpointNotifierProvider
    extends $NotifierProvider<ActiveBreakpointNotifier, Breakpoints?> {
  ActiveBreakpointNotifierProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'activeBreakpointNotifierProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$activeBreakpointNotifierHash();

  @$internal
  @override
  ActiveBreakpointNotifier create() => ActiveBreakpointNotifier();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(Breakpoints? value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<Breakpoints?>(value),
    );
  }
}

String _$activeBreakpointNotifierHash() =>
    r'023c3f7ba920ecda364f40a38a62e67e216043e8';

abstract class _$ActiveBreakpointNotifier extends $Notifier<Breakpoints?> {
  Breakpoints? build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<Breakpoints?, Breakpoints?>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<Breakpoints?, Breakpoints?>,
              Breakpoints?,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

@ProviderFor(isMobileBreakpoint)
final isMobileBreakpointProvider = IsMobileBreakpointProvider._();

final class IsMobileBreakpointProvider
    extends $FunctionalProvider<bool?, bool?, bool?>
    with $Provider<bool?> {
  IsMobileBreakpointProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'isMobileBreakpointProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$isMobileBreakpointHash();

  @$internal
  @override
  $ProviderElement<bool?> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  bool? create(Ref ref) {
    return isMobileBreakpoint(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(bool? value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<bool?>(value),
    );
  }
}

String _$isMobileBreakpointHash() =>
    r'ac02576e223977b680c9f4ae214159b60e0fb85b';
