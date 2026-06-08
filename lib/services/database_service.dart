import 'package:sqflite/sqflite.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart';
import '../models/user.dart';
import '../models/group.dart';
import '../models/group_member.dart';
import '../models/message.dart';

class DatabaseService {
  static final DatabaseService _instance = DatabaseService._internal();
  static Database? _database;

  factory DatabaseService() {
    return _instance;
  }

  DatabaseService._internal();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    final documentsDirectory = await getApplicationDocumentsDirectory();
    final path = join(documentsDirectory.path, 'contacts.db');

    return await openDatabase(path, version: 1, onCreate: _createTables);
  }

  Future<void> _createTables(Database db, int version) async {
    await db.execute('''
      CREATE TABLE users(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        username TEXT UNIQUE NOT NULL,
        password TEXT NOT NULL,
        email TEXT NOT NULL,
        isAdmin INTEGER NOT NULL,
        createdAt TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE groups(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        description TEXT,
        adminId INTEGER NOT NULL,
        createdAt TEXT NOT NULL,
        FOREIGN KEY (adminId) REFERENCES users(id)
      )
    ''');

    await db.execute('''
      CREATE TABLE group_members(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        groupId INTEGER NOT NULL,
        userId INTEGER NOT NULL,
        addedAt TEXT NOT NULL,
        FOREIGN KEY (groupId) REFERENCES groups(id),
        FOREIGN KEY (userId) REFERENCES users(id)
      )
    ''');

    await db.execute('''
      CREATE TABLE messages(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        groupId INTEGER NOT NULL,
        senderId INTEGER NOT NULL,
        content TEXT NOT NULL,
        sentAt TEXT NOT NULL,
        FOREIGN KEY (groupId) REFERENCES groups(id),
        FOREIGN KEY (senderId) REFERENCES users(id)
      )
    ''');
  }

  // User operations
  Future<int> insertUser(User user) async {
    final db = await database;
    return await db.insert('users', user.toMap());
  }

  Future<User?> getUser(String username, String password) async {
    final db = await database;
    final result = await db.query(
      'users',
      where: 'username = ? AND password = ?',
      whereArgs: [username, password],
    );

    if (result.isEmpty) return null;
    return User.fromMap(result.first);
  }

  Future<User?> getUserById(int id) async {
    final db = await database;
    final result = await db.query('users', where: 'id = ?', whereArgs: [id]);

    if (result.isEmpty) return null;
    return User.fromMap(result.first);
  }

  Future<bool> usernameExists(String username) async {
    final db = await database;
    final result = await db.query(
      'users',
      where: 'username = ?',
      whereArgs: [username],
    );
    return result.isNotEmpty;
  }

  // Group operations
  Future<int> insertGroup(Group group) async {
    final db = await database;
    return await db.insert('groups', group.toMap());
  }

  Future<List<Group>> getGroupsByAdmin(int adminId) async {
    final db = await database;
    final result = await db.query(
      'groups',
      where: 'adminId = ?',
      whereArgs: [adminId],
      orderBy: 'createdAt DESC',
    );

    return result.map((map) => Group.fromMap(map)).toList();
  }

  Future<List<Group>> getUserGroups(int userId) async {
    final db = await database;
    final result = await db.rawQuery(
      '''
      SELECT DISTINCT g.* FROM groups g
      JOIN group_members gm ON g.id = gm.groupId
      WHERE gm.userId = ?
      ORDER BY g.createdAt DESC
    ''',
      [userId],
    );

    return result.map((map) => Group.fromMap(map)).toList();
  }

  Future<Group?> getGroupById(int id) async {
    final db = await database;
    final result = await db.query('groups', where: 'id = ?', whereArgs: [id]);

    if (result.isEmpty) return null;
    return Group.fromMap(result.first);
  }

  // Group member operations
  Future<int> addGroupMember(GroupMember member) async {
    final db = await database;
    return await db.insert('group_members', member.toMap());
  }

  Future<List<User>> getGroupMembers(int groupId) async {
    final db = await database;
    final result = await db.rawQuery(
      '''
      SELECT u.* FROM users u
      JOIN group_members gm ON u.id = gm.userId
      WHERE gm.groupId = ?
    ''',
      [groupId],
    );

    return result.map((map) => User.fromMap(map)).toList();
  }

  Future<List<Map>> getGroupMembersWithDetails(int groupId) async {
    final db = await database;
    return await db.rawQuery(
      '''
      SELECT u.id, u.username, u.email, gm.addedAt FROM users u
      JOIN group_members gm ON u.id = gm.userId
      WHERE gm.groupId = ?
      ORDER BY gm.addedAt DESC
    ''',
      [groupId],
    );
  }

  Future<bool> isMemberOfGroup(int userId, int groupId) async {
    final db = await database;
    final result = await db.query(
      'group_members',
      where: 'userId = ? AND groupId = ?',
      whereArgs: [userId, groupId],
    );
    return result.isNotEmpty;
  }

  // Message operations
  Future<int> insertMessage(Message message) async {
    final db = await database;
    return await db.insert('messages', message.toMap());
  }

  Future<List<Message>> getGroupMessages(int groupId) async {
    final db = await database;
    final result = await db.query(
      'messages',
      where: 'groupId = ?',
      whereArgs: [groupId],
      orderBy: 'sentAt DESC',
    );

    return result.map((map) => Message.fromMap(map)).toList();
  }

  Future<List<Map>> getGroupMessagesWithSender(int groupId) async {
    final db = await database;
    return await db.rawQuery(
      '''
      SELECT m.id, m.groupId, m.senderId, m.content, m.sentAt,
             u.username, u.email FROM messages m
      JOIN users u ON m.senderId = u.id
      WHERE m.groupId = ?
      ORDER BY m.sentAt DESC
    ''',
      [groupId],
    );
  }
}
