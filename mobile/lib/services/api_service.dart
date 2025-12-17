import 'package:http/http.dart' as http;
import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter/foundation.dart';

class ApiService {
  // Update this with your server URL
  // For local development: 'http://10.0.2.2:3000' (Android emulator)
  // For local development: 'http://localhost:3000' (iOS simulator)
  // For production: your actual server URL
  static const String baseUrl = 'https://2m423gdw-3000.inc1.devtunnels.ms/api';
  
  // Flask server URL for feature extraction
  static const String flaskServerUrl = 'https://2m423gdw-5000.inc1.devtunnels.ms';
  
  // BioMistral LLM URL for diagnosis
  static const String bioMistralUrl = 'https://delta-praticle-jilo-health-biomistral.hf.space';

  // Create or get user after authentication
  static Future<Map<String, dynamic>?> createOrGetUser({
    required String email,
    required String firebaseUid,
  }) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/users'),
        headers: {
          'Content-Type': 'application/json',
        },
        body: jsonEncode({
          'email': email,
          'firebaseUid': firebaseUid,
        }),
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        final data = jsonDecode(response.body);
        if (data['success'] == true) {
          return data['user'] as Map<String, dynamic>;
        }
      }

      debugPrint('Failed to create/get user: ${response.statusCode} - ${response.body}');
      return null;
    } catch (e) {
      debugPrint('Error creating/getting user: $e');
      return null;
    }
  }

  // Get user by email or firebaseUid
  static Future<Map<String, dynamic>?> getUser({
    String? email,
    String? firebaseUid,
  }) async {
    try {
      final queryParams = <String, String>{};
      if (email != null) queryParams['email'] = email;
      if (firebaseUid != null) queryParams['firebaseUid'] = firebaseUid;

      final uri = Uri.parse('$baseUrl/users').replace(queryParameters: queryParams);
      final response = await http.get(uri);

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['success'] == true) {
          return data['user'] as Map<String, dynamic>;
        }
      }

      debugPrint('Failed to get user: ${response.statusCode} - ${response.body}');
      return null;
    } catch (e) {
      debugPrint('Error getting user: $e');
      return null;
    }
  }

  // Update user profile
  static Future<Map<String, dynamic>?> updateUserProfile({
    required String firebaseUid,
    int? age,
    double? weight,
    double? height,
    String? biologicalSex,
    Map<String, bool>? medicalConditions,
  }) async {
    try {
      final body = <String, dynamic>{};
      if (age != null) body['age'] = age;
      if (weight != null) body['weight'] = weight;
      if (height != null) body['height'] = height;
      if (biologicalSex != null) body['biologicalSex'] = biologicalSex;
      if (medicalConditions != null) body['medicalConditions'] = medicalConditions;

      final response = await http.put(
        Uri.parse('$baseUrl/users/$firebaseUid'),
        headers: {
          'Content-Type': 'application/json',
        },
        body: jsonEncode(body),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['success'] == true) {
          return data['user'] as Map<String, dynamic>;
        }
      }

      debugPrint('Failed to update user profile: ${response.statusCode} - ${response.body}');
      return null;
    } catch (e) {
      debugPrint('Error updating user profile: $e');
      return null;
    }
  }

  // Check server health
  static Future<bool> checkHealth() async {
    try {
      final response = await http.get(Uri.parse('$baseUrl/../health'));
      return response.statusCode == 200;
    } catch (e) {
      debugPrint('Health check failed: $e');
      return false;
    }
  }

  // Create a new diet
  static Future<Map<String, dynamic>?> createDiet({
    required String firebaseUid,
    required Map<String, dynamic> preferences,
  }) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/diets'),
        headers: {
          'Content-Type': 'application/json',
        },
        body: jsonEncode({
          'firebaseUid': firebaseUid,
          'preferences': preferences,
        }),
      );

      if (response.statusCode == 201) {
        final data = jsonDecode(response.body);
        if (data['success'] == true) {
          return data['diet'] as Map<String, dynamic>;
        }
      }

      debugPrint('Failed to create diet: ${response.statusCode} - ${response.body}');
      return null;
    } catch (e) {
      debugPrint('Error creating diet: $e');
      return null;
    }
  }

  // Get all diets for a user
  static Future<List<Map<String, dynamic>>> getUserDiets({
    required String firebaseUid,
  }) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/diets/user/$firebaseUid'),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['success'] == true) {
          final diets = data['diets'] as List;
          return diets.cast<Map<String, dynamic>>();
        }
      }

      debugPrint('Failed to get diets: ${response.statusCode} - ${response.body}');
      return [];
    } catch (e) {
      debugPrint('Error getting diets: $e');
      return [];
    }
  }

  // Delete a diet
  static Future<bool> deleteDiet({
    required String dietId,
  }) async {
    try {
      final response = await http.delete(
        Uri.parse('$baseUrl/diets/$dietId'),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return data['success'] == true;
      }

      debugPrint('Failed to delete diet: ${response.statusCode} - ${response.body}');
      return false;
    } catch (e) {
      debugPrint('Error deleting diet: $e');
      return false;
    }
  }

  // Detect diseases from captured images using Flask server
  static Future<Map<String, dynamic>?> detectDiseases({
    required Uint8List faceImage,
    required Uint8List eyesImage,
    required Uint8List teethImage,
    required Uint8List tongueImage,
  }) async {
    try {
      // Create multipart request
      final request = http.MultipartRequest(
        'POST',
        Uri.parse('$flaskServerUrl/api/detect'),
      );

      // Add images as files (matching Flask server's expected field names)
      request.files.add(
        http.MultipartFile.fromBytes(
          'face_image',
          faceImage,
          filename: 'face.jpg',
        ),
      );
      request.files.add(
        http.MultipartFile.fromBytes(
          'eyes_image',
          eyesImage,
          filename: 'eyes.jpg',
        ),
      );
      request.files.add(
        http.MultipartFile.fromBytes(
          'teeth_image',
          teethImage,
          filename: 'teeth.jpg',
        ),
      );
      request.files.add(
        http.MultipartFile.fromBytes(
          'tongue_image',
          tongueImage,
          filename: 'tongue.jpg',
        ),
      );

      debugPrint('Sending disease detection request to Flask server...');
      
      // Send request
      final streamedResponse = await request.send();
      final response = await http.Response.fromStream(streamedResponse);

      debugPrint('Response status: ${response.statusCode}');

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        
        if (data['status'] == 'success') {
          debugPrint('Disease detection successful!');
          
          // Parse extracted features
          final Map<String, Uint8List> extractedImages = {};
          if (data['extracted_features'] != null) {
            final features = data['extracted_features'] as Map<String, dynamic>;
            
            if (features['face'] != null) {
              extractedImages['face'] = base64Decode(features['face']);
            }
            if (features['left_eye'] != null) {
              extractedImages['left_eye'] = base64Decode(features['left_eye']);
            }
            if (features['right_eye'] != null) {
              extractedImages['right_eye'] = base64Decode(features['right_eye']);
            }
            if (features['teeth_gum'] != null) {
              extractedImages['teeth_gum'] = base64Decode(features['teeth_gum']);
            }
            if (features['tongue'] != null) {
              extractedImages['tongue'] = base64Decode(features['tongue']);
            }
          }
          
          // Return both extracted images and health analysis
          return {
            'extracted_images': extractedImages,
            'health_analysis': data['health_analysis'],
          };
        }
      }

      debugPrint('Disease detection failed: ${response.statusCode} - ${response.body}');
      return null;
    } catch (e) {
      debugPrint('Error detecting diseases: $e');
      return null;
    }
  }

  // Get detailed diagnosis from Groq Llama 3 via Flask server
  static Future<String?> getDiagnosis({
    required Map<String, dynamic> healthAnalysis,
    required Map<String, dynamic> userData,
    String? symptoms,
    String languageCode = 'en',
  }) async {
    try {
      debugPrint('Sending data to Groq AI for diagnosis...');
      
      // Format health analysis - send full analysis results
      final mlProbabilities = {
        'anemia': healthAnalysis['anemia'],
        'jaundice': healthAnalysis['jaundice'],
        'dental_health': healthAnalysis['dental_health'],
        'tongue_health': healthAnalysis['tongue_health'],
        'conjunctivitis': healthAnalysis['conjunctivitis'],
        'chikungunya': healthAnalysis['chikungunya'],
      };
      
      // Format patient data
      final patientData = {
        'age': userData['age'] ?? 'Unknown',
        'sex': userData['biologicalSex'] ?? 'Unknown',
        'height': userData['height'] ?? 'Unknown',
        'weight': userData['weight'] ?? 'Unknown',
        'history': _formatMedicalHistory(userData['medicalConditions']),
        'symptoms': symptoms ?? 'Visual health screening performed',
      };
      
      // Create request body with language
      final requestBody = {
        'patient_data': patientData,
        'ml_probabilities': mlProbabilities,
        'language': languageCode,  // Send language preference
      };
      
      debugPrint('Request body: $requestBody');
      
      // Send POST request to Flask server with Groq
      final response = await http.post(
        Uri.parse('$flaskServerUrl/api/diagnose'),
        headers: {
          'Content-Type': 'application/json',
        },
        body: jsonEncode(requestBody),
      ).timeout(const Duration(seconds: 30)); // 30 second timeout (Groq is fast!)
      
      debugPrint('Groq AI response status: ${response.statusCode}');
      
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final diagnosis = data['diagnosis'] as String?;
        
        if (diagnosis != null && diagnosis.isNotEmpty) {
          debugPrint('Diagnosis received successfully from Groq AI');
          return diagnosis;
        }
      }
      
      debugPrint('Failed to get diagnosis: ${response.statusCode} - ${response.body}');
      return null;
    } catch (e) {
      debugPrint('Error getting diagnosis from Groq AI: $e');
      return null;
    }
  }
  
  // Helper: Format medical history
  static String _formatMedicalHistory(Map<String, dynamic>? conditions) {
    if (conditions == null || conditions.isEmpty) {
      return 'None reported';
    }
    
    final activeConditions = conditions.entries
        .where((e) => e.value == true)
        .map((e) => e.key)
        .toList();
    
    if (activeConditions.isEmpty) {
      return 'None reported';
    }
    
    return activeConditions.join(', ');
  }
}

