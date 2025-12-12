# Symptom Input & Emergency Detection Setup

## Overview

A new symptom input screen has been added before the ocular signs capture that:
1. Allows users to type or speak their symptoms
2. Uses Gemini AI to detect medical emergencies
3. Shows a big red "Call 108" button for emergencies
4. Saves symptoms and displays them on the review screen if not an emergency

## Installation

### 1. Install Flutter Packages

Run in the `mobile` directory:

```bash
flutter pub get
```

This will install the new packages:
- `speech_to_text` - For voice input
- `url_launcher` - For phone dialer

### 2. Android Setup

Permissions have been added to `AndroidManifest.xml`:
- `RECORD_AUDIO` - For microphone access
- `CALL_PHONE` - For emergency dialer
- Query intents for phone dialer

No additional Android setup needed.

### 3. iOS Setup (if targeting iOS)

Add to `ios/Podfile` if not already present:

```ruby
post_install do |installer|
  installer.pods_project.targets.each do |target|
    flutter_additional_ios_build_settings(target)
    
    target.build_configurations.each do |config|
      # Add microphone permissions
      config.build_settings['GCC_PREPROCESSOR_DEFINITIONS'] ||= [
        '$(inherited)',
        'PERMISSION_MICROPHONE=1',
      ]
    end
  end
end
```

Add to `ios/Runner/Info.plist`:

```xml
<key>NSMicrophoneUsageDescription</key>
<string>We need access to your microphone to record your symptoms</string>
<key>NSSpeechRecognitionUsageDescription</key>
<string>We need access to speech recognition to transcribe your symptoms</string>
```

## How It Works

### User Flow

1. **Symptom Input Screen** (New)
   - User taps "ML Models" on home screen
   - Symptom input screen appears
   - User can:
     - Type symptoms manually
     - Speak symptoms (mic button)
     - Skip if no symptoms

2. **Emergency Detection**
   - When user taps "Continue", Gemini AI analyzes symptoms
   - If emergency detected (heart attack, stroke, severe chest pain, etc.):
     - Shows red emergency screen
     - Displays emergency type and message
     - Shows big red "CALL 108" button
     - Tapping button opens phone dialer with 108
   - If not emergency:
     - Proceeds to ocular signs capture
     - Symptoms saved for later display

3. **Ocular Signs Capture**
   - Same as before (4-stage face capture)
   - User symptoms passed through

4. **Review Screen**
   - Shows user symptoms in a blue card at the top (if provided)
   - Shows all captured images below

### Emergency Detection Logic

The system uses Gemini AI to analyze symptoms with this prompt structure:

```
Analyze the following symptoms and determine if this is a MEDICAL EMERGENCY:
Symptoms: "[user input]"
User Context: age, medical conditions

Response format:
EMERGENCY|Type|Explanation  (if emergency)
NOT_EMERGENCY|Advice        (if not emergency)
```

**Triggers for Emergency:**
- Heart attack keywords (chest pain, arm pain, shortness of breath)
- Stroke keywords (facial drooping, arm weakness, speech difficulty)
- Severe bleeding
- Loss of consciousness
- Severe difficulty breathing
- Severe allergic reaction

## Testing

### Test Normal Symptoms

1. Open app → ML Models
2. Type: "I have a headache and feel tired"
3. Tap Continue
4. Should proceed to capture screen
5. Complete capture
6. Review screen should show symptoms at top

### Test Emergency Symptoms

1. Open app → ML Models
2. Type: "Severe chest pain radiating to left arm"
3. Tap Continue
4. Should show RED emergency screen
5. "CALL 108" button should be visible
6. Tap button → phone dialer opens with 108

### Test Voice Input

1. Open app → ML Models
2. Tap "Speak Your Symptoms" button
3. Grant microphone permission if prompted
4. Speak clearly: "I have fever and cough"
5. Text should appear in text field
6. Tap Continue to proceed

## Files Modified

1. **`lib/screens/symptom_input_screen.dart`** (NEW)
   - Main symptom input UI
   - Speech-to-text functionality
   - Emergency detection logic
   - Emergency UI with Call 108 button

2. **`lib/screens/ocular_signs_capture_screen.dart`**
   - Added `userSymptoms` parameter
   - Passes symptoms to review screen

3. **`lib/screens/ocular_signs_review_screen.dart`**
   - Added `userSymptoms` parameter
   - Displays symptoms in blue card

4. **`lib/screens/home_screen.dart`**
   - Updated to navigate to `SymptomInputScreen`

5. **`pubspec.yaml`**
   - Added `speech_to_text: ^6.6.0`
   - Added `url_launcher: ^6.2.2`

6. **`android/app/src/main/AndroidManifest.xml`**
   - Added microphone permission
   - Added phone call permission
   - Added phone dialer query intents

## Troubleshooting

### Microphone Not Working
- Check if RECORD_AUDIO permission is granted in app settings
- Restart the app after granting permission

### Phone Dialer Not Opening
- Check if CALL_PHONE permission is granted
- Ensure device has a phone app installed

### Emergency Not Detected
- Check Gemini API key in `gemini_service.dart`
- Check internet connection
- Try more explicit emergency keywords

### Speech Recognition Error
- Ensure device has Google Speech Services installed
- Check if language is set correctly (defaults to device language)
- Grant microphone permission

## Production Considerations

1. **Rate Limiting**: Add rate limits to prevent API abuse
2. **Offline Mode**: Cache common emergency keywords for offline detection
3. **Localization**: Add translations for emergency messages
4. **Logging**: Log emergency detections for audit trail
5. **Privacy**: Ensure HIPAA compliance if storing symptoms
6. **Testing**: Test with various languages and accents

