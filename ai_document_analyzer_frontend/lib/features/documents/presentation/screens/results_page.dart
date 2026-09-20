import 'package:ai_document_analyzer/features/chat/presentation/widgets/chat_tab.dart';
import 'package:ai_document_analyzer/features/documents/presentation/widgets/extracted_text_tab.dart';
import 'package:ai_document_analyzer/features/documents/presentation/widgets/summary_tab.dart';
import 'package:ai_document_analyzer/features/documents/presentation/widgets/translate_tab.dart';
import 'package:ai_document_analyzer/features/documents/provider/results_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ai_document_analyzer/core/theme/theme.dart';

/// Which tab the results page shows. A superset of ResultTab (extracted /
/// summary / translate, which drive ResultsController) plus `chat`, which
/// has its own controller (ChatController) and isn't part of ResultsState —
/// chat is a separate entity/lifecycle, not a document "result".
enum _PageTab { extracted, summary, translate, chat }

class ResultsPage extends ConsumerStatefulWidget {
  const ResultsPage({
    super.key,
    required this.documentId,
    this.documentTitle,
  });

  final int documentId;
  final String? documentTitle;

  @override
  ConsumerState<ResultsPage> createState() => _ResultsPageState();
}

class _ResultsPageState extends ConsumerState<ResultsPage> {
  _PageTab _tab = _PageTab.extracted;

  @override
  Widget build(BuildContext context) {
    final controller =
    ref.read(resultsControllerProvider(widget.documentId).notifier);
    final state = ref.watch(resultsControllerProvider(widget.documentId));

    return Scaffold(
      backgroundColor: AppColors.slate50,
      appBar: AppBar(
        title: Text(widget.documentTitle ?? 'Document #${widget.documentId}'),
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _ResultsNavBar(
                    selected: _tab,
                    onChanged: (tab) {
                      setState(() => _tab = tab);
                      // Lazy-load the tab's data the first time it's opened.
                      if (tab == _PageTab.summary && state.summary == null) {
                        controller.loadSummary();
                      }
                      if (tab == _PageTab.translate &&
                          state.translation == null) {
                        controller.loadTranslation();
                      }
                      // Chat needs no explicit trigger here — ChatController
                      // loads its own session/history as soon as its family
                      // provider is first watched, inside ChatTab.
                    },
                  ),
                  const SizedBox(height: 20),
                  Expanded(
                    child: _tab == _PageTab.chat
                    // Chat manages its own scrolling (message list +
                    // fixed input bar), so it does NOT go inside the
                    // SingleChildScrollView the other tabs share.
                        ? ChatTab(documentId: widget.documentId)
                        : SingleChildScrollView(
                      child: switch (_tab) {
                        _PageTab.extracted => ExtractedTextTab(
                          value: state.extraction,
                          onRetry: () =>
                              controller.loadExtraction(force: true),
                        ),
                        _PageTab.summary => SummaryTab(
                          value: state.summary,
                          onGenerate: () => controller.loadSummary(),
                          onRegenerate: () =>
                              controller.loadSummary(force: true),
                        ),
                        _PageTab.translate => TranslateTab(
                          value: state.translation,
                          selectedLanguage: state.targetLanguage,
                          onLanguageChanged: (lang) => controller
                              .loadTranslation(targetLanguage: lang),
                          onTranslate: () =>
                              controller.loadTranslation(),
                        ),
                        _PageTab.chat => const SizedBox.shrink(), // unreachable
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Segmented nav bar: Extracted Text / Summary / Translate / Chat.
class _ResultsNavBar extends StatelessWidget {
  const _ResultsNavBar({required this.selected, required this.onChanged});

  final _PageTab selected;
  final ValueChanged<_PageTab> onChanged;

  static const _items = [
    (tab: _PageTab.extracted, label: 'Extracted Text', icon: Icons.article_outlined),
    (tab: _PageTab.summary, label: 'Summary', icon: Icons.auto_awesome_outlined),
    (tab: _PageTab.translate, label: 'Translate', icon: Icons.translate_rounded),
    (tab: _PageTab.chat, label: 'Chat', icon: Icons.chat_bubble_outline_rounded),
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: AppColors.slate100,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          for (final item in _items)
            Expanded(
              child: _NavItem(
                label: item.label,
                icon: item.icon,
                isSelected: selected == item.tab,
                onTap: () => onChanged(item.tab),
              ),
            ),
        ],
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  const _NavItem({
    required this.label,
    required this.icon,
    required this.isSelected,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.white : Colors.transparent,
          borderRadius: BorderRadius.circular(10),
          boxShadow: isSelected
              ? [
            BoxShadow(
              color: AppColors.slate900.withOpacity(0.06),
              blurRadius: 6,
              offset: const Offset(0, 1),
            ),
          ]
              : null,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 18,
              color: isSelected ? AppColors.primary : AppColors.slate400,
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: AppTextStyles.bodySm.copyWith(
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                color: isSelected ? AppColors.primary : AppColors.slate600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}