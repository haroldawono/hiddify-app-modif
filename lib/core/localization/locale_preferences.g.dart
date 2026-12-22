// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'locale_preferences.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(LocalePreferences)
final localePreferencesProvider = LocalePreferencesProvider._();

final class LocalePreferencesProvider
    extends $NotifierProvider<LocalePreferences, AppLocale> {
  LocalePreferencesProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'localePreferencesProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$localePreferencesHash();

  @$internal
  @override
  LocalePreferences create() => LocalePreferences();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AppLocale value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AppLocale>(value),
    );
  }
}

String _$localePreferencesHash() => r'0eaca53d9c2c7377c394db42bcf670bdb42c164c';

abstract class _$LocalePreferences extends $Notifier<AppLocale> {
  AppLocale build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<AppLocale, AppLocale>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AppLocale, AppLocale>,
              AppLocale,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
