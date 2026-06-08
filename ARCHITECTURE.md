# App Architecture & Implementation Details

## Architecture Overview

```
┌─────────────────────────────────────────────────────────┐
│                      Flutter App UI                      │
│  (LoginSignupScreen, AdminDashboard, UserHome, etc.)    │
└──────────────────┬──────────────────────────────────────┘
                   │
┌──────────────────▼──────────────────────────────────────┐
│              State Management (Provider)                 │
│  ┌──────────────────┐        ┌────────────────────┐    │
│  │  AuthProvider    │        │  GroupProvider     │    │
│  │  ├─ currentUser  │        │  ├─ groups[]       │    │
│  │  ├─ isLoggedIn   │        │  ├─ messages[]     │    │
│  │  └─ isAdmin      │        │  └─ groupMembers[] │    │
│  └──────────────────┘        └────────────────────┘    │
└──────────────────┬──────────────────────────────────────┘
                   │
┌──────────────────▼──────────────────────────────────────┐
│              Services & Models                           │
│  ┌──────────────────┐        ┌────────────────────┐    │
│  │ DatabaseService  │        │  Models            │    │
│  │  ├─ insertUser   │        │  ├─ User           │    │
│  │  ├─ getUser      │        │  ├─ Group          │    │
│  │  └─ insertGroup  │        │  ├─ GroupMember    │    │
│  │                  │        │  └─ Message        │    │
│  └──────────────────┘        └────────────────────┘    │
└──────────────────┬──────────────────────────────────────┘
                   │
┌──────────────────▼──────────────────────────────────────┐
│              SQLite Database                             │
│  ┌──────┐ ┌────────┐ ┌──────────────┐ ┌──────────┐   │
│  │Users │ │ Groups │ │GroupMembers  │ │ Messages │   │
│  └──────┘ └────────┘ └──────────────┘ └──────────┘   │
└─────────────────────────────────────────────────────────┘
```

## Data Models

### User Model
```dart
class User {
  int? id;                    // Primary key
  String username;            // Unique identifier
  String password;            // SHA256 hashed
  String email;               // User email
  bool isAdmin;               // Role (admin/user)
  DateTime createdAt;         // Account creation time
}
```

### Group Model
```dart
class Group {
  int? id;                    // Primary key
  String name;                // Group name
  String description;         // Group description
  int adminId;                // Foreign key to User
  DateTime createdAt;         // Group creation time
}
```

### GroupMember Model
```dart
class GroupMember {
  int? id;                    // Primary key
  int groupId;                // Foreign key to Group
  int userId;                 // Foreign key to User
  DateTime addedAt;           // When user was added
}
```

### Message Model
```dart
class Message {
  int? id;                    // Primary key
  int groupId;                // Foreign key to Group
  int senderId;               // Foreign key to User
  String content;             // Message text
  DateTime sentAt;            // When message was sent
}
```

## State Management with Provider

### AuthProvider
Manages user authentication state:
- Login/Signup operations
- Password hashing
- Current user session
- Admin status checking
- Error handling

```dart
// Usage:
final authProvider = context.read<AuthProvider>();
authProvider.login(username, password);
authProvider.currentUser   // Get logged-in user
authProvider.isAdmin       // Check if admin
authProvider.logout()      // Clear session
```

### GroupProvider
Manages group and message operations:
- Load user's groups
- Load admin's created groups
- Create groups
- Add members to groups
- Send messages
- Load message history

```dart
// Usage:
final groupProvider = context.read<GroupProvider>();
groupProvider.createGroup(name, description, adminId);
groupProvider.addMemberToGroup(groupId, userId);
groupProvider.sendMessage(groupId, senderId, content);
```

## Database Schema

### Users Table
```sql
CREATE TABLE users(
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  username TEXT UNIQUE NOT NULL,
  password TEXT NOT NULL,              -- SHA256 hashed
  email TEXT NOT NULL,
  isAdmin INTEGER NOT NULL,            -- 0 or 1
  createdAt TEXT NOT NULL              -- ISO8601
)
```

### Groups Table
```sql
CREATE TABLE groups(
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  name TEXT NOT NULL,
  description TEXT,
  adminId INTEGER NOT NULL,            -- FK to users
  createdAt TEXT NOT NULL
)
```

### GroupMembers Table
```sql
CREATE TABLE group_members(
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  groupId INTEGER NOT NULL,            -- FK to groups
  userId INTEGER NOT NULL,             -- FK to users
  addedAt TEXT NOT NULL
)
```

### Messages Table
```sql
CREATE TABLE messages(
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  groupId INTEGER NOT NULL,            -- FK to groups
  senderId INTEGER NOT NULL,           -- FK to users
  content TEXT NOT NULL,
  sentAt TEXT NOT NULL
)
```

## Navigation Flow

```
┌─────────────────────────────────────────┐
│      LoginSignupScreen                  │
│  ├─ Login mode                          │
│  └─ Signup mode (with Admin checkbox)   │
└────────────────┬────────────────────────┘
                 │ (Successful login)
                 │
        ┌────────▼────────┐
        │ Check isAdmin?  │
        └────┬────────┬───┘
             │        │
    ┌────────▼─┐    ┌─▼──────────────┐
    │ User     │    │ Admin          │
    │ Dashboard│    │ Dashboard      │
    └────────┬─┘    └─┬──────────┬───┘
             │        │          │
    ┌────────▼─┐  ┌──▼────┐  ┌──▼──────────┐
    │ Messages │  │Groups │  │Group Detail │
    │ Screen   │  │Tab    │  │  Screen     │
    └──────────┘  └───────┘  └─┬─────────┬─┘
                                │         │
                            ┌───▼─┐  ┌──▼─────┐
                            │Msgs │  │Members │
                            │Tab  │  │ Tab    │
                            └─────┘  └────────┘
```

## Authentication Flow

```
┌─────────────┐
│ Start App   │
└──────┬──────┘
       │
       ├─→ [Is User Logged In?]
       │   ├─ Yes → Check isAdmin
       │   │        ├─ Yes → Load AdminDashboard
       │   │        └─ No → Load UserHomeScreen
       │   │
       │   └─ No → Load LoginSignupScreen
       │
       └─→ [User Signup]
           ├─ Enter username, email, password
           ├─ Check "Register as Admin" (optional)
           ├─ Hash password (SHA256)
           ├─ Save to database
           └─ Return to Login
       
       └─→ [User Login]
           ├─ Enter username, password
           ├─ Hash password (SHA256)
           ├─ Query database
           ├─ If match found:
           │  ├─ Set currentUser in AuthProvider
           │  ├─ Check isAdmin flag
           │  └─ Navigate to appropriate dashboard
           └─ If no match:
              └─ Show error message
```

## Admin Operations Flow

```
┌──────────────────────┐
│ Admin Dashboard      │
└──────────┬───────────┘
           │
      ┌────▼────────────────────────┐
      │ 1. Create Group             │
      │    ├─ Click + button         │
      │    ├─ Enter group name/desc  │
      │    ├─ Create GroupModel      │
      │    ├─ Save to database       │
      │    ├─ Add admin as member    │
      │    └─ Show in groups list    │
      └────┬────────────────────────┘
           │
      ┌────▼────────────────────────┐
      │ 2. View Group               │
      │    ├─ Click on group        │
      │    ├─ Load group details    │
      │    ├─ Load members list     │
      │    └─ Load message history  │
      └────┬────────────────────────┘
           │
      ┌────▼────────────────────────┐
      │ 3. Add Member to Group      │
      │    ├─ Click "Add Member"    │
      │    ├─ Enter username        │
      │    ├─ Create GroupMember    │
      │    ├─ Save to database      │
      │    └─ Refresh members list  │
      └────┬────────────────────────┘
           │
      ┌────▼────────────────────────┐
      │ 4. Send Message             │
      │    ├─ Type message content  │
      │    ├─ Create Message model  │
      │    ├─ Save to database      │
      │    ├─ Update message list   │
      │    └─ Clear text field      │
      └─────────────────────────────┘
```

## User Operations Flow

```
┌──────────────────────┐
│ User Home Screen     │
└──────────┬───────────┘
           │
      ┌────▼────────────────────────┐
      │ 1. Load User Groups         │
      │    ├─ Query GroupMembers    │
      │    │  WHERE userId = ?      │
      │    ├─ Join with Groups      │
      │    └─ Display group list    │
      └────┬────────────────────────┘
           │
      ┌────▼────────────────────────┐
      │ 2. View Group Messages      │
      │    ├─ Click on group        │
      │    ├─ Load message history  │
      │    ├─ Query Messages table  │
      │    │  WHERE groupId = ?     │
      │    ├─ Join with Users       │
      │    │  (to get sender names) │
      │    └─ Display in chat UI    │
      └────┬────────────────────────┘
           │
      ┌────▼────────────────────────┐
      │ 3. Read-Only Messages       │
      │    ├─ Display all messages  │
      │    ├─ Cannot send messages  │
      │    ├─ Cannot edit messages  │
      │    └─ Cannot delete messages│
      └─────────────────────────────┘
```

## Security Implementation

### Password Hashing
```dart
String _hashPassword(String password) {
  return sha256.convert(utf8.encode(password)).toString();
}
```
- Uses SHA256 algorithm
- One-way hash (cannot be reversed)
- Same password always produces same hash
- Compared with hashed value in database

### Database Security
- Local SQLite database
- No network exposure
- Data persists on device
- Accessible only to app

### Limitations
⚠️ Not suitable for production:
- SHA256 is outdated (use bcrypt, Argon2)
- No API key/token security
- No HTTPS
- No rate limiting
- No audit logging

## Scalability Considerations

Current architecture is suitable for:
- Single device use
- Local testing
- Small groups (< 100 users)
- < 1000 messages per group

For production scaling:
1. Migrate to cloud backend (Firebase, AWS, Azure)
2. Implement real-time messaging (WebSockets, Firebase Realtime DB)
3. Add server-side authentication
4. Implement push notifications
5. Add data encryption
6. Use CDN for media
7. Implement caching layer
8. Add API rate limiting

## Memory Management

- Providers automatically dispose of resources
- SQLite connections pooled
- Efficient list rendering with ListView.builder
- Message history loaded on-demand

## Performance Optimizations

1. **Lazy Loading**: Messages loaded when viewing group
2. **Query Optimization**: Indexed primary keys and foreign keys
3. **State Reuse**: Provider caching reduces rebuilds
4. **Async Operations**: Database calls don't block UI
5. **Efficient Storage**: SQLite is lightweight (~100KB-1MB for typical usage)

---

**Last Updated**: 2026-06-08
