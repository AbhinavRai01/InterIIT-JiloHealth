# Flutter Mobile App Setup Guide

## 📋 Quick Setup

### 1. Install Flutter Dependencies
```bash
cd mobile
flutter pub get
```

### 2. Firebase Setup

#### Create Firebase Project
1. Go to [Firebase Console](https://console.firebase.google.com/)
2. Click "Add Project"
3. Enter project name (e.g., "QuickCheck")
4. Follow the wizard

#### Add Android App
1. In Firebase Console, click "Add app" → Android (Android icon)
2. Register app:
   - Package name: `com.example.jilo_health`
   - App nickname: QuickCheck
3. Download `google-services.json`
4. Place in `mobile/android/app/`

#### Add iOS App (Optional)
1. In Firebase Console, click "Add app" → iOS
2. Register app with bundle ID
3. Download `GoogleService-Info.plist`
4. Place in `mobile/ios/Runner/`

#### Enable Authentication
1. Go to Authentication → Sign-in method
2. Enable "Email/Password"
3. Enable "Google" (optional, for Google Sign-in)

### 3. Update API URLs

Edit `mobile/lib/services/api_service.dart`:

```dart
// For Android Emulator
static const String baseUrl = 'http://10.0.2.2:3000/api';
static const String flaskServerUrl = 'http://10.0.2.2:5000';

// For iOS Simulator
static const String baseUrl = 'http://localhost:3000/api';
static const String flaskServerUrl = 'http://localhost:5000';

// For Physical Device
static const String baseUrl = 'http://192.168.1.100:3000/api';  // Your computer's IP
static const String flaskServerUrl = 'http://192.168.1.100:5000';
```

Also update `mobile/lib/services/gemini_service.dart`:
```dart
static const String _flaskServerUrl = 'http://10.0.2.2:5000';  // Match your setup
```

### 4. Run the App
```bash
flutter run
```

## 📱 Running on Different Platforms

### Android Emulator
```bash
flutter run
# Uses 10.0.2.2 for localhost
```

### iOS Simulator
```bash
flutter run -d ios
# Uses localhost
```

### Physical Device
1. Enable USB Debugging (Android) or trust computer (iOS)
2. Connect device
3. Update API URLs to your computer's IP address
4. Run: `flutter run`

## 🔧 Configuration

### Required Packages

Key dependencies in `pubspec.yaml`:
- firebase_core & firebase_auth - Authentication
- camera - Image capture
- google_mlkit_face_detection - Face detection
- easy_localization - Multi-language support
- flutter_markdown - Markdown rendering
- speech_to_text - Voice input
- http - API calls

### Permissions

**Android** (`android/app/src/main/AndroidManifest.xml`):
- CAMERA
- INTERNET
- RECORD_AUDIO
- CALL_PHONE

**iOS** (`ios/Runner/Info.plist`):
- NSCameraUsageDescription
- NSMicrophoneUsageDescription
- NSPhotoLibraryUsageDescription

## 🌍 Localization

The app supports:
- English (en)
- Hindi (हिंदी) (hi)

Translation files:
- `assets/translations/en.json`
- `assets/translations/hi.json`

## 🐛 Troubleshooting

### Issue: "google-services.json not found"
```bash
# Solution:
1. Download from Firebase Console
2. Place in android/app/
3. Run: flutter clean && flutter pub get && flutter run
```

### Issue: "MissingPluginException"
```bash
# Solution: Rebuild the app
flutter clean
flutter pub get
flutter run
```

### Issue: "Camera permission denied"
```
Solution:
- Android: Go to Settings → Apps → QuickCheck → Permissions → Allow Camera
- iOS: Go to Settings → QuickCheck → Allow Camera
```

### Issue: "Connection refused to Flask server"
```
Solution:
1. Make sure Flask server is running (python app.py)
2. Check API URLs in api_service.dart
3. Use correct localhost address:
   - Android Emulator: 10.0.2.2:5000
   - iOS Simulator: localhost:5000
   - Physical Device: Your computer's IP
```

### Issue: ML Kit errors
```bash
# Solution: Check google_mlkit_face_detection version
flutter pub upgrade google_mlkit_face_detection
```

## 📦 Build for Release

### Android APK
```bash
flutter build apk --release
# Output: build/app/outputs/flutter-apk/app-release.apk
```

### Android App Bundle (for Play Store)
```bash
flutter build appbundle --release
# Output: build/app/outputs/bundle/release/app-release.aab
```

### iOS (requires Mac + Xcode)
```bash
flutter build ios --release
# Then open in Xcode and archive
```

## 🔒 Security Checklist

Before deploying:
- [ ] Update Firebase security rules
- [ ] Never commit `google-services.json` (add to .gitignore)
- [ ] Never commit API keys
- [ ] Use HTTPS in production
- [ ] Implement proper authentication
- [ ] Validate all user inputs
- [ ] Use secure storage for sensitive data

## 📞 Need Help?

Common commands:
```bash
# Check Flutter installation
flutter doctor

# Clean build
flutter clean

# Update dependencies
flutter pub upgrade

# Check for outdated packages
flutter pub outdated

# Analyze code
flutter analyze

# Run tests
flutter test
```

