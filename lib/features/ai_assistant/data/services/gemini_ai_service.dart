import 'package:dio/dio.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

import '../../../../core/network/app_dio.dart';
import '../models/gemini_generate_request.dart';
import '../models/gemini_generate_response.dart';

class GeminiAIService {
  final Dio _dio;

  GeminiAIService() : _dio = AppDio.createGeminiDio();

  Future<String> generateText({
    required String prompt,
  }) async {
    final apiKey = (dotenv.env['GEMINI_API_KEY'] ?? '').trim();
    final model = (dotenv.env['MODEL'] ?? 'gemini-2.5-flash').trim();

    if (apiKey.isEmpty) {
      throw Exception('ไม่พบ GEMINI_API_KEY ในไฟล์ .env');
    }

    final request = GeminiGenerateRequest(
      contents: [
        GeminiRequestContent(
          role: 'user',
          parts: [
            GeminiRequestPart(text: prompt),
          ],
        ),
      ],
      generationConfig: const GeminiGenerationConfig(
        temperature: 0.5,
        maxOutputTokens: 500,
      ),
    );

    try {
      final response = await _dio.post(
        '/v1beta/models/$model:generateContent',
        queryParameters: {
          'key': apiKey,
        },
        data: request.toJson(),
      );

      final data = response.data;
      if (data is! Map<String, dynamic>) {
        throw Exception('รูปแบบข้อมูลตอบกลับไม่ถูกต้อง');
      }

      final parsed = GeminiGenerateResponse.fromJson(data);

      final text = parsed.candidates
              ?.firstOrNull
              ?.content
              ?.parts
              ?.map((part) => part.text ?? '')
              .where((text) => text.trim().isNotEmpty)
              .join('\n')
              .trim() ??
          '';

      if (text.isEmpty) {
        final blockReason = parsed.promptFeedback?.blockReason;
        if (blockReason != null && blockReason.isNotEmpty) {
          throw Exception('คำขอนี้ถูกบล็อก: $blockReason');
        }

        throw Exception('AI ไม่ได้ส่งข้อความกลับมา');
      }

      return text;
    } on DioException catch (e) {
      final responseData = e.response?.data;
      String message = 'เกิดข้อผิดพลาดในการเชื่อมต่อ AI API';

      if (responseData is Map<String, dynamic>) {
        final error = responseData['error'];
        if (error is Map<String, dynamic>) {
          final apiMessage = error['message'];
          if (apiMessage is String && apiMessage.trim().isNotEmpty) {
            message = apiMessage;
          }
        }
      }

      throw Exception(message);
    } catch (e) {
      rethrow;
    }
  }
}

extension _FirstOrNullExtension<T> on List<T> {
  T? get firstOrNull => isEmpty ? null : first;
}