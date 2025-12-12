#!/bin/bash

echo "============================================"
echo "QuickCheck Flask Server Setup"
echo "============================================"
echo ""

echo "[1/4] Creating virtual environment..."
python3 -m venv venv
if [ $? -ne 0 ]; then
    echo "ERROR: Failed to create virtual environment"
    exit 1
fi
echo "✓ Virtual environment created"
echo ""

echo "[2/4] Activating virtual environment..."
source venv/bin/activate
echo "✓ Virtual environment activated"
echo ""

echo "[3/4] Installing dependencies..."
pip install -r requirements.txt
if [ $? -ne 0 ]; then
    echo "ERROR: Failed to install dependencies"
    exit 1
fi
echo "✓ Dependencies installed"
echo ""

echo "[4/4] Creating .env file..."
if [ ! -f .env ]; then
    cat > .env << 'EOF'
# Flask Server Environment Variables
FLASK_ENV=development
FLASK_DEBUG=True
SECRET_KEY=dev-secret-key-change-in-production
PORT=5000

# Groq API Configuration
GROQ_API_KEY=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

# File Upload Configuration
MAX_CONTENT_LENGTH=52428800
EOF
    echo "✓ .env file created"
else
    echo "✓ .env file already exists"
fi
echo ""

echo "============================================"
echo "Setup Complete! 🎉"
echo "============================================"
echo ""
echo "To start the server:"
echo "  1. Run: source venv/bin/activate"
echo "  2. Run: python app.py"
echo ""

