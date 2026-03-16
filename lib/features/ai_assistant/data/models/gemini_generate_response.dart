import 'package:json_annotation/json_annotation.dart';

part 'gemini_generate_response.g.dart';

@JsonSerializable(explicitToJson: true)
class GeminiGenerateResponse {
  final List<GeminiCandidate>? candidates;
  final GeminiPromptFeedback? promptFeedback;

  const GeminiGenerateResponse({
    this.candidates,
    this.promptFeedback,
  });

  factory GeminiGenerateResponse.fromJson(Map<String, dynamic> json) =>
      _$GeminiGenerateResponseFromJson(json);

  Map<String, dynamic> toJson() => _$GeminiGenerateResponseToJson(this);
}

@JsonSerializable(explicitToJson: true)
class GeminiCandidate {
  final GeminiResponseContent? content;
  final String? finishReason;
  final int? index;

  const GeminiCandidate({
    this.content,
    this.finishReason,
    this.index,
  });

  factory GeminiCandidate.fromJson(Map<String, dynamic> json) =>
      _$GeminiCandidateFromJson(json);

  Map<String, dynamic> toJson() => _$GeminiCandidateToJson(this);
}

@JsonSerializable(explicitToJson: true)
class GeminiResponseContent {
  final String? role;
  final List<GeminiResponsePart>? parts;

  const GeminiResponseContent({
    this.role,
    this.parts,
  });

  factory GeminiResponseContent.fromJson(Map<String, dynamic> json) =>
      _$GeminiResponseContentFromJson(json);

  Map<String, dynamic> toJson() => _$GeminiResponseContentToJson(this);
}

@JsonSerializable()
class GeminiResponsePart {
  final String? text;

  const GeminiResponsePart({
    this.text,
  });

  factory GeminiResponsePart.fromJson(Map<String, dynamic> json) =>
      _$GeminiResponsePartFromJson(json);

  Map<String, dynamic> toJson() => _$GeminiResponsePartToJson(this);
}

@JsonSerializable()
class GeminiPromptFeedback {
  final String? blockReason;

  const GeminiPromptFeedback({
    this.blockReason,
  });

  factory GeminiPromptFeedback.fromJson(Map<String, dynamic> json) =>
      _$GeminiPromptFeedbackFromJson(json);

  Map<String, dynamic> toJson() => _$GeminiPromptFeedbackToJson(this);
}