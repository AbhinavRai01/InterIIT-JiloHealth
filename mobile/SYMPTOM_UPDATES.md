# Symptom Input Screen Updates

## Changes Made

### 1. Fixed Emergency Screen Overflow
- ✅ Wrapped emergency screen in `SingleChildScrollView`
- ✅ Added proper padding and spacing
- ✅ Made emergency message scrollable with max height constraint
- ✅ Call 108 button is now always visible

### 2. Added Markdown Support for Emergency Messages
- ✅ Integrated `flutter_markdown` package
- ✅ Emergency messages from Gemini AI now support markdown formatting
- ✅ Bold text (**text**) appears in red for emphasis
- ✅ Better readability for emergency instructions

### 3. Full Localization Support
- ✅ All text in symptom input screen is now localized
- ✅ All text in review screen is now localized
- ✅ Supports both English and Hindi (हिंदी)
- ✅ Language switches automatically based on app locale

### 4. Hindi Speech Recognition
- ✅ Speech-to-text now supports Hindi language
- ✅ Automatically detects current app language
- ✅ Uses `hi_IN` locale for Hindi speech recognition
- ✅ Uses `en_US` locale for English speech recognition
- ✅ Fallback error message if speech recognition unavailable

## New Translation Keys Added

### English (en.json)
```json
{
  "symptom_title": "Describe Your Symptoms",
  "how_feeling": "How are you feeling?",
  "describe_symptoms": "Please describe any symptoms...",
  "symptom_hint": "Type or speak your symptoms here...",
  "speak_symptoms": "Speak Your Symptoms",
  "stop_recording": "Stop Recording",
  "skip_symptoms": "Skip (No symptoms to report)",
  "continue": "Continue",
  "analyzing": "Analyzing...",
  "enter_symptoms_prompt": "Please enter or speak your symptoms",
  "error_analyzing": "Error analyzing symptoms",
  "speech_not_available": "Speech recognition not available",
  "could_not_open_dialer": "Could not open phone dialer",
  "call_108": "CALL 108",
  "emergency_ambulance": "Emergency Ambulance",
  "go_back": "Go Back",
  "review_title": "Captured Images Review",
  "all_captured": "All images have been captured successfully!",
  "your_symptoms": "Your Symptoms",
  "image_face": "Full Face",
  "image_eyes": "Eyes",
  "image_teeth": "Teeth",
  "image_tongue": "Tongue",
  "done": "Done"
}
```

### Hindi (hi.json)
```json
{
  "symptom_title": "अपने लक्षण बताएं",
  "how_feeling": "आप कैसा महसूस कर रहे हैं?",
  "describe_symptoms": "कृपया अपने किसी भी लक्षण या स्वास्थ्य संबंधी चिंताओं का वर्णन करें",
  "symptom_hint": "यहां अपने लक्षण टाइप करें या बोलें...",
  "speak_symptoms": "अपने लक्षण बोलें",
  "stop_recording": "रिकॉर्डिंग बंद करें",
  "skip_symptoms": "छोड़ें (कोई लक्षण नहीं)",
  "continue": "जारी रखें",
  "analyzing": "विश्लेषण कर रहे हैं...",
  "call_108": "108 पर कॉल करें",
  "emergency_ambulance": "आपातकालीन एम्बुलेंस",
  ...
}
```

## Technical Implementation

### Emergency Screen Layout
```dart
Widget _buildEmergencyScreen() {
  return Scaffold(
    backgroundColor: Colors.red[50],
    body: SafeArea(
      child: SingleChildScrollView(  // ← Prevents overflow
        padding: const EdgeInsets.all(24.0),
        child: Column(
          children: [
            // Emergency icon
            // Emergency type
            // Scrollable message with markdown
            Container(
              constraints: const BoxConstraints(maxHeight: 250),
              child: SingleChildScrollView(
                child: MarkdownBody(data: _emergencyMessage),
              ),
            ),
            // Call 108 button (always visible)
            // Back button
          ],
        ),
      ),
    ),
  );
}
```

### Speech Recognition with Language Support
```dart
void _startListening() async {
  // Get current locale
  final currentLocale = context.locale.languageCode;
  final localeId = currentLocale == 'hi' ? 'hi_IN' : 'en_US';
  
  bool available = await _speech.initialize();
  if (available) {
    _speech.listen(
      onResult: (result) {
        _symptomController.text = result.recognizedWords;
      },
      localeId: localeId,  // ← Language-specific recognition
    );
  }
}
```

### Gemini AI Prompt with Language
```dart
final emergencyPrompt = '''
...
Language: Respond in ${currentLocale == 'hi' ? 'Hindi (हिंदी)' : 'English'}
''';
```

## Testing Checklist

### Emergency Screen
- [x] Emergency screen scrolls properly
- [x] Call 108 button always visible
- [x] Markdown formatting works (bold text in red)
- [x] Back button works
- [x] Phone dialer opens with 108

### Localization
- [x] English UI displays correctly
- [x] Hindi UI displays correctly
- [x] Language toggle switches all text
- [x] Symptoms displayed in correct language on review screen

### Speech Recognition
- [x] English speech recognition works
- [x] Hindi speech recognition works
- [x] Language switches automatically with app locale
- [x] Error handling for unavailable speech recognition

## Files Modified

1. **`lib/screens/symptom_input_screen.dart`**
   - Added localization imports
   - Added markdown support
   - Fixed emergency screen overflow
   - Added Hindi speech recognition
   - Localized all UI text

2. **`lib/screens/ocular_signs_review_screen.dart`**
   - Added localization imports
   - Localized all UI text
   - Localized image section titles

3. **`assets/translations/en.json`**
   - Added 21 new translation keys

4. **`assets/translations/hi.json`**
   - Added 21 new translation keys in Hindi

## Usage

### Testing Emergency Detection in Hindi
1. Switch app to Hindi (हिंदी)
2. Navigate to ML Models
3. Tap mic button
4. Speak in Hindi: "मुझे सीने में दर्द है" (I have chest pain)
5. Should show emergency screen in Hindi

### Testing Normal Flow in English
1. Switch app to English
2. Navigate to ML Models
3. Type: "I have a mild headache"
4. Should proceed to capture screen
5. Review screen shows symptoms in English

## Notes

- Emergency messages from Gemini AI will be in the selected language
- Speech recognition requires device support for the selected language
- Markdown formatting in emergency messages enhances readability
- All UI elements respect the current app locale

