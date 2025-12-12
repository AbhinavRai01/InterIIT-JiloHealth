from flask import Flask, jsonify, request
from flask_cors import CORS
import os
import cv2
import numpy as np
from dotenv import load_dotenv
from feature_extractor import FacialFeatureExtractor
from calculate_probability import HealthAnalyzer
from langchain_groq import ChatGroq
from langchain_core.prompts import PromptTemplate

# Load environment variables from .env file
load_dotenv()

app = Flask(__name__)
CORS(app)  # Enable CORS for all routes

# Configuration
app.config['SECRET_KEY'] = os.environ.get('SECRET_KEY', 'dev-secret-key-change-in-production')
app.config['DEBUG'] = os.environ.get('FLASK_DEBUG', 'True') == 'True'
app.config['MAX_CONTENT_LENGTH'] = int(os.environ.get('MAX_CONTENT_LENGTH', 50 * 1024 * 1024))  # 50MB default

# Groq API Configuration
GROK_API_KEY = os.environ.get('GROQ_API_KEY', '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')

if not GROK_API_KEY or GROK_API_KEY == 'your-groq-api-key-here':
    print("⚠️  WARNING: GROQ_API_KEY not set in environment variables!")
    print("   Using fallback key. Set GROQ_API_KEY in .env file for production.")

# Initialize feature extractor and health analyzer
feature_extractor = FacialFeatureExtractor()
health_analyzer = HealthAnalyzer()

# Initialize Groq LLM
print("🚀 Connecting to Groq Cloud API...")
try:
    llm = ChatGroq(
        temperature=0.1,             # Keep low for consistent medical advice
        model_name="llama-3.3-70b-versatile",  # The model running on Groq's cloud
        api_key=GROK_API_KEY
    )
    print("✅ Connected to Llama 3 (Cloud API)!")
except Exception as e:
    print(f"❌ Error connecting to Groq: {e}")
    print("   Check your GROQ_API_KEY in .env file")
    llm = None

@app.route('/')
def home():
    """Health check endpoint"""
    return jsonify({
        'status': 'success',
        'message': 'Jilo Health Flask Server is running',
        'version': '1.0.0'
    })

@app.route('/api/health', methods=['GET'])
def health_check():
    """Health check endpoint"""
    return jsonify({
        'status': 'healthy',
        'service': 'Jilo Health API'
    })

@app.route('/api/test', methods=['GET', 'POST'])
def test_endpoint():
    """Test endpoint for API connectivity"""
    if request.method == 'GET':
        return jsonify({
            'status': 'success',
            'message': 'GET request successful',
            'method': 'GET'
        })
    elif request.method == 'POST':
        data = request.get_json() or {}
        return jsonify({
            'status': 'success',
            'message': 'POST request successful',
            'method': 'POST',
            'received_data': data
        })

@app.route('/api/extract', methods=['POST'])
def extract_features():
    """
    Extract facial features from 4 uploaded images
    
    Expected form data:
    - face_image: Full face image
    - eyes_image: Eyes image (with lower eyelid visible)
    - teeth_image: Teeth/gum image (with smile)
    - tongue_image: Tongue image (with mouth open)
    
    Returns:
    JSON with base64 encoded extracted feature images
    """
    try:
        # Check if all required files are present
        required_files = ['face_image', 'eyes_image', 'teeth_image', 'tongue_image']
        for file_key in required_files:
            if file_key not in request.files:
                return jsonify({
                    'status': 'error',
                    'message': f'Missing required file: {file_key}'
                }), 400
        
        # Read and decode images
        def read_image_from_request(file_key):
            file = request.files[file_key]
            # Read file as bytes
            file_bytes = np.frombuffer(file.read(), np.uint8)
            # Decode image
            image = cv2.imdecode(file_bytes, cv2.IMREAD_COLOR)
            if image is None:
                raise ValueError(f"Failed to decode {file_key}")
            return image
        
        face_img = read_image_from_request('face_image')
        eye_img = read_image_from_request('eyes_image')
        teeth_img = read_image_from_request('teeth_image')
        tongue_img = read_image_from_request('tongue_image')
        
        # Process images using feature extractor
        results = feature_extractor.process_four_images(
            face_img=face_img,
            eye_img=eye_img,
            teeth_gum_img=teeth_img,
            tongue_img=tongue_img
        )
        
        # Convert results to base64
        response_data = {}
        for key, img in results.items():
            if img is not None:
                response_data[key] = feature_extractor.image_to_base64(img)
            else:
                response_data[key] = None
        
        return jsonify({
            'status': 'success',
            'message': 'Features extracted successfully',
            'data': response_data
        }), 200
        
    except ValueError as ve:
        return jsonify({
            'status': 'error',
            'message': str(ve)
        }), 400
    except Exception as e:
        return jsonify({
            'status': 'error',
            'message': f'An error occurred: {str(e)}'
        }), 500

