# AI Bot Chat - Technical Documentation

## Architecture Overview

This application follows a clean architecture pattern with clear separation of concerns:

```
Presentation Layer (Screens & Widgets)
          ↓
State Management Layer (Provider)
          ↓
Service Layer (API & Business Logic)
          ↓
Data Layer (Models & Local Storage)
```

## Data Models

### ChatMessage
Represents a single message in the conversation.

```dart
class ChatMessage {
  final String id;              // Unique message identifier
  final String text;            // Message content
  final bool isUser;            // true if user message, false if AI
  final DateTime timestamp;     // Message timestamp
  final String? imageUrl;       // Optional image URL
}
```

**Features:**
- Unique ID generation using timestamp
- Formatted time display (HH:mm)
- JSON serialization for API communication

### ConversationSession
Represents a conversation session/thread.

```dart
class ConversationSession {
  final String id;              // Unique session ID
  final String title;           // Session title
  final DateTime createdAt;     // Creation timestamp
  final DateTime lastUpdated;   // Last update timestamp
  final int messageCount;       // Number of messages
}
```

## State Management Implementation

### ChatProvider - State Flow Diagram

```
User Input
    ↓
sendMessage(text)
    ↓
addUserMessage(text) → notifyListeners()
    ↓
API Call (ApiService.sendMessage)
    ↓
addAIMessage(response) → notifyListeners()
    ↓
UI Updates via Consumer Widget
```

### Provider Pattern Usage

**1. Creating Provider (in main.dart)**
```dart
MultiProvider(
  providers: [
    ChangeNotifierProvider(create: (_) => ChatProvider()),
    ChangeNotifierProvider(create: (_) => SessionProvider()),
  ],
  child: MyApp(),
)
```

**2. Consuming Provider (in Widgets)**
```dart
// Option 1: Consumer Widget
Consumer<ChatProvider>(
  builder: (context, chatProvider, child) {
    return Text(chatProvider.isLoading ? 'Loading...' : 'Ready');
  },
)

// Option 2: Context Watch (Dart 3.0+)
context.watch<ChatProvider>().messages

// Option 3: Reading without listening
context.read<ChatProvider>().sendMessage(text)
```

## Service Layer

### ApiService Architecture

The `ApiService` class handles all external API communication:

```dart
class ApiService {
  Future<String> sendMessage(String message, String sessionId)
  Future<List<Map>> getConversationHistory(String sessionId)
  Future<bool> saveConversation(String sessionId, List messages)
  Future<bool> deleteConversation(String sessionId)
}
```

**Current Implementation:**
- Mock responses for testing
- Ready for real API integration
- Error handling with timeouts
- Session-based message management

**Integration Example (OpenAI):**
```dart
Future<String> sendMessage(String message, String sessionId) async {
  try {
    final response = await http.post(
      Uri.parse('$baseUrl/chat/completions'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $apiKey',
      },
      body: jsonEncode({
        'model': 'gpt-3.5-turbo',
        'messages': [
          {'role': 'user', 'content': message}
        ],
        'temperature': 0.7,
        'max_tokens': 1000,
      }),
    ).timeout(const Duration(seconds: 30));
    
    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      return data['choices'][0]['message']['content'];
    } else {
      throw Exception('API Error: ${response.body}');
    }
  } catch (e) {
    throw Exception('Network error: $e');
  }
}
```

## UI Component Hierarchy

```
MyApp (MultiProvider)
  └─ HomeScreen
      ├─ AppBar (with action buttons)
      ├─ Row (Responsive layout)
      │   ├─ Sidebar (if not mobile)
      │   │   ├─ Header
      │   │   ├─ Sessions ListView
      │   │   └─ Footer
      │   └�� ChatScreen (Expanded)
      │       ├─ Messages ListView
      │       ├─ Error Message (if error)
      │       ├─ Loading Indicator (if loading)
      │       └─ MessageInputField
```

## Key Implementation Patterns

### 1. Responsive Layout Pattern

```dart
final isMobile = MediaQuery.of(context).size.width < 600;

return Row(
  children: [
    if (_showSidebar || !isMobile)
      SizedBox(width: isMobile ? 250 : 280, child: Sidebar()),
    if (!isMobile || !_showSidebar)
      Expanded(child: ChatArea()),
  ],
);
```

### 2. Error Handling Pattern

```dart
try {
  await chatProvider.sendMessage(text);
} catch (e) {
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(content: Text('Error: $e')),
  );
}
```

### 3. Auto-scrolling Pattern

```dart
void _scrollToBottom() {
  Future.delayed(const Duration(milliseconds: 100), () {
    if (_scrollController.hasClients) {
      _scrollController.animateTo(
        _scrollController.position.maxScrollExtent,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOut,
      );
    }
  });
}
```

### 4. Dialog Pattern

