// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'ocr_job_payload.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

OcrJobPayload _$OcrJobPayloadFromJson(Map<String, dynamic> json) =>
    OcrJobPayload(
      docId: json['docId'] as String,
      groupId: json['groupId'] as String,
      ext: json['ext'] as String? ?? 'md',
    );

Map<String, dynamic> _$OcrJobPayloadToJson(OcrJobPayload instance) =>
    <String, dynamic>{
      'docId': instance.docId,
      'groupId': instance.groupId,
      'ext': instance.ext,
    };
