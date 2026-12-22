// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'go_router_notifier.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(GoRouterNotifer)
final goRouterNotiferProvider = GoRouterNotiferProvider._();

final class GoRouterNotiferProvider
    extends $NotifierProvider<GoRouterNotifer, GoRouter> {
  GoRouterNotiferProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'goRouterNotiferProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$goRouterNotiferHash();

  @$internal
  @override
  GoRouterNotifer create() => GoRouterNotifer();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(GoRouter value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<GoRouter>(value),
    );
  }
}

String _$goRouterNotiferHash() => r'f3f59114d232a57641432f4263a966a86a386b63';

abstract class _$GoRouterNotifer extends $Notifier<GoRouter> {
  GoRouter build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<GoRouter, GoRouter>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<GoRouter, GoRouter>,
              GoRouter,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
