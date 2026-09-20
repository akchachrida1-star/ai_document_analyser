import 'package:ai_document_analyzer/features/admin/providers/admin_users_controller_provider.dart';
import 'package:ai_document_analyzer/features/auth/data/models/user_model.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/theme.dart'; // adjust path to your app_theme.dart

class AdminUsersPage extends ConsumerWidget {
  const AdminUsersPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(adminUsersControllerProvider);
    final controller = ref.read(adminUsersControllerProvider.notifier);

    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Users', style: AppTextStyles.headline),
              IconButton(
                icon: const Icon(Icons.refresh),
                onPressed: state.status == AdminUsersStatus.loading
                    ? null
                    : controller.loadUsers,
              ),
            ],
          ),
          const SizedBox(height: 16),

          if (state.errorMessage != null)
            Container(
              margin: const EdgeInsets.only(bottom: 16),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.dangerSurface,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                state.errorMessage!,
                style: AppTextStyles.bodySm.copyWith(color: AppColors.danger),
              ),
            ),

          Expanded(
            child: state.status == AdminUsersStatus.loading && state.users.isEmpty
                ? const Center(child: CircularProgressIndicator())
                : state.users.isEmpty
                ? Center(child: Text('No users found', style: AppTextStyles.body))
                : _UsersTable(
              users: state.users,
              onToggleAdmin: controller.toggleAdmin,
              onToggleActive: controller.toggleActive,
              onDelete: (user) => _confirmDelete(context, controller, user),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _confirmDelete(
      BuildContext context,
      AdminUsersController controller,
      User user,
      ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete user'),
        content: Text('Delete ${user.username}? This cannot be undone.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Delete', style: TextStyle(color: AppColors.danger)),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await controller.deleteUser(user.id);
    }
  }
}

class _UsersTable extends StatelessWidget {
  final List<User> users;
  final void Function(User) onToggleAdmin;
  final void Function(User) onToggleActive;
  final void Function(User) onDelete;

  const _UsersTable({
    required this.users,
    required this.onToggleAdmin,
    required this.onToggleActive,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.slate200),
      ),
      clipBehavior: Clip.antiAlias,
      child: SingleChildScrollView(
        child: SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: DataTable(
            headingRowColor: WidgetStateProperty.all(AppColors.slate50),
            headingTextStyle: AppTextStyles.label,
            dataTextStyle: AppTextStyles.body,
            columns: const [
              DataColumn(label: Text('ID')),
              DataColumn(label: Text('Username')),
              DataColumn(label: Text('Email')),
              DataColumn(label: Text('Full name')),
              DataColumn(label: Text('Active')),
              DataColumn(label: Text('Verified')),
              DataColumn(label: Text('Admin')),
              DataColumn(label: Text('')),
            ],
            rows: [
              for (final user in users)
                DataRow(
                  cells: [
                    DataCell(Text('${user.id}')),
                    DataCell(Text(user.username)),
                    DataCell(Text(user.email)),
                    DataCell(Text(user.fullName ?? '—')),
                    DataCell(
                      Switch(
                        value: user.isActive,
                        onChanged: (_) => onToggleActive(user),
                      ),
                    ),
                    DataCell(
                      Icon(
                        user.isVerified ? Icons.check_circle : Icons.cancel_outlined,
                        color: user.isVerified ? AppColors.success : AppColors.slate300,
                        size: 18,
                      ),
                    ),
                    DataCell(
                      Switch(
                        value: user.isAdmin,
                        onChanged: (_) => onToggleAdmin(user),
                      ),
                    ),
                    DataCell(
                      IconButton(
                        icon: const Icon(Icons.delete_outline, color: AppColors.danger),
                        onPressed: () => onDelete(user),
                      ),
                    ),
                  ],
                ),
            ],
          ),
        ),
      ),
    );
  }
}