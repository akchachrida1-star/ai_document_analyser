
import 'package:ai_document_analyzer/features/documents/data/models/summary_model.dart';
import 'package:ai_document_analyzer/features/documents/presentation/widgets/async_section_view.dart';
import 'package:flutter/material.dart';
import 'package:ai_document_analyzer/core/theme/theme.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
class SummaryTab extends StatelessWidget {
  const SummaryTab({
    super.key,
    required this.value,
    required this.onGenerate,
    required this.onRegenerate,
  });

  /// null = summary hasn't been requested for this document yet.
  final AsyncValue<SummaryResponse>? value;
  final VoidCallback onGenerate;
  final VoidCallback onRegenerate;

  @override
  Widget build(BuildContext context) {
    if (value == null) {
      return _StartState(onGenerate: onGenerate);
    }

    return AsyncSectionView<SummaryResponse>(
      value: value,
      loadingLabel: 'Summarizing…',
      onRetry: onGenerate,
      builder: (context, response) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                if (response.cached)
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: AppColors.slate100,
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      'Cached',
                      style: AppTextStyles.caption
                          .copyWith(color: AppColors.slate600),
                    ),
                  ),
                const Spacer(),
                TextButton.icon(
                  onPressed: onRegenerate,
                  icon: const Icon(Icons.refresh_rounded, size: 16),
                  label: const Text('Regenerate'),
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
                response.summary,
                style: AppTextStyles.body.copyWith(height: 1.6),
              ),
            ),
          ],
        );
      },
    );
  }
}

class _StartState extends StatelessWidget {
  const _StartState({required this.onGenerate});
  final VoidCallback onGenerate;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 48),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 44,
              height: 44,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: AppColors.primarySurface,
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(Icons.auto_awesome_outlined,
                  color: AppColors.primary, size: 22),
            ),
            const SizedBox(height: 14),
            Text('No summary yet', style: AppTextStyles.title),
            const SizedBox(height: 4),
            Text(
              'Generate a concise summary of this document.',
              style: AppTextStyles.bodySm,
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: onGenerate,
              child: const Text('Generate summary'),
            ),
          ],
        ),
      ),
    );
  }
}