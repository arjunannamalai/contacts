# Group Messaging App

A Flutter-based Android application that enables group messaging with role-based access control (Admin and User roles).

## Overview

This app allows:
- **Admins** to create groups, manage members, and send messages
- **Users** to view groups they're members of and read messages (read-only)

## Features

### Authentication
- ✅ Separate login/signup screens
- ✅ Admin and User account types
- ✅ Password hashing with SHA256
- ✅ Session management with Provider state management

### Admin Capabilities
- ✅ Create new groups
- ✅ Add users to groups
- ✅ Send messages to groups
- ✅ View group members
- ✅ View message history
- ✅ Admin dashboard with tabs

### User Capabilities
- ✅ View assigned groups
- ✅ View messages in groups (read-only)
- ✅ User-friendly message interface
- ✅ Clean, organized UI

### Data Management
- ✅ Local SQLite database
- ✅ Persistent data storage
- ✅ User management
- ✅ Group member tracking
- ✅ Message history

## Technology Stack

- **Framework**: Flutter 3.44.1
- **Language**: Dart 3.12.1
- **Database**: SQLite (sqflite)
- **State Management**: Provider
- **UI**: Material Design 3
- **Encryption**: SHA256 (crypto package)

## Dependencies

```yaml
flutter:
  sdk: flutter
cupertino_icons: ^1.0.8
provider: ^6.0.0
sqflite: ^2.3.0
path_provider: ^2.1.0
path: ^1.8.0
crypto: ^3.0.3
intl: ^0.19.0
```

## Project Structure

```
lib/
├── main.dart
├── models/
│   ├── user.dart
│   ├── group.dart
│   ├── group_member.dart
│   ├── message.dart
│   └── index.dart
├── services/
│   └── database_service.dart
├── providers/
│   ├── auth_provider.dart
│   └── group_provider.dart
└── screens/
    ├── login_signup_screen.dart
    ├── admin_dashboard_screen.dart
    ├── user_home_screen.dart
    ├── group_detail_screen.dart
    └── messages_screen.dart
```

## Quick Start

### Prerequisites
- Flutter SDK (3.12.1+)
- Android SDK (API level 34+)
- Dart (3.12.1+)

### Installation

1. **Clone/Extract the project**
   ```bash
   cd /Users/arjun/Downloads/test/contacts
   ```

2. **Get dependencies**
   ```bash
   flutter pub get
   ```

3. **Run on emulator or device**
   ```bash
   flutter run
   ```

4. **Build APK**
   ```bash
   flutter build apk --release
   ```

For detailed setup instructions, see [BUILD_INSTRUCTIONS.md](BUILD_INSTRUCTIONS.md)

## Usage

### First Time Setup

1. **Create Admin Account**
   - Tap "Create Account"
   - Enter username, email, password
   - Check "Register as Admin"
   - Create account

2. **Create User Account**
   - Tap "Create Account"
   - Enter username, email, password
   - DO NOT check "Register as Admin"
   - Create account

### Admin Workflow

1. **Login** with admin credentials
2. **Create Group** using + button
3. **Add Members** to group
4. **Send Messages** to group
5. **Manage Groups** from dashboard

### User Workflow

1. **Login** with user credentials
2. **View Groups** assigned by admin
3. **Read Messages** (view-only access)
4. **Cannot Send Messages** (limitation enforced)

## Database Schema

### Users
- id, username (unique), password (hashed), email, isAdmin, createdAt

### Groups
- id, name, description, adminId, createdAt

### GroupMembers
- id, groupId, userId, addedAt

### Messages
- id, groupId, senderId, content, sentAt

## Testing

### Test Credentials

After first launch, create test accounts:

**Admin Account:**
- Username: admin
- Password: password123
- Email: admin@test.com

**User Account:**
- Username: user1
- Password: password123
- Email: user@test.com

### Testing Scenarios

1. **Create Group as Admin**
   - Login as admin
   - Create group with members
   - Add user1 to group
   - Send message

2. **View as User**
   - Login as user1
   - See group created by admin
   - View messages (read-only)
   - Cannot send messages

## Security Considerations

⚠️ **Note**: This is a demo app. For production:
- Implement proper backend server
- Use secure authentication (OAuth, JWT)
- Encrypt sensitive data in transit (HTTPS/TLS)
- Add rate limiting
- Implement proper access controls
- Use secure password hashing (bcrypt, Argon2)
- Add input validation and sanitization
- Implement audit logging
- Regular security testing

## APK Details

- **Package Name**: com.example.contacts
- **Target SDK**: 34 (Android 14)
- **Min SDK**: 21 (Android 5.0)
- **Architecture**: arm64-v8a (primary), armeabi-v7a, x86_64

## Build Output Locations

After building:
- **Debug APK**: `build/app/outputs/flutter-apk/app-debug.apk`
- **Release APK**: `build/app/outputs/flutter-apk/app-release.apk`

## Common Issues & Solutions

| Issue | Solution |
|-------|----------|
| "No Android SDK found" | Run `flutter config --android-sdk=/path/to/sdk` |
| "Gradle build failed" | Run `flutter clean && flutter pub get` |
| "Database locked" | Clear app data and reinstall |
| "Port already in use" | Use `flutter run -d <device_id>` |

## Future Enhancements

- [ ] Firebase integration for cloud sync
- [ ] Push notifications
- [ ] Image/media sharing
- [ ] User search functionality
- [ ] Group settings and permissions
- [ ] Message reactions/emojis
- [ ] Voice messages
- [ ] Group chat encryption
- [ ] User presence status
- [ ] Read receipts

## License

This project is provided for educational purposes.

## Support

For setup issues, refer to:
- [BUILD_INSTRUCTIONS.md](BUILD_INSTRUCTIONS.md) - Detailed build guide
- [Flutter Documentation](https://flutter.dev/docs)
- [Android Documentation](https://developer.android.com/docs)

---

**App Version**: 1.0.0  
**Flutter Version**: 3.44.1  
**Dart Version**: 3.12.1  
**Last Updated**: 2026-06-08

## Getting Started

This project is a starting point for a Flutter application.

A few resources to get you started if this is your first Flutter project:

- [Learn Flutter](https://docs.flutter.dev/get-started/learn-flutter)
- [Write your first Flutter app](https://docs.flutter.dev/get-started/codelab)
- [Flutter learning resources](https://docs.flutter.dev/reference/learning-resources)

For help getting started with Flutter development, view the
[online documentation](https://docs.flutter.dev/), which offers tutorials,
samples, guidance on mobile development, and a full API reference.
