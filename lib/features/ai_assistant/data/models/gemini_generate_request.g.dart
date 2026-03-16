// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'gemini_generate_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

GeminiGenerateRequest _$GeminiGenerateRequestFromJson(
  Map<String, dynamic> json,
) => GeminiGenerateRequest(
  contents: (json['contents'] as List<dynamic>)
      .map((e) => GeminiRequestContent.fromJson(e as Map<String, dynamic>))
      .toList(),
  generationConfig: GeminiGenerationConfig.fromJson(
    json['generationConfig'] as Map<String, dynamic>,
  ),
);

Map<String, dynamic> _$GeminiGenerateRequestToJson(
  GeminiGenerateRequest instance,
) => <String, dynamic>{
  'contents': instance.contents.map((e) => e.toJson()).toList(),
  'generationConfig': instance.generationConfig.toJson(),
};

GeminiRequestContent _$GeminiRequestContentFromJson(
  Map<String, dynamic> json,
) => GeminiRequestContent(
  role: json['role'] as String,
  parts: (json['parts'] as List<dynamic>)
      .map((e) => GeminiRequestPart.fromJson(e as Map<String, dynamic>))
      .toList(),
);

Map<String, dynamic> _$GeminiRequestContentToJson(
  GeminiRequestContent instance,
) => <String, dynamic>{
  'role': instance.role,
  'parts': instance.parts.map((e) => e.toJson()).toList(),
};

GeminiRequestPart _$GeminiRequestPartFromJson(Map<String, dynamic> json) =>
    GeminiRequestPart(text: json['text'] as String);

Map<String, dynamic> _$GeminiRequestPartToJson(GeminiRequestPart instance) =>
    <String, dynamic>{'text': instance.text};

GeminiGenerationConfig _$GeminiGenerationConfigFromJson(
  Map<String, dynamic> json,
) => GeminiGenerationConfig(
  temperature: (json['temperature'] as num).toDouble(),
  maxOutputTokens: (json['maxOutputTokens'] as num).toInt(),
);

Map<String, dynamic> _$GeminiGenerationConfigToJson(
  GeminiGenerationConfig instance,
) => <String, dynamic>{
  'temperature': instance.temperature,
  'maxOutputTokens': instance.maxOutputTokens,
};
