import 'package:ai_document_analyzer/core/theme/theme.dart';
import 'package:ai_document_analyzer/features/documents/data/models/document_model.dart';
import 'package:ai_document_analyzer/features/documents/presentation/widgets/async_section_view.dart';
import 'package:ai_document_analyzer/features/documents/presentation/widgets/document_list_item.dart';
import 'package:ai_document_analyzer/features/documents/provider/document_list_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

class DocumentsListPage extends ConsumerWidget {
  const DocumentsListPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final documentsAsync = ref.watch(documentsListProvider);

    return Scaffold(
      backgroundColor: AppColors.slate50,
      appBar: AppBar(title: const Text('My Documents')),
      body: SafeArea(
        child: RefreshIndicator(
          color: AppColors.primary,
          onRefresh: () => ref.refresh(documentsListProvider.future),
          child: AsyncSectionView<List<Document>>(
            value: documentsAsync,
            loadingLabel: 'Loading documents…',
            onRetry: () => ref.invalidate(documentsListProvider),
            builder: (context, documents) {
              if (documents.isEmpty) {
                // Wrapped in a scroll view so pull-to-refresh still works
                // when the list is empty.
                return LayoutBuilder(
                  builder: (context, constraints) => SingleChildScrollView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    child: ConstrainedBox(
                      constraints:
                      BoxConstraints(minHeight: constraints.maxHeight),
                      child: const _EmptyDocumentsState(),
                    ),
                  ),
                );
              }
              return ListView.separated(
                padding: const EdgeInsets.all(16),
                physics: const AlwaysScrollableScrollPhysics(),
                itemCount: documents.length,
                separatorBuilder: (_, __) => const SizedBox(height: 10),
                itemBuilder: (context, index) {
                  final document = documents[index];
                  return DocumentListItem(
                    document: document,
                    onTap: () => context.goNamed(
                      'results',
                      pathParameters: {'documentId': '${document.id}'},
                    ),
                  );
                },
              );
            },
          ),
        ),
      ),
    );
  }
}

class _EmptyDocumentsState extends StatelessWidget {
  const _EmptyDocumentsState();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.folder_open_rounded,
                size: 40, color: AppColors.slate300),
            const SizedBox(height: 12),
            Text(
              'No documents yet.',
              style: AppTextStyles.title,
            ),
            const SizedBox(height: 4),
            Text(
              'Upload a document to get started.',
              style: AppTextStyles.bodySm,
            ),
          ],
        ),
      ),
    );
  }
}