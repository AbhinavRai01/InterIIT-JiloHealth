import 'dart:async';
import 'dart:io';
import 'dart:typed_data';
import 'dart:math';
import 'dart:ui' as ui; // <--- REQUIRED IMPORT FOR PATHMETRIC

import 'package:camera/camera.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_mlkit_face_detection/google_mlkit_face_detection.dart';
import 'package:easy_localization/easy_localization.dart';
import 'ocular_signs_review_screen.dart';

enum CaptureStage {
  face,
  eyes,
  teeth,
  tongue,
  completed,
}

class OcularSignsCaptureScreen extends StatefulWidget {
  final String? userSymptoms;
  
  const OcularSignsCaptureScreen({
    super.key,
    this.userSymptoms,
  });

  @override
  State<OcularSignsCaptureScreen> createState() => _OcularSignsCaptureScreenState();
}

class _OcularSignsCaptureScreenState extends State<OcularSignsCaptureScreen> {
  // --- Camera & ML Utils ---
  CameraController? _cameraController;
  FaceDetector? _faceDetector;
  bool _isCameraInitialized = false;
  bool _isProcessingFrame = false;
  List<CameraDescription>? _cameras;
  CameraDescription? _frontCamera;
  Size? _imageSize; 

  // --- State Management ---
  CaptureStage _currentStage = CaptureStage.face;
  bool _isCapturing = false;
  
  // --- Detection Data ---
  Face? _lastDetectedFace;
  bool _faceDetected = false;
  DateTime? _stableConditionStartTime;
  
  // --- Debug Data ---
  String _debugInfo = "Initializing...";
  String _uiStatusMessage = "Hold still...";
  double _currentMouthRatio = 0.0;
  double _currentEyeHeightRatio = 0.0;
  
  // --- Captured Images ---
  Uint8List? _faceImage;
  Uint8List? _eyesImage;
  Uint8List? _teethImage;
  Uint8List? _tongueImage;

  @override
  void initState() {
    super.initState();
    _initialize();
  }

  Future<void> _initialize() async {
    final options = FaceDetectorOptions(
      enableContours: true, 
      enableLandmarks: true, 
      enableClassification: true, 
      enableTracking: true,
      minFaceSize: 0.15,
      performanceMode: FaceDetectorMode.fast,
    );
    _faceDetector = FaceDetector(options: options);

    try {
      _cameras = await availableCameras();
      _frontCamera = _cameras!.firstWhere(
        (camera) => camera.lensDirection == CameraLensDirection.front,
        orElse: () => _cameras!.first,
      );

      _cameraController = CameraController(
        _frontCamera!,
        ResolutionPreset.medium,
        enableAudio: false,
        imageFormatGroup: Platform.isAndroid 
            ? ImageFormatGroup.nv21 
            : ImageFormatGroup.bgra8888,
      );

      await _cameraController!.initialize();
      await _cameraController!.startImageStream(_processCameraFrame);

      if (mounted) setState(() => _isCameraInitialized = true);
    } catch (e) {
      debugPrint("Camera Init Error: $e");
    }
  }

  Future<void> _processCameraFrame(CameraImage image) async {
    if (_isProcessingFrame || _isCapturing || !mounted || _currentStage == CaptureStage.completed) return;
    _isProcessingFrame = true;
    
    if (_imageSize == null) {
      _imageSize = Size(image.width.toDouble(), image.height.toDouble());
    }

    try {
      final inputImage = _inputImageFromCameraImage(image);
      if (inputImage == null) return;

      final faces = await _faceDetector!.processImage(inputImage);

      if (mounted) {
        setState(() {
          _faceDetected = faces.isNotEmpty;
          _lastDetectedFace = faces.isNotEmpty ? faces.first : null;
          
          if (_faceDetected && _lastDetectedFace != null) {
            _checkStageConditions(_lastDetectedFace!);
          } else {
            _stableConditionStartTime = null;
            _debugInfo = "No Face Detected";
            _uiStatusMessage = "No face detected";
          }
        });
      }
    } catch (e) {
      debugPrint("Frame Processing Error: $e");
    } finally {
      _isProcessingFrame = false;
    }
  }

