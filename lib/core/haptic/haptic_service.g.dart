// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'haptic_service.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(HapticService)
final hapticServiceProvider = HapticServiceProvider._();

final class HapticServiceProvider
    extends $NotifierProvider<HapticService, bool> {
  HapticServiceProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'hapticServiceProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$hapticServiceHash();

  @$internal
  @override
  HapticService create() => HapticService();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(bool value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<bool>(value),
    );
  }
}

String _$hapticServiceHash() => r'2e1920ea0d59bef016e33498ff6eacd062b3b3c2';

abstract class _$HapticService extends $Notifier<bool> {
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
