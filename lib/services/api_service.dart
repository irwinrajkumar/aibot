import 'dart:convert';
import 'package:http/http.dart' as http;

class ApiService {
  // Replace with your actual API endpoint
  static const String baseUrl = 'https://api.openai.com/v1'; // Example: OpenAI API
  static const String apiKey = 'YOUR_API_KEY_HERE'; // Store securely in production

  /// Send a message to the AI API and get response
  Future<String> sendMessage(String message, String sessionId) async {
    try {
      // This is a mock implementation. Replace with your actual API call
      // Example using OpenAI API:

      // For demonstration, we'll simulate an API response
      await Future.delayed(const Duration(seconds: 1));

      // Mock response based on input
      return _generateMockResponse(message);

      /*
      // Actual implementation example for OpenAI:
      final response = await http.post(
        Uri.parse('$baseUrl/chat/completions'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $apiKey',
        },
        body: jsonEncode({
          'model': 'gpt-3.5-turbo',
          'messages': [
            {
              'role': 'user',
              'content': message,
            }
          ],
        }),
      ).timeout(const Duration(seconds: 30));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return data['choices'][0]['message']['content'];
      } else {
        throw Exception('Failed to get response: ${response.statusCode}');
      }
      */
    } catch (e) {
      throw Exception('Error sending message: $e');
    }
  }

  /// Generate a mock response for demonstration
  String _generateMockResponse(String userMessage) {
    final responses = {
      'hello': 'Hi there! How can I assist you today?',
      'hi': 'Hello! What can I help you with?',
      'how are you': 'I\'m doing great! Thanks for asking. How can I help you?',
      'help': 'I\'m an AI assistant. I can help you with:\n• Answering questions\n• Providing information\n• Having conversations\n• And much more!\n\nWhat would you like to know?',
      'what can you do': 'I can:\n• Answer questions\n• Provide explanations\n• Help with coding\n• Discuss various topics\n• And much more!\n\nFeel free to ask me anything!',
    };

    final lowerMessage = userMessage.toLowerCase().trim();

    // Check for exact or partial matches
    for (final key in responses.keys) {
      if (lowerMessage.contains(key)) {
        return responses[key]!;
      }
    }

    // Default response
    return 'That\'s an interesting question! I received: "$userMessage". '
        'In a real implementation, this would be sent to an AI service. '
        'For now, this is a mock response.';
  }

  /// Get conversation history
  Future<List<Map<String, dynamic>>> getConversationHistory(String sessionId) async {
    try {
      // Mock implementation
      await Future.delayed(const Duration(milliseconds: 500));
      return [];

      // Real implementation would fetch from API or database
    } catch (e) {
      throw Exception('Error fetching conversation history: $e');
    }
  }

  /// Save conversation
  Future<bool> saveConversation(String sessionId, List<Map<String, dynamic>> messages) async {
    try {
      // Mock implementation
      await Future.delayed(const Duration(milliseconds: 500));
      return true;

      // Real implementation would save to API or database
    } catch (e) {
      throw Exception('Error saving conversation: $e');
    }
  }

  /// Delete conversation
  Future<bool> deleteConversation(String sessionId) async {
    try {
      // Mock implementation
      await Future.delayed(const Duration(milliseconds: 500));
      return true;

      // Real implementation would delete from API or database
    } catch (e) {
      throw Exception('Error deleting conversation: $e');
    }
  }
}