@app.route('/api/detect', methods=['POST'])
def detect_diseases():
    """
    Detect health conditions from extracted facial features
    
    Expected form data (same as /api/extract):
    - face_image: Full face image
    - eyes_image: Eyes image
    - teeth_image: Teeth image
    - tongue_image: Tongue image
    
    Returns:
    JSON with health analysis including:
    - Risk levels for anemia, jaundice, dental issues, tongue issues
    - Overall health score
    - Recommendations
    - Extracted feature images (base64)
    """
    try:
        # Check if all required files are present
        required_files = ['face_image', 'eyes_image', 'teeth_image', 'tongue_image']
        for file_key in required_files:
            if file_key not in request.files:
                return jsonify({
                    'status': 'error',
                    'message': f'Missing required file: {file_key}'
                }), 400
        
        # Read and decode images
        def read_image_from_request(file_key):
            file = request.files[file_key]
            file_bytes = np.frombuffer(file.read(), np.uint8)
            image = cv2.imdecode(file_bytes, cv2.IMREAD_COLOR)
            if image is None:
                raise ValueError(f"Failed to decode {file_key}")
            return image
        
        face_img = read_image_from_request('face_image')
        eye_img = read_image_from_request('eyes_image')
        teeth_img = read_image_from_request('teeth_image')
        tongue_img = read_image_from_request('tongue_image')
        
        print("🔬 Step 1: Extracting features...")
        # Process images using feature extractor
        extracted_features = feature_extractor.process_four_images(
            face_img=face_img,
            eye_img=eye_img,
            teeth_gum_img=teeth_img,
            tongue_img=tongue_img
        )
        
        # Convert extracted features to base64 for response
        extracted_data = {}
        for key, img in extracted_features.items():
            if img is not None:
                extracted_data[key] = feature_extractor.image_to_base64(img)
            else:
                extracted_data[key] = None
        
        print("🩺 Step 2: Analyzing health conditions...")
        # Run health analysis on extracted features (include face for better jaundice detection)
        health_results = health_analyzer.analyze_all(
            left_eye_img=extracted_features.get('left_eye'),
            right_eye_img=extracted_features.get('right_eye'),
            teeth_img=extracted_features.get('teeth_gum'),
            tongue_img=extracted_features.get('tongue'),
            face_img=extracted_features.get('face')  # Pass face for improved jaundice analysis
        )
        
        print("✅ Analysis complete!")
        
        # Return combined response
        return jsonify({
            'status': 'success',
            'message': 'Health analysis completed successfully',
            'extracted_features': extracted_data,
            'health_analysis': health_results
        }), 200
        
    except ValueError as ve:
        return jsonify({
            'status': 'error',
            'message': str(ve)
        }), 400
    except Exception as e:
        print(f"❌ Error: {str(e)}")
        return jsonify({
            'status': 'error',
            'message': f'An error occurred: {str(e)}'
        }), 500

