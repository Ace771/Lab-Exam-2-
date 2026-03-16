abstract class AIRepository {
  Future<String> generateText({
    required String prompt,
  });
}