@echo off
echo ============================================
echo  Metronome Pro - Project Setup
echo ============================================
echo.

REM Check Flutter is installed
where flutter >nul 2>nul
if %ERRORLEVEL% neq 0 (
    echo ERROR: Flutter is not installed or not in PATH.
    echo.
    echo Install Flutter from: https://docs.flutter.dev/get-started/install
    echo After installing, ensure 'flutter' is in your system PATH.
    pause
    exit /b 1
)

echo [1/5] Flutter version:
flutter --version
echo.

echo [2/5] Creating platform runners (ios, android, windows, macos, linux)...
flutter create --platforms=ios,android,windows,macos,linux .
echo.

echo [3/5] Getting dependencies...
flutter pub get
echo.

echo [4/5] Generating click sound assets...
dart run tool/generate_click_sounds.dart
echo.

echo [5/5] Running Flutter doctor...
flutter doctor
echo.

echo ============================================
echo  Setup complete!
echo.
echo  To run the app:
echo    flutter run              (default device)
echo    flutter run -d windows   (Windows desktop)
echo    flutter run -d macos     (macOS desktop)
echo    flutter run -d linux     (Linux desktop)
echo.
echo  IMPORTANT: After setup, add these to your
echo  iOS Info.plist and Android Manifest:
echo    - Microphone permission (for tuner)
echo    - Bluetooth permission (for wearables)
echo    - Background audio mode (iOS)
echo ============================================
pause
