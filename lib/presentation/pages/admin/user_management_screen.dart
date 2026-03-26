import 'package:flutter/material.dart';
import 'package:hotel_reservation_app/data/datasources/services/firebase_service.dart';
import 'package:hotel_reservation_app/data/models/user_model.dart';

class UserManagementScreen extends StatefulWidget {
  const UserManagementScreen({super.key});

  @override
  State<UserManagementScreen> createState() => _UserManagementScreenState();
}

class _UserManagementScreenState extends State<UserManagementScreen> {
  final FirebaseService _firebaseService = FirebaseService();
  List<UserModel> _users = [];
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadUsers();
  }

  Future<void> _loadUsers() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final users = await _firebaseService.getAllUsers();
      setState(() {
        _users = users;
      });
    } catch (e) {
      setState(() {
        _error = e.toString();
      });
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_error != null) {
      return Center(child: Text('Error loading users: $_error'));
    }

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: _users.isEmpty
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.person_outline, size: 64),
                  const SizedBox(height: 12),
                  const Text('No users found'),
                  const SizedBox(height: 12),
                  ElevatedButton(
                    onPressed: _loadUsers,
                    child: const Text('Reload'),
                  ),
                ],
              ),
            )
          : RefreshIndicator(
              onRefresh: _loadUsers,
              child: ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: _users.length,
                itemBuilder: (context, index) {
                  final user = _users[index];
                  return Card(
                    margin: const EdgeInsets.only(bottom: 12),
                    child: ListTile(
                      leading: CircleAvatar(
                        child: Text(user.fullName.isNotEmpty
                            ? user.fullName[0]
                            : '?'),
                      ),
                      title: Text(user.fullName),
                      subtitle: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const SizedBox(height: 4),
                          Text(user.email),
                          const SizedBox(height: 4),
                          Row(
                            children: [
                              _buildRoleBadge(user.role),
                              const SizedBox(width: 8),
                              Text(
                                'Joined: ${user.createdAt?.toLocal().toString().split(' ')[0] ?? 'Unknown'}',
                                style: Theme.of(context).textTheme.bodySmall,
                              ),
                            ],
                          ),
                        ],
                      ),
                      trailing: PopupMenuButton<String>(
                        onSelected: (value) {
                          if (value == 'makeAdmin') {
                            _showRoleChangeConfirmation(context, user.id, 'admin');
                          } else if (value == 'removeAdmin') {
                            _showRoleChangeConfirmation(context, user.id, 'customer');
                          } else if (value == 'delete') {
                            _showDeleteConfirmation(context, user.id);
                          }
                        },
                        itemBuilder: (BuildContext context) {
                          final isAdmin = user.role == 'admin';
                          return [
                            if (!isAdmin)
                              const PopupMenuItem(
                                value: 'makeAdmin',
                                child: Text('Make Admin'),
                              ),
                            if (isAdmin)
                              const PopupMenuItem(
                                value: 'removeAdmin',
                                child: Text('Remove Admin'),
                              ),
                            const PopupMenuItem(
                              value: 'delete',
                              child: Text('Delete User'),
                            ),
                          ];
                        },
                      ),
                    ),
                  );
                },
              ),
            ),
    );
  }

  Widget _buildRoleBadge(String role) {
    final color = role == 'admin' ? Colors.red : Colors.blue;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.2),
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(
        role.toUpperCase(),
        style: TextStyle(
          color: color,
          fontWeight: FontWeight.bold,
          fontSize: 12,
        ),
      ),
    );
  }

  void _showRoleChangeConfirmation(
    BuildContext context,
    String userId,
    String newRole,
  ) {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Change User Role'),
        content: Text(
          'Are you sure you want to change this user\'s role to ${newRole.toUpperCase()}?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              try {
                await _firebaseService.setUserRole(userId, newRole);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Role updated to $newRole')),
                );
                await _loadUsers();
              } catch (e) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Error updating role: $e')),
                );
              } finally {
                Navigator.pop(dialogContext);
              }
            },
            child: const Text('Update Role'),
          ),
        ],
      ),
    );
  }

  void _showDeleteConfirmation(BuildContext context, String userId) {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete User'),
        content: const Text(
          'Are you sure you want to delete this user? This action cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              try {
                await _firebaseService.deleteUserAdmin(userId);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('User deleted')),
                );
                await _loadUsers();
              } catch (e) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Error deleting user: $e')),
                );
              } finally {
                Navigator.pop(dialogContext);
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
            ),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }
}
