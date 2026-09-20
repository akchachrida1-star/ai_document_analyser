
import 'package:ai_document_analyzer/features/documents/data/models/document_analyse_results.dart';
import 'package:ai_document_analyzer/features/documents/presentation/widgets/async_section_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ai_document_analyzer/core/theme/theme.dart';
class ExtractedTextTab extends ConsumerWidget {
  const ExtractedTextTab({
    super.key,
    required this.value,
    required this.onRetry,
  });

  final AsyncValue<DocumentAnalyseResult> value;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return AsyncSectionView<DocumentAnalyseResult>(
      value: value,
      loadingLabel: 'Extracting text…',
      onRetry: onRetry,
      builder: (context, result) {
        if (result.errorMessage != null) {
          return _ErrorBanner(message: result.errorMessage!);
        }
        final text = result.extractedText ?? '';
        if (text.trim().isEmpty) {
          return const _EmptyState();
        }
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Text(
                  '${result.charCount} characters',
                  style: AppTextStyles.bodySm,
                ),
                const Spacer(),
                TextButton.icon(
                  onPressed: () {
                    Clipboard.setData(ClipboardData(text: text));
                    ScaffoldMessenger.of(context)
                      ..hideCurrentSnackBar()
                      ..showSnackBar(
                        const SnackBar(content: Text('Copied to clipboard')),
                      );
                  },
                  icon: const Icon(Icons.copy_rounded, size: 16),
                  label: const Text('Copy'),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.slate200),
              ),
              child: SelectableText(
                text,
                style: AppTextStyles.body.copyWith(height: 1.6),
              ),
            ),
          ],
        );
      },
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 48),
      child: Center(
        child: Text('No text was extracted from this document.',
            style: AppTextStyles.bodySm),
      ),
    );
  }
}

class _ErrorBanner extends StatelessWidget {
  const _ErrorBanner({required this.message});
  final String message;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.dangerSurface,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          const Icon(Icons.error_outline_rounded,
              color: AppColors.danger, size: 18),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              message,
              style: AppTextStyles.bodySm.copyWith(color: AppColors.danger),
            ),
          ),
        ],
      ),
    );
  }
}