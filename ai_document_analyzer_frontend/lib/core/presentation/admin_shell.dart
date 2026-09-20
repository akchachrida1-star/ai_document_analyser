import 'package:ai_document_analyzer/features/admin/presentation/screens/admin_dashboard_page.dart';
import 'package:ai_document_analyzer/features/admin/presentation/screens/admin_documents_page.dart';
import 'package:ai_document_analyzer/features/admin/presentation/screens/admin_users_page.dart';
import 'package:ai_document_analyzer/features/auth/provider/auth_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/theme.dart';

class AdminShell extends ConsumerStatefulWidget {
  const AdminShell({super.key});

  @override
  ConsumerState<AdminShell> createState() => _AdminShellState();
}

class _AdminShellState extends ConsumerState<AdminShell> {
  int _selectedIndex = 0;

  static const _destinations = [
    NavigationRailDestination(
      icon: Icon(Icons.dashboard_outlined),
      selectedIcon: Icon(Icons.dashboard),
      label: Text('Dashboard'),
    ),
    NavigationRailDestination(
      icon: Icon(Icons.people_outline),
      selectedIcon: Icon(Icons.people),
      label: Text('Users'),
    ),
    NavigationRailDestination(
      icon: Icon(Icons.description_outlined),
      selectedIcon: Icon(Icons.description),
      label: Text('Documents'),
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.slate50,
      body: Row(
        children: [
          NavigationRail(
            backgroundColor: AppColors.white,
            selectedIndex: _selectedIndex,
            onDestinationSelected: (index) => setState(() => _selectedIndex = index),
            labelType: NavigationRailLabelType.all,
            leading: const Padding(
              padding: EdgeInsets.symmetric(vertical: 16),
              child: Icon(Icons.shield_outlined, color: AppColors.primary, size: 28),
            ),
            trailing: Expanded(
              child: Align(
                alignment: Alignment.bottomCenter,
                child: Padding(
                  padding: const EdgeInsets.only(bottom: 16),
                  child: IconButton(
                    tooltip: 'Log out',
                    icon: const Icon(Icons.logout_outlined),
                    color: AppColors.slate400,
                    onPressed: () {
                      ref.read(authControllerProvider.notifier).logout();
                    },
                  ),
                ),
              ),
            ),
            destinations: _destinations,
          ),
          const VerticalDivider(width: 1),
          Expanded(
            child: IndexedStack(
              index: _selectedIndex,
              children: [
                AdminDashboardPage(
                  onViewUsers: () => setState(() => _selectedIndex = 1),
                  onViewDocuments: () => setState(() => _selectedIndex = 2),
                ),
                const AdminUsersPage(),
                const AdminDocumentsPage(),
              ],
            ),
          ),
        ],
      ),
    );
  }
}