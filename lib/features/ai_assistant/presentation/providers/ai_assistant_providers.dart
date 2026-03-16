import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/repositories/ai_repository_impl.dart';
import '../../data/services/gemini_ai_service.dart';
import '../../domain/repositories/ai_repository.dart';
import '../../domain/usecases/generate_ai_text.dart';

final geminiAIServiceProvider = Provider<GeminiAIService>((ref) {
  return GeminiAIService();
});

final aiRepositoryProvider = Provider<AIRepository>((ref) {
  final service = ref.read(geminiAIServiceProvider);
  return AIRepositoryImpl(service);
});

final generateAITextUseCaseProvider = Provider<GenerateAITextUseCase>((ref) {
  final repository = ref.read(aiRepositoryProvider);
  return GenerateAITextUseCase(repository);
});

class AIAssistantState {
  final bool isLoading;
  final String result;
  final String? errorMessage;

  const AIAssistantState({
    required this.isLoading,
    required this.result,
    this.errorMessage,
  });

  factory AIAssistantState.initial() {
    return const AIAssistantState(
      isLoading: false,
      result: '',
      errorMessage: null,
    );
  }

  AIAssistantState copyWith({
    bool? isLoading,
    String? result,
    String? errorMessage,
  }) {
    return AIAssistantState(
      isLoading: isLoading ?? this.isLoading,
      result: result ?? this.result,
      errorMessage: errorMessage,
    );
  }
}

class AIAssistantController extends StateNotifier<AIAssistantState> {
  final GenerateAITextUseCase generateAITextUseCase;

  AIAssistantController({
    required this.generateAITextUseCase,
  }) : super(AIAssistantState.initial());

  Future<void> generateText({
    required String prompt,
  }) async {
    state = state.copyWith(
      isLoading: true,
      result: '',
      errorMessage: null,
    );

    try {
      final result = await generateAITextUseCase(prompt: prompt);

      state = state.copyWith(
        isLoading: false,
        result: result,
        errorMessage: null,
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        result: '',
        errorMessage: e.toString().replaceFirst('Exception: ', ''),
      );
    }
  }

  void clear() {
    state = AIAssistantState.initial();
  }
}

final aiAssistantControllerProvider =
    StateNotifierProvider<AIAssistantController, AIAssistantState>((ref) {
  final generateAITextUseCase = ref.read(generateAITextUseCaseProvider);

  return AIAssistantController(
    generateAITextUseCase: generateAITextUseCase,
  );
});