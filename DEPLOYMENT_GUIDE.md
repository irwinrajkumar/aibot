# Deployment & API Integration Guide

## Part 1: API Integration

### Integration with OpenAI GPT-3.5

**Step 1: Update pubspec.yaml**
```yaml
dependencies:
  flutter:
    sdk: flutter
  cupertino_icons: ^1.0.8
  provider: ^6.0.0
  http: ^1.1.0
  intl: ^0.19.0
  dio: ^5.0.0  # Better error handling than http
  flutter_dotenv: ^5.0.0  # For environment variables
```

**Step 2: Update api_service.dart**
```dart
import 'package:dio/dio.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

class ApiService {
  late Dio _dio;
  
  ApiService() {
    _dio = Dio(BaseOptions(
      baseUrl: 'https://api.openai.com/v1',
      connectTimeout: const Duration(seconds: 30),
      receiveTimeout: const Duration(seconds: 30),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer ${dotenv.env['OPENAI_API_KEY']}',
      },
    ));
  }
  
  Future<String> sendMessage(String message, String sessionId) async {
    try {
      final response = await _dio.post(
        '/chat/completions',
        data: {
          'model': 'gpt-3.5-turbo',
          'messages': [
            {
              'role': 'user',
              'content': message,
            }
          ],
          'temperature': 0.7,
          'max_tokens': 1000,
          'top_p': 1.0,
          'frequency_penalty': 0.0,
          'presence_penalty': 0.0,
        },
      );
      
      return response.data['choices'][0]['message']['content'];
    } on DioException catch (e) {
      throw Exception(_handleError(e));
    }
  }
  
  String _handleError(DioException error) {
    if (error.response?.statusCode == 401) {
      return 'Authentication failed. Check your API key.';
    } else if (error.response?.statusCode == 429) {
      return 'Rate limit exceeded. Please try again later.';
    } else if (error.response?.statusCode == 500) {
      return 'OpenAI service is currently unavailable.';
    } else {
      return 'Error: ${error.message}';
    }
  }
}
```

**Step 3: Create .env file**
```
OPENAI_API_KEY=sk-xxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx
API_BASE_URL=https://api.openai.com/v1
```

**Step 4: Load environment in main.dart**
```dart
import 'package:flutter_dotenv/flutter_dotenv.dart';

void main() async {
  await dotenv.load(fileName: '.env');
  runApp(const MyApp());
}
```

### Integration with Google Cloud Dialogflow

```dart
class DialogflowService {
  final String projectId = 'your-project-id';
  final String credentialsPath = 'assets/credentials.json';
  
  Future<String> sendMessage(String message) async {
    try {
      final response = await http.post(
        Uri.parse(
          'https://dialogflow.googleapis.com/v2/projects/$projectId/agent/sessions/unique-session-id:detectIntent',
        ),
        headers: {
          'Authorization': 'Bearer YOUR_ACCESS_TOKEN',
          'Content-Type': 'application/json',
        },
        body: jsonEncode({
          'queryInput': {
            'text': {
              'text': message,
              'languageCode': 'en-US',
            }
          }
        }),
      );
      
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return data['result']['fulfillment']['speech'];
      } else {
        throw Exception('Dialogflow error: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Failed to process message: $e');
    }
  }
}
```

### Integration with Custom Backend API

```dart
class CustomApiService {
  static const String baseUrl = 'https://your-backend.com/api';
  final Dio _dio;
  
  CustomApiService() : _dio = Dio();
  
  Future<String> sendMessage(String message, String sessionId) async {
    try {
      final response = await _dio.post(
        '$baseUrl/chat/send',
        data: {
          'message': message,
          'sessionId': sessionId,
          'userId': await _getUserId(),
          'timestamp': DateTime.now().toIso8601String(),
        },
      );
      
      return response.data['response'];
    } catch (e) {
      throw Exception('API Error: $e');
    }
  }
  
  Future<String> _getUserId() async {
    // Get from secure storage or preferences
    return 'user_id_123';
  }
}
```

---

## Part 2: Deployment

### Android Deployment

