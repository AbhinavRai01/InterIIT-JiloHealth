import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:provider/provider.dart';
import 'package:flutter_markdown/flutter_markdown.dart';
import '../services/api_service.dart';
import '../services/user_service.dart';

class OcularSignsReviewScreen extends StatefulWidget {
  final Uint8List? fullFaceImage;
  final Uint8List? eyesImage;
  final Uint8List? teethImage;
  final Uint8List? tongueImage;
  final String? userSymptoms;

  const OcularSignsReviewScreen({
    super.key,
    required this.fullFaceImage,
    required this.eyesImage,
    required this.teethImage,
    required this.tongueImage,
    this.userSymptoms,
  });

  @override
  State<OcularSignsReviewScreen> createState() => _OcularSignsReviewScreenState();
}

class _OcularSignsReviewScreenState extends State<OcularSignsReviewScreen> {
  bool _isAnalyzing = false;
  bool _hasAnalyzed = false;
  bool _isGeneratingDiagnosis = false;
  bool _hasDiagnosis = false;
  Map<String, Uint8List>? _extractedImages;
  Map<String, dynamic>? _healthAnalysis;
  String? _finalDiagnosis;
  String? _errorMessage;

  Future<void> _analyzeHealth() async {
    if (widget.fullFaceImage == null || 
        widget.eyesImage == null || 
        widget.teethImage == null || 
        widget.tongueImage == null) {
      setState(() {
        _errorMessage = 'Missing required images';
      });
      return;
    }

    setState(() {
      _isAnalyzing = true;
      _errorMessage = null;
    });

    try {
      final result = await ApiService.detectDiseases(
        faceImage: widget.fullFaceImage!,
        eyesImage: widget.eyesImage!,
        teethImage: widget.teethImage!,
        tongueImage: widget.tongueImage!,
      );

      if (result != null) {
        setState(() {
          _extractedImages = result['extracted_images'] as Map<String, Uint8List>?;
          _healthAnalysis = result['health_analysis'] as Map<String, dynamic>?;
          _hasAnalyzed = true;
          _isAnalyzing = false;
        });
        
        // Automatically generate detailed diagnosis
        _generateDiagnosis();
      } else {
        setState(() {
          _errorMessage = 'Failed to analyze health. Please try again.';
          _isAnalyzing = false;
        });
      }
    } catch (e) {
      setState(() {
        _errorMessage = 'Error: $e';
        _isAnalyzing = false;
      });
    }
  }
  
