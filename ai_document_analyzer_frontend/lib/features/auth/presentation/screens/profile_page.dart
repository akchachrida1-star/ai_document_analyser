import 'package:ai_document_analyzer/features/auth/provider/auth_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ai_document_analyzer/core/theme/theme.dart';
import 'package:go_router/go_router.dart';
import '../../data/models/user_model.dart';
 // adjust path to wherever authControllerProvider lives





class ProfilePage extends ConsumerWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authControllerProvider);
    final user = authState.user;

    return Scaffold(
      backgroundColor: AppColors.slate50,
      appBar: AppBar(
        title: const Text('Profile'),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit_outlined),
            onPressed: () {
              context.pushNamed("editProfile");
            },
          ),
        ],
      ),
      body: user == null
          ? Center(
        child: Text(
          'No user loaded',
          style: AppTextStyles.body,
        ),
      )
          : SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // ---------- header ----------
            _ProfileHeader(user: user),
            const SizedBox(height: 24),

            // ---------- account details card ----------
            _SectionCard(
              title: 'Account details',
              children: [
                _InfoRow(label: 'Username', value: user.username),
                _InfoRow(label: 'Email', value: user.email),
                _InfoRow(
                  label: 'Full name',
                  value: user.fullName ?? 'Not set',
                ),
              ],
            ),
            const SizedBox(height: 16),

            // ---------- status card ----------
            _SectionCard(
              title: 'Status',
              children: [
                _StatusRow(label: 'Active', value: user.isActive),
                _StatusRow(label: 'Verified', value: user.isVerified),
                _StatusRow(label: 'Admin', value: user.isAdmin),
              ],
            ),
            const SizedBox(height: 16),

            // ---------- meta card ----------
            _SectionCard(
              title: 'Meta',
              children: [
                _InfoRow(
                  label: 'Member since',
                  value: _formatDate(user.createdAt),
                ),
                _InfoRow(
                  label: 'Last updated',
                  value: _formatDate(user.updatedAt),
                ),
              ],
            ),
            const SizedBox(height: 24),

            // ---------- edit profile button ----------
            ElevatedButton.icon(
              onPressed: () {
                context.pushNamed("editProfile");
              },
              icon: const Icon(Icons.edit_outlined),
              label: const Text('Edit profile'),
            ),
            const SizedBox(height: 12),


          ],
        ),
      ),
    );
  }

  String _formatDate(DateTime date) {
    return '${date.day.toString().padLeft(2, '0')}/'
        '${date.month.toString().padLeft(2, '0')}/'
        '${date.year}';
  }
}

// ============================================================
// HEADER
// ============================================================

class _ProfileHeader extends StatelessWidget {
  final User user;

  const _ProfileHeader({required this.user});

  @override
  Widget build(BuildContext context) {
    final initials = user.username.isNotEmpty
        ? user.username.substring(0, 1).toUpperCase()
        : '?';

    return Column(
      children: [
        Container(
          width: 88,
          height: 88,
          alignment: Alignment.center,
          decoration: const BoxDecoration(
            gradient: AppColors.brandGradient,
            shape: BoxShape.circle,
          ),
          child: Text(
            initials,
            style: AppTextStyles.displayMd.copyWith(color: AppColors.white),
          ),
        ),
        const SizedBox(height: 16),
        Text(
          user.fullName?.isNotEmpty == true ? user.fullName! : user.username,
          style: AppTextStyles.headline,
        ),
        const SizedBox(height: 4),
        Text(
          '@${user.username}',
          style: AppTextStyles.body,
        ),
      ],
    );
  }
}

// ============================================================
// SECTION CARD
// ============================================================

class _SectionCard extends StatelessWidget {
  final String title;
  final List<Widget> children;

  const _SectionCard({required this.title, required this.children});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.slate200),
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: AppTextStyles.label),
          const SizedBox(height: 12),
          ...children,
        ],
      ),
    );
  }
}

// ============================================================
// ROWS
// ============================================================

class _InfoRow extends StatelessWidget {
  final String label;
  final String value;

  const _InfoRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: AppTextStyles.body),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: AppTextStyles.bodyLg.copyWith(
                fontWeight: FontWeight.w600,
                color: AppColors.slate900,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _StatusRow extends StatelessWidget {
  final String label;
  final bool value;

  const _StatusRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: AppTextStyles.body),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: value ? AppColors.primarySurface : AppColors.slate100,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              value ? 'Yes' : 'No',
              style: AppTextStyles.caption.copyWith(
                color: value ? AppColors.primaryDark : AppColors.slate600,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}