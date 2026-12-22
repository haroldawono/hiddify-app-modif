// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'dialog_notifier.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(DialogNotifier)
final dialogNotifierProvider = DialogNotifierProvider._();

final class DialogNotifierProvider
    extends $NotifierProvider<DialogNotifier, void> {
  DialogNotifierProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'dialogNotifierProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$dialogNotifierHash();

  @$internal
  @override
  DialogNotifier create() => DialogNotifier();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(void value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<void>(value),
    );
  }
}

String _$dialogNotifierHash() => r'0eff049fa82ef8ac51ca4c29aa59d6d01c876fb0';

abstract class _$DialogNotifier extends $Notifier<void> {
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
