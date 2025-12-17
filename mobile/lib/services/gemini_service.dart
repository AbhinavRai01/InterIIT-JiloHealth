import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

class GeminiService {
  // Flask server URL with Groq integration
  static const String _flaskServerUrl = 'https://2m423gdw-5000.inc1.devtunnels.ms';
  
  GeminiService();
  
  /// Send a message with user context to Groq AI via Flask server
  Future<String> sendMessage({
    required String message,
    required Map<String, dynamic> userContext,
    String languageCode = 'en',
  }) async {
    try {
      // Build context prompt with user information
      final contextPrompt = _buildContextPrompt(userContext);
      
      // Determine response language
      final responseLanguage = languageCode == 'hi' ? 'Hindi' : 'English';
      final languageInstruction = languageCode == 'hi' 
          ? 'IMPORTANT: Respond entirely in Hindi (हिंदी). Use Devanagari script for all text.'
          : 'IMPORTANT: Respond in English.';
      
      // Combine context with user message
      final fullMessage = '''$contextPrompt

User Question: $message

Please provide a helpful, empathetic, and medically accurate response in $responseLanguage.

$languageInstruction

IMPORTANT REQUIREMENTS:
1. Keep your response under 150 words
2. Use markdown formatting:
   - Use **text** for bold (e.g., **important terms**)
   - Use ## for headers (e.g., ## Main Points)
   - Use - for bullet points
   - Use *text* for italic emphasis
3. Structure your response clearly with headers and formatting
4. If the question requires urgent medical attention, advise the user to seek immediate professional help.''';
      
      debugPrint('Sending to Groq AI: ${message.substring(0, message.length > 50 ? 50 : message.length)}...');
      
      // Send POST request to Flask server with language
      final response = await http.post(
        Uri.parse('$_flaskServerUrl/api/chat'),
        headers: {
          'Content-Type': 'application/json',
        },
        body: jsonEncode({
          'message': fullMessage,
          'language': languageCode,  // Send language preference
        }),
      ).timeout(const Duration(seconds: 30));
      
      debugPrint('Groq AI response status: ${response.statusCode}');
      
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final aiResponse = data['response'] as String?;
        
        if (aiResponse != null && aiResponse.isNotEmpty) {
          debugPrint('Response received from Groq AI');
          return aiResponse;
        } else {
          return 'I apologize, but I couldn\'t generate a response. Please try again.';
        }
      } else {
        debugPrint('Error: ${response.statusCode} - ${response.body}');
        return 'I encountered an error. Please try again.';
      }
    } catch (e) {
      debugPrint('Error sending message to Groq AI: $e');
      return 'I encountered an error. Please check your internet connection and try again.';
    }
  }
  
  /// Build context prompt from user data
  String _buildContextPrompt(Map<String, dynamic> userContext) {
    final age = userContext['age'];
    final weight = userContext['weight'];
    final height = userContext['height'];
    final biologicalSex = userContext['biologicalSex'];
    final medicalConditions = userContext['medicalConditions'] as Map<String, dynamic>?;
    
    String context = '''You are a medical consultant AI assistant. You are helping a patient with the following profile:

Patient Information:''';
    
    if (age != null) context += '\n- Age: $age years old';
    if (biologicalSex != null) context += '\n- Biological Sex: $biologicalSex';
    if (weight != null) context += '\n- Weight: $weight kg';
    if (height != null) context += '\n- Height: $height cm';
    
    if (medicalConditions != null && medicalConditions.isNotEmpty) {
      final activeConditions = medicalConditions.entries
          .where((entry) => entry.value == true)
          .map((entry) => entry.key)
          .toList();
      
      if (activeConditions.isNotEmpty) {
        context += '\n- Medical Conditions: ${activeConditions.join(', ')}';
      }
    }
    
    context += '''\n
Important Guidelines:
1. Provide evidence-based medical information
2. Be empathetic and supportive
3. Never make definitive diagnoses
4. Recommend seeing a healthcare professional for serious concerns
5. Explain medical concepts in simple, understandable language
6. Consider the patient's profile when giving advice''';
    
    return context;
  }
}