@app.route('/api/diagnose', methods=['POST'])
def diagnose():
    """
    Generate AI diagnosis using Groq Llama 3 based on patient data and ML probabilities
    
    Expected JSON:
    {
        "patient_data": {
            "age": 30,
            "sex": "Male",
            "height": 175,
            "weight": 70,
            "history": "No major conditions",
            "symptoms": "Mild headache"
        },
        "ml_probabilities": {
            "anemia": {"risk_level": "low", "score": 15.0, "confidence": 75},
            "jaundice": {"risk_level": "high", "score": 80.0, "confidence": 85},
            ...
        },
        "language": "en" or "hi"
    }
    
    Returns:
    {
        "diagnosis": "AI-generated diagnosis and recommendations"
    }
    """
    try:
        data = request.json
        
        # 1. Get Data from Flutter
        patient = data.get("patient_data", {})
        ml_results = data.get("ml_probabilities", {})
        language = data.get("language", "en")  # Default to English
        
        # 2. Format ML results for the prompt
        probs_lines = []
        for condition, result in ml_results.items():
            if isinstance(result, dict) and 'risk_level' in result:
                risk = result.get('risk_level', 'unknown')
                score = result.get('score', 0)
                confidence = result.get('confidence', 0)
                probs_lines.append(f"- {condition.upper()}: {risk.upper()} risk (Score: {score:.1f}, Confidence: {confidence}%)")
        
        probs_str = "\n".join(probs_lines) if probs_lines else "No ML results provided"
        
        # 3. Determine language instructions
        if language == "hi":
            language_instruction = """
LANGUAGE REQUIREMENT:
You MUST respond entirely in Hindi (हिंदी). Use Devanagari script for all text.
Write the entire diagnostic report in Hindi language.
"""
            response_language = "Hindi (हिंदी)"
        else:
            language_instruction = """
LANGUAGE REQUIREMENT:
Respond in English.
"""
            response_language = "English"
        
        # 4. Create the Prompt Template
        template = f"""
You are an expert medical diagnostic assistant.
Analyze the patient data and AI-detected probabilities to suggest a diagnosis.

{language_instruction}

PATIENT PROFILE:
- Age: {{age}}
- Sex: {{sex}}
- Height: {{height}} cm
- Weight: {{weight}} kg
- Medical History: {{history}}
- Current Symptoms: {{symptoms}}

AI IMAGE ANALYSIS RESULTS:
{{probabilities}}

INSTRUCTIONS:
1. Analyze the AI probabilities. Image models can have false positives.
2. Compare the high-probability image results with the patient's symptoms.
3. If the image result conflicts with symptoms (e.g., "Jaundice" detected but no liver symptoms), note this discrepancy.
4. Provide a differential diagnosis and recommended next steps.
5. Keep the response concise, professional, and actionable.
6. Always recommend consulting a healthcare professional for confirmation.
7. IMPORTANT: Write your entire response in {response_language}.

DIAGNOSTIC REPORT:
"""
        
        prompt = PromptTemplate(
            template=template,
            input_variables=["age", "sex", "height", "weight", "history", "symptoms", "probabilities"]
        )
        
        # 4. Create the Chain (Prompt -> API Call)
        chain = prompt | llm
        
        # 5. Make the API Call
        print("🤖 Generating diagnosis with Groq...")
        response = chain.invoke({
            "age": patient.get('age', 'Unknown'),
            "sex": patient.get('sex', 'Unknown'),
            "height": patient.get('height', 'Unknown'),
            "weight": patient.get('weight', 'Unknown'),
            "history": patient.get('history', 'None'),
            "symptoms": patient.get('symptoms', 'None'),
            "probabilities": probs_str
        })
        
        print("✅ Diagnosis generated!")
        
        # 6. Return Result to Flutter
        return jsonify({
            "status": "success",
            "diagnosis": response.content
        }), 200
    
    except Exception as e:
        print(f"❌ Diagnosis error: {str(e)}")
        return jsonify({
            "status": "error",
            "error": str(e)
        }), 500


@app.route('/api/chat', methods=['POST'])
def chat():
    """
    Medical chat endpoint using Groq Llama 3
    
    Expected JSON:
    {
        "message": "What are the symptoms of anemia?",
        "language": "en" or "hi",
        "conversation_history": [
            {"role": "user", "content": "Previous question"},
            {"role": "assistant", "content": "Previous answer"}
        ]
    }
    
    Returns:
    {
        "response": "AI response to the question"
    }
    """
    try:
        data = request.json
        user_message = data.get("message", "")
        language = data.get("language", "en")  # Default to English
        
        if not user_message:
            return jsonify({
                "status": "error",
                "error": "No message provided"
            }), 400
        
        # Determine language instructions
        if language == "hi":
            language_instruction = """
LANGUAGE REQUIREMENT:
You MUST respond entirely in Hindi (हिंदी). Use Devanagari script for all text.
Write your entire response in Hindi language.
"""
            response_language = "Hindi (हिंदी)"
        else:
            language_instruction = """
LANGUAGE REQUIREMENT:
Respond in English.
"""
            response_language = "English"
        
        # Create medical chat prompt
        chat_template = f"""
You are a knowledgeable medical assistant helping users understand health-related questions.

{language_instruction}

GUIDELINES:
1. Provide accurate, evidence-based medical information
2. Be empathetic and clear in your explanations
3. Always recommend consulting a healthcare professional for diagnosis or treatment
4. If asked about serious symptoms, urge immediate medical attention
5. Keep responses concise (3-5 paragraphs maximum)
6. Use simple language that non-medical people can understand
7. IMPORTANT: Write your entire response in {response_language}.

USER QUESTION:
{{question}}

YOUR RESPONSE:
"""
        
        prompt = PromptTemplate(
            template=chat_template,
            input_variables=["question"]
        )
        
        # Create chain
        chain = prompt | llm
        
        # Generate response
        print(f"💬 Processing chat: {user_message[:50]}...")
        response = chain.invoke({"question": user_message})
        
        print("✅ Chat response generated!")
        
        return jsonify({
            "status": "success",
            "response": response.content
        }), 200
    
    except Exception as e:
        print(f"❌ Chat error: {str(e)}")
        return jsonify({
            "status": "error",
            "error": str(e)
        }), 500


if __name__ == '__main__':
    port = int(os.environ.get('PORT', 5000))
    app.run(host='0.0.0.0', port=port, debug=app.config['DEBUG'])


