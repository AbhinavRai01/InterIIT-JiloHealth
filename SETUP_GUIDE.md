# QuickCheck - Setup Guide

## 📋 Quick Start

### 1. Clone the Repository
```bash
git clone <your-repo-url>
cd JiloHealth
```

### 2. Setup Backend (Flask Server)

```bash
# Navigate to server directory
cd server

# Create virtual environment
python -m venv venv

# Activate virtual environment
# Windows:
venv\Scripts\activate
# macOS/Linux:
source venv/bin/activate

# Install dependencies
pip install -r requirements.txt

# Setup environment variables
cp .env.example .env
# Edit .env and add your GROQ_API_KEY

# Run the server
python app.py
```

Server will start on `http://localhost:5000`

### 3. Setup Mobile App (Flutter)

```bash
# Navigate to mobile directory
cd mobile

# Install Flutter dependencies
flutter pub get

# Setup Firebase (see Firebase Setup section below)

# Run the app
flutter run
```

## 🔥 Firebase Setup

### 1. Create Firebase Project
1. Go to [Firebase Console](https://console.firebase.google.com/)
2. Click "Add Project"
3. Follow the setup wizard

### 2. Add Android App
1. In Firebase Console, click "Add app" → Android
2. Register app with package name: `com.example.jilo_health`
3. Download `google-services.json`
4. Place it in `mobile/android/app/`

### 3. Add iOS App (if deploying to iOS)
1. In Firebase Console, click "Add app" → iOS
2. Register app with bundle ID from Xcode
3. Download `GoogleService-Info.plist`
4. Place it in `mobile/ios/Runner/`

### 4. Enable Authentication
1. Go to Authentication → Sign-in method
2. Enable "Email/Password"
3. Enable "Google" (optional)

## 🔑 Environment Variables

### Backend (.env in server/)

Create `server/.env` file:
```env
GROQ_API_KEY=gsk_your_actual_groq_api_key_here
FLASK_ENV=development
FLASK_DEBUG=True
SECRET_KEY=your-random-secret-key
PORT=5000
```

**Get Groq API Key:**
1. Go to [console.groq.com](https://console.groq.com/)
2. Sign up/Login
3. Navigate to API Keys
4. Create new API key
5. Copy and paste into `.env`

### Frontend (Mobile App)

The mobile app currently has hardcoded API URLs in:
- `mobile/lib/services/api_service.dart`

Update these lines:
```dart
static const String baseUrl = 'http://10.0.2.2:3000/api';  // Your backend
static const String flaskServerUrl = 'http://10.0.2.2:5000';  // Flask server
```

**Note:** 
- `10.0.2.2` = localhost for Android emulator
- `localhost` = for iOS simulator
- Use actual IP/domain for physical devices

## 🧪 Testing the Setup

### 1. Test Flask Server
```bash
# In server directory with venv activated
python app.py
```

You should see:
```
🚀 Connecting to Groq Cloud API...
✅ Connected to Llama 3 (Cloud API)!
* Running on http://0.0.0.0:5000
```

Test the health endpoint:
```bash
curl http://localhost:5000/
```

### 2. Test Mobile App
```bash
# In mobile directory
flutter run
```

The app should:
1. Start successfully
2. Show login screen
3. Allow Firebase authentication
4. Navigate to home screen after login

## 🐛 Common Issues

### Issue: "Module not found" errors in Flask
```bash
# Solution: Ensure virtual environment is activated
cd server
source venv/bin/activate  # or venv\Scripts\activate on Windows
pip install -r requirements.txt
```

### Issue: "google-services.json not found"
```
Solution: 
1. Download from Firebase Console
2. Place in mobile/android/app/
3. Rebuild: flutter clean && flutter run
```

### Issue: "GROQ_API_KEY not set"
```
Solution:
1. Create server/.env file
2. Add: GROQ_API_KEY=your_actual_key
3. Restart Flask server
```

### Issue: "Connection refused" when calling API
```
Solution:
- Android Emulator: Use 10.0.2.2:5000
- iOS Simulator: Use localhost:5000
- Physical Device: Use computer's IP (e.g., 192.168.1.100:5000)
```

### Issue: MediaPipe errors
```bash
# Solution: Use specific compatible versions
pip uninstall mediapipe numpy
pip install mediapipe==0.10.11 numpy==1.24.4
```

## 📱 Running on Physical Device

### Android
1. Enable USB Debugging on your phone
2. Connect via USB
3. Run: `flutter run`
4. Update API URLs to use your computer's IP address

### iOS
1. Open `ios/Runner.xcworkspace` in Xcode
2. Select your device
3. Configure signing & certificates
4. Run from Xcode or `flutter run`

## 🚀 Production Deployment

### Backend (Flask)
```bash
# Use production WSGI server
pip install gunicorn

# Run with Gunicorn
gunicorn -w 4 -b 0.0.0.0:5000 app:app
```

Deploy to:
- Heroku
- AWS EC2
- Google Cloud Run
- DigitalOcean

### Mobile App
```bash
# Build APK (Android)
flutter build apk --release

# Build App Bundle (Android - for Play Store)
flutter build appbundle --release

# Build iOS (requires Mac + Xcode)
flutter build ios --release
```

## 📦 Dependencies

### Backend
- Flask 3.0.0
- flask-cors 4.0.0
- mediapipe 0.10.11
- opencv-python-headless 4.10.0
- numpy 1.24.4
- langchain 0.1.5
- langchain-groq 0.0.1

### Mobile
- Flutter SDK >=3.0.0
- firebase_core
- firebase_auth
- camera
- google_mlkit_face_detection
- easy_localization
- flutter_markdown
- http
- provider

## 🔒 Security Checklist

- [ ] Never commit `.env` files
- [ ] Never commit API keys
- [ ] Never commit `google-services.json` (add to .gitignore)
- [ ] Use environment variables for all secrets
- [ ] Enable Firebase security rules
- [ ] Use HTTPS in production
- [ ] Implement rate limiting on Flask endpoints
- [ ] Validate all user inputs
- [ ] Sanitize file uploads

## 📞 Need Help?

1. Check this guide thoroughly
2. Review the main README.md
3. Check error messages carefully
4. Ensure all prerequisites are installed
5. Verify all configuration files are in place

---

**Happy Coding! 🎉**

