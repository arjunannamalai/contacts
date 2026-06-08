# Group Messaging App - Setup and Build Instructions

## Prerequisites

- Flutter SDK (version 3.12.1 or later) - Already installed ✓
- Android SDK (needs to be installed)
- Java Development Kit (JDK)
- Android Studio (recommended) OR Command-line tools

## Project Features

✅ **Admin Panel**
- Admin login and registration
- Create groups
- Add members to groups
- Send messages to groups
- View group members

✅ **User Features**
- User login and registration  
- View assigned groups
- Read-only message viewing
- Cannot send messages (read-only mode)

✅ **Database**
- Local SQLite database for data persistence
- Supports multiple users
- Group management
- Message history

## Installation Steps

### Step 1: Install Android SDK (if not already installed)

#### Option A: Using Android Studio (Recommended)
1. Download Android Studio from: https://developer.android.com/studio
2. Install Android Studio
3. On first launch, Android Studio will guide you through SDK setup
4. Install Android SDK and tools when prompted

#### Option B: Using Command-line tools
1. Download Android SDK command-line tools from: https://developer.android.com/studio
2. Extract to a directory (e.g., `/Users/arjun/android-sdk`)
3. Set environment variables:

```bash
export ANDROID_HOME="/Users/arjun/android-sdk"
export PATH="$ANDROID_HOME/cmdline-tools/latest/bin:$PATH"
```

4. Install SDK components:
```bash
sdkmanager --sdk_root=/Users/arjun/android-sdk "platforms;android-34"
sdkmanager --sdk_root=/Users/arjun/android-sdk "build-tools;34.0.0"
sdkmanager --sdk_root=/Users/arjun/android-sdk "platform-tools"
sdkmanager --sdk_root=/Users/arjun/android-sdk "emulator"
```

### Step 2: Configure Flutter with Android SDK

After installing Android SDK, tell Flutter where it is:

```bash
flutter config --android-sdk=/path/to/android-sdk
```

Example:
```bash
flutter config --android-sdk=/Users/arjun/android-sdk
```

### Step 3: Verify Installation

```bash
flutter doctor
```

Ensure you see checkmarks (✓) next to:
- Flutter
- Android toolchain

## Building the APK

### Debug APK (for testing)
```bash
cd /Users/arjun/Downloads/test/contacts
flutter build apk --debug
```

The output APK will be at:
```
build/app/outputs/flutter-apk/app-debug.apk
```

### Release APK (for distribution) - Recommended
```bash
cd /Users/arjun/Downloads/test/contacts
flutter build apk --release
```

The output APK will be at:
```
build/app/outputs/flutter-apk/app-release.apk
```

## Testing the App

### On Android Emulator
1. Start an Android emulator using Android Studio
2. Run the app:
```bash
flutter run
```

### On Physical Device
1. Enable USB Debugging on your Android device
2. Connect device via USB
3. List connected devices:
```bash
flutter devices
```
4. Run the app:
```bash
flutter run
```

### On Android Studio
1. Open the project in Android Studio (File → Open → select project folder)
2. Click "Run" → "Run 'app'" or press Shift+F10

## App Usage

### Admin Account Setup
1. Launch the app
2. Select "Create Account" tab
3. Enter credentials
4. **Check "Register as Admin"** checkbox
5. Create account
6. Login with admin credentials

### Admin Dashboard
- **My Groups Tab**: View all groups created
- **Manage Users Tab**: Placeholder for future user management
- **+ Button**: Create a new group
  - Enter group name and description
  - Group is created with admin as first member

### Group Management
1. From admin dashboard, tap on a group
2. Go to "Members" tab:
   - View all group members
   - Tap "Add Member" button
   - Enter username (requires knowing the user ID currently)
3. Go to "Messages" tab:
   - View all messages in the group
   - Type message and tap send button
   - Only admins can send messages from this view

### User Account Setup
1. Launch the app
2. Select "Create Account" tab
3. Enter credentials
4. **DO NOT check "Register as Admin"**
5. Create account
6. Login with user credentials

