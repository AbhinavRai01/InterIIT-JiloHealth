# Quick Fix for Google Sign-In Error 10

Since you've already added the SHA-1 fingerprint, try these steps in order:

## Step 1: Verify Firebase Console Settings

1. **Go to Firebase Console:** https://console.firebase.google.com/
2. **Select your project:** `jilohealth-e068c`
3. **Go to:** Authentication → Sign-in method
4. **Click on Google:**
   - Ensure it's **Enabled** (toggle should be ON)
   - **Support email** should be set
   - **Project support email** should be set
   - Click **Save**

## Step 2: Check Package Name Match

Your app uses: `com.example.jilo_health`

**In Firebase Console:**
1. Project Settings → Your apps → Android app
2. Verify the **Package name** is exactly: `com.example.jilo_health`
3. If different, you need to either:
   - Update Firebase to match your app, OR
   - Update your app to match Firebase

## Step 3: Wait and Rebuild

After adding SHA-1, Firebase can take 5-15 minutes to propagate changes:

1. **Wait 10-15 minutes** after adding SHA-1
2. **Uninstall the app** from your device/emulator completely
3. **Clean and rebuild:**
   ```bash
   cd mobile
   flutter clean
   flutter pub get
   flutter run
   ```

## Step 4: Check Google Cloud Console

1. **Go to:** https://console.cloud.google.com/
2. **Select project:** `jilohealth-e068c`
3. **APIs & Services** → **Credentials**
4. **Look for:** OAuth 2.0 Client IDs
5. **Verify:** There should be an Android client with:
   - Package name: `com.example.jilo_health`
   - SHA-1: Your fingerprint

If the OAuth client doesn't exist or is incorrect:
- Firebase should create it automatically (wait 10-15 min)
- Or manually create it in Google Cloud Console

## Step 5: Alternative - Use Web Client ID

If still not working, try using the Web client ID:

1. **Firebase Console** → **Project Settings** → **General**
2. **Scroll down** to "Your apps"
3. **Find your Web app** (or create one)
4. **Copy the Web API key**

Then update the code to use the web client ID (I can help with this if needed).

## Most Common Issue

**Error 10 usually means:**
- OAuth client not created yet (wait 10-15 min after adding SHA-1)
- Package name mismatch
- Google Sign-In not properly enabled in Firebase

Try waiting 15 minutes, then uninstall and reinstall the app.


