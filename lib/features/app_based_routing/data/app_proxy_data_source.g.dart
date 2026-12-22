// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_proxy_data_source.dart';

// ignore_for_file: type=lint
mixin _$AppProxyDaoMixin on DatabaseAccessor<Db> {
  $AppProxyEntriesTable get appProxyEntries => attachedDatabase.appProxyEntries;
  AppProxyDaoManager get managers => AppProxyDaoManager(this);
}

class AppProxyDaoManager {
  final _$AppProxyDaoMixin _db;
  AppProxyDaoManager(this._db);
  $$AppProxyEntriesTableTableManager get appProxyEntries =>
      $$AppProxyEntriesTableTableManager(
        _db.attachedDatabase,
        _db.appProxyEntries,
      );
}
