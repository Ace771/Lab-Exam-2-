import '../repositories/ai_repository.dart';

class GenerateAITextUseCase {
  final AIRepository repository;

  GenerateAITextUseCase(this.repository);

  Future<String> call({
    required String prompt,
  }) {
    return repository.generateText(prompt: prompt);
  }
}