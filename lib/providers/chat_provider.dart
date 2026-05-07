import 'package:flutter/foundation.dart';
import '../models/chat_message.dart';
import '../services/api_service.dart';
import 'dart:async';

class ChatProvider extends ChangeNotifier {
  final ApiService _apiService = ApiService();

  List<ChatMessage> _messages = [];
  bool _isLoading = false;
  String? _error;
  String _currentSessionId = '';

  // Getters
  List<ChatMessage> get messages => _messages;
  bool get isLoading => _isLoading;
  String? get error => _error;
  String get currentSessionId => _currentSessionId;

  ChatProvider() {
    _currentSessionId = DateTime.now().millisecondsSinceEpoch.toString();
  }

  /// Initialize a new chat session
  void initializeNewSession() {
    _currentSessionId = DateTime.now().millisecondsSinceEpoch.toString();
    _messages = [];
    _error = null;
    notifyListeners();
  }

  /// Add a user message
  void addUserMessage(String text) {
    final message = ChatMessage(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      text: text,
      isUser: true,
      timestamp: DateTime.now(),
    );
    _messages.add(message);
    notifyListeners();
  }

  /// Add an AI response message
  void addAIMessage(String text) {
    final message = ChatMessage(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      text: text,
      isUser: false,
      timestamp: DateTime.now(),
    );
    _messages.add(message);
    notifyListeners();
  }

  /// Send message and get AI response
  Future<void> sendMessage(String text) async {
    if (text.isEmpty) {
      _error = 'Message cannot be empty';
      notifyListeners();
      return;
    }

    // Add user message
    addUserMessage(text);

    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      // Call API service to get AI response
      final response = await _apiService.sendMessage(text, _currentSessionId);
      addAIMessage(response);
    } catch (e) {
      _error = e.toString();
      // Add error message to chat
      addAIMessage('Sorry, I encountered an error: ${e.toString()}');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Clear error message
  void clearError() {
    _error = null;
    notifyListeners();
  }

  /// Clear all messages
  void clearMessages() {
    _messages = [];
    _error = null;
    notifyListeners();
  }

  /// Delete a specific message
  void deleteMessage(String messageId) {
    _messages.removeWhere((msg) => msg.id == messageId);
    notifyListeners();
  }

  /// Edit a message
  void editMessage(String messageId, String newText) {
    final index = _messages.indexWhere((msg) => msg.id == messageId);
    if (index != -1) {
      final oldMessage = _messages[index];
      _messages[index] = ChatMessage(
        id: oldMessage.id,
        text: newText,
        isUser: oldMessage.isUser,
        timestamp: oldMessage.timestamp,
        imageUrl: oldMessage.imageUrl,
      );
      notifyListeners();
    }
  }

  /// Get message count
  int getMessageCount() => _messages.length;

  /// Get last user message
  ChatMessage? getLastUserMessage() {
    final userMessages = _messages.where((msg) => msg.isUser).toList();
    return userMessages.isNotEmpty ? userMessages.last : null;
  }

  /// Get conversation summary
  String getConversationSummary() {
    if (_messages.isEmpty) return '';
    return _messages.take(3).map((msg) => msg.text).join(' ');
  }
}

