# QuickCheck - Quick Start Guide

## 🚀 Get Up and Running in 5 Minutes

### Step 1: Setup Backend Server (2 minutes)

```bash
# Navigate to server folder
cd server

# Windows users - run this:
setup.bat

# Mac/Linux users - run this:
chmod +x setup.sh
./setup.sh
```

This will:
- ✅ Create Python virtual environment
- ✅ Install all dependencies
- ✅ Create .env file with Groq API key
- ✅ Everything ready to run!

Start the server:
```bash
# Windows
venv\Scripts\activate
python app.py

# Mac/Linux
source venv/bin/activate
python app.py
```

### Step 2: Setup Mobile App (3 minutes)

```bash
# Navigate to mobile folder
cd mobile

# Run setup script
# Windows:
setup.bat

# Mac/Linux:
chmod +x setup.sh
./setup.sh
```

**Important:** You need to setup Firebase:
1. Go to [Firebase Console](https://console.firebase.google.com/)
2. Create project
3. Add Android app
4. Download `google-services.json`
5. Place in `mobile/android/app/`

Then run the app:
```bash
flutter run
```

## ✅ Verify Everything Works

### 1. Test Flask Server
Open browser: `http://localhost:5000/`

You should see:
```json
{
  "status": "success",
  "message": "Jilo Health Flask Server is running"
}
```

### 2. Test Mobile App
- Launch app
- Login with email/password
- Navigate to "Start a Diagnosis"
- Camera should open for capture

## 🔑 Important Files

**Server:**
- `server/.env` - API keys (create this from .env.example)
- `server/app.py` - Main Flask application
- `server/requirements.txt` - Python dependencies

**Mobile:**
- `mobile/android/app/google-services.json` - Firebase config (download from Firebase)
- `mobile/lib/services/api_service.dart` - API configuration
- `mobile/pubspec.yaml` - Flutter dependencies

## 🎯 Default Configuration

The setup scripts create `.env` with working defaults:
- ✅ Groq API Key is pre-configured
- ✅ Flask runs on port 5000
- ✅ Debug mode enabled for development

You can use it immediately without changing anything!

## 🐛 Something Not Working?

### Backend Issues
```bash
cd server
venv\Scripts\activate  # or source venv/bin/activate
pip install -r requirements.txt
python app.py
```

### Flutter Issues
```bash
cd mobile
flutter clean
flutter pub get
flutter run
```

### Still stuck?
- Check `server/SETUP.md` for detailed backend setup
- Check `mobile/SETUP.md` for detailed mobile setup
- Check `README.md` for full documentation

## 📱 For Physical Device Testing

1. Find your computer's IP address:
   ```bash
   # Windows
   ipconfig
   
   # Mac/Linux
   ifconfig
   ```

2. Update API URLs in `mobile/lib/services/api_service.dart`:
   ```dart
   static const String flaskServerUrl = 'http://YOUR_IP:5000';
   ```

3. Make sure Flask server allows external connections (it does by default)

4. Run Flutter app on your physical device

## 🎉 You're Ready!

After following these steps, you should have:
- ✅ Flask server running on port 5000
- ✅ Flutter app running on emulator/device
- ✅ AI diagnosis working
- ✅ Medical chat working
- ✅ Multi-language support active

**Start using QuickCheck for instant health diagnostics!**

---

**Need more details?** Check the full documentation in `README.md`