### User View
- **My Groups Tab**: Shows all groups user is member of
- Tap on any group to view messages
- **Messages Tab**: View-only messages (users cannot send messages)
- All messages are read-only

## Project Structure

```
lib/
├── main.dart                    # Main app entry point
├── models/                      # Data models
│   ├── user.dart
│   ├── group.dart
│   ├── group_member.dart
│   ├── message.dart
│   └── index.dart
├── services/
│   └── database_service.dart   # SQLite database operations
├── providers/
│   ├── auth_provider.dart      # Authentication state management
│   └── group_provider.dart     # Group management state
└── screens/
    ├── login_signup_screen.dart
    ├── admin_dashboard_screen.dart
    ├── user_home_screen.dart
    ├── group_detail_screen.dart
    └── messages_screen.dart
```

## Database Schema

### Users Table
- id (INTEGER PRIMARY KEY)
- username (TEXT UNIQUE)
- password (TEXT - SHA256 hashed)
- email (TEXT)
- isAdmin (INTEGER - 0 or 1)
- createdAt (TEXT ISO8601)

### Groups Table
- id (INTEGER PRIMARY KEY)
- name (TEXT)
- description (TEXT)
- adminId (INTEGER FK)
- createdAt (TEXT ISO8601)

### GroupMembers Table
- id (INTEGER PRIMARY KEY)
- groupId (INTEGER FK)
- userId (INTEGER FK)
- addedAt (TEXT ISO8601)

### Messages Table
- id (INTEGER PRIMARY KEY)
- groupId (INTEGER FK)
- senderId (INTEGER FK)
- content (TEXT)
- sentAt (TEXT ISO8601)

## Troubleshooting

### "No Android SDK found"
```bash
flutter config --android-sdk=/path/to/your/android-sdk
flutter doctor
```

### "Gradle build failed"
Clean and rebuild:
```bash
flutter clean
flutter pub get
flutter build apk --release
```

### "Gradle wrapper not found"
The Gradle wrapper is included in the android folder. Ensure android/ directory exists and run:
```bash
chmod +x android/gradlew
flutter build apk --release
```

### App crashes on startup
- Ensure database permissions are set in AndroidManifest.xml
- Check device storage availability
- Try clearing app data and rebuilding

## Default Credentials (for testing after first build)

After first launch, create test accounts:
- **Admin Account**: 
  - Username: `admin`
  - Password: `password123`
  - Email: `admin@test.com`

- **User Account**:
  - Username: `user1`
  - Password: `password123`
  - Email: `user@test.com`

## Security Notes

⚠️ **Important for Production**:
1. Passwords are hashed with SHA256
2. Never commit sensitive data to version control
3. Implement proper encryption for production
4. Use secure backend server for production deployment
5. Enable SSL/TLS for server communication
6. Implement user authentication tokens
7. Add API rate limiting

## Building for Distribution

### Generate a Keystore
```bash
keytool -genkey -v -keystore ~/contacts_keystore.jks -keyalg RSA -keysize 2048 -validity 10000 -alias contacts
```

### Create key.properties file
Create `android/key.properties`:
```
storePassword=<your_password>
keyPassword=<your_password>
keyAlias=contacts
storeFile=/path/to/contacts_keystore.jks
```

### Build signed APK
```bash
flutter build apk --release --split-per-abi
```

Output files:
- `build/app/outputs/flutter-apk/app-armeabi-v7a-release.apk`
- `build/app/outputs/flutter-apk/app-arm64-v8a-release.apk`
- `build/app/outputs/flutter-apk/app-x86_64-release.apk`

## Support & Documentation

- Flutter Documentation: https://flutter.dev/docs
- Android Development: https://developer.android.com/docs
- Firebase Integration (optional): https://firebase.google.com/docs

---

**Version**: 1.0.0  
**Last Updated**: 2026-06-08  
**Target SDK**: Android 34 (API Level 34)