**Step 1: Configure app/build.gradle.kts**
```kotlin
android {
    compileSdk = 34
    
    defaultConfig {
        applicationId = "com.example.aibot"
        minSdk = 21
        targetSdk = 34
        versionCode = 1
        versionName = "1.0.0"
    }
    
    buildTypes {
        release {
            signingConfig = signingConfigs.getByName("release")
            minifyEnabled = true
            proguardFiles(getDefaultProguardFile("proguard-android-optimize.txt"), "proguard-rules.pro")
        }
    }
}
```

**Step 2: Generate Signing Key**
```bash
keytool -genkey -v -keystore ~/key.jks -keyalg RSA -keysize 2048 -validity 10000 -alias upload
```

**Step 3: Create key.properties**
```properties
storeFile=~/key.jks
storePassword=your_password
keyAlias=upload
keyPassword=your_password
```

**Step 4: Build Release APK**
```bash
flutter build apk --release
# Output: build/app/outputs/flutter-apk/app-release.apk
```

**Step 5: Build App Bundle (for Google Play)**
```bash
flutter build appbundle --release
# Output: build/app/outputs/bundle/release/app-release.aab
```

### iOS Deployment

**Step 1: Configure iOS project**
```bash
cd ios
pod install
cd ..
```

**Step 2: Set up signing in Xcode**
- Open `ios/Runner.xcworkspace`
- Select Runner project
- Go to Signing & Capabilities
- Select team and set bundle identifier

**Step 3: Build iOS App**
```bash
flutter build ios --release
```

**Step 4: Create IPA for TestFlight**
```bash
flutter build ipa --release
```

**Step 5: Upload to TestFlight**
- Use Xcode or Transporter app
- Or use Fastlane: `fastlane deliver --ipa path/to/app.ipa`

### Web Deployment

**Step 1: Build Web Release**
```bash
flutter build web --release --cull-ophash
```

**Step 2: Deploy to Firebase Hosting**
```bash
# Install Firebase CLI
npm install -g firebase-tools

# Initialize Firebase
firebase init hosting

# Deploy
firebase deploy --only hosting
```

**Step 3: Alternative - Deploy to Vercel**
```bash
npm install -g vercel
vercel
```

**Step 4: Alternative - Deploy to Netlify**
```bash
# Install Netlify CLI
npm install -g netlify-cli

# Deploy
netlify deploy --prod --dir=build/web
```

### Desktop Deployment

**Linux:**
```bash
flutter build linux --release
# Output: build/linux/x64/release/bundle/
```

**Windows:**
```bash
flutter build windows --release
# Output: build/windows/runner/Release/
```

**macOS:**
```bash
flutter build macos --release
# Output: build/macos/Build/Products/Release/
```

---

## Part 3: Environment-Specific Configuration

### Development Configuration

**pubspec.yaml**
```yaml
dependencies:
  flutter_dotenv: ^5.0.0

dev_dependencies:
  flutter_test:
    sdk: flutter
```

**.env.development**
```
API_BASE_URL=http://localhost:8000
OPENAI_API_KEY=sk-test-xxxxxxxx
LOG_LEVEL=DEBUG
```

**main.dart**
```dart
Future<void> main() async {
  const String env = String.fromEnvironment('FLAVOR', defaultValue: 'development');
  await dotenv.load(fileName: '.env.$env');
  
  runApp(const MyApp());
}
```

### Production Configuration

**.env.production**
```
API_BASE_URL=https://api.production.com
OPENAI_API_KEY=sk-prod-xxxxxxxx
LOG_LEVEL=ERROR
```

**Build command:**
```bash
flutter run --dart-define=FLAVOR=production
flutter build apk --dart-define=FLAVOR=production
```

---

## Part 4: Performance Optimization

### Image Caching
```dart
// Configure HTTP image cache
CacheManager.instance.cacheStore.clean();
CacheManager.instance.emptyCache();
```

### Lazy Loading
```dart
class ChatListView extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      itemCount: messages.length,
      itemBuilder: (context, index) {
        return index < 50
            ? ChatBubble(message: messages[index])
            : ChatBubbleSkeleton();
      },
    );
  }
}
```

