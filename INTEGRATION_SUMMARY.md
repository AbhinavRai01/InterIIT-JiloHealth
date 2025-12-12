# Integration Summary

This document summarizes the Node.js server and Flutter app integration for Jilo Health.

## What Was Created

### 1. Node.js Server (`server-nodejs/`)

- **Express server** with MongoDB integration
- **User model** with complete profile fields:
  - Email, Firebase UID
  - Age, Weight, Height
  - Biological Sex
  - Medical Conditions (Diabetes, Hypertension, Arthritis, COPD, Heart Disease, None)
  - Profile completion status

- **API Endpoints:**
  - `POST /api/users` - Create or get user (called after login/signup)
  - `GET /api/users` - Get user by email or firebaseUid
  - `PUT /api/users/:firebaseUid` - Update user profile
  - `GET /api/users/all` - Get all users (for testing)

### 2. Flutter Integration

#### New Services:
- **`api_service.dart`** - Handles all HTTP requests to Node.js server
- **`user_service.dart`** - Manages user data and profile state

#### Updated Services:
- **`auth_service.dart`** - Now syncs users with backend after authentication

#### New Screens:
- **`profile_form_screen.dart`** - Form to collect user profile information

#### Updated Files:
- **`main.dart`** - Added UserService provider and profile completion check
- **`pubspec.yaml`** - Added `http` package dependency

## How It Works

### Authentication Flow:

1. **User logs in/signs up** via Firebase Auth
2. **Auth state changes** → `authStateChanges()` listener fires
3. **User synced with backend** → `_syncUserWithBackend()` creates/gets user in MongoDB
4. **AuthWrapper checks profile** → Fetches user data from backend
5. **Navigation decision:**
   - If profile incomplete → Show `ProfileFormScreen`
   - If profile complete → Show `HomeScreen`
   - If not authenticated → Show `LoginScreen`

### Profile Form:

- Collects: Age, Weight, Height, Biological Sex, Medical Conditions
- Validates all fields before submission
- Handles "None" option for medical conditions (mutually exclusive)
- Updates user profile in MongoDB
- Automatically navigates to home after successful submission

## Setup Instructions

### 1. Node.js Server

```bash
cd server-nodejs
npm install
# Create .env file with MONGODB_URI
npm run dev
```

See `server-nodejs/SETUP.md` for detailed instructions.

### 2. Flutter App

1. **Install dependencies:**
   ```bash
   cd mobile
   flutter pub get
   ```

2. **Update API base URL** in `mobile/lib/services/api_service.dart`:
   - Android Emulator: `http://10.0.2.2:3000/api`
   - iOS Simulator: `http://localhost:3000/api`
   - Physical Device: `http://YOUR_COMPUTER_IP:3000/api`

3. **Run the app:**
   ```bash
   flutter run
   ```

## Important Notes

- **Authentication is preserved** - All Firebase Auth functionality remains intact
- **Backend sync is non-blocking** - Errors in backend sync don't break authentication
- **Profile check happens automatically** - No manual navigation needed
- **Form validation** - All fields are validated before submission
- **Medical conditions logic** - "None" and other conditions are mutually exclusive

## Testing

1. Start MongoDB
2. Start Node.js server (`npm run dev` in `server-nodejs/`)
3. Run Flutter app
4. Sign up or log in
5. Complete profile form (if new user)
6. Verify user appears in MongoDB

## Troubleshooting

- **"Connection refused"** - Check if Node.js server is running and API URL is correct
- **"User not found"** - Backend sync might have failed, check server logs
- **Profile form not showing** - Check if `userService.isProfileComplete` is working correctly
- **MongoDB connection error** - Verify MongoDB is running and connection string is correct

