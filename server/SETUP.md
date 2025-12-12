# Flask Server Setup Guide

## 📋 Quick Setup

### 1. Create Virtual Environment
```bash
python -m venv venv
```

### 2. Activate Virtual Environment
```bash
# Windows:
venv\Scripts\activate

# macOS/Linux:
source venv/bin/activate
```

### 3. Install Dependencies
```bash
pip install -r requirements.txt
```

### 4. Create .env File

Create a file named `.env` in the `server/` directory with:

```env
# Flask Configuration
FLASK_ENV=development
FLASK_DEBUG=True
SECRET_KEY=dev-secret-key-change-in-production
PORT=5000

# Groq API Configuration
# Get your key from: https://console.groq.com/
GROQ_API_KEY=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

# File Upload Configuration
MAX_CONTENT_LENGTH=52428800
```

**Note:** The GROQ_API_KEY above is the current working key. You can:
- Keep using this key
- Or get your own from [console.groq.com](https://console.groq.com/)

### 5. Run the Server
```bash
python app.py
```

You should see:
```
🚀 Connecting to Groq Cloud API...
✅ Connected to Llama 3 (Cloud API)!
 * Running on http://0.0.0.0:5000
```

## 🧪 Testing

Test the server is working:
```bash
curl http://localhost:5000/
```

Expected response:
```json
{
  "status": "success",
  "message": "Jilo Health Flask Server is running",
  "version": "1.0.0"
}
```

## 🔒 Security Notes

- ✅ `.env` file is already in `.gitignore`
- ✅ Never commit API keys to git
- ✅ Use environment variables for all secrets
- ✅ Change `SECRET_KEY` in production

## 🐛 Troubleshooting

### Error: "Module not found"
```bash
# Make sure virtual environment is activated
venv\Scripts\activate  # Windows
source venv/bin/activate  # Mac/Linux

# Reinstall dependencies
pip install -r requirements.txt
```

### Error: "GROQ_API_KEY not set"
1. Create `.env` file in `server/` directory
2. Add line: `GROQ_API_KEY=your-key-here`
3. Restart Flask server

### Error: MediaPipe or OpenCV issues
```bash
pip uninstall mediapipe opencv-python-headless numpy
pip install mediapipe==0.10.11 opencv-python-headless==4.10.0.84 numpy==1.24.4
```

## 📦 Installed Packages

- Flask 3.0.0 - Web framework
- flask-cors 4.0.0 - CORS support
- mediapipe 0.10.11 - Facial feature extraction
- opencv-python-headless 4.10.0 - Image processing
- numpy 1.24.4 - Numerical computations
- langchain 0.1.5 - LLM orchestration
- langchain-groq 0.0.1 - Groq integration
- python-dotenv 1.0.0 - Environment variable management

## 🚀 Production Deployment

For production, update `.env`:
```env
FLASK_ENV=production
FLASK_DEBUG=False
SECRET_KEY=use-a-strong-random-secret-key
GROQ_API_KEY=your-production-groq-key
ALLOWED_ORIGINS=https://yourdomain.com
```

And run with Gunicorn:
```bash
pip install gunicorn
gunicorn -w 4 -b 0.0.0.0:5000 app:app
```