  Future<void> _generateDiagnosis() async {
    if (_healthAnalysis == null) return;
    
    setState(() {
      _isGeneratingDiagnosis = true;
      _errorMessage = null;
    });
    
    try {
      // Get user data from UserService
      final userService = Provider.of<UserService>(context, listen: false);
      final userData = userService.userData ?? {};
      
      // Get diagnosis from Groq AI with language support
      final currentLocale = context.locale;
      final diagnosis = await ApiService.getDiagnosis(
        healthAnalysis: _healthAnalysis!,
        userData: userData,
        symptoms: widget.userSymptoms,
        languageCode: currentLocale.languageCode,
      );
      
      if (diagnosis != null && diagnosis.isNotEmpty) {
        setState(() {
          _finalDiagnosis = diagnosis;
          _hasDiagnosis = true;
          _isGeneratingDiagnosis = false;
        });
      } else {
        setState(() {
          _errorMessage = 'Could not generate detailed diagnosis. Showing analysis results only.';
          _isGeneratingDiagnosis = false;
        });
      }
    } catch (e) {
      setState(() {
        _errorMessage = 'Error generating diagnosis: $e';
        _isGeneratingDiagnosis = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.white,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black87),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'review_title'.tr(),
          style: const TextStyle(
            color: Colors.black87,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  children: [
                    Icon(
                      _hasAnalyzed ? Icons.check_circle : Icons.photo_camera,
                      size: 48,
                      color: _hasAnalyzed ? Colors.green[600] : Colors.blue[600],
                    ),
                    const SizedBox(height: 12),
                    Text(
                      _hasAnalyzed ? 'health_analysis_complete'.tr() : 'all_captured'.tr(),
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        color: Colors.black87,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              
              // Health Analysis Results
              if (_hasAnalyzed && _healthAnalysis != null) ...[
                _buildHealthScoreCard(),
                const SizedBox(height: 16),
                
                // AI Diagnosis Section
                if (_isGeneratingDiagnosis || _hasDiagnosis) ...[
                  _buildDiagnosisCard(),
                  const SizedBox(height: 16),
                ],
                
                // Detailed Conditions
                Text(
                  'detailed_analysis'.tr(),
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.grey[800],
                  ),
                ),
                const SizedBox(height: 12),
                _buildConditionCard('Anemia Risk', _healthAnalysis!['anemia'], Icons.water_drop),
                const SizedBox(height: 12),
                _buildConditionCard('Jaundice Risk', _healthAnalysis!['jaundice'], Icons.visibility),
                const SizedBox(height: 12),
                _buildConditionCard('Dental Health', _healthAnalysis!['dental_health'], Icons.emoji_emotions),
                const SizedBox(height: 12),
                _buildConditionCard('Tongue Health', _healthAnalysis!['tongue_health'], Icons.report),
                const SizedBox(height: 12),
                _buildConditionCard('Conjunctivitis Risk', _healthAnalysis!['conjunctivitis'], Icons.remove_red_eye),
                const SizedBox(height: 12),
                _buildConditionCard('Chikungunya Risk', _healthAnalysis!['chikungunya'], Icons.bug_report),
                const SizedBox(height: 24),
              ],
              
              // User Symptoms (if provided)
              if (widget.userSymptoms != null && widget.userSymptoms!.isNotEmpty) ...[
                Card(
                  elevation: 2,
                  color: Colors.blue[50],
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const Icon(Icons.notes, color: Colors.blue),
                            const SizedBox(width: 8),
                            Text(
                              'your_symptoms'.tr(),
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: Colors.blue,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Text(
                          widget.userSymptoms!,
                          style: const TextStyle(
                            fontSize: 16,
                            height: 1.5,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 24),
              ],
              
              // Show extracted images or original images
              if (_hasAnalyzed && _extractedImages != null) ...[
                // Extracted Full Face
                if (_extractedImages!['face'] != null) ...[
                  _buildImageSection('extracted_face'.tr(), _extractedImages!['face']!),
                  const SizedBox(height: 24),
                ],
                
                // Extracted Left Eye
                if (_extractedImages!['left_eye'] != null) ...[
                  _buildImageSection('extracted_left_eye'.tr(), _extractedImages!['left_eye']!),
                  const SizedBox(height: 24),
                ],
                
                // Extracted Right Eye
                if (_extractedImages!['right_eye'] != null) ...[
                  _buildImageSection('extracted_right_eye'.tr(), _extractedImages!['right_eye']!),
                  const SizedBox(height: 24),
                ],
                
                // Extracted Teeth & Gum
                if (_extractedImages!['teeth_gum'] != null) ...[
                  _buildImageSection('extracted_teeth_gum'.tr(), _extractedImages!['teeth_gum']!),
                  const SizedBox(height: 24),
                ],
                
                // Extracted Tongue
                if (_extractedImages!['tongue'] != null) ...[
                  _buildImageSection('extracted_tongue'.tr(), _extractedImages!['tongue']!),
                  const SizedBox(height: 24),
                ],
              ] else ...[
                // Original Images
                // Full Face Image
                if (widget.fullFaceImage != null) ...[
                  _buildImageSection('image_face'.tr(), widget.fullFaceImage!),
                  const SizedBox(height: 24),
                ],
                
                // Eyes Image
                if (widget.eyesImage != null) ...[
                  _buildImageSection('image_eyes'.tr(), widget.eyesImage!),
                  const SizedBox(height: 24),
                ],
                
                // Teeth Image
                if (widget.teethImage != null) ...[
                  _buildImageSection('image_teeth'.tr(), widget.teethImage!),
                  const SizedBox(height: 24),
                ],
                
                // Tongue Image
                if (widget.tongueImage != null) ...[
                  _buildImageSection('image_tongue'.tr(), widget.tongueImage!),
                  const SizedBox(height: 24),
                ],
              ],
              
              const SizedBox(height: 16),
              
              // Error Message
              if (_errorMessage != null) ...[
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.red[100],
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    _errorMessage!,
                    style: const TextStyle(color: Colors.red),
                    textAlign: TextAlign.center,
                  ),
                ),
                const SizedBox(height: 16),
              ],
              
              // Analyze Health Button
              if (!_hasAnalyzed)
                ElevatedButton.icon(
                  onPressed: _isAnalyzing ? null : _analyzeHealth,
                  icon: _isAnalyzing
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                          ),
                        )
                      : const Icon(Icons.medical_services),
                  label: Text(_isAnalyzing ? 'analyzing_health'.tr() : 'analyze_health'.tr()),
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 18),
                    backgroundColor: Colors.blue[600],
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              
              if (!_hasAnalyzed) const SizedBox(height: 12),
              
              // Done Button
              ElevatedButton(
                onPressed: () {
                  Navigator.pop(context);
                },
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 18),
                  backgroundColor: Colors.white,
                  foregroundColor: Colors.blue[600],
                  elevation: 0,
                  side: BorderSide(color: Colors.blue[600]!, width: 2),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: Text(
                  'done'.tr(),
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHealthScoreCard() {
    final score = _healthAnalysis!['overall_health_score'] as int;
    final urgentConditions = _healthAnalysis!['urgent_conditions'] as List<dynamic>;
    
    Color scoreColorLight;
    Color scoreColorDark;
    Color scoreColor;
    
    if (score >= 70) {
      scoreColorLight = Colors.green[400]!;
      scoreColorDark = Colors.green[600]!;
      scoreColor = Colors.green;
    } else if (score >= 40) {
      scoreColorLight = Colors.orange[400]!;
      scoreColorDark = Colors.orange[600]!;
      scoreColor = Colors.orange;
    } else {
      scoreColorLight = Colors.red[400]!;
      scoreColorDark = Colors.red[600]!;
      scoreColor = Colors.red;
    }
    
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [scoreColorLight, scoreColorDark],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: scoreColor.withOpacity(0.3),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          Text(
            'overall_health_score'.tr(),
            style: const TextStyle(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            '$score/100',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 48,
              fontWeight: FontWeight.bold,
            ),
          ),
          if (urgentConditions.isNotEmpty) ...[
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.2),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Column(
                children: [
                  Row(
                    children: [
                      const Icon(Icons.warning, color: Colors.white, size: 20),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'urgent_attention'.tr(),
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  ...urgentConditions.map((condition) => Padding(
                    padding: const EdgeInsets.only(bottom: 4),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          '• ',
                          style: TextStyle(color: Colors.white, fontSize: 13),
                        ),
                        Expanded(
                          child: Text(
                            condition,
                            style: const TextStyle(color: Colors.white, fontSize: 13),
                            maxLines: 3,
                            overflow: TextOverflow.visible,
                          ),
                        ),
                      ],
                    ),
                  )).toList(),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildDiagnosisCard() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [Colors.purple[400]!, Colors.purple[600]!],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.purple.withOpacity(0.3),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(
                  Icons.smart_toy,
                  color: Colors.white,
                  size: 24,
                ),
              ),
              const SizedBox(width: 12),
              const Expanded(
                child: Text(
                  'AI Medical Diagnosis',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          
          if (_isGeneratingDiagnosis) ...[
            // Loading state
            Center(
              child: Column(
                children: [
                  const SizedBox(
                    width: 40,
                    height: 40,
                    child: CircularProgressIndicator(
                      color: Colors.white,
                      strokeWidth: 3,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'analyzing_with_ai'.tr(),
                    style: TextStyle(
                      color: Colors.white.withOpacity(0.9),
                      fontSize: 14,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'please_wait_diagnosis'.tr(),
                    style: TextStyle(
                      color: Colors.white.withOpacity(0.7),
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
          ] else if (_hasDiagnosis && _finalDiagnosis != null) ...[
            // Diagnosis result (collapsible)
            Theme(
              data: Theme.of(context).copyWith(
                dividerColor: Colors.transparent,
                splashColor: Colors.white.withOpacity(0.1),
              ),
              child: ExpansionTile(
                initiallyExpanded: false,
                tilePadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                backgroundColor: Colors.white.withOpacity(0.05),
                collapsedBackgroundColor: Colors.white.withOpacity(0.05),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                collapsedShape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                leading: Icon(
                  Icons.verified,
                  color: Colors.white.withOpacity(0.9),
                  size: 24,
                ),
                title: Text(
                  'ai_diagnosis'.tr(),
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.9),
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                subtitle: Text(
                  'tap_to_view'.tr(),
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.6),
                    fontSize: 12,
                  ),
                ),
                iconColor: Colors.white.withOpacity(0.9),
                collapsedIconColor: Colors.white.withOpacity(0.9),
                children: [
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(16),
                    child: MarkdownBody(
                      data: _finalDiagnosis!,
                      styleSheet: MarkdownStyleSheet(
                        p: TextStyle(
                          color: Colors.white.withOpacity(0.95),
                          fontSize: 14,
                          height: 1.6,
                        ),
                        h1: TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          height: 1.4,
                        ),
                        h2: TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          height: 1.4,
                        ),
                        h3: TextStyle(
                          color: Colors.white,
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                          height: 1.4,
                        ),
                        strong: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                        em: TextStyle(
                          color: Colors.white.withOpacity(0.9),
                          fontStyle: FontStyle.italic,
                        ),
                        listBullet: TextStyle(
                          color: Colors.white.withOpacity(0.9),
                        ),
                        blockquote: TextStyle(
                          color: Colors.white.withOpacity(0.8),
                          fontSize: 14,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    Icons.info_outline,
                    color: Colors.white.withOpacity(0.7),
                    size: 16,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'ai_disclaimer'.tr(),
                      style: TextStyle(
                        color: Colors.white.withOpacity(0.7),
                        fontSize: 11,
                      ),
                      maxLines: 3,
                      overflow: TextOverflow.visible,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildConditionCard(String title, Map<String, dynamic> analysis, IconData icon) {
    final riskLevel = analysis['risk_level'] as String;
    final confidence = analysis['confidence'] as int;
    final details = analysis['details'] as String;
    final recommendation = analysis['recommendation'] as String;
    
    Color riskColor;
    Color bgColor;
    IconData riskIcon;
    
    switch (riskLevel) {
      case 'high':
        riskColor = Colors.red;
        bgColor = Colors.red[50]!;
        riskIcon = Icons.error;
        break;
      case 'moderate':
        riskColor = Colors.orange;
        bgColor = Colors.orange[50]!;
        riskIcon = Icons.warning;
        break;
      default:
        riskColor = Colors.green;
        bgColor = Colors.green[50]!;
        riskIcon = Icons.check_circle;
    }
    
    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: Card(
        elevation: 2,
        clipBehavior: Clip.hardEdge,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(color: riskColor.withOpacity(0.3), width: 1),
        ),
        child: ExpansionTile(
        leading: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: bgColor,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(icon, color: riskColor),
        ),
        title: Text(
          title,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 16,
          ),
        ),
        subtitle: Row(
          children: [
            Icon(riskIcon, size: 16, color: riskColor),
            const SizedBox(width: 4),
            Text(
              '${riskLevel.toUpperCase()} RISK',
              style: TextStyle(
                color: riskColor,
                fontWeight: FontWeight.bold,
                fontSize: 12,
              ),
            ),
            const SizedBox(width: 8),
            Text(
              '$confidence% confidence',
              style: TextStyle(
                color: Colors.grey[600],
                fontSize: 12,
              ),
            ),
          ],
        ),
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Analysis:',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  details,
                  style: const TextStyle(fontSize: 14, height: 1.5),
                ),
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.blue[50],
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(Icons.lightbulb, color: Colors.blue[700], size: 20),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Recommendation:',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                color: Colors.blue[900],
                                fontSize: 13,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              recommendation,
                              style: TextStyle(
                                color: Colors.blue[900],
                                fontSize: 13,
                                height: 1.4,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      ),
    );
  }

  Widget _buildImageSection(String title, Uint8List imageBytes) {
    return Card(
      elevation: 4,
      clipBehavior: Clip.hardEdge,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: Image.memory(
                imageBytes,
                fit: BoxFit.contain,
                width: double.infinity,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

