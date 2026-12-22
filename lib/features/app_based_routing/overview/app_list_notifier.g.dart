// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_list_notifier.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// An app's logo, fetched once per run: the plugin lists every installed app for each lookup. Each logo stays in
/// memory until the app closes, so this is for a few logos, like the routing page's apps row, not for whole lists.

@ProviderFor(appLogo)
final appLogoProvider = AppLogoFamily._();

/// An app's logo, fetched once per run: the plugin lists every installed app for each lookup. Each logo stays in
/// memory until the app closes, so this is for a few logos, like the routing page's apps row, not for whole lists.

final class AppLogoProvider
    extends
        $FunctionalProvider<
          AsyncValue<Uint8List?>,
          Uint8List?,
          FutureOr<Uint8List?>
        >
    with $FutureModifier<Uint8List?>, $FutureProvider<Uint8List?> {
  /// An app's logo, fetched once per run: the plugin lists every installed app for each lookup. Each logo stays in
  /// memory until the app closes, so this is for a few logos, like the routing page's apps row, not for whole lists.
  AppLogoProvider._({
    required AppLogoFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'appLogoProvider',
         isAutoDispose: false,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$appLogoHash();

  @override
  String toString() {
    return r'appLogoProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $FutureProviderElement<Uint8List?> $createElement($ProviderPointer pointer) =>
      $FutureProviderElement(pointer);

  @override
  FutureOr<Uint8List?> create(Ref ref) {
    final argument = this.argument as String;
    return appLogo(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is AppLogoProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$appLogoHash() => r'c43f674423f5e6d2211b42b8ff36d355103ad6c9';

/// An app's logo, fetched once per run: the plugin lists every installed app for each lookup. Each logo stays in
/// memory until the app closes, so this is for a few logos, like the routing page's apps row, not for whole lists.

final class AppLogoFamily extends $Family
    with $FunctionalFamilyOverride<FutureOr<Uint8List?>, String> {
  AppLogoFamily._()
    : super(
        retry: null,
        name: r'appLogoProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: false,
      );

  /// An app's logo, fetched once per run: the plugin lists every installed app for each lookup. Each logo stays in
  /// memory until the app closes, so this is for a few logos, like the routing page's apps row, not for whole lists.

  AppLogoProvider call(String packageName) =>
      AppLogoProvider._(argument: packageName, from: this);

  @override
  String toString() => r'appLogoProvider';
}

@ProviderFor(AppList)
final appListProvider = AppListFamily._();

final class AppListProvider
    extends $StreamNotifierProvider<AppList, Map<String, int>> {
  AppListProvider._({
    required AppListFamily super.from,
    required AppProxyMode? super.argument,
  }) : super(
         retry: null,
         name: r'appListProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$appListHash();

  @override
  String toString() {
    return r'appListProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  AppList create() => AppList();

  @override
  bool operator ==(Object other) {
    return other is AppListProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$appListHash() => r'1fbe846bd4b855dbe8b227e091f5be111a71fa60';

final class AppListFamily extends $Family
    with
        $ClassFamilyOverride<
          AppList,
          AsyncValue<Map<String, int>>,
          Map<String, int>,
          Stream<Map<String, int>>,
          AppProxyMode?
        > {
  AppListFamily._()
    : super(
        retry: null,
        name: r'appListProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  AppListProvider call(AppProxyMode? mode) =>
      AppListProvider._(argument: mode, from: this);

  @override
  String toString() => r'appListProvider';
}

abstract class _$AppList extends $StreamNotifier<Map<String, int>> {
  late final _$args = ref.$arg as AppProxyMode?;
  AppProxyMode? get mode => _$args;

  Stream<Map<String, int>> build(AppProxyMode? mode);
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref =
        this.ref as $Ref<AsyncValue<Map<String, int>>, Map<String, int>>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AsyncValue<Map<String, int>>, Map<String, int>>,
              AsyncValue<Map<String, int>>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, () => build(_$args));
  }
}
