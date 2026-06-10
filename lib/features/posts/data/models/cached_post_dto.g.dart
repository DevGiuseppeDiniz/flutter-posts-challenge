// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'cached_post_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CachedPostDto _$CachedPostDtoFromJson(Map<String, dynamic> json) =>
    CachedPostDto(
      localId: json['localId'] as String,
      userId: (json['userId'] as num).toInt(),
      title: json['title'] as String,
      body: json['body'] as String,
      isLocal: json['isLocal'] as bool,
      remoteId: (json['remoteId'] as num?)?.toInt(),
    );

Map<String, dynamic> _$CachedPostDtoToJson(CachedPostDto instance) =>
    <String, dynamic>{
      'localId': instance.localId,
      'remoteId': instance.remoteId,
      'userId': instance.userId,
      'title': instance.title,
      'body': instance.body,
      'isLocal': instance.isLocal,
    };
