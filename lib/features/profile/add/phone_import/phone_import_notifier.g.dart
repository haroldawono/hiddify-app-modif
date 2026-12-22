// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'phone_import_notifier.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Whether this is an Android TV, which shows the code to send it a link from a phone by itself.

@ProviderFor(isAndroidTv)
final isAndroidTvProvider = IsAndroidTvProvider._();

/// Whether this is an Android TV, which shows the code to send it a link from a phone by itself.

final class IsAndroidTvProvider
    extends $FunctionalProvider<AsyncValue<bool>, bool, FutureOr<bool>>
    with $FutureModifier<bool>, $FutureProvider<bool> {
  /// Whether this is an Android TV, which shows the code to send it a link from a phone by itself.
  IsAndroidTvProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'isAndroidTvProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$isAndroidTvHash();

  @$internal
  @override
  $FutureProviderElement<bool> $createElement($ProviderPointer pointer) =>
      $FutureProviderElement(pointer);

  @override
  FutureOr<bool> create(Ref ref) {
    return isAndroidTv(ref);
  }
}

String _$isAndroidTvHash() => r'5715904c4842f7c59dc507217e56598265df53da';

/// The page another device sends a link to, served while something watches this: the add profile
/// sheet on Android TV, or the "Other device" dialog on desktop. It closes with them, so each opening
/// has a new address and secret.

@ProviderFor(PhoneImport)
final phoneImportProvider = PhoneImportProvider._();

/// The page another device sends a link to, served while something watches this: the add profile
/// sheet on Android TV, or the "Other device" dialog on desktop. It closes with them, so each opening
/// has a new address and secret.
final class PhoneImportProvider
    extends $AsyncNotifierProvider<PhoneImport, PhoneImportState> {
  /// The page another device sends a link to, served while something watches this: the add profile
  /// sheet on Android TV, or the "Other device" dialog on desktop. It closes with them, so each opening
  /// has a new address and secret.
  PhoneImportProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'phoneImportProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$phoneImportHash();

  @$internal
  @override
  PhoneImport create() => PhoneImport();
}

String _$phoneImportHash() => r'ee59ba8b57edfc2337f1181a06b2fa5cac434cb2';

/// The page another device sends a link to, served while something watches this: the add profile
/// sheet on Android TV, or the "Other device" dialog on desktop. It closes with them, so each opening
/// has a new address and secret.

abstract class _$PhoneImport extends $AsyncNotifier<PhoneImportState> {
  FutureOr<PhoneImportState> build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref =
        this.ref as $Ref<AsyncValue<PhoneImportState>, PhoneImportState>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AsyncValue<PhoneImportState>, PhoneImportState>,
              AsyncValue<PhoneImportState>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
