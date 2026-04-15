# NeuralChat — Flutter AI Chatbot App

A complete, production-quality Flutter mobile application featuring a full AI chatbot experience with beautiful dark UI design.

---

## 📱 Screens Included

| Screen | Description |
|---|---|
| **Landing Page** | Animated hero with CTA, features, and floating AI orb |
| **Login** | Email/password auth with validation, social buttons, remember me |
| **Register** | Full registration form with confirm password and terms |
| **Dashboard (Home)** | Stats, quick start, recent chats, AI capabilities grid |
| **Chat** | Real-time AI chat with typing indicators, prompt suggestions |
| **History** | Searchable chat history with swipe-to-delete |
| **Profile** | Settings, preferences, AI config, logout |

---

## 🚀 Getting Started

### Prerequisites
- Flutter SDK `>=3.0.0`
- Dart SDK `>=3.0.0`
- Android Studio / VS Code with Flutter plugin

### Installation

```bash
# 1. Navigate to project
cd chatbot_app

# 2. Install dependencies
flutter pub get

# 3. Create assets directories
mkdir -p assets/images assets/icons

# 4. Run on connected device or emulator
flutter run

# 5. Build release APK
flutter build apk --release

# 6. Build iOS (on macOS)
flutter build ios --release
```

---

## 🎨 Design System

### Color Palette
```dart
Primary Background:  #0A0E1A  (Deep Navy)
Secondary Surface:   #0D1B2A
Card Background:     #162033
Accent (Cyan):       #00D4FF
Text Primary:        #F0F4FF
Text Secondary:      #8A9BC1
Success:             #00E5A0
Error:               #FF4D6A
```

### Typography
- **Display/Headings**: Space Grotesk (bold, tight tracking)
- **Body/UI**: DM Sans (clean, readable)

---

## 📦 Dependencies

```yaml
google_fonts: ^6.1.0       # Space Grotesk + DM Sans
provider: ^6.1.1           # State management
flutter_animate: ^4.5.0    # Animations
uuid: ^4.3.3               # Unique IDs
intl: ^0.19.0              # Date formatting
shared_preferences: ^2.2.2 # Local persistence
http: ^1.2.0               # API calls
```

---

## 🏗️ Architecture

```
lib/
├── main.dart                    # App entry point
├── theme/
│   └── app_theme.dart           # Colors, typography, theme
├── models/
│   └── models.dart              # ChatMessage, ChatSession, User
├── services/
│   └── providers.dart           # AuthProvider, ChatProvider (ChangeNotifier)
└── screens/
    ├── landing_screen.dart      # Landing page
    ├── login_screen.dart        # Login form
    ├── register_screen.dart     # Registration form
    ├── dashboard_screen.dart    # Main dashboard + home tab
    ├── chat_screen.dart         # Chat interface
    ├── history_screen.dart      # Chat history
    └── profile_screen.dart      # Profile & settings
```

### State Management
Uses **Provider** pattern:
- `AuthProvider` — handles login/register/logout state
- `ChatProvider` — manages chat sessions and messages

---

## 🔌 Connecting to a Real AI API

Replace the `_generateReply()` method in `providers.dart` with an actual API call:

```dart
Future<void> sendMessage(String content) async {
  // ... add user message ...
  
  final response = await http.post(
    Uri.parse('https://api.anthropic.com/v1/messages'),
    headers: {
      'x-api-key': 'YOUR_API_KEY',
      'anthropic-version': '2023-06-01',
      'content-type': 'application/json',
    },
    body: jsonEncode({
      'model': 'claude-opus-4-6',
      'max_tokens': 1024,
      'messages': [{'role': 'user', 'content': content}],
    }),
  );
  
  final data = jsonDecode(response.body);
  final reply = data['content'][0]['text'];
  // ... add bot message ...
}
```

---

## ✨ Key Features

- ✅ Smooth page transitions (slide animations)
- ✅ Animated typing indicator (bouncing dots)
- ✅ Floating background orbs with pulse animation
- ✅ Swipe-to-delete in history
- ✅ Form validation on all auth screens
- ✅ Session management with titles auto-generated from first message
- ✅ Responsive layout works on all screen sizes
- ✅ Bottom navigation with FAB-style chat button
- ✅ System UI customized (status bar, nav bar)
- ✅ Portrait-only orientation locked

---

## 📄 License
MIT — free to use and modify.
