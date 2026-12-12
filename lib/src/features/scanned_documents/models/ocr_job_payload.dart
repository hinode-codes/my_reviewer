import 'dart:convert';

import 'package:json_annotation/json_annotation.dart';

part 'ocr_job_payload.g.dart';

@JsonSerializable()
class OcrJobPayload {
  final String docId;
  final String groupId;
  final String ext;

  const OcrJobPayload({
    required this.docId,
    required this.groupId,
    this.ext = 'md',
  });

  factory OcrJobPayload.fromJson(Map<String, dynamic> json) =>
      _$OcrJobPayloadFromJson(json);

  factory OcrJobPayload.fromRawJson(String raw) =>
      OcrJobPayload.fromJson(jsonDecode(raw) as Map<String, dynamic>);

  Map<String, dynamic> toJson() => _$OcrJobPayloadToJson(this);

  String toRawJson() => jsonEncode(toJson());
}
