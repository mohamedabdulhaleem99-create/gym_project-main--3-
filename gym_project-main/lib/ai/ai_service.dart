
import 'dart:convert';
import 'package:http/http.dart' as http;

// Sends chat text to a configured endpoint; the UI must call this service to
// display a real AI response.
class AIService {
  final String functionUrl;
  final String supabaseAnonKey;

  AIService({
    required this.functionUrl,
    required this.supabaseAnonKey,
  });

  // Posts one message and returns the endpoint's `reply` value.
  Future<String> sendMessage(String message) async {
    final response = await http.post(
      Uri.parse(functionUrl),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $supabaseAnonKey',
        'apikey': supabaseAnonKey,
      },
      body: jsonEncode({
        'message': message,
      }),
    );

    if (response.statusCode != 200) {
      throw Exception('Failed to get AI response: ${response.body}');
    }

    // The endpoint is expected to return JSON shaped like {"reply": "..."}.
    final data = jsonDecode(response.body) as Map<String, dynamic>;

    return data['reply'] as String;
  }
}
