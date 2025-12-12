# QuickCheck - Flask Server

Flask backend server for health condition detection using image analysis.

## Setup Instructions

1. **Create a virtual environment (recommended):**
   ```bash
   python -m venv venv
   ```

2. **Activate the virtual environment:**
   - Windows:
     ```bash
     venv\Scripts\activate
     ```
   - Linux/Mac:
     ```bash
     source venv/bin/activate
     ```

3. **Install dependencies:**
   ```bash
   pip install -r requirements.txt
   ```

4. **Run the server:**
   ```bash
   python app.py
   ```

   The server will start on `http://localhost:5000` by default.

## API Endpoints

- `GET /` - Health check
- `GET /api/health` - Health check endpoint
- `GET /api/test` - Test GET endpoint
- `POST /api/test` - Test POST endpoint
- `POST /api/detect` - Combined endpoint: Extract features + Analyze health conditions

### `/api/detect` Endpoint

Performs comprehensive health analysis by extracting facial features and detecting multiple health conditions.

**Method:** POST

**Content-Type:** multipart/form-data

**Required Files:**
- `face_image` - Full face image (neutral expression)
- `eyes_image` - Eyes image (with lower eyelid visible/pulled down)
- `teeth_image` - Teeth/gum image (with wide smile)
- `tongue_image` - Tongue image (with mouth open and tongue out)

**Detected Conditions:**
1. **Anemia** - Conjunctival pallor + glossitis detection
2. **Jaundice** - Scleral icterus using CIELAB color space + fuzzy logic
3. **Dental Health** - Gingivitis and caries detection
4. **Tongue Health** - White coating and texture analysis
5. **Conjunctivitis** - Pink eye detection using scleral redness
6. **Chikungunya** - Combined eye + tongue symptoms using fuzzy logic

**Response:**
```json
{
  "status": "success",
  "message": "Health analysis completed successfully",
  "extracted_features": {
    "face": "base64_encoded_image",
    "left_eye": "base64_encoded_image",
    "right_eye": "base64_encoded_image",
    "teeth_gum": "base64_encoded_image",
    "tongue": "base64_encoded_image"
  },
  "health_analysis": {
    "anemia": {
      "risk_level": "low|moderate|high",
      "confidence": 75,
      "score": 15.0,
      "details": "...",
      "recommendation": "..."
    },
    "jaundice": { ... },
    "dental_health": { ... },
    "tongue_health": { ... },
    "conjunctivitis": { ... },
    "chikungunya": { ... },
    "overall_health_score": 85,
    "urgent_conditions": []
  }
}
```

**Example using curl:**
```bash
curl -X POST http://localhost:5000/api/detect \
  -F "face_image=@face.jpg" \
  -F "eyes_image=@eyes.jpg" \
  -F "teeth_image=@teeth.jpg" \
  -F "tongue_image=@tongue.jpg"
```

## Environment Variables

- `PORT` - Server port (default: 5000)
- `FLASK_DEBUG` - Enable debug mode (default: True)
- `SECRET_KEY` - Flask secret key (default: dev-secret-key-change-in-production)

## Detection Algorithms

### Anemia Detection
- **Method:** CIELAB a* channel analysis of conjunctiva + glossitis texture analysis
- **Indicators:** Pallor (low red values in eyes) + smooth/beefy red tongue
- **Research-backed:** Uses medical thresholds from clinical studies

### Jaundice Detection
- **Method:** CIELAB b* channel analysis + Fuzzy Logic System
- **Indicators:** Yellow tint in sclera and facial skin
- **Advanced:** Combines eye score and face score using fuzzy inference rules

### Conjunctivitis Detection
- **Method:** CIELAB a* channel analysis of sclera
- **Indicators:** Elevated redness in eye whites
- **Threshold:** a* > 135 indicates inflammation

### Chikungunya Detection
- **Method:** Fuzzy Logic combining conjunctivitis + white tongue coating
- **Indicators:** Red eyes + coated tongue
- **Smart:** Eye is primary indicator, tongue is secondary (dampens false positives)

### Dental Health
- **Method:** HSV color analysis for discoloration and gum redness
- **Indicators:** Yellow/brown teeth + red inflamed gums

### Tongue Health
- **Method:** Lightness analysis for coating + Canny edge detection for texture
- **Indicators:** White coating + smooth surface (glossitis)

## Technical Stack

- **Flask** - Web framework
- **MediaPipe** - Facial feature extraction
- **OpenCV** - Image processing
- **NumPy** - Numerical computations
- **CIELAB Color Space** - Perceptually uniform color analysis
- **Fuzzy Logic** - Intelligent symptom combination

## Files

- `app.py` - Flask server with API routes
- `feature_extractor.py` - MediaPipe-based facial feature extraction
- `calculate_probability.py` - Health condition detection algorithms
- `requirements.txt` - Python dependencies

## Next Steps

- Add authentication middleware
- Add database integration for patient history
- Add more disease detection algorithms
- Implement caching for faster response times


