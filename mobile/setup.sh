#!/bin/bash

echo "============================================"
echo "QuickCheck Flutter App Setup"
echo "============================================"
echo ""

echo "[1/2] Cleaning previous builds..."
flutter clean
echo "✓ Clean complete"
echo ""

echo "[2/2] Installing Flutter dependencies..."
flutter pub get
if [ $? -ne 0 ]; then
    echo "ERROR: Failed to install dependencies"
    exit 1
fi
echo "✓ Dependencies installed"
echo ""

echo "============================================"
echo "Setup Complete! 🎉"
echo "============================================"
echo ""
echo "Next steps:"
echo "  1. Setup Firebase (see SETUP.md)"
echo "  2. Add google-services.json to android/app/"
echo "  3. Update API URLs in lib/services/api_service.dart"
echo "  4. Run: flutter run"
echo ""

