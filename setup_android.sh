#!/bin/bash

# Group Messaging App - Android SDK Setup Script
# This script helps set up Android SDK for building the Flutter app

set -e

echo "========================================"
echo "Group Messaging App - Setup Script"
echo "========================================"
echo ""

# Detect macOS or Linux
if [[ "$OSTYPE" == "darwin"* ]]; then
    PLATFORM="macOS"
    DEFAULT_SDK_PATH="$HOME/android-sdk"
elif [[ "$OSTYPE" == "linux-gnu"* ]]; then
    PLATFORM="Linux"
    DEFAULT_SDK_PATH="$HOME/android-sdk"
else
    echo "Unsupported platform: $OSTYPE"
    exit 1
fi

echo "Detected Platform: $PLATFORM"
echo ""

# Check if Flutter is installed
if ! command -v flutter &> /dev/null; then
    echo "❌ Flutter is not installed!"
    echo "Please install Flutter from: https://flutter.dev/docs/get-started/install"
    exit 1
fi

echo "✅ Flutter is installed"
echo "   Version: $(flutter --version | head -1)"
echo ""

# Check if Android SDK is already configured
if [ ! -z "$ANDROID_HOME" ] && [ -d "$ANDROID_HOME" ]; then
    echo "✅ Android SDK found at: $ANDROID_HOME"
    echo ""
    echo "Running: flutter doctor"
    flutter doctor
    exit 0
fi

# Offer to install Android SDK
echo "⚠️  Android SDK is not configured"
echo ""
echo "Options:"
echo "1. Install Android SDK (requires ~5GB disk space)"
echo "2. Use existing Android SDK at custom location"
echo "3. Install Android Studio (includes Android SDK)"
echo ""
read -p "Enter your choice (1-3): " choice

case $choice in
    1)
        echo ""
        echo "Installing Android SDK..."
        echo "This will download Android SDK Command-line tools (~1-2GB)"
        echo ""
        
        # Create SDK directory
        mkdir -p "$DEFAULT_SDK_PATH"
        cd "$DEFAULT_SDK_PATH"
        
        echo "Downloading Android SDK command-line tools..."
        # Download Android SDK command-line tools
        if [[ "$PLATFORM" == "macOS" ]]; then
            SDK_URL="https://dl.google.com/android/repository/commandlinetools-mac-11076708_latest.zip"
        else
            SDK_URL="https://dl.google.com/android/repository/commandlinetools-linux-11076708_latest.zip"
        fi
        
        curl -o cmdline-tools.zip "$SDK_URL"
        
        echo "Extracting..."
        unzip -q cmdline-tools.zip
        rm cmdline-tools.zip
        
        # Create proper directory structure
        mkdir -p "$DEFAULT_SDK_PATH/cmdline-tools/latest"
        mv cmdline-tools/* "$DEFAULT_SDK_PATH/cmdline-tools/latest/"
        
        echo "Installing SDK components..."
        "$DEFAULT_SDK_PATH/cmdline-tools/latest/bin/sdkmanager" \
            --sdk_root="$DEFAULT_SDK_PATH" \
            "platforms;android-34" \
            "build-tools;34.0.0" \
            "platform-tools" \
            "emulator"
        
        echo ""
        echo "Setting up environment variables..."
        export ANDROID_HOME="$DEFAULT_SDK_PATH"
        export PATH="$ANDROID_HOME/cmdline-tools/latest/bin:$PATH"
        
        # Add to ~/.zshrc or ~/.bash_profile
        if [[ -f "$HOME/.zshrc" ]]; then
            echo "export ANDROID_HOME=\"$DEFAULT_SDK_PATH\"" >> "$HOME/.zshrc"
            echo "export PATH=\"\$ANDROID_HOME/cmdline-tools/latest/bin:\$PATH\"" >> "$HOME/.zshrc"
            source "$HOME/.zshrc"
        elif [[ -f "$HOME/.bash_profile" ]]; then
            echo "export ANDROID_HOME=\"$DEFAULT_SDK_PATH\"" >> "$HOME/.bash_profile"
            echo "export PATH=\"\$ANDROID_HOME/cmdline-tools/latest/bin:\$PATH\"" >> "$HOME/.bash_profile"
            source "$HOME/.bash_profile"
        fi
        
        # Configure Flutter
        flutter config --android-sdk="$DEFAULT_SDK_PATH"
        
        echo "✅ Android SDK installed successfully!"
        echo ""
        ;;
    
    2)
        echo ""
        read -p "Enter the path to your Android SDK: " sdk_path
        
        if [ ! -d "$sdk_path" ]; then
            echo "❌ Directory not found: $sdk_path"
            exit 1
        fi
        
        export ANDROID_HOME="$sdk_path"
        flutter config --android-sdk="$sdk_path"
        
        echo "✅ Android SDK configured: $sdk_path"
        echo ""
        ;;
    
    3)
        echo ""
        echo "Please download Android Studio from:"
        echo "https://developer.android.com/studio"
        echo ""
        echo "After installation, run this script again."
        exit 0
        ;;
    
    *)
        echo "Invalid choice"
        exit 1
        ;;
esac

# Verify installation
echo "Running: flutter doctor"
echo ""
flutter doctor

echo ""
echo "========================================"
echo "Setup Complete!"
echo "========================================"
echo ""
echo "Next steps:"
echo "1. If Flutter doctor shows all ✓, you're ready to build!"
echo "2. Run: flutter build apk --release"
echo "3. APK will be saved to: build/app/outputs/flutter-apk/app-release.apk"
echo ""
