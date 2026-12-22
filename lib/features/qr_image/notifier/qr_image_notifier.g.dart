// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'qr_image_notifier.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Reads the QR codes in an image (hiddify-app#2446, #2900): on desktop, which has no camera, an area of
/// the screen the user picks or the image on the clipboard; anywhere, an image file.
///
/// Each returns the codes the user wants to add: every code found, or the ones picked when there are
/// several. Empty when there is nothing to add; the user has been told why.
///
/// The state is whether a read is running.

@ProviderFor(QrImageNotifier)
final qrImageNotifierProvider = QrImageNotifierProvider._();

/// Reads the QR codes in an image (hiddify-app#2446, #2900): on desktop, which has no camera, an area of
/// the screen the user picks or the image on the clipboard; anywhere, an image file.
///
/// Each returns the codes the user wants to add: every code found, or the ones picked when there are
/// several. Empty when there is nothing to add; the user has been told why.
///
/// The state is whether a read is running.
final class QrImageNotifierProvider
    extends $NotifierProvider<QrImageNotifier, bool> {
  /// Reads the QR codes in an image (hiddify-app#2446, #2900): on desktop, which has no camera, an area of
  /// the screen the user picks or the image on the clipboard; anywhere, an image file.
  ///
  /// Each returns the codes the user wants to add: every code found, or the ones picked when there are
  /// several. Empty when there is nothing to add; the user has been told why.
  ///
  /// The state is whether a read is running.
  QrImageNotifierProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'qrImageNotifierProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$qrImageNotifierHash();

  @$internal
  @override
  QrImageNotifier create() => QrImageNotifier();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(bool value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<bool>(value),
    );
  }
}

String _$qrImageNotifierHash() => r'9ab593a22449840df8b9f987d7da947aaeb8a470';

/// Reads the QR codes in an image (hiddify-app#2446, #2900): on desktop, which has no camera, an area of
/// the screen the user picks or the image on the clipboard; anywhere, an image file.
///
/// Each returns the codes the user wants to add: every code found, or the ones picked when there are
/// several. Empty when there is nothing to add; the user has been told why.
///
/// The state is whether a read is running.

abstract class _$QrImageNotifier extends $Notifier<bool> {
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