```dart
showDialog(
  context: context,
  builder: (context) => AlertDialog(
    title: Text('New Conversation'),
    content: TextField(...),
    actions: [
      TextButton(onPressed: () => Navigator.pop(context)),
      ElevatedButton(onPressed: _createSession),
    ],
  ),
);
```

## State Management Best Practices

### 1. Immutable Models
Always use `final` fields in models:
```dart
class ChatMessage {
  final String id;
  final String text;
  final bool isUser;
}
```

### 2. Notify Listeners Properly
Always call `notifyListeners()` after state changes:
```dart
void addMessage(ChatMessage message) {
  _messages.add(message);
  notifyListeners(); // ✅ Don't forget!
}
```

### 3. Use Consumer for Selective Updates
```dart
// ✅ Good: Only rebuilds when ChatProvider changes
Consumer<ChatProvider>(
  builder: (context, chatProvider, child) {
    return Text(chatProvider.messages.length.toString());
  },
)

// ❌ Avoid: Rebuilds entire widget tree
```

### 4. Separate Read and Watch
```dart
// ✅ Read for one-time operations
context.read<ChatProvider>().sendMessage(text);

// ✅ Watch for reactive updates
context.watch<ChatProvider>().messages;
```

## Error Handling Strategy

```
Error Occurs
    ↓
Catch in try-catch
    ↓
Set error state in Provider
    ↓
notifyListeners()
    ↓
Consumer rebuilds with error
    ↓
UI displays error message
    ↓
User taps close/retry
    ↓
clearError() is called
```

## Performance Optimization

### 1. ListView with ItemCount
```dart
ListView.builder(
  itemCount: messages.length,
  itemBuilder: (context, index) => ChatBubble(...),
)
```

### 2. Const Constructors
```dart
const MyApp() // Mark as const when possible
```

### 3. Selective Listening
```dart
// Only rebuild message list when messages change
Selector<ChatProvider, List<ChatMessage>>(
  selector: (context, provider) => provider.messages,
  builder: (context, messages, _) => ListView(...),
)
```

## Testing Strategy

### Unit Tests for Providers
```dart
test('ChatProvider adds messages correctly', () {
  final provider = ChatProvider();
  provider.addUserMessage('Hello');
  expect(provider.messages.length, 1);
  expect(provider.messages[0].isUser, true);
});
```

### Widget Tests for UI
```dart
testWidgets('ChatBubble displays message', (WidgetTester tester) async {
  await tester.pumpWidget(
    MaterialApp(
      home: Scaffold(
        body: ChatBubble(
          message: 'Test',
          isUser: true,
          timestamp: '10:30',
        ),
      ),
    ),
  );
  expect(find.text('Test'), findsOneWidget);
});
```

## Debugging Tips

### 1. Provider Debugging
```dart
// Add this to see provider changes in console
ChangeNotifierProvider(
  create: (_) => ChatProvider(),
  builder: (context, child) {
    debugPrint('ChatProvider rebuilt');
    return child!;
  },
)
```

### 2. Message Logging
```dart
void sendMessage(String text) {
  debugPrint('Sending message: $text');
  debugPrint('Current messages: ${_messages.length}');
  // ... rest of implementation
}
```

### 3. Performance Monitoring
```dart
Future<void> sendMessage(String text) async {
  final stopwatch = Stopwatch()..start();
  try {
    // ... implementation
  } finally {
    debugPrint('Message sent in ${stopwatch.elapsedMilliseconds}ms');
  }
}
```

## Deployment Checklist

- [ ] Update `apiKey` in `api_service.dart`
- [ ] Replace mock API responses with real API calls
- [ ] Add error tracking (Firebase Crashlytics, Sentry)
- [ ] Implement message persistence (SQLite, Hive)
- [ ] Add analytics tracking
- [ ] Configure app signing for Android/iOS
- [ ] Add app icon and splash screen
- [ ] Test on real devices
- [ ] Run `flutter analyze` for code quality
- [ ] Run tests: `flutter test`
- [ ] Build release: `flutter build apk/ipa/web/linux/windows/macos`

## Security Considerations

1. **API Key Protection**
   - Never commit API keys to version control
   - Use environment variables or secure storage
   - Implement backend proxy for API calls

2. **Data Encryption**
   - Encrypt sensitive data at rest
   - Use HTTPS for all API calls
   - Implement SSL pinning for sensitive endpoints

3. **Input Validation**
   - Validate user input before sending
   - Sanitize API responses
   - Implement rate limiting

## Resources

- [Flutter Documentation](https://flutter.dev/docs)
- [Provider Package](https://pub.dev/packages/provider)
- [HTTP Package](https://pub.dev/packages/http)
- [Dart Documentation](https://dart.dev/guides)

---

**Document Version:** 1.0
**Last Updated:** February 2026