  InputImage? _inputImageFromCameraImage(CameraImage image) {
    if (_cameraController == null) return null;
    final camera = _frontCamera!;
    final sensorOrientation = camera.sensorOrientation;
    
    InputImageRotation? rotation;
    if (Platform.isIOS) {
      rotation = InputImageRotationValue.fromRawValue(sensorOrientation);
    } else if (Platform.isAndroid) {
      var rotationCompensation = _orientations[_cameraController!.value.deviceOrientation];
      if (rotationCompensation == null) return null;
      if (camera.lensDirection == CameraLensDirection.front) {
        rotationCompensation = (sensorOrientation + rotationCompensation) % 360;
      } else {
        rotationCompensation = (sensorOrientation - rotationCompensation + 360) % 360;
      }
      rotation = InputImageRotationValue.fromRawValue(rotationCompensation);
    }
    if (rotation == null) return null;

    final format = InputImageFormatValue.fromRawValue(image.format.raw);
    if (format == null) return null;

    final plane = image.planes[0];
    return InputImage.fromBytes(
      bytes: plane.bytes, 
      metadata: InputImageMetadata(
        size: Size(image.width.toDouble(), image.height.toDouble()),
        rotation: rotation,
        format: format,
        bytesPerRow: plane.bytesPerRow,
      ),
    );
  }

  // --- LOGIC ---
  void _checkStageConditions(Face face) {
    bool conditionsMet = false;
    final faceHeight = face.boundingBox.height;

    // Mouth Ratio
    final upperLipTop = face.contours[FaceContourType.upperLipTop]?.points;
    final lowerLipBottom = face.contours[FaceContourType.lowerLipBottom]?.points;
    if (upperLipTop != null && lowerLipBottom != null && upperLipTop.isNotEmpty && lowerLipBottom.isNotEmpty) {
      final topY = upperLipTop.map((p) => p.y).reduce((a, b) => a + b) / upperLipTop.length;
      final bottomY = lowerLipBottom.map((p) => p.y).reduce((a, b) => a + b) / lowerLipBottom.length;
      _currentMouthRatio = (bottomY - topY).abs() / faceHeight;
    }

    // Eye Ratio
    final leftEyeContour = face.contours[FaceContourType.leftEye]?.points;
    if (leftEyeContour != null && leftEyeContour.isNotEmpty) {
      final minY = leftEyeContour.map((p) => p.y).reduce(min);
      final maxY = leftEyeContour.map((p) => p.y).reduce(max);
      _currentEyeHeightRatio = (maxY - minY) / faceHeight;
    }

    // --- THRESHOLDS ---
    const double mouthOpenThreshold = 0.085; // 8.5%
    const double eyeStretchThreshold = 0.05; // 5.0%

    switch (_currentStage) {
      case CaptureStage.face:
        conditionsMet = true; 
        break;
        
      case CaptureStage.eyes:
        final isStretched = _currentEyeHeightRatio > eyeStretchThreshold;
        final isEyeOpenSanity = (face.leftEyeOpenProbability ?? 0) > 0.5;
        
        conditionsMet = isStretched && isEyeOpenSanity;
        break;
        
      case CaptureStage.teeth:
        conditionsMet = (face.smilingProbability ?? 0) > 0.7;
        break;
        
      case CaptureStage.tongue:
        final isMouthWideOpen = _currentMouthRatio > mouthOpenThreshold;
        final isNotSmiling = (face.smilingProbability ?? 0) < 0.5;
        conditionsMet = isMouthWideOpen && isNotSmiling;
        break;
        
      case CaptureStage.completed:
        break;
    }

    if (conditionsMet) {
      if (_stableConditionStartTime == null) {
        _stableConditionStartTime = DateTime.now();
      } else {
        final elapsed = DateTime.now().difference(_stableConditionStartTime!).inMilliseconds;
        // 1.5s Hold + 1.0s Buffer
        if (elapsed > 2500) { 
           _captureAndAdvance();
           _stableConditionStartTime = null;
        }
      }
    } else {
      _stableConditionStartTime = null;
    }
    _updateDebugInfo(face);
  }