### Minification Settings
```bash
flutter build apk --split-per-abi
flutter build apk --target-platform android-arm64
```

---

## Part 5: Analytics & Monitoring

### Firebase Analytics Integration

**pubspec.yaml**
```yaml
dependencies:
  firebase_core: ^2.0.0
  firebase_analytics: ^10.0.0
  firebase_crashlytics: ^3.0.0
```

**main.dart**
```dart
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  
  // Enable Crashlytics
  FlutterError.onError = FirebaseCrashlytics.instance.recordFlutterError;
  
  runApp(const MyApp());
}
```

### Analytics Events
```dart
class AnalyticsService {
  static final FirebaseAnalytics _analytics = FirebaseAnalytics.instance;
  
  static Future<void> logMessageSent({
    required String sessionId,
    required int messageLength,
  }) async {
    await _analytics.logEvent(
      name: 'message_sent',
      parameters: {
        'session_id': sessionId,
        'message_length': messageLength,
      },
    );
  }
  
  static Future<void> logSessionCreated() async {
    await _analytics.logEvent(
      name: 'session_created',
      parameters: {
        'timestamp': DateTime.now().toIso8601String(),
      },
    );
  }
}
```

---

## Part 6: Testing Before Release

### Unit Tests
```dart
// test/providers/chat_provider_test.dart
void main() {
  group('ChatProvider', () {
    test('addUserMessage adds message to list', () {
      final provider = ChatProvider();
      provider.addUserMessage('Hello');
      
      expect(provider.messages.length, 1);
      expect(provider.messages[0].isUser, true);
      expect(provider.messages[0].text, 'Hello');
    });
    
    test('sendMessage updates loading state', () async {
      final provider = ChatProvider();
      
      expect(provider.isLoading, false);
      
      // Mock the API call
      // provider.sendMessage('test');
      
      // expect(provider.isLoading, true);
    });
  });
}
```

### Widget Tests
```dart
void main() {
  testWidgets('ChatBubble displays correctly', (WidgetTester tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: ChatBubble(
            message: 'Test message',
            isUser: true,
            timestamp: '10:30',
          ),
        ),
      ),
    );
    
    expect(find.text('Test message'), findsOneWidget);
  });
}
```

### Run Tests
```bash
flutter test
flutter test test/
flutter test --coverage
```

### Check Code Quality
```bash
flutter analyze
flutter format --set-exit-if-changed lib/
```

---

## Part 7: Post-Deployment Monitoring

### Monitor App Performance
```dart
Future<void> trackApiPerformance(String endpoint, Duration duration) async {
  if (duration.inSeconds > 5) {
    FirebaseCrashlytics.instance.recordError(
      'Slow API response',
      StackTrace.current,
      reason: '$endpoint took ${duration.inSeconds}s',
    );
  }
}
```

### User Feedback Collection
```dart
showDialog(
  context: context,
  builder: (context) => AlertDialog(
    title: Text('How was your experience?'),
    content: Column(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(5, (index) {
        return GestureDetector(
          onTap: () {
            AnalyticsService.logRating(index + 1);
            Navigator.pop(context);
          },
          child: Padding(
            padding: EdgeInsets.all(8.0),
            child: Text('⭐' * (index + 1)),
          ),
        );
      }),
    ),
  ),
);
```

---

## Checklist Before Release

- [ ] Update version number in pubspec.yaml
- [ ] Update app icon and splash screen
- [ ] Test on physical devices (Android & iOS)
- [ ] Run `flutter analyze`
- [ ] Run `flutter test`
- [ ] Test all API integrations
- [ ] Test offline functionality
- [ ] Configure Firebase (if using)
- [ ] Set up privacy policy
- [ ] Set up terms of service
- [ ] Create app store listings
- [ ] Prepare screenshots and descriptions
- [ ] Test deeplinks (if any)
- [ ] Test notifications (if applicable)
- [ ] Set up error reporting (Sentry, Firebase)
- [ ] Create release notes
- [ ] Sign APK/Bundle
- [ ] Test signed APK/Bundle
- [ ] Upload to stores
- [ ] Monitor crash reports
- [ ] Monitor user feedback

---

**Last Updated:** February 2026

