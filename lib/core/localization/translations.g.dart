// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'translations.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(translations)
final translationsProvider = TranslationsProvider._();

final class TranslationsProvider
    extends
        $FunctionalProvider<
          AsyncValue<Translations>,
          Translations,
          FutureOr<Translations>
        >
    with $FutureModifier<Translations>, $FutureProvider<Translations> {
  TranslationsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'translationsProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$translationsHash();

  @$internal
  @override
  $FutureProviderElement<Translations> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<Translations> create(Ref ref) {
    return translations(ref);
  }
}

String _$translationsHash() => r'1eed59c8e793226aa4ff4904ff725ef16155708b';
