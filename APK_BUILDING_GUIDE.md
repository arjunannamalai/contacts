# APK Building and Installation Guide

## Overview
This guide explains how to build the Group Messaging App as an Android APK file that can be installed on Android devices.

## Prerequisites Checklist

- [ ] Flutter SDK 3.44.1 installed
- [ ] Android SDK installed and configured
- [ ] Java Development Kit (JDK) 17+ installed
- [ ] Minimum 5GB free disk space
- [ ] Android device or emulator for testing

## Quick Build (If Android SDK is already set up)

```bash
cd /Users/arjun/Downloads/test/contacts
flutter build apk --release
```

The APK will be located at:
```
build/app/outputs/flutter-apk/app-release.apk
```

## Method 1: Automated Setup (Recommended for First Time)

### On macOS or Linux:

```bash
cd /Users/arjun/Downloads/test/contacts
chmod +x setup_android.sh
./setup_android.sh
```

This script will:
1. Check Flutter installation
2. Detect Android SDK
3. Offer to install Android SDK automatically (if not present)
4. Configure Flutter with Android SDK
5. Run `flutter doctor` to verify setup

Then build:
```bash
flutter build apk --release
```

## Method 2: Manual Setup

### Step 1: Install Android Studio

1. Download from: https://developer.android.com/studio
2. Install and launch Android Studio
3. Go through initial setup wizard
4. Select "Standard Installation"
5. Accept SDK components installation

### Step 2: Configure Flutter

```bash
# Find Android SDK location (usually ~/Library/Android/sdk on macOS)
flutter config --android-sdk=~/Library/Android/sdk

# Verify setup
flutter doctor
```

All checkmarks should show ✓ (except possibly iOS if not relevant)

### Step 3: Build APK

```bash
cd /Users/arjun/Downloads/test/contacts

# Clean previous build
flutter clean

# Get dependencies
flutter pub get

# Build release APK
flutter build apk --release
```

## Method 3: Cloud Build (Using GitHub)

No local Android SDK needed! Uses GitHub Actions:

1. Push code to GitHub repository
2. GitHub automatically builds APK in cloud
3. Download APK from Actions artifacts

### Setup:
```bash
# Initialize git repo (if not already done)
cd /Users/arjun/Downloads/test/contacts
git init
git remote add origin https://github.com/YOUR_USERNAME/contacts.git

# Push code
git push -u origin main
```

GitHub Actions will automatically build and provide APK download link.

## Build Variations

### Debug APK (for development/testing)
```bash
flutter build apk --debug
```
- Larger file size
- Contains debug symbols
- Can be used for testing on devices

### Release APK (for distribution)
```bash
flutter build apk --release
```
- Optimized and minified
- Smaller file size
- Ready for app store distribution

### Split APKs by Architecture
```bash
flutter build apk --release --split-per-abi
```

Generates separate APKs:
- `app-armeabi-v7a-release.apk` (32-bit ARM)
- `app-arm64-v8a-release.apk` (64-bit ARM) ← Most modern devices
- `app-x86_64-release.apk` (Intel/x86)

**Recommendation**: Use split APKs for smaller downloads

## Installation on Android Device

### Method 1: Using ADB (Android Debug Bridge)

```bash
# List connected devices
adb devices

# Install APK
adb install build/app/outputs/flutter-apk/app-release.apk

# Launch app
adb shell am start -n com.example.contacts/.MainActivity
```

### Method 2: Direct APK Installation

1. Transfer `app-release.apk` to Android device
2. Open file manager on device
3. Locate and tap the APK file
4. Tap "Install"
5. Grant permissions if prompted
6. Launch app

### Method 3: Google Play Store (Production)

1. Create Google Play Developer account ($25 one-time)
2. Sign APK with release keystore (see "Signing APK" section)
3. Create app listing on Google Play Console
4. Upload APK and manage release

## Signing APK for Distribution

Required for publishing to Google Play Store.

### Generate Keystore

```bash
keytool -genkey -v -keystore ~/contacts-key.jks \
  -keyalg RSA -keysize 2048 -validity 10000 \
  -alias contacts-key
```

