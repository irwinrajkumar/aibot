# Code Examples & Common Patterns

## Example 1: Adding a New Feature - Typing Indicator

### Step 1: Add to ChatProvider
```dart
// In lib/providers/chat_provider.dart
class ChatProvider extends ChangeNotifier {
  // ... existing code ...
  bool _isAITyping = false;
  
  bool get isAITyping => _isAITyping;
  
  void setAITyping(bool value) {
    _isAITyping = value;
    notifyListeners();
  }
}
```

### Step 2: Create TypingIndicator Widget
```dart
// lib/widgets/typing_indicator.dart
class TypingIndicator extends StatefulWidget {
  const TypingIndicator({Key? key}) : super(key: key);

  @override
  State<TypingIndicator> createState() => _TypingIndicatorState();
}

class _TypingIndicatorState extends State<TypingIndicator>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 600),
      vsync: this,
    )..repeat();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Container(
        margin: EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
        padding: EdgeInsets.all(12.0),
        decoration: BoxDecoration(
          color: Colors.grey[300],
          borderRadius: BorderRadius.circular(18.0),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: List.generate(3, (index) {
            return ScaleTransition(
              scale: Tween<double>(begin: 0.8, end: 1.2).animate(
                CurvedAnimation(
                  parent: _animationController,
                  curve: Interval(index * 0.2, (index + 1) * 0.2 + 0.6),
                ),
              ),
              child: Container(
                width: 8.0,
                height: 8.0,
                margin: EdgeInsets.symmetric(horizontal: 4.0),
                decoration: BoxDecoration(
                  color: Colors.grey,
                  shape: BoxShape.circle,
                ),
              ),
            );
          }),
        ),
      ),
    );
  }
}
```

### Step 3: Use in ChatScreen
```dart
// In lib/screens/chat_screen.dart
if (chatProvider.isAITyping)
  TypingIndicator(),

if (chatProvider.isLoading)
  LoadingIndicator(),
```

---

## Example 2: Implementing Message Search

### Step 1: Add Search Method to Provider
```dart
// In lib/providers/chat_provider.dart
List<ChatMessage> _searchMessages(String query) {
  if (query.isEmpty) return _messages;
  
  final lowerQuery = query.toLowerCase();
  return _messages
      .where((msg) => msg.text.toLowerCase().contains(lowerQuery))
      .toList();
}
```

### Step 2: Create Search Screen
```dart
// lib/screens/search_screen.dart
class SearchScreen extends StatefulWidget {
  const SearchScreen({Key? key}) : super(key: key);

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  late TextEditingController _searchController;
  List<ChatMessage> _searchResults = [];

  @override
  void initState() {
    super.initState();
    _searchController = TextEditingController();
    _searchController.addListener(_performSearch);
  }

  void _performSearch() {
    final chatProvider = context.read<ChatProvider>();
    final query = _searchController.text;
    
    setState(() {
      _searchResults = chatProvider._searchMessages(query);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: TextField(
          controller: _searchController,
          decoration: InputDecoration(
            hintText: 'Search messages...',
            border: InputBorder.none,
          ),
          style: TextStyle(color: Colors.white),
        ),
      ),
      body: ListView.builder(
        itemCount: _searchResults.length,
        itemBuilder: (context, index) {
          final message = _searchResults[index];
          return ChatBubble(
            message: message.text,
            isUser: message.isUser,
            timestamp: message.formattedTime,
          );
        },
      ),
    );
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }
}
```

---

## Example 3: Implementing Message Reactions

### Step 1: Extend ChatMessage Model
```dart
// lib/models/chat_message.dart
class ChatMessage {
  // ... existing code ...
  final Map<String, int> reactions; // emoji -> count
  
  ChatMessage({
    required this.id,
    required this.text,
    required this.isUser,
    required this.timestamp,
    this.imageUrl,
    this.reactions = const {},
  });
}
```

### Step 2: Add Reaction Methods to ChatProvider
```dart
// lib/providers/chat_provider.dart
void addReaction(String messageId, String emoji) {
  final index = _messages.indexWhere((msg) => msg.id == messageId);
  if (index != -1) {
    final oldMessage = _messages[index];
    final newReactions = Map<String, int>.from(oldMessage.reactions);
    newReactions[emoji] = (newReactions[emoji] ?? 0) + 1;
    
    _messages[index] = ChatMessage(
      id: oldMessage.id,
      text: oldMessage.text,
      isUser: oldMessage.isUser,
      timestamp: oldMessage.timestamp,
      imageUrl: oldMessage.imageUrl,
      reactions: newReactions,
    );
    notifyListeners();
  }
}
```

### Step 3: Update ChatBubble Widget
```dart
// lib/widgets/chat_bubble.dart
class ChatBubble extends StatelessWidget {
  final String message;
  final bool isUser;
  final String timestamp;
  final Map<String, int> reactions;
  final Function(String) onReactionAdd;
  
  // ... existing code ...

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
      child: Column(
        crossAxisAlignment: isUser ? CrossAxisAlignment.end : CrossAxisAlignment.start,
        children: [
          // Message bubble
          GestureDetector(
            onLongPress: () => _showReactionPicker(context),
            child: Container(
              // ... existing container code ...
            ),
          ),
          // Reactions
          if (reactions.isNotEmpty)
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 16.0, vertical: 4.0),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: reactions.entries.map((entry) {
                  return Padding(
                    padding: EdgeInsets.symmetric(horizontal: 4.0),
                    child: Chip(
                      label: Text('${entry.key} ${entry.value}'),
                      padding: EdgeInsets.zero,
                    ),
                  );
                }).toList(),
              ),
            ),
        ],
      ),
    );
  }

  void _showReactionPicker(BuildContext context) {
    final reactions = ['👍', '❤️', '😂', '😮', '😢', '😡'];
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        content: Wrap(
          children: reactions.map((emoji) {
            return GestureDetector(
              onTap: () {
                onReactionAdd(emoji);
                Navigator.pop(context);
              },
              child: Padding(
                padding: EdgeInsets.all(8.0),
                child: Text(emoji, style: TextStyle(fontSize: 24)),
              ),
            );
          }).toList(),
        ),
      ),
    );
  }
}
```

---

## Example 4: Implementing Message Editing

### Step 1: Add Edit State
```dart
// lib/providers/chat_provider.dart
String? _editingMessageId;
String? get editingMessageId => _editingMessageId;

void startEditingMessage(String messageId) {
  _editingMessageId = messageId;
  notifyListeners();
}

void cancelEditingMessage() {
  _editingMessageId = null;
  notifyListeners();
}
```

### Step 2: Create Edit Dialog
```dart
// lib/dialogs/edit_message_dialog.dart
Future<String?> showEditMessageDialog(
  BuildContext context,
  String initialText,
) {
  final controller = TextEditingController(text: initialText);
  
  return showDialog<String>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text('Edit Message'),
      content: TextField(
        controller: controller,
        maxLines: null,
        decoration: InputDecoration(border: OutlineInputBorder()),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text('Cancel'),
        ),
        ElevatedButton(
          onPressed: () => Navigator.pop(context, controller.text),
          child: Text('Save'),
        ),
      ],
    ),
  );
}
```

---

## Example 5: Implementing Conversation Export

### Step 1: Add Export Method
```dart
// lib/providers/chat_provider.dart
String exportConversationAsText() {
  final buffer = StringBuffer();
  buffer.writeln('=== Conversation Export ===');
  buffer.writeln('Date: ${DateTime.now()}');
  buffer.writeln('Messages: ${_messages.length}\n');
  
  for (final msg in _messages) {
    final sender = msg.isUser ? 'You' : 'AI';
    buffer.writeln('[$sender - ${msg.formattedTime}]');
    buffer.writeln(msg.text);
    buffer.writeln('');
  }
  
  return buffer.toString();
}

Future<void> exportConversationAsJSON() async {
  final jsonData = jsonEncode({
    'exportedAt': DateTime.now().toIso8601String(),
    'messageCount': _messages.length,
    'messages': _messages.map((msg) => msg.toJson()).toList(),
  });
  
  // Save to file
  final directory = await getApplicationDocumentsDirectory();
  final file = File('${directory.path}/conversation_${_currentSessionId}.json');
  await file.writeAsString(jsonData);
}
```

### Step 2: Add Export UI
```dart
// In chat_screen.dart
showModalBottomSheet(
  context: context,
  builder: (context) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      ListTile(
        leading: Icon(Icons.text_fields),
        title: Text('Export as Text'),
        onTap: () {
          final text = context.read<ChatProvider>().exportConversationAsText();
          // Share or copy text
        },
      ),
      ListTile(
        leading: Icon(Icons.code),
        title: Text('Export as JSON'),
        onTap: () {
          context.read<ChatProvider>().exportConversationAsJSON();
        },
      ),
    ],
  ),
);
```

---

## Example 6: Implementing Local Storage with Hive

### Step 1: Setup Hive
```bash
flutter pub add hive hive_flutter path_provider
flutter pub add -d hive_generator build_runner
```

