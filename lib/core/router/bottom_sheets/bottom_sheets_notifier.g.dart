// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'bottom_sheets_notifier.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(BottomSheetsNotifier)
final bottomSheetsNotifierProvider = BottomSheetsNotifierProvider._();

final class BottomSheetsNotifierProvider
    extends $NotifierProvider<BottomSheetsNotifier, void> {
  BottomSheetsNotifierProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'bottomSheetsNotifierProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$bottomSheetsNotifierHash();

  @$internal
  @override
  BottomSheetsNotifier create() => BottomSheetsNotifier();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(void value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<void>(value),
    );
  }
}

String _$bottomSheetsNotifierHash() =>
    r'7081063f4b9f8923d7e25b438972189f47d73934';

abstract class _$BottomSheetsNotifier extends $Notifier<void> {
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
