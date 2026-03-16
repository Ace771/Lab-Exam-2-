import 'package:json_annotation/json_annotation.dart';

part 'gemini_generate_request.g.dart';

@JsonSerializable(explicitToJson: true)
class GeminiGenerateRequest {
  final List<GeminiRequestContent> contents;
  final GeminiGenerationConfig generationConfig;

  const GeminiGenerateRequest({
    required this.contents,
    required this.generationConfig,
  });

  factory GeminiGenerateRequest.fromJson(Map<String, dynamic> json) =>
      _$GeminiGenerateRequestFromJson(json);

  Map<String, dynamic> toJson() => _$GeminiGenerateRequestToJson(this);
}

@JsonSerializable(explicitToJson: true)
class GeminiRequestContent {
  final String role;
  final List<GeminiRequestPart> parts;

  const GeminiRequestContent({
    required this.role,
    required this.parts,
  });

  factory GeminiRequestContent.fromJson(Map<String, dynamic> json) =>
      _$GeminiRequestContentFromJson(json);

  Map<String, dynamic> toJson() => _$GeminiRequestContentToJson(this);
}

@JsonSerializable()
class GeminiRequestPart {
  final String text;

  const GeminiRequestPart({
    required this.text,
  });

  factory GeminiRequestPart.fromJson(Map<String, dynamic> json) =>
      _$GeminiRequestPartFromJson(json);

  Map<String, dynamic> toJson() => _$GeminiRequestPartToJson(this);
}

@JsonSerializable()
class GeminiGenerationConfig {
  final double temperature;
  final int maxOutputTokens;

  const GeminiGenerationConfig({
    required this.temperature,
    required this.maxOutputTokens,
  });

  factory GeminiGenerationConfig.fromJson(Map<String, dynamic> json) =>
      _$GeminiGenerationConfigFromJson(json);

  Map<String, dynamic> toJson() => _$GeminiGenerationConfigToJson(this);
}