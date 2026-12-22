// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'per_app_proxy_backup.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_PerAppProxyBackup _$PerAppProxyBackupFromJson(
  Map<String, dynamic> json,
) => _PerAppProxyBackup(
  include: json['include'] == null
      ? const PerAppProxyBackupMode()
      : PerAppProxyBackupMode.fromJson(json['include'] as Map<String, dynamic>),
  exclude: json['exclude'] == null
      ? const PerAppProxyBackupMode()
      : PerAppProxyBackupMode.fromJson(json['exclude'] as Map<String, dynamic>),
);

Map<String, dynamic> _$PerAppProxyBackupToJson(_PerAppProxyBackup instance) =>
    <String, dynamic>{
      'include': instance.include.toJson(),
      'exclude': instance.exclude.toJson(),
    };

_PerAppProxyBackupMode _$PerAppProxyBackupModeFromJson(
  Map<String, dynamic> json,
) => _PerAppProxyBackupMode(
  selected:
      (json['selected'] as List<dynamic>?)?.map((e) => e as String).toList() ??
      const [],
  deselected:
      (json['deselected'] as List<dynamic>?)
          ?.map((e) => e as String)
          .toList() ??
      const [],
);

Map<String, dynamic> _$PerAppProxyBackupModeToJson(
  _PerAppProxyBackupMode instance,
) => <String, dynamic>{
  'selected': instance.selected,
  'deselected': instance.deselected,
};
