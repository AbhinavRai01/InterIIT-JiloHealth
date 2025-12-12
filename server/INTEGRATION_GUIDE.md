# Facial Feature Extraction API - Integration Guide

## Overview

The `/api/extract` endpoint processes 4 facial images and extracts specific regions using MediaPipe Face Mesh for medical analysis of ocular and periocular signs.

## What It Does

The endpoint extracts the following features from uploaded images:

1. **Face** - Full face region with proper boundaries
2. **Left Eye** - Left eye with lower eyelid area (for pallor/jaundice detection)
3. **Right Eye** - Right eye with lower eyelid area
4. **Teeth & Gums** - Mouth region showing teeth and gums (for gingivitis/caries)
5. **Tongue** - Tongue region (for glossitis/dehydration)

## Setup

### 1. Install Dependencies

```bash
cd server
pip install -r requirements.txt
```

### 2. Start the Server

```bash
python app.py
```

Server will run on `http://localhost:5000`

## API Usage

### Endpoint Details

- **URL:** `/api/extract`
- **Method:** `POST`
- **Content-Type:** `multipart/form-data`
- **Max File Size:** 50MB total

### Required Form Fields

| Field Name | Description | Type |
|------------|-------------|------|
| `face_image` | Full face image (neutral expression) | Image file |
| `eyes_image` | Eyes with lower eyelid visible/pulled down | Image file |
| `teeth_image` | Teeth/gums with wide smile | Image file |
| `tongue_image` | Tongue with mouth open | Image file |

### Response Format

**Success (200):**
```json
{
  "status": "success",
  "message": "Features extracted successfully",
  "data": {
    "face": "base64_encoded_jpeg_string",
    "left_eye": "base64_encoded_jpeg_string",
    "right_eye": "base64_encoded_jpeg_string",
    "teeth_gum": "base64_encoded_jpeg_string",
    "tongue": "base64_encoded_jpeg_string"
  }
}
```

**Error (400/500):**
```json
{
  "status": "error",
  "message": "Error description"
}
```

## Flutter Integration Example

```dart
import 'dart:convert';
import 'dart:typed_data';
import 'package:http/http.dart' as http;

Future<Map<String, Uint8List?>> extractFeatures({
  required Uint8List faceImage,
  required Uint8List eyesImage,
  required Uint8List teethImage,
  required Uint8List tongueImage,
}) async {
  final url = Uri.parse('http://localhost:5000/api/extract');
  
  var request = http.MultipartRequest('POST', url);
  
  // Add images as multipart files
  request.files.add(http.MultipartFile.fromBytes(
    'face_image',
    faceImage,
    filename: 'face.jpg',
  ));
  request.files.add(http.MultipartFile.fromBytes(
    'eyes_image',
    eyesImage,
    filename: 'eyes.jpg',
  ));
  request.files.add(http.MultipartFile.fromBytes(
    'teeth_image',
    teethImage,
    filename: 'teeth.jpg',
  ));
  request.files.add(http.MultipartFile.fromBytes(
    'tongue_image',
    tongueImage,
    filename: 'tongue.jpg',
  ));
  
  // Send request
  var response = await request.send();
  var responseData = await response.stream.bytesToString();
  
  if (response.statusCode == 200) {
    final jsonData = json.decode(responseData);
    final data = jsonData['data'];
    
    // Decode base64 images
    return {
      'face': data['face'] != null ? base64Decode(data['face']) : null,
      'left_eye': data['left_eye'] != null ? base64Decode(data['left_eye']) : null,
      'right_eye': data['right_eye'] != null ? base64Decode(data['right_eye']) : null,
      'teeth_gum': data['teeth_gum'] != null ? base64Decode(data['teeth_gum']) : null,
      'tongue': data['tongue'] != null ? base64Decode(data['tongue']) : null,
    };
  } else {
    throw Exception('Failed to extract features: $responseData');
  }
}
```

## Testing with curl

```bash
curl -X POST http://localhost:5000/api/extract \
  -F "face_image=@/path/to/face.jpg" \
  -F "eyes_image=@/path/to/eyes.jpg" \
  -F "teeth_image=@/path/to/teeth.jpg" \
  -F "tongue_image=@/path/to/tongue.jpg"
```

## Testing with Python

Use the provided test script:

```bash
python test_extract.py
```

(Update image paths in the script first)

## Technical Details

### MediaPipe Face Mesh

The extraction uses MediaPipe Face Mesh which provides:
- 468 facial landmarks
- Face contours
- Precise region detection

### Landmark Groups Used

- **Face Oval:** 36 landmarks defining face boundary
- **Eyes:** 16 landmarks per eye + lower eyelid area
- **Mouth:** 20 outer + 20 inner landmarks
- **Extended regions:** Additional margins for medical examination needs

### Image Processing

1. Images are uploaded as multipart form data
2. Each image is decoded using OpenCV
3. MediaPipe Face Mesh detects landmarks
4. Regions are extracted with appropriate margins
5. Results are encoded as JPEG base64 strings
6. Response is returned as JSON

## Error Handling

| Error | Status Code | Description |
|-------|-------------|-------------|
| Missing file | 400 | One or more required images not provided |
| Invalid image | 400 | Image could not be decoded |
| No face detected | 500 | MediaPipe couldn't find a face |
| Processing error | 500 | Internal processing error |

## Performance Considerations

- **Average processing time:** 2-5 seconds for 4 images
- **Memory usage:** ~200-500MB during processing
- **Recommended image size:** 640x480 to 1920x1080
- **Supported formats:** JPEG, PNG, BMP

## Next Steps for Production

1. Add authentication/API keys
2. Implement rate limiting
3. Add image size validation
4. Add request logging
5. Implement image caching
6. Deploy with Gunicorn/uWSGI
7. Add HTTPS support
8. Implement async processing for large batches

