import 'package:ai_document_analyzer/features/admin/providers/admin_dashboard_controller_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:ai_document_analyzer/core/theme/theme.dart';
import 'package:ai_document_analyzer/features/admin/data/models/dashboard_stats.dart';
import 'package:ai_document_analyzer/features/auth/data/models/user_model.dart';

/// Optional callbacks let AdminShell switch its own tab index when the
/// person taps "View all" — pass null (default) if you'd rather they
/// navigate manually via the rail.
class AdminDashboardPage extends ConsumerWidget {
  const AdminDashboardPage({super.key, this.onViewUsers, this.onViewDocuments});

  final VoidCallback? onViewUsers;
  final VoidCallback? onViewDocuments;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(adminDashboardControllerProvider);
    final controller = ref.read(adminDashboardControllerProvider.notifier);

    return RefreshIndicator(
      onRefresh: controller.load,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Dashboard', style: AppTextStyles.headline),
                IconButton(
                  icon: const Icon(Icons.refresh),
                  onPressed: state.status == AdminDashboardStatus.loading
                      ? null
                      : controller.load,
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

            if (state.status == AdminDashboardStatus.loading && state.stats == null)
              const Padding(
                padding: EdgeInsets.only(top: 80),
                child: Center(child: CircularProgressIndicator()),
              )
            else if (state.stats != null) ...[
              _StatCardsGrid(stats: state.stats!),
              const SizedBox(height: 24),
              _AnalysesRatioCard(stats: state.stats!),
              const SizedBox(height: 24),
              _RecentUsersSection(users: state.recentUsers, onViewAll: onViewUsers),
            ],
          ],
        ),
      ),
    );
  }
}

// ============================================================
// STAT CARDS
// ============================================================

class _StatCardsGrid extends StatelessWidget {
  final DashboardStats stats;

  const _StatCardsGrid({required this.stats});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        // 4-across on wide screens, wraps to 2x2 on narrower ones.
        final isWide = constraints.maxWidth > 720;
        final cards = [
          _StatCard(
            label: 'Total users',
            value: '${stats.totalUsers}',
            icon: Icons.people_outline,
            color: AppColors.primary,
            backgroundColor: AppColors.primarySurface,
          ),
          _StatCard(
            label: 'Total analyses',
            value: '${stats.totalAnalyses}',
            icon: Icons.description_outlined,
            color: AppColors.slate700,
            backgroundColor: AppColors.slate100,
          ),
          _StatCard(
            label: 'Successful',
            value: '${stats.totalSuccessfulAnalyses}',
            icon: Icons.check_circle_outline,
            color: AppColors.success,
            backgroundColor: const Color(0xFFEFFDF4), // light green tint
          ),
          _StatCard(
            label: 'Failed',
            value: '${stats.totalFailedAnalyses}',
            icon: Icons.error_outline,
            color: AppColors.danger,
            backgroundColor: AppColors.dangerSurface,
          ),
        ];

        if (isWide) {
          return Row(
            children: [
              for (var i = 0; i < cards.length; i++) ...[
                Expanded(child: cards[i]),
                if (i != cards.length - 1) const SizedBox(width: 16),
              ],
            ],
          );
        }

        return GridView.count(
          crossAxisCount: 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: 16,
          crossAxisSpacing: 16,
          childAspectRatio: 1.4,
          children: cards,
        );
      },
    );
  }
}

class _StatCard extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final Color color;
  final Color backgroundColor;

  const _StatCard({
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
    required this.backgroundColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.slate200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 40,
            height: 40,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: backgroundColor,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: color, size: 20),
          ),
          const SizedBox(height: 16),
          Text(value, style: AppTextStyles.displayMd),
          const SizedBox(height: 4),
          Text(label, style: AppTextStyles.bodySm),
        ],
      ),
    );
  }
}

// ============================================================
// SUCCESS / FAILURE RATIO
// ============================================================

