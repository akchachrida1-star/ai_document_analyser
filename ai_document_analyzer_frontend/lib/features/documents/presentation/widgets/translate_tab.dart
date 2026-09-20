
import 'package:ai_document_analyzer/features/documents/data/models/translate_model.dart';
import 'package:ai_document_analyzer/features/documents/presentation/widgets/async_section_view.dart';
import 'package:flutter/material.dart';
import 'package:ai_document_analyzer/core/theme/theme.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
// Adjust to whatever languages your backend / ai_service actually supports.
const _languages = [
  'Arabic', 'French', 'Spanish', 'German', 'English', 'Chinese',
];

class TranslateTab extends StatelessWidget {
  const TranslateTab({
    super.key,
    required this.value,
    required this.selectedLanguage,
    required this.onLanguageChanged,
    required this.onTranslate,
  });

  /// null = no translation requested yet for the current language.
  final AsyncValue<TranslationResponse>? value;
  final String selectedLanguage;
  final ValueChanged<String> onLanguageChanged;
  final VoidCallback onTranslate;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 14),
                decoration: BoxDecoration(
                  color: AppColors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.slate200),
                ),
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<String>(
                    value: selectedLanguage,
                    isExpanded: true,
                    icon: const Icon(Icons.expand_more_rounded,
                        color: AppColors.slate400),
                    style: AppTextStyles.body.copyWith(
                      color: AppColors.slate900,
                      fontWeight: FontWeight.w500,
                    ),
                    items: [
                      for (final lang in _languages)
                        DropdownMenuItem(value: lang, child: Text(lang)),
                    ],
                    onChanged: (lang) {
                      if (lang != null) onLanguageChanged(lang);
                    },
                  ),
                ),
              ),
            ),
            const SizedBox(width: 12),
            SizedBox(
              height: 48,
              child: ElevatedButton(
                onPressed: onTranslate,
                child: const Text('Translate'),
              ),
            ),
          ],
        ),
        const SizedBox(height: 20),
        if (value == null)
          const _StartState()
        else
          AsyncSectionView<TranslationResponse>(
            value: value,
            loadingLabel: 'Translating…',
            onRetry: onTranslate,
            builder: (context, response) {
              return Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.slate200),
                ),
                child: SelectableText(
                  response.translation,
                  style: AppTextStyles.body.copyWith(height: 1.6),
                ),
              );
            },
          ),
      ],
    );
  }
}

class _StartState extends StatelessWidget {
  const _StartState();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 40),
      child: Center(
        child: Text(
          'Choose a language and translate the extracted text.',
          style: AppTextStyles.bodySm,
        ),
      ),
    );
  }
}