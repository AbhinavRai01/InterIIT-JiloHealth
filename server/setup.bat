@echo off
echo ============================================
echo QuickCheck Flask Server Setup
echo ============================================
echo.

echo [1/4] Creating virtual environment...
python -m venv venv
if %errorlevel% neq 0 (
    echo ERROR: Failed to create virtual environment
    pause
    exit /b 1
)
echo ✓ Virtual environment created
echo.

echo [2/4] Activating virtual environment...
call venv\Scripts\activate
echo ✓ Virtual environment activated
echo.

echo [3/4] Installing dependencies...
pip install -r requirements.txt
if %errorlevel% neq 0 (
    echo ERROR: Failed to install dependencies
    pause
    exit /b 1
)
echo ✓ Dependencies installed
echo.

echo [4/4] Creating .env file...
if not exist .env (
    (
        echo # Flask Server Environment Variables
        echo FLASK_ENV=development
        echo FLASK_DEBUG=True
        echo SECRET_KEY=dev-secret-key-change-in-production
        echo PORT=5000
        echo.
        echo # Groq API Configuration
        echo GROQ_API_KEY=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
        echo.
        echo # File Upload Configuration
        echo MAX_CONTENT_LENGTH=52428800
    ) > .env
    echo ✓ .env file created
) else (
    echo ✓ .env file already exists
)
echo.

echo ============================================
echo Setup Complete! 🎉
echo ============================================
echo.
echo To start the server:
echo   1. Run: venv\Scripts\activate
echo   2. Run: python app.py
echo.
pause