When prompted:
- **Keystore Password**: Create a strong password (remember it!)
- **Key Password**: Same as keystore password
- **First/Last Name**: Your name
- **Organization**: Company name
- **City**: Your city
- **State**: Your state
- **Country**: Your country (2-letter code, e.g., US)

### Create key.properties

Create `android/key.properties`:
```properties
storePassword=YOUR_KEYSTORE_PASSWORD
keyPassword=YOUR_KEY_PASSWORD
keyAlias=contacts-key
storeFile=/Users/YOUR_USERNAME/contacts-key.jks
```

### Build Signed APK

```bash
flutter build apk --release
```

Flutter will automatically use `key.properties` if it exists.

## Troubleshooting

### Issue: "No Android SDK found"
```bash
# Solution 1: Set ANDROID_HOME
export ANDROID_HOME=~/Library/Android/sdk
export PATH=$ANDROID_HOME/cmdline-tools/latest/bin:$PATH

# Solution 2: Configure Flutter
flutter config --android-sdk=~/Library/Android/sdk
```

### Issue: "Gradle build failed"
```bash
# Clean and rebuild
flutter clean
rm -rf build/
flutter pub get
flutter build apk --release
```

### Issue: "Gradle wrapper permission denied"
```bash
chmod +x android/gradlew
flutter build apk --release
```

### Issue: "Android SDK at ~/.android-sdk does not have platform-tools installed"
```bash
# Install missing components
sdkmanager platform-tools
sdkmanager "platforms;android-34"
sdkmanager "build-tools;34.0.0"
```

### Issue: "App crashes on first launch"
- Check device has 100MB+ storage available
- Clear app data: `adb shell pm clear com.example.contacts`
- Reinstall APK
- Check logcat: `adb logcat`

### Issue: "Build takes very long"
- First build is slow (downloads dependencies)
- Subsequent builds are faster
- Use `--verbose` flag to see build progress: `flutter build apk --verbose --release`

## APK File Information

After successful build:

```
File: app-release.apk
Size: ~40-60 MB (depends on architecture)
Format: ZIP archive containing Android app components
Installable on: Android 5.0 (API 21) and above
Target: Android 14 (API 34)
```

### What's inside APK:
- Dart VM and runtime
- Flutter framework
- App code and resources
- Native libraries for ARM
- SQLite database driver

## Performance Tips

- **Skip minification** for debug faster: `flutter build apk --debug`
- **Use gradle cache**: First build caches dependencies for faster subsequent builds
- **Parallel builds**: `flutter build apk --release -j 4`

## Verification

After building, verify APK:

```bash
# Check APK exists
ls -lh build/app/outputs/flutter-apk/app-release.apk

# Verify APK integrity
zipinfo -1 build/app/outputs/flutter-apk/app-release.apk | head -20

# Check APK size
du -h build/app/outputs/flutter-apk/app-release.apk
```

## Distribution Channels

### 1. Direct APK Distribution
- Share APK file via email, cloud storage, etc.
- Users install manually
- Works for any APK

### 2. Google Play Store
- Most common way
- Automatic updates
- Requires:
  - Google Play Developer account ($25)
  - Signed APK
  - App store listing
  - Privacy policy

### 3. Alternative App Stores
- Amazon Appstore
- Samsung Galaxy Store
- Huawei AppGallery
- F-Droid (for open-source)

### 4. Enterprise Distribution
- Internal app portal
- Device management solutions
- Mobile Device Management (MDM)

## Next Steps

1. ✅ Build APK: `flutter build apk --release`
2. ✅ Test on device: Install and run
3. ✅ Collect feedback: Fix issues
4. ✅ Publish: Upload to app store or share

## Support & Resources

- [Flutter Build Documentation](https://flutter.dev/docs/deployment/android)
- [Android App Publishing](https://developer.android.com/distribute)
- [Google Play Console Help](https://support.google.com/googleplay/android-developer)
- [Advanced APK Optimization](https://developer.android.com/guide/app-bundle)

---

**Last Updated**: 2026-06-08  
**Flutter Version**: 3.44.1  
**Target Android**: API 34 (Android 14)
