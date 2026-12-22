// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'db_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(db)
final dbProvider = DbProvider._();

final class DbProvider extends $FunctionalProvider<Db, Db, Db>
    with $Provider<Db> {
  DbProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'dbProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$dbHash();

  @$internal
  @override
  $ProviderElement<Db> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  Db create(Ref ref) {
    return db(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(Db value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<Db>(value),
    );
  }
}

String _$dbHash() => r'2d230a9595f3e0da30eb7640a1eedf7939259da2';
