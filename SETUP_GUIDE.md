# AI Bot Chat Application

A modern Flutter application for an AI chatbot with responsive design, state management using Provider, and support for both mobile and web platforms.

## Features

✅ **Real-time Chat Interface** - Send and receive messages in real-time
✅ **Conversation Management** - Create, save, and manage multiple chat sessions
✅ **Provider State Management** - Efficient state management with the Provider package
✅ **Responsive Design** - Works seamlessly on mobile, tablet, and web
✅ **Error Handling** - Comprehensive error handling and user feedback
✅ **Message Formatting** - Display messages with timestamps and user/AI distinction
✅ **Session Persistence** - Keep track of multiple conversation sessions

## Project Structure

```
lib/
├── main.dart                 # Application entry point
├── models/
│   ├── chat_message.dart     # ChatMessage model
│   └── conversation_session.dart  # ConversationSession model
├── providers/
│   ├── chat_provider.dart    # Chat state management
│   └── session_provider.dart # Session state management
├── screens/
│   ├── home_screen.dart      # Main home screen with sidebar
│   └── chat_screen.dart      # Chat interface screen
├── services/
│   └── api_service.dart      # API integration service
└── widgets/
    ├── chat_bubble.dart      # Message bubble widget
    ├── loading_indicator.dart# Loading indicator widget
    ├── message_input_field.dart # Message input widget
    └── session_tile.dart     # Session list tile widget
```

## State Management with Provider

### ChatProvider
Manages all chat-related state:
- `messages` - List of chat messages
- `isLoading` - Loading state while waiting for AI response
- `error` - Error messages from API calls
- `currentSessionId` - Current active session ID

**Key Methods:**
- `addUserMessage(String text)` - Add user message
- `addAIMessage(String text)` - Add AI response
- `sendMessage(String text)` - Send message and get AI response
- `deleteMessage(String messageId)` - Delete a message
- `editMessage(String messageId, String newText)` - Edit a message
- `clearMessages()` - Clear all messages
- `getConversationSummary()` - Get summary of conversation

### SessionProvider
Manages conversation sessions:
- `sessions` - List of conversation sessions
- `currentSessionId` - Currently selected session
- `isLoading` - Loading state
- `error` - Error messages

**Key Methods:**
- `createSession(String title)` - Create new conversation
- `loadSessions()` - Load all sessions
- `deleteSession(String sessionId)` - Delete a session
- `selectSession(String sessionId)` - Select a session
- `updateSession(String sessionId, {int? messageCount})` - Update session info
- `renameSession(String sessionId, String newTitle)` - Rename session

## Getting Started

### Prerequisites
- Flutter SDK 3.8.1 or higher
- Dart SDK
- Android Studio or Xcode for mobile development
- Chrome/Browser for web development

### Installation

1. **Clone the project** (if not already done)

2. **Install dependencies**
```bash
cd /path/to/aibot
flutter pub get
```

3. **Run on different platforms**

**Android:**
```bash
flutter run -d android
```

**iOS:**
```bash
flutter run -d ios
```

**Web:**
```bash
flutter run -d chrome
```

**Desktop (Linux/Windows/macOS):**
```bash
flutter run -d linux   # or windows, macos
```

## Dependencies

```yaml
dependencies:
  flutter:
    sdk: flutter
  cupertino_icons: ^1.0.8
  provider: ^6.0.0          # State management
  http: ^1.1.0              # API calls
  intl: ^0.19.0             # Internationalization & date formatting
```

## Configuration

### API Integration

To integrate with an actual AI API (e.g., OpenAI, Google PaLM, etc.), modify `lib/services/api_service.dart`:

```dart
// Update the baseUrl and apiKey
static const String baseUrl = 'https://api.your-ai-service.com/v1';
static const String apiKey = 'YOUR_API_KEY_HERE';

// Implement the actual API call in sendMessage() method
```

**Example for OpenAI API:**
```dart
Future<String> sendMessage(String message, String sessionId) async {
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
    }),
  );
  
  if (response.statusCode == 200) {
    final data = jsonDecode(response.body);
    return data['choices'][0]['message']['content'];
  } else {
    throw Exception('API Error: ${response.statusCode}');
  }
}
```

## Usage

### Basic Chat Flow

1. **App starts** → `HomeScreen` initializes
2. **Create session** → Click the "+" button to create a new conversation
3. **Send message** → Type in the input field and tap the send button
4. **Receive response** → AI response appears as a chat bubble
5. **Manage sessions** → Click on different sessions in the sidebar to switch conversations

### For Web/Desktop

The app automatically adapts to wider screens:
- Shows sidebar on the left with conversation list
- Main chat area on the right
- Responsive layout for all screen sizes

### For Mobile

- Sidebar is hidden by default (tap menu icon to toggle)
- Full-screen chat interface
- Touch-friendly UI components

## Widget Components

### ChatBubble
Displays individual messages with styling:
- Different colors for user vs AI messages
- Timestamp display
- Delete functionality (long press)

### MessageInputField
Input field for user messages:
- Text input with multiline support
- Send button
- Disabled state during loading

### LoadingIndicator
Shows loading state while waiting for AI response

### SessionTile
Displays conversation sessions in sidebar:
- Session title and message count
- Selection indicator
- Delete option via popup menu

## Extending the Application

### Add Database Persistence
Use `sqflite` or `hive` to persist messages and sessions locally:

```bash
flutter pub add sqflite hive
```

### Add Voice Features
Integrate speech-to-text and text-to-speech:

```bash
flutter pub add speech_to_text tts
```

### Add Image Support
Add image selection and preview:

```bash
flutter pub add image_picker
```

### Add Authentication
Implement user authentication:

```bash
flutter pub add firebase_auth
```

## Best Practices Used

✅ **Clean Architecture** - Separation of concerns with models, providers, services, screens, and widgets
✅ **State Management** - Provider package for reactive state management
✅ **Responsive Design** - Mobile-first approach with desktop adaptation
✅ **Error Handling** - Comprehensive error messages and user feedback
✅ **Code Organization** - Logical folder structure and clear naming conventions
✅ **Widget Reusability** - Modular widgets that can be reused across screens

## Building for Production

### Android
```bash
flutter build apk --release
# or
flutter build appbundle --release
```

### iOS
```bash
flutter build ios --release
```

### Web
```bash
flutter build web --release
```

### Desktop
```bash
flutter build linux --release    # or windows, macos
```

## Troubleshooting

### Provider not updating UI
- Ensure you're using `Consumer` or `watch()` to listen to changes
- Check that `notifyListeners()` is called when state changes

### API calls timing out
- Increase timeout duration in `api_service.dart`
- Check internet connection
- Verify API endpoint and authentication

### Build errors
- Run `flutter clean`
- Delete `pubspec.lock` and run `flutter pub get`
- Update Flutter SDK: `flutter upgrade`

## Future Enhancements

- [ ] User authentication system
- [ ] Cloud synchronization
- [ ] Message search functionality
- [ ] Export conversations
- [ ] Customizable themes
- [ ] Voice input/output
- [ ] Image sharing in chats
- [ ] Real-time collaboration
- [ ] Offline mode with local storage
- [ ] Analytics and usage tracking

## License

This project is open source and available under the MIT License.

## Support

For issues and questions:
1. Check the Flutter documentation: https://flutter.dev/docs
2. Provider package guide: https://pub.dev/packages/provider
3. Create an issue in the project repository

## Author

Created with ❤️ for Flutter developers

---

**Last Updated:** February 2026

