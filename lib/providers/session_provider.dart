import 'package:flutter/foundation.dart';
import '../models/conversation_session.dart';

class SessionProvider extends ChangeNotifier {
  List<ConversationSession> _sessions = [];
  String? _currentSessionId;
  bool _isLoading = false;
  String? _error;

  // Getters
  List<ConversationSession> get sessions => _sessions;
  String? get currentSessionId => _currentSessionId;
  bool get isLoading => _isLoading;
  String? get error => _error;

  /// Create a new session
  void createSession(String title) {
    final newSession = ConversationSession(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      title: title.isEmpty ? 'New Conversation' : title,
      createdAt: DateTime.now(),
      lastUpdated: DateTime.now(),
      messageCount: 0,
    );
    _sessions.add(newSession);
    _currentSessionId = newSession.id;
    _error = null;
    notifyListeners();
  }

  /// Load all sessions
  Future<void> loadSessions() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      // Simulate loading from local storage or API
      await Future.delayed(const Duration(milliseconds: 500));
      // In real implementation, load from database
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Delete a session
  void deleteSession(String sessionId) {
    _sessions.removeWhere((session) => session.id == sessionId);
    if (_currentSessionId == sessionId) {
      _currentSessionId = _sessions.isNotEmpty ? _sessions.first.id : null;
    }
    notifyListeners();
  }

  /// Select a session
  void selectSession(String sessionId) {
    if (_sessions.any((session) => session.id == sessionId)) {
      _currentSessionId = sessionId;
      notifyListeners();
    }
  }

  /// Update session last updated time and message count
  void updateSession(String sessionId, {int? messageCount}) {
    final index = _sessions.indexWhere((s) => s.id == sessionId);
    if (index != -1) {
      final oldSession = _sessions[index];
      _sessions[index] = ConversationSession(
        id: oldSession.id,
        title: oldSession.title,
        createdAt: oldSession.createdAt,
        lastUpdated: DateTime.now(),
        messageCount: messageCount ?? oldSession.messageCount,
      );
      notifyListeners();
    }
  }

  /// Rename a session
  void renameSession(String sessionId, String newTitle) {
    final index = _sessions.indexWhere((s) => s.id == sessionId);
    if (index != -1) {
      final oldSession = _sessions[index];
      _sessions[index] = ConversationSession(
        id: oldSession.id,
        title: newTitle,
        createdAt: oldSession.createdAt,
        lastUpdated: oldSession.lastUpdated,
        messageCount: oldSession.messageCount,
      );
      notifyListeners();
    }
  }

  /// Get current session
  ConversationSession? getCurrentSession() {
    if (_currentSessionId == null) return null;
    return _sessions.firstWhere(
      (session) => session.id == _currentSessionId,
      orElse: () => null as ConversationSession,
    );
  }

  /// Clear error
  void clearError() {
    _error = null;
    notifyListeners();
  }
}

