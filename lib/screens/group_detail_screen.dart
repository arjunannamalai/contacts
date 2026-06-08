import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../providers/group_provider.dart';

class GroupDetailScreen extends StatefulWidget {
  final int groupId;

  const GroupDetailScreen({super.key, required this.groupId});

  @override
  State<GroupDetailScreen> createState() => _GroupDetailScreenState();
}

class _GroupDetailScreenState extends State<GroupDetailScreen> {
  late GroupProvider _groupProvider;
  final _userSearchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _groupProvider = context.read<GroupProvider>();
    _groupProvider.loadGroupMembers(widget.groupId);
  }

  @override
  void dispose() {
    _userSearchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Group Details'),
          bottom: const TabBar(
            tabs: [
              Tab(text: 'Members'),
              Tab(text: 'Messages'),
            ],
          ),
        ),
        body: TabBarView(children: [_buildMembersTab(), _buildMessagesTab()]),
      ),
    );
  }

  Widget _buildMembersTab() {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(16),
          child: ElevatedButton(
            onPressed: _showAddMemberDialog,
            child: const Text('Add Member'),
          ),
        ),
        Expanded(
          child: Consumer<GroupProvider>(
            builder: (context, groupProvider, _) {
              if (groupProvider.isLoading) {
                return const Center(child: CircularProgressIndicator());
              }

              if (groupProvider.groupMembers.isEmpty) {
                return const Center(child: Text('No members in this group'));
              }

              return ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: groupProvider.groupMembers.length,
                itemBuilder: (context, index) {
                  final member = groupProvider.groupMembers[index];
                  return Card(
                    child: ListTile(
                      leading: const Icon(Icons.person),
                      title: Text(member.username),
                      subtitle: Text(member.email),
                    ),
                  );
                },
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildMessagesTab() {
    return Column(
      children: [
        Expanded(
          child: Consumer<GroupProvider>(
            builder: (context, groupProvider, _) {
              if (groupProvider.isLoading) {
                return const Center(child: CircularProgressIndicator());
              }

              if (groupProvider.messages.isEmpty) {
                return const Center(child: Text('No messages yet'));
              }

              return ListView.builder(
                reverse: true,
                padding: const EdgeInsets.all(16),
                itemCount: groupProvider.messages.length,
                itemBuilder: (context, index) {
                  final message = groupProvider.messages[index];
                  return Card(
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'User ID: ${message.senderId}',
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                          const SizedBox(height: 4),
                          Text(message.content),
                          const SizedBox(height: 8),
                          Text(
                            message.sentAt.toString(),
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                        ],
                      ),
                    ),
                  );
                },
              );
            },
          ),
        ),
        Padding(padding: const EdgeInsets.all(16), child: _buildMessageInput()),
      ],
    );
  }

  Widget _buildMessageInput() {
    final messageController = TextEditingController();

    return Row(
      children: [
        Expanded(
          child: TextField(
            controller: messageController,
            decoration: InputDecoration(
              hintText: 'Enter message',
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            maxLines: null,
          ),
        ),
        const SizedBox(width: 8),
        IconButton(
          icon: const Icon(Icons.send),
          onPressed: () async {
            if (messageController.text.isEmpty) return;

            final groupProvider = context.read<GroupProvider>();
            final userId = context.read<AuthProvider>().currentUser!.id!;

            final success = await groupProvider.sendMessage(
              widget.groupId,
              userId,
              messageController.text,
            );

            if (success) {
              messageController.clear();
            } else {
              if (mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      groupProvider.error ?? 'Failed to send message',
                    ),
                  ),
                );
              }
            }
          },
        ),
      ],
    );
  }

  void _showAddMemberDialog() {
    final usernameController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Add Member'),
        content: TextField(
          controller: usernameController,
          decoration: const InputDecoration(labelText: 'Username'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              // This would require a service to find user by username
              // For now, we'll just show a placeholder
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Add user by ID feature coming soon'),
                ),
              );
              if (mounted) {
                Navigator.pop(context);
              }
            },
            child: const Text('Add'),
          ),
        ],
      ),
    );
  }
}
