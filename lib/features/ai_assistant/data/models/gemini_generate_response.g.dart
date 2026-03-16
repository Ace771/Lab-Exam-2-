// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'gemini_generate_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

GeminiGenerateResponse _$GeminiGenerateResponseFromJson(
  Map<String, dynamic> json,
) => GeminiGenerateResponse(
  candidates: (json['candidates'] as List<dynamic>?)
      ?.map((e) => GeminiCandidate.fromJson(e as Map<String, dynamic>))
      .toList(),
  promptFeedback: json['promptFeedback'] == null
      ? null
      : GeminiPromptFeedback.fromJson(
          json['promptFeedback'] as Map<String, dynamic>,
        ),
);

Map<String, dynamic> _$GeminiGenerateResponseToJson(
  GeminiGenerateResponse instance,
) => <String, dynamic>{
  'candidates': instance.candidates?.map((e) => e.toJson()).toList(),
  'promptFeedback': instance.promptFeedback?.toJson(),
};

GeminiCandidate _$GeminiCandidateFromJson(Map<String, dynamic> json) =>
    GeminiCandidate(
      content: json['content'] == null
          ? null
          : GeminiResponseContent.fromJson(
              json['content'] as Map<String, dynamic>,
            ),
      finishReason: json['finishReason'] as String?,
      index: (json['index'] as num?)?.toInt(),
    );

Map<String, dynamic> _$GeminiCandidateToJson(GeminiCandidate instance) =>
    <String, dynamic>{
      'content': instance.content?.toJson(),
      'finishReason': instance.finishReason,
      'index': instance.index,
    };

GeminiResponseContent _$GeminiResponseContentFromJson(
  Map<String, dynamic> json,
) => GeminiResponseContent(
  role: json['role'] as String?,
  parts: (json['parts'] as List<dynamic>?)
      ?.map((e) => GeminiResponsePart.fromJson(e as Map<String, dynamic>))
      .toList(),
);

Map<String, dynamic> _$GeminiResponseContentToJson(
  GeminiResponseContent instance,
) => <String, dynamic>{
  'role': instance.role,
  'parts': instance.parts?.map((e) => e.toJson()).toList(),
};

GeminiResponsePart _$GeminiResponsePartFromJson(Map<String, dynamic> json) =>
    GeminiResponsePart(text: json['text'] as String?);

Map<String, dynamic> _$GeminiResponsePartToJson(GeminiResponsePart instance) =>
    <String, dynamic>{'text': instance.text};

GeminiPromptFeedback _$GeminiPromptFeedbackFromJson(
  Map<String, dynamic> json,
) => GeminiPromptFeedback(blockReason: json['blockReason'] as String?);

Map<String, dynamic> _$GeminiPromptFeedbackToJson(
  GeminiPromptFeedback instance,
) => <String, dynamic>{'blockReason': instance.blockReason};
