// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'profile_entity.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_UserOverride _$UserOverrideFromJson(Map<String, dynamic> json) =>
    _UserOverride(
      version: (json['version'] as num?)?.toInt() ?? latestUserOverrideVersion,
      name: json['name'] as String?,
      isAutoUpdateDisable: json['isAutoUpdateDisable'] as bool? ?? false,
      updateInterval: (json['updateInterval'] as num?)?.toInt(),
      extraSecurity: json['extraSecurity'] as String?,
      enableFragment: json['enableFragment'] as bool?,
      keepTop: (json['keepTop'] as num?)?.toInt(),
      keepTopQuick: json['keepTopQuick'] as bool?,
      keepTopFirstFound: json['keepTopFirstFound'] as bool?,
      keepTopCountries: (json['keepTopCountries'] as List<dynamic>?)
          ?.map((e) => e as String)
          .toList(),
      keepTopProtocols: (json['keepTopProtocols'] as List<dynamic>?)
          ?.map((e) => e as String)
          .toList(),
      keepTopTransports: (json['keepTopTransports'] as List<dynamic>?)
          ?.map((e) => e as String)
          .toList(),
      keepTopPinned: (json['keepTopPinned'] as List<dynamic>?)
          ?.map((e) => e as String)
          .toList(),
      keepTags: (json['keepTags'] as List<dynamic>?)
          ?.map((e) => e as String)
          .toList(),
      adminPreference:
          $enumDecodeNullable(
            _$UserAdminPreferenceEnumMap,
            json['adminPreference'],
          ) ??
          UserAdminPreference.unset,
    );

Map<String, dynamic> _$UserOverrideToJson(
  _UserOverride instance,
) => <String, dynamic>{
  'version': instance.version,
  'name': instance.name,
  'isAutoUpdateDisable': instance.isAutoUpdateDisable,
  'updateInterval': instance.updateInterval,
  'extraSecurity': instance.extraSecurity,
  'enableFragment': instance.enableFragment,
  'keepTop': instance.keepTop,
  'keepTopQuick': instance.keepTopQuick,
  'keepTopFirstFound': instance.keepTopFirstFound,
  'keepTopCountries': instance.keepTopCountries,
  'keepTopProtocols': instance.keepTopProtocols,
  'keepTopTransports': instance.keepTopTransports,
  'keepTopPinned': instance.keepTopPinned,
  'keepTags': instance.keepTags,
  'adminPreference': _$UserAdminPreferenceEnumMap[instance.adminPreference]!,
};

const _$UserAdminPreferenceEnumMap = {
  UserAdminPreference.unset: 'unset',
  UserAdminPreference.preferAdmin: 'preferAdmin',
  UserAdminPreference.preferNoAdmin: 'preferNoAdmin',
};