### Step 2: Create Adapters
```dart
// lib/models/chat_message.dart
import 'package:hive/hive.dart';

part 'chat_message.g.dart';

@HiveType(typeId: 0)
class ChatMessage {
  @HiveField(0)
  final String id;
  
  @HiveField(1)
  final String text;
  
  @HiveField(2)
  final bool isUser;
  
  @HiveField(3)
  final DateTime timestamp;
  
  ChatMessage({
    required this.id,
    required this.text,
    required this.isUser,
    required this.timestamp,
  });
}
```

### Step 3: Integrate with Provider
```dart
// lib/services/local_storage_service.dart
class LocalStorageService {
  static const String messagesBoxKey = 'messages';
  late Box<ChatMessage> _messagesBox;
  
  Future<void> init() async {
    await Hive.initFlutter();
    Hive.registerAdapter(ChatMessageAdapter());
    _messagesBox = await Hive.openBox<ChatMessage>(messagesBoxKey);
  }
  
  Future<void> saveMessage(ChatMessage message) async {
    await _messagesBox.put(message.id, message);
  }
  
  List<ChatMessage> getAllMessages() {
    return _messagesBox.values.toList();
  }
  
  Future<void> deleteMessage(String messageId) async {
    await _messagesBox.delete(messageId);
  }
  
  Future<void> clearAllMessages() async {
    await _messagesBox.clear();
  }
}

// Update ChatProvider
class ChatProvider extends ChangeNotifier {
  final LocalStorageService _storage = LocalStorageService();
  
  Future<void> init() async {
    await _storage.init();
    _messages = _storage.getAllMessages();
    notifyListeners();
  }
}
```

---

## Example 7: Implementing Image Sharing

### Step 1: Add Dependencies
```bash
flutter pub add image_picker share_plus
```

### Step 2: Create Image Picker Utility
```dart
// lib/services/image_service.dart
class ImageService {
  final ImagePicker _picker = ImagePicker();
  
  Future<File?> pickImage() async {
    final XFile? image = await _picker.pickImage(
      source: ImageSource.gallery,
    );
    return image != null ? File(image.path) : null;
  }
  
  Future<void> shareImage(File imageFile) async {
    await Share.shareXFiles(
      [XFile(imageFile.path)],
      text: 'Check out this image!',
    );
  }
}
```

### Step 3: Extend ChatMessage
```dart
// Update ChatMessage model
class ChatMessage {
  final String? imagePath;
  
  ChatMessage({
    required this.id,
    required this.text,
    required this.isUser,
    required this.timestamp,
    this.imagePath,
  });
}
```

### Step 4: Update UI
```dart
// Update MessageInputField
class MessageInputField extends StatefulWidget {
  // ... existing code ...
  
  @override
  State<MessageInputField> createState() => _MessageInputFieldState();
}

class _MessageInputFieldState extends State<MessageInputField> {
  File? _selectedImage;
  
  void _pickImage() async {
    final imageService = ImageService();
    final image = await imageService.pickImage();
    setState(() => _selectedImage = image);
  }
  
  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        if (_selectedImage != null)
          Container(
            height: 100,
            margin: EdgeInsets.all(8.0),
            decoration: BoxDecoration(
              border: Border.all(color: Colors.grey),
              borderRadius: BorderRadius.circular(8.0),
            ),
            child: Stack(
              children: [
                Image.file(_selectedImage!, fit: BoxFit.cover),
                Positioned(
                  top: 0,
                  right: 0,
                  child: IconButton(
                    icon: Icon(Icons.close, color: Colors.white),
                    onPressed: () => setState(() => _selectedImage = null),
                  ),
                ),
              ],
            ),
          ),
        Row(
          children: [
            IconButton(
              icon: Icon(Icons.image),
              onPressed: _pickImage,
            ),
            Expanded(
              child: TextField(
                controller: widget.controller,
                decoration: InputDecoration(hintText: 'Type a message...'),
              ),
            ),
            IconButton(
              icon: Icon(Icons.send),
              onPressed: widget.onSend,
            ),
          ],
        ),
      ],
    );
  }
}
```

---

## Best Practices Summary

1. **Always use notifyListeners() after state changes**
2. **Keep models immutable with final fields**
3. **Separate concerns: Services, Providers, Screens, Widgets**
4. **Use Consumer for UI updates, read() for one-time access**
5. **Handle errors gracefully with try-catch**
6. **Test your providers with unit tests**
7. **Use const constructors when possible**
8. **Avoid rebuilding entire widget trees unnecessarily**

---

**Last Updated:** February 2026

