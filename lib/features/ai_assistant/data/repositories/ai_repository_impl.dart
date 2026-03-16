import '../../domain/repositories/ai_repository.dart';
import '../services/gemini_ai_service.dart';

class AIRepositoryImpl implements AIRepository {
  final GeminiAIService service;

  AIRepositoryImpl(this.service);

  @override
  Future<String> generateText({
    required String prompt,
  }) {
    return service.generateText(prompt: prompt);
  }
}