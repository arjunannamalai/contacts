import 'package:flutter/material.dart';
import '../models/group.dart';
import '../models/group_member.dart';
import '../models/message.dart';
import '../models/user.dart';
import '../services/database_service.dart';

class GroupProvider extends ChangeNotifier {
  final DatabaseService _dbService = DatabaseService();
  List<Group> _groups = [];
  List<Message> _messages = [];
  List<User> _groupMembers = [];
  bool _isLoading = false;
  String? _error;

  List<Group> get groups => _groups;
  List<Message> get messages => _messages;
  List<User> get groupMembers => _groupMembers;
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<void> loadUserGroups(int userId) async {
    _isLoading = true;
    notifyListeners();

    try {
      _groups = await _dbService.getUserGroups(userId);
      _error = null;
    } catch (e) {
      _error = 'Failed to load groups: $e';
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<void> loadAdminGroups(int adminId) async {
    _isLoading = true;
    notifyListeners();

    try {
      _groups = await _dbService.getGroupsByAdmin(adminId);
      _error = null;
    } catch (e) {
      _error = 'Failed to load groups: $e';
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<bool> createGroup(String name, String description, int adminId) async {
    _isLoading = true;
    notifyListeners();

    try {
      final group = Group(
        name: name,
        description: description,
        adminId: adminId,
        createdAt: DateTime.now(),
      );

      final groupId = await _dbService.insertGroup(group);

      // Add admin as a member
      final member = GroupMember(
        groupId: groupId,
        userId: adminId,
        addedAt: DateTime.now(),
      );
      await _dbService.addGroupMember(member);

      await loadAdminGroups(adminId);
      _error = null;
      return true;
    } catch (e) {
      _error = 'Failed to create group: $e';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> addMemberToGroup(int groupId, int userId) async {
    _isLoading = true;
    notifyListeners();

    try {
      final isMember = await _dbService.isMemberOfGroup(userId, groupId);
      if (isMember) {
        _error = 'User is already a member of this group';
        _isLoading = false;
        notifyListeners();
        return false;
      }

      final member = GroupMember(
        groupId: groupId,
        userId: userId,
        addedAt: DateTime.now(),
      );

      await _dbService.addGroupMember(member);
      await loadGroupMembers(groupId);
      _error = null;
      return true;
    } catch (e) {
      _error = 'Failed to add member: $e';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<void> loadGroupMembers(int groupId) async {
    _isLoading = true;
    notifyListeners();

    try {
      _groupMembers = await _dbService.getGroupMembers(groupId);
      _error = null;
    } catch (e) {
      _error = 'Failed to load group members: $e';
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<void> loadGroupMessages(int groupId) async {
    _isLoading = true;
    notifyListeners();

    try {
      _messages = await _dbService.getGroupMessages(groupId);
      _error = null;
    } catch (e) {
      _error = 'Failed to load messages: $e';
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<bool> sendMessage(int groupId, int senderId, String content) async {
    _isLoading = true;
    notifyListeners();

    try {
      final message = Message(
        groupId: groupId,
        senderId: senderId,
        content: content,
        sentAt: DateTime.now(),
      );

      await _dbService.insertMessage(message);
      await loadGroupMessages(groupId);
      _error = null;
      return true;
    } catch (e) {
      _error = 'Failed to send message: $e';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }
}