  void _updateDebugInfo(Face face) {
    int elapsed = 0;
    if (_stableConditionStartTime != null) {
       elapsed = DateTime.now().difference(_stableConditionStartTime!).inMilliseconds;
    }

      if (elapsed > 1500) {
      _uiStatusMessage = "capture_taking_photo".tr();
    } else if (elapsed > 0) {
      _uiStatusMessage = "capture_hold_still".tr();
    } else {
      if (_currentStage == CaptureStage.eyes) _uiStatusMessage = "capture_stretch_eyes".tr();
      else if (_currentStage == CaptureStage.teeth) _uiStatusMessage = "capture_show_teeth".tr();
      else if (_currentStage == CaptureStage.tongue) _uiStatusMessage = "capture_stick_tongue".tr();
      else _uiStatusMessage = "capture_center_face".tr();
    }

    String specific = "";
    if (_currentStage == CaptureStage.eyes) {
      specific = "Eye Height: ${(_currentEyeHeightRatio*100).toStringAsFixed(1)}% (> 5.0%)";
    } else if (_currentStage == CaptureStage.teeth) {
      specific = "Smile: ${(face.smilingProbability ?? 0).toStringAsFixed(2)} (> 0.7)";
    } else if (_currentStage == CaptureStage.tongue) {
      specific = "Mouth Height: ${(_currentMouthRatio*100).toStringAsFixed(1)}% (> 8.5%)\nNot Smiling: ${(face.smilingProbability ?? 0).toStringAsFixed(2)} (< 0.5)";
    }
    _debugInfo = "STAGE: ${_currentStage.name.toUpperCase()}\nStatus: $_uiStatusMessage\n----------------\n$specific";
  }

  Future<void> _captureAndAdvance() async {
    if (_isCapturing) return;
    setState(() => _isCapturing = true);

    try {
      await _cameraController!.stopImageStream();
      final xFile = await _cameraController!.takePicture();
      final bytes = await xFile.readAsBytes();

      if (mounted) {
        setState(() {
          if (_currentStage == CaptureStage.face) {
            _faceImage = bytes;
            _currentStage = CaptureStage.eyes;
          } else if (_currentStage == CaptureStage.eyes) {
            _eyesImage = bytes;
            _currentStage = CaptureStage.teeth;
          } else if (_currentStage == CaptureStage.teeth) {
            _teethImage = bytes;
            _currentStage = CaptureStage.tongue;
          } else if (_currentStage == CaptureStage.tongue) {
            _tongueImage = bytes;
            _currentStage = CaptureStage.completed;
          }
          _isCapturing = false;
        });

        if (_currentStage != CaptureStage.completed) {
            await _cameraController!.startImageStream(_processCameraFrame);
        } else {
             Navigator.pushReplacement(
              context,
              MaterialPageRoute(
                builder: (context) => OcularSignsReviewScreen(
                  fullFaceImage: _faceImage, 
                  eyesImage: _eyesImage,
                  teethImage: _teethImage,
                  tongueImage: _tongueImage,
                  userSymptoms: widget.userSymptoms,
                ),
              ),
            );
        }
      }
    } catch (e) {
      setState(() => _isCapturing = false);
      await _cameraController!.startImageStream(_processCameraFrame);
    }
  }

  @override
  void dispose() {
    _cameraController?.dispose();
    _faceDetector?.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!_isCameraInitialized) return const Scaffold(body: Center(child: CircularProgressIndicator()));

    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          CameraPreview(_cameraController!),
          
          if (_lastDetectedFace != null && _imageSize != null)
             CustomPaint(
                painter: FaceGuidePainter(
                   face: _lastDetectedFace!,
                   imageSize: _imageSize!,
                   currentStage: _currentStage,
                ),
             ),
          
