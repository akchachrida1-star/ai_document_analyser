import 'package:ai_document_analyzer/features/admin/providers/admin_documents_controller_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/theme.dart'; // adjust path to your app_theme.dart
import '../../../documents/data/models/document_model.dart'; // adjust path to your document_model.dart

/// NOTE: I don't have your actual Document model fields, so this assumes
/// id, filename, status, userId, createdAt — the common shape implied by
/// your DocumentsListPage/ResultsPage/UploadPage. Rename the DataCell
/// lookups below (document.xxx) to match your real Document class.
class AdminDocumentsPage extends ConsumerWidget {
  const AdminDocumentsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(adminDocumentsControllerProvider);
    final controller = ref.read(adminDocumentsControllerProvider.notifier);

    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Documents', style: AppTextStyles.headline),
              IconButton(
                icon: const Icon(Icons.refresh),
                onPressed: state.status == AdminDocumentsStatus.loading
                    ? null
                    : controller.loadDocuments,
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
            child: state.status == AdminDocumentsStatus.loading && state.documents.isEmpty
                ? const Center(child: CircularProgressIndicator())
                : state.documents.isEmpty
                ? Center(child: Text('No documents found', style: AppTextStyles.body))
                : _DocumentsTable(
              documents: state.documents,
              onDelete: (doc) => _confirmDelete(context, controller, doc),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _confirmDelete(
      BuildContext context,
      AdminDocumentsController controller,
      Document document,
      ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete document'),
        content: Text('Delete "${document.filename}"? This cannot be undone.'),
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
      await controller.deleteDocument(document.id);
    }
  }
}

class _DocumentsTable extends StatelessWidget {
  final List<Document> documents;
  final void Function(Document) onDelete;

  const _DocumentsTable({required this.documents, required this.onDelete});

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
              DataColumn(label: Text('Filename')),
              DataColumn(label: Text('Owner (user id)')),
              DataColumn(label: Text('Status')),
              DataColumn(label: Text('Created')),
              DataColumn(label: Text('')),
            ],
            rows: [
              for (final document in documents)
                DataRow(
                  cells: [
                    DataCell(Text('${document.id}')),
                    DataCell(Text(document.filename)),
                    DataCell(Text('${document.userId}')),
                    DataCell(_StatusBadge(status: document.status)),
                    DataCell(Text(_formatDate(document.createdAt))),
                    DataCell(
                      IconButton(
                        icon: const Icon(Icons.delete_outline, color: AppColors.danger),
                        onPressed: () => onDelete(document),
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

  String _formatDate(DateTime date) {
    return '${date.day.toString().padLeft(2, '0')}/'
        '${date.month.toString().padLeft(2, '0')}/'
        '${date.year}';
  }
}

class _StatusBadge extends StatelessWidget {
  final String status;

  const _StatusBadge({required this.status});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: AppColors.slate100,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        status,
        style: AppTextStyles.caption.copyWith(
          color: AppColors.slate700,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}