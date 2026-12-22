// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'free_profiles_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_FreeProfilesModel _$FreeProfilesModelFromJson(Map<String, dynamic> json) =>
    _FreeProfilesModel(
      profiles: (json['profiles'] as List<dynamic>)
          .map((e) => FreeProfile.fromJson(e as Map<String, dynamic>))
          .toList(),
    );

Map<String, dynamic> _$FreeProfilesModelToJson(_FreeProfilesModel instance) =>
    <String, dynamic>{
      'profiles': instance.profiles.map((e) => e.toJson()).toList(),
    };

_FreeProfile _$FreeProfileFromJson(Map<String, dynamic> json) => _FreeProfile(
  region: (json['region'] as List<dynamic>).map((e) => e as String).toList(),
  title: StringByLocale.fromJson(json['title'] as Map<String, dynamic>),
  sublink: json['sublink'] as String,
  tags: ListOfStringByLocale.fromJson(json['tags'] as Map<String, dynamic>),
  consent: StringByLocale.fromJson(json['consent'] as Map<String, dynamic>),
  neededFeatures: (json['needed_features'] as List<dynamic>?)
      ?.map((e) => e as String)
      .toList(),
);

Map<String, dynamic> _$FreeProfileToJson(_FreeProfile instance) =>
    <String, dynamic>{
      'region': instance.region,
      'title': instance.title.toJson(),
      'sublink': instance.sublink,
      'tags': instance.tags.toJson(),
      'consent': instance.consent.toJson(),
      'needed_features': instance.neededFeatures,
    };

_StringByLocale _$StringByLocaleFromJson(Map<String, dynamic> json) =>
    _StringByLocale(en: json['en'] as String, fa: json['fa'] as String);

Map<String, dynamic> _$StringByLocaleToJson(_StringByLocale instance) =>
    <String, dynamic>{'en': instance.en, 'fa': instance.fa};

_ListOfStringByLocale _$ListOfStringByLocaleFromJson(
  Map<String, dynamic> json,
) => _ListOfStringByLocale(
  en: (json['en'] as List<dynamic>).map((e) => e as String).toList(),
  fa: (json['fa'] as List<dynamic>).map((e) => e as String).toList(),
);

Map<String, dynamic> _$ListOfStringByLocaleToJson(
  _ListOfStringByLocale instance,
) => <String, dynamic>{'en': instance.en, 'fa': instance.fa};
