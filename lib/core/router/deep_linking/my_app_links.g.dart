// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'my_app_links.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Zéphyr ignore silencieusement tous les liens entrants en P2.

@ProviderFor(myAppLinks)
final myAppLinksProvider = MyAppLinksProvider._();

/// Zéphyr ignore silencieusement tous les liens entrants en P2.

final class MyAppLinksProvider
    extends $FunctionalProvider<AsyncValue<String>, String, Stream<String>>
    with $FutureModifier<String>, $StreamProvider<String> {
  /// Zéphyr ignore silencieusement tous les liens entrants en P2.
  MyAppLinksProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'myAppLinksProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$myAppLinksHash();

  @$internal
  @override
  $StreamProviderElement<String> $createElement($ProviderPointer pointer) =>
      $StreamProviderElement(pointer);

  @override
  Stream<String> create(Ref ref) {
    return myAppLinks(ref);
  }
}

String _$myAppLinksHash() => r'5c1db5dc8206d691bf6f4147383a97e4aee65d36';