          // Debug Overlay
          Positioned(
            top: 50, left: 20,
            child: Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(color: Colors.black.withOpacity(0.7), borderRadius: BorderRadius.circular(8)),
              child: Text(_debugInfo, style: const TextStyle(color: Colors.greenAccent, fontFamily: 'Courier', fontWeight: FontWeight.bold)),
            ),
          ),
          
          // Instructions
          Positioned(bottom: 40, left: 20, right: 20, child: _buildInstructionCard()),
          
          if (_isCapturing) Container(color: Colors.black54, child: const Center(child: CircularProgressIndicator(color: Colors.white))),
        ],
      ),
    );
  }

  Widget _buildInstructionCard() {
    String title = "", desc = "";
    switch (_currentStage) {
      case CaptureStage.face:
        title = "capture_stage_face".tr(); desc = "capture_desc_face".tr(); break;
      case CaptureStage.eyes:
        title = "capture_stage_eyes".tr(); desc = "capture_desc_eyes".tr(); break;
      case CaptureStage.teeth:
        title = "capture_stage_teeth".tr(); desc = "capture_desc_teeth".tr(); break;
      case CaptureStage.tongue:
        title = "capture_stage_tongue".tr(); desc = "capture_desc_tongue".tr(); break;
      default: break;
    }

    double progress = 0.0;
    if (_stableConditionStartTime != null) {
      int elapsed = DateTime.now().difference(_stableConditionStartTime!).inMilliseconds;
      progress = (elapsed / 1500).clamp(0.0, 1.0);
    }

    return Card(
      elevation: 8,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Text(title, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.blueAccent)),
            const SizedBox(height: 8),
            Text(desc, textAlign: TextAlign.center, style: const TextStyle(fontSize: 16)),
             const SizedBox(height: 12),
            Text(_uiStatusMessage, style: TextStyle(color: _uiStatusMessage.contains("Perfect") ? Colors.green : Colors.orange, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            LinearProgressIndicator(value: progress, backgroundColor: Colors.grey[300], valueColor: AlwaysStoppedAnimation<Color>(progress >= 1.0 ? Colors.green : Colors.blue)),
          ],
        ),
      ),
    );
  }
}

// --- FACE GUIDE PAINTER ---
class FaceGuidePainter extends CustomPainter {
  final Face face;
  final Size imageSize;
  final CaptureStage currentStage;

  FaceGuidePainter({required this.face, required this.imageSize, required this.currentStage});

