
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ai_document_analyzer/core/theme/theme.dart';
/// Consistent loading / error / data rendering for any AsyncValue, used by
/// all three result tabs so they don't each reinvent spinner/error UI.
class AsyncSectionView<T> extends StatelessWidget {
  const AsyncSectionView({
    super.key,
    required this.value,
    required this.builder,
    this.onRetry,
    this.loadingLabel,
  });

  final AsyncValue<T>? value;
  final Widget Function(BuildContext context, T data) builder;
  final VoidCallback? onRetry;
  final String? loadingLabel;

  @override
  Widget build(BuildContext context) {
    final v = value;
    if (v == null) {
      return const SizedBox.shrink();
    }
    return v.when(
      loading: () => _LoadingState(label: loadingLabel),
      error: (error, _) => _ErrorState(error: error, onRetry: onRetry),
      data: (data) => builder(context, data),
    );
  }
}

class _LoadingState extends StatelessWidget {
  const _LoadingState({this.label});
  final String? label;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 48),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(
              width: 24,
              height: 24,
              child: CircularProgressIndicator(strokeWidth: 2.4),
            ),
            if (label != null) ...[
              const SizedBox(height: 14),
              Text(label!, style: AppTextStyles.bodySm),
            ],
          ],
        ),
      ),
    );
  }
}

class _ErrorState extends StatelessWidget {
  const _ErrorState({required this.error, this.onRetry});
  final Object error;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 40),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.error_outline_rounded,
              color: AppColors.danger,
              size: 28,
            ),
            const SizedBox(height: 12),
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 320),
              child: Text(
                '$error',
                textAlign: TextAlign.center,
                style: AppTextStyles.bodySm,
              ),
            ),
            if (onRetry != null) ...[
              const SizedBox(height: 16),
              OutlinedButton(onPressed: onRetry, child: const Text('Retry')),
            ],
          ],
        ),
      ),
    );
  }
}