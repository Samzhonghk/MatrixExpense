import 'dart:convert';
import 'package:google_generative_ai/google_generative_ai.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../config/env_config.dart';

part 'gemini_service.g.dart';

class GeminiService {
  late final GenerativeModel _model;

  GeminiService() {
    _model = GenerativeModel(
      model: 'gemini-2.0-flash',
      apiKey: EnvConfig.geminiApiKey,
    );
  }

  Future<List<Map<String, dynamic>>> parseExpense(String input) async {
    final prompt = '''
      The following text is from voice recognition and may contain homophone errors (e.g., "我妈" instead of "我买", "花销" instead of "花小").
      Please correct any obvious speech-to-text errors based on the context of expense tracking BEFORE extracting the data.

      Extract expense details from the text and return a JSON array of objects.
      Even if there is only one expense, return it inside an array [ ... ].
      
      Fields required for each object: 
      - amount (number)
      - category (string, e.g., Food, Transport, Entertainment, Bills, Other)
      - description (string, brief summary, corrected if needed)
      - date (string, ISO 8601 format YYYY-MM-DDTHH:mm:ss. If the user does not specify a date/time, use the current timestamp: ${DateTime.now().toIso8601String()}. If they specify 'yesterday', calculate the date but keep the current time.)
      
      Text: "$input"
      
      Return ONLY the JSON array, no markdown formatting.
    ''';

    final content = [Content.text(prompt)];
    final response = await _model.generateContent(content);
    
    final text = response.text;
    if (text == null) throw Exception('Failed to generate content');

    // Clean up potential markdown code blocks
    String cleanText = text.replaceAll('```json', '').replaceAll('```', '').trim();
    // Ensure it starts with [ and ends with ]
    final startIndex = cleanText.indexOf('[');
    final endIndex = cleanText.lastIndexOf(']');
    if (startIndex != -1 && endIndex != -1) {
      cleanText = cleanText.substring(startIndex, endIndex + 1);
    }
    
    try {
      final decoded = jsonDecode(cleanText);
      if (decoded is List) {
        return List<Map<String, dynamic>>.from(decoded);
      } else if (decoded is Map) {
        return [decoded as Map<String, dynamic>];
      } else {
        throw Exception('Unexpected JSON format');
      }
    } catch (e) {
      throw Exception('Failed to parse JSON from Gemini: $text');
    }
  }

  Future<Map<String, dynamic>> analyzeFinances(List<dynamic> expenses) async {
    // Limit to last 50 expenses to save tokens
    final recentExpenses = expenses.take(50).toList();
    final expensesJson = jsonEncode(recentExpenses);
    
    final prompt = '''
      Act as a professional financial advisor. Analyze the following expense data and provide a financial report in JSON format.
      Expenses: $expensesJson
      
      Return a JSON object with the following fields:
      - score (integer, 0-100, based on spending habits, 100 is best)
      - trend (string, brief analysis of spending trend, e.g., "Spending is increasing on food")
      - advice (string, practical financial advice based on the data)
      - guidance (string, long-term wealth guidance and investment suggestions)
      
      Return ONLY the JSON object, no markdown formatting.
    ''';

    final content = [Content.text(prompt)];
    final response = await _model.generateContent(content);
    
    final text = response.text;
    if (text == null) throw Exception('Failed to generate content');

    String cleanText = text.replaceAll('```json', '').replaceAll('```', '').trim();
    final startIndex = cleanText.indexOf('{');
    final endIndex = cleanText.lastIndexOf('}');
    if (startIndex != -1 && endIndex != -1) {
      cleanText = cleanText.substring(startIndex, endIndex + 1);
    }
    
    try {
      return jsonDecode(cleanText) as Map<String, dynamic>;
    } catch (e) {
      throw Exception('Failed to parse analysis from Gemini');
    }
  }
}

@riverpod
GeminiService geminiService(GeminiServiceRef ref) {
  return GeminiService();
}
