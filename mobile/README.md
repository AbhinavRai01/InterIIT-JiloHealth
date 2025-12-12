# Jilo Health - Mobile App

Flutter mobile application with Firebase authentication.

## Setup Instructions

1. **Install Flutter dependencies:**
   ```bash
   flutter pub get
   ```

2. **Firebase Configuration:**
   - Create a Firebase project at https://console.firebase.google.com/
   - Add Android/iOS apps to your Firebase project
   - Download `google-services.json` (Android) and `GoogleService-Info.plist` (iOS)
   - Place them in the appropriate directories:
     - Android: `android/app/google-services.json`
     - iOS: `ios/Runner/GoogleService-Info.plist`
   - Enable Email/Password authentication in Firebase Console

3. **Run the app:**
   ```bash
   flutter run
   ```

## Features

- Login/Signup with Firebase Authentication
- Email/Password authentication
- Modern Material Design 3 UI
- State management with Provider