class _AnalysesRatioCard extends StatelessWidget {
  final DashboardStats stats;

  const _AnalysesRatioCard({required this.stats});

  @override
  Widget build(BuildContext context) {
    final total = stats.totalSuccessfulAnalyses + stats.totalFailedAnalyses;
    final successRatio = total == 0 ? 0.0 : stats.totalSuccessfulAnalyses / total;
    final successPercent = (successRatio * 100).round();

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.slate200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Analysis success rate', style: AppTextStyles.title),
              Text(
                total == 0 ? '—' : '$successPercent%',
                style: AppTextStyles.headline.copyWith(
                  color: total == 0 ? AppColors.slate400 : AppColors.success,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: SizedBox(
              height: 10,
              child: total == 0
                  ? Container(color: AppColors.slate100)
                  : Row(
                children: [
                  Expanded(
                    flex: stats.totalSuccessfulAnalyses,
                    child: Container(color: AppColors.success),
                  ),
                  if (stats.totalFailedAnalyses > 0)
                    Expanded(
                      flex: stats.totalFailedAnalyses,
                      child: Container(color: AppColors.danger),
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              _LegendDot(color: AppColors.success),
              const SizedBox(width: 6),
              Text('Successful (${stats.totalSuccessfulAnalyses})', style: AppTextStyles.bodySm),
              const SizedBox(width: 20),
              _LegendDot(color: AppColors.danger),
              const SizedBox(width: 6),
              Text('Failed (${stats.totalFailedAnalyses})', style: AppTextStyles.bodySm),
            ],
          ),
        ],
      ),
    );
  }
}

class _LegendDot extends StatelessWidget {
  final Color color;
  const _LegendDot({required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 8,
      height: 8,
      decoration: BoxDecoration(color: color, shape: BoxShape.circle),
    );
  }
}

// ============================================================
// RECENT USERS
// ============================================================

class _RecentUsersSection extends StatelessWidget {
  final List<User> users;
  final VoidCallback? onViewAll;

  const _RecentUsersSection({required this.users, this.onViewAll});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.slate200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 12, 16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Newest users', style: AppTextStyles.title),
                if (onViewAll != null)
                  TextButton(onPressed: onViewAll, child: const Text('View all')),
              ],
            ),
          ),
          const Divider(height: 1),
          if (users.isEmpty)
            Padding(
              padding: const EdgeInsets.all(24),
              child: Center(child: Text('No users yet', style: AppTextStyles.body)),
            )
          else
            for (final user in users) ...[
              _RecentUserRow(user: user),
              if (user != users.last) const Divider(height: 1, indent: 20, endIndent: 20),
            ],
        ],
      ),
    );
  }
}

class _RecentUserRow extends StatelessWidget {
  final User user;
  const _RecentUserRow({required this.user});

  @override
  Widget build(BuildContext context) {
    final initials = user.username.isNotEmpty ? user.username.substring(0, 1).toUpperCase() : '?';

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      child: Row(
        children: [
          CircleAvatar(
            radius: 16,
            backgroundColor: AppColors.primarySurface,
            child: Text(
              initials,
              style: AppTextStyles.bodySm.copyWith(
                color: AppColors.primaryDark,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(user.username, style: AppTextStyles.body.copyWith(fontWeight: FontWeight.w600)),
                Text(user.email, style: AppTextStyles.caption),
              ],
            ),
          ),
          if (user.isAdmin)
            Container(
              margin: const EdgeInsets.only(right: 8),
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                color: AppColors.primarySurface,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                'Admin',
                style: AppTextStyles.caption.copyWith(
                  color: AppColors.primaryDark,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          Text(_formatDate(user.createdAt), style: AppTextStyles.caption),
        ],
      ),
    );
  }

  String _formatDate(DateTime date) {
    return '${date.day.toString().padLeft(2, '0')}/'
        '${date.month.toString().padLeft(2, '0')}/'
        '${date.year}';
  }
}