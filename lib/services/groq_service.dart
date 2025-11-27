import 'dart:convert';
import 'package:http/http.dart' as http;

import '../config/env.dart';

class GroqService {
  Future<String> generateWorkoutRecommendation({
    required String prompt,
  }) async {
    try {
      final response = await http.post(
        Uri.parse(Env.groqBaseUrl),
        headers: {
          'Authorization': 'Bearer ${Env.groqApiKey}',
          'Content-Type': 'application/json',
        },
        body: json.encode({
          'model': Env.groqModel,
          'messages': [
            {
              'role': 'user',
              'content': prompt,
            }
          ],
        }),
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return data['choices'][0]['message']['content'] as String;
      } else {
        throw Exception('Failed to generate recommendation: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error calling Groq API: $e');
    }
  }
}