  @override
  void paint(Canvas canvas, Size size) {
    final double scaleX = size.width / imageSize.height; 
    final double scaleY = size.height / imageSize.width;

    Paint greenPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.0
      ..color = Colors.greenAccent;

    Paint whiteDashedPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0
      ..color = Colors.white.withOpacity(0.8);
      
    Paint arrowPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4.0
      ..color = Colors.redAccent;

    Offset mapPoint(Point<int> p) {
      return Offset(
        size.width - (p.x * scaleX), 
        p.y * scaleY
      );
    }

    // --- STAGE SPECIFIC DRAWING ---

    if (currentStage == CaptureStage.face) {
      // 1. Draw Dashed Face Oval
      final rect = Rect.fromLTRB(
        size.width - (face.boundingBox.left * scaleX),
        face.boundingBox.top * scaleY,
        size.width - (face.boundingBox.right * scaleX),
        face.boundingBox.bottom * scaleY,
      );
      
      final path = Path()..addOval(rect);
      _drawDashedPath(canvas, path, whiteDashedPaint);

      // 2. Draw Horizontal Dashed Line (across eyes/nose)
      final noseBase = face.landmarks[FaceLandmarkType.noseBase];
      if (noseBase != null) {
        final noseY = mapPoint(noseBase.position).dy;
        // Draw line slightly above nose base
        final startLine = Offset(rect.left, noseY - 20); 
        final endLine = Offset(rect.right, noseY - 20);
        
        final linePath = Path()..moveTo(startLine.dx, startLine.dy)..lineTo(endLine.dx, endLine.dy);
        _drawDashedPath(canvas, linePath, whiteDashedPaint);
      }
    } 
    
    else if (currentStage == CaptureStage.eyes) {
      final leftEye = face.landmarks[FaceLandmarkType.leftEye];
      final rightEye = face.landmarks[FaceLandmarkType.rightEye];

      if (leftEye != null) {
        final start = mapPoint(leftEye.position);
        final arrowStart = Offset(start.dx, start.dy + 30);
        final arrowEnd = Offset(start.dx, start.dy + 100); 
        _drawArrow(canvas, arrowStart, arrowEnd, arrowPaint);
      }
      if (rightEye != null) {
        final start = mapPoint(rightEye.position);
        final arrowStart = Offset(start.dx, start.dy + 30);
        final arrowEnd = Offset(start.dx, start.dy + 100);
        _drawArrow(canvas, arrowStart, arrowEnd, arrowPaint);
      }
      _drawText(canvas, "Pull Down", Offset(size.width / 2, size.height * 0.45));
    } 
    
    else if (currentStage == CaptureStage.teeth) {
      final mouth = face.boundingBox; 
      final rect = Rect.fromLTRB(
        size.width - (mouth.left * scaleX + 20),
        mouth.bottom * scaleY - 80, 
        size.width - (mouth.right * scaleX - 20),
        mouth.bottom * scaleY + 20,
      );
      canvas.drawOval(rect, greenPaint..color = Colors.blue);
    }

    else if (currentStage == CaptureStage.tongue) {
       final bottomMouth = face.landmarks[FaceLandmarkType.bottomMouth];
       if (bottomMouth != null) {
          final start = mapPoint(bottomMouth.position);
          final end = Offset(start.dx, start.dy + 100);
          _drawArrow(canvas, start, end, arrowPaint);
          _drawText(canvas, "Stick It Out!", Offset(size.width / 2, end.dy + 20));
       }
    }
  }

  // UPDATED: Using ui.PathMetric from the required import
  void _drawDashedPath(Canvas canvas, Path path, Paint paint) {
    final Path dashedPath = Path();
    double dashWidth = 10.0;
    double dashSpace = 5.0;
    double distance = 0.0;

    for (ui.PathMetric pathMetric in path.computeMetrics()) {
      while (distance < pathMetric.length) {
        dashedPath.addPath(
          pathMetric.extractPath(distance, distance + dashWidth),
          Offset.zero,
        );
        distance += dashWidth + dashSpace;
      }
    }
    canvas.drawPath(dashedPath, paint);
  }
  
  void _drawArrow(Canvas canvas, Offset start, Offset end, Paint paint) {
    canvas.drawLine(start, end, paint);
    final double arrowSize = 15;
    final double angle = pi / 6;
    final double lineAngle = atan2(end.dy - start.dy, end.dx - start.dx);
    
    final path = Path();
    path.moveTo(end.dx - arrowSize * cos(lineAngle - angle), end.dy - arrowSize * sin(lineAngle - angle));
    path.lineTo(end.dx, end.dy);
    path.lineTo(end.dx - arrowSize * cos(lineAngle + angle), end.dy - arrowSize * sin(lineAngle + angle));
    canvas.drawPath(path, paint);
  }

  void _drawText(Canvas canvas, String text, Offset center) {
    final textSpan = TextSpan(
      text: text,
      style: const TextStyle(color: Colors.redAccent, fontSize: 24, fontWeight: FontWeight.bold, backgroundColor: Colors.black45),
    );
    final textPainter = TextPainter(
      text: textSpan,
      textDirection: ui.TextDirection.ltr,
      textAlign: TextAlign.center,
    );
    textPainter.layout();
    textPainter.paint(canvas, Offset(center.dx - textPainter.width / 2, center.dy));
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}

final _orientations = {
  DeviceOrientation.portraitUp: 0,
  DeviceOrientation.landscapeLeft: 90,
  DeviceOrientation.portraitDown: 180,
  DeviceOrientation.landscapeRight: 270,
};