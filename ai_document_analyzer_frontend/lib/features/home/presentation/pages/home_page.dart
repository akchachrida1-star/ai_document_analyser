
import 'package:ai_document_analyzer/features/home/providers/analysis_stats_provider.dart';
import 'package:flutter/material.dart';
import 'package:ai_document_analyzer/core/theme/theme.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
class HomePage extends StatelessWidget {
  const HomePage({
    super.key,

    this.onSeeDemo,
    this.onUploadNow,
  });


  final VoidCallback? onSeeDemo;
  final VoidCallback? onUploadNow;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.white,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final isWide = constraints.maxWidth >= 900;
            return ListView(
              children: [
                _HeroSection(
                  isWide: isWide,
                  onStartAnalyzing: (){
                    context.goNamed("upload");
                  },
                  onSeeDemo: onSeeDemo,
                ),
                _StatsSection(isWide: isWide),
                const SizedBox(height: 8),
                _CapabilitiesSection(isWide: isWide),
                _FormatsSection(),
                _ProcessSection(isWide: isWide),
                _CtaSection(onUploadNow: onUploadNow),
              ],
            );
          },
        ),
      ),
    );
  }
}

/// Shared horizontal padding + max-width wrapper used by every section.
class _SectionWrap extends StatelessWidget {
  const _SectionWrap({
    required this.child,
    this.background,
    this.padding = const EdgeInsets.symmetric(vertical: 56),
  });

  final Widget child;
  final Color? background;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      color: background,
      padding: padding,
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1080),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: child,
          ),
        ),
      ),
    );
  }
}

/// ---------- 1. Hero ----------
class _HeroSection extends StatelessWidget {
  const _HeroSection({
    required this.isWide,
    this.onStartAnalyzing,
    this.onSeeDemo,
  });

  final bool isWide;
  final VoidCallback? onStartAnalyzing;
  final VoidCallback? onSeeDemo;

  @override
  Widget build(BuildContext context) {
    return _SectionWrap(
      padding: EdgeInsets.only(top: isWide ? 96 : 56, bottom: 64),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // Eyebrow pill
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
            decoration: BoxDecoration(
              color: AppColors.primarySurface,
              borderRadius: BorderRadius.circular(999),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 6,
                  height: 6,
                  decoration: const BoxDecoration(
                    color: AppColors.primary,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  '< 3s analysis',
                  style: AppTextStyles.bodySm.copyWith(
                    color: AppColors.primaryDark,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),

          // Headline
          Text.rich(
            TextSpan(
              style: (isWide ? AppTextStyles.displayLg : AppTextStyles.displayMd)
                  .copyWith(fontSize: isWide ? 48 : 32, height: 1.1),
              children: [
                const TextSpan(text: 'Analyze Documents\nwith '),
                TextSpan(
                  text: 'AI Precision',
                  style: TextStyle(color: AppColors.primary),
                ),
              ],
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 20),

          // Subtext
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: Text(
              'Extract insights, summarize content, and detect entities from '
                  'any document in seconds. Built for professionals who need '
                  'answers fast.',
              textAlign: TextAlign.center,
              style: AppTextStyles.bodyLg,
            ),
          ),
          const SizedBox(height: 32),

          // CTAs
          Wrap(
            spacing: 12,
            runSpacing: 12,
            alignment: WrapAlignment.center,
            children: [
              SizedBox(
                height: 48,
                child: ElevatedButton(
                  onPressed: onStartAnalyzing,
                  child: const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 8),
                    child: Text('Start Analyzing'),
                  ),
                ),
              ),
              SizedBox(
                height: 48,
                child: OutlinedButton(
                  onPressed: onSeeDemo,
                  child: const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 8),
                    child: Text('See Demo'),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}


/// ---------- 2. Stats ----------
class _StatsSection extends ConsumerWidget {
  const _StatsSection({required this.isWide});

  final bool isWide;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final statsAsync = ref.watch(analysisStatsProvider);

    return _SectionWrap(
      padding: const EdgeInsets.symmetric(vertical: 32),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 28, horizontal: 24),
        decoration: BoxDecoration(
          color: AppColors.slate50,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: AppColors.slate200),
        ),
        child: statsAsync.when(
          loading: () => const SizedBox(
            height: 80,
            child: Center(child: CircularProgressIndicator()),
          ),
          error: (err, stack) => SizedBox(
            height: 80,
            child: Center(
              child: Text('Unable to load stats', style: AppTextStyles.bodySm),
            ),
          ),
          data: (stats) {
            final accuracyRate = stats.totalAnalyses > 0
                ? (stats.successfulAnalyses / stats.totalAnalyses * 100)
                .toStringAsFixed(1)
                : '0.0';

            final items = [
              (value: '${stats.totalAnalyses}', label: 'Documents Analyzed'),
              (value: '$accuracyRate%', label: 'Accuracy Rate'),
              (value: '<3s', label: 'Avg. Analysis Time'),
            ];

            return Flex(
              direction: isWide ? Axis.horizontal : Axis.vertical,
              children: [
                for (var i = 0; i < items.length; i++) ...[
                  Expanded(
                    child: Column(
                      children: [
                        Text(items[i].value, style: AppTextStyles.displayMd),
                        const SizedBox(height: 4),
                        Text(items[i].label, style: AppTextStyles.bodySm),
                      ],
                    ),
                  ),
                  if (i != items.length - 1)
                    isWide
                        ? const SizedBox(
                      height: 40,
                      child: VerticalDivider(color: AppColors.slate200),
                    )
                        : const Padding(
                      padding: EdgeInsets.symmetric(vertical: 20),
                      child: Divider(color: AppColors.slate200),
                    ),
                ],
              ],
            );
          },
        ),
      ),
    );
  }
}

/// ---------- 3. Capabilities ----------
class _Feature {
  final IconData icon;
  final String title;
  final String description;
  const _Feature(this.icon, this.title, this.description);
}

class _CapabilitiesSection extends StatelessWidget {
  const _CapabilitiesSection({required this.isWide});

  final bool isWide;

  static const _features = [
    _Feature(
      Icons.auto_awesome_outlined,
      'AI Summarization',
      'Concise summaries of any length with key points extracted '
          'automatically.',
    ),
    _Feature(
      Icons.person_search_outlined,
      'Entity Detection',
      'Identify people, organizations, locations, and dates from '
          'unstructured text.',
    ),
    _Feature(
      Icons.insights_outlined,
      'Sentiment Analysis',
      'Understand emotional tone and sentiment with granular '
          'section-level scoring.',
    ),
    _Feature(
      Icons.shield_outlined,
      'Privacy First',
      'Documents are processed in isolation and never stored after '
          'analysis completes.',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return _SectionWrap(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          _Eyebrow('Capabilities'),
          const SizedBox(height: 10),
          Text(
            'Everything you need to understand documents',
            textAlign: TextAlign.center,
            style: AppTextStyles.displayMd.copyWith(fontSize: 28),
          ),
          const SizedBox(height: 40),
          LayoutBuilder(
            builder: (context, c) {
              final columns = isWide ? 4 : (c.maxWidth >= 560 ? 2 : 1);
              final cardWidth = (c.maxWidth - (columns - 1) * 16) / columns;
              return Wrap(
                spacing: 16,
                runSpacing: 16,
                children: [
                  for (final f in _features)
                    SizedBox(
                      width: cardWidth,
                      child: _FeatureCard(f),
                    ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}

class _FeatureCard extends StatelessWidget {
  const _FeatureCard(this.feature);
  final _Feature feature;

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
              color: AppColors.primarySurface,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(feature.icon, color: AppColors.primary, size: 20),
          ),
          const SizedBox(height: 16),
          Text(feature.title, style: AppTextStyles.title),
          const SizedBox(height: 6),
          Text(feature.description, style: AppTextStyles.bodySm),
        ],
      ),
    );
  }
}

/// ---------- Supported formats ----------
class _FormatsSection extends StatelessWidget {
  static const _formats = [
    'PDF', 'DOCX', 'PPTX', 'TXT', 'XLSX', 'CSV', 'RTF', 'ODT',
  ];

  @override
  Widget build(BuildContext context) {
    return _SectionWrap(
      padding: const EdgeInsets.only(bottom: 56),
      child: Column(
        children: [
          Text(
            'Supported Formats',
            style: AppTextStyles.label.copyWith(
              letterSpacing: 0.6,
              color: AppColors.slate400,
            ),
          ),
          const SizedBox(height: 14),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            alignment: WrapAlignment.center,
            children: [
              for (final f in _formats)
                Container(
                  padding:
                  const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: AppColors.slate100,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    f,
                    style: AppTextStyles.bodySm.copyWith(
                      fontWeight: FontWeight.w600,
                      color: AppColors.slate700,
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

/// ---------- 4. Process ----------
class _Step {
  final String number;
  final String title;
  final String description;
  const _Step(this.number, this.title, this.description);
}

class _ProcessSection extends StatelessWidget {
  const _ProcessSection({required this.isWide});

  final bool isWide;

  static const _steps = [
    _Step(
      '1',
      'Upload Your Document',
      'Drop any PDF, DOCX, PPTX, or TXT file. Up to 100MB supported '
          'across all formats.',
    ),
    _Step(
      '2',
      'AI Processes Content',
      'Models extract structure, named entities, sentiment, and key '
          'insights in parallel.',
    ),
    _Step(
      '3',
      'Review & Export',
      'Get a full analysis report. Export insights as JSON, CSV, or '
          'share with your team.',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return _SectionWrap(
      background: AppColors.slate50,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          _Eyebrow('Process'),
          const SizedBox(height: 10),
          Text(
            'From upload to insights in seconds',
            textAlign: TextAlign.center,
            style: AppTextStyles.displayMd.copyWith(fontSize: 28),
          ),
          const SizedBox(height: 40),
          Flex(
            direction: isWide ? Axis.horizontal : Axis.vertical,
            crossAxisAlignment:
            isWide ? CrossAxisAlignment.start : CrossAxisAlignment.stretch,
            children: [
              for (var i = 0; i < _steps.length; i++) ...[
                Expanded(child: _StepTile(_steps[i])),
                if (i != _steps.length - 1)
                  SizedBox(width: isWide ? 16 : 0, height: isWide ? 0 : 24),
              ],
            ],
          ),
        ],
      ),
    );
  }
}

class _StepTile extends StatelessWidget {
  const _StepTile(this.step);
  final _Step step;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 36,
          height: 36,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: AppColors.primary,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Text(
            step.number,
            style: AppTextStyles.title.copyWith(color: AppColors.white),
          ),
        ),
        const SizedBox(height: 14),
        Text(step.title, style: AppTextStyles.title),
        const SizedBox(height: 6),
        Text(step.description, style: AppTextStyles.bodySm),
      ],
    );
  }
}

/// ---------- 5. Final CTA ----------
class _CtaSection extends StatelessWidget {
  const _CtaSection({this.onUploadNow});
  final VoidCallback? onUploadNow;

  @override
  Widget build(BuildContext context) {
    return _SectionWrap(
      padding: const EdgeInsets.symmetric(vertical: 72),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 48, horizontal: 32),
        decoration: BoxDecoration(
          gradient: AppColors.brandGradient,
          borderRadius: BorderRadius.circular(24),
        ),
        child: Column(
          children: [
            Text(
              'Ready to analyze your first document?',
              textAlign: TextAlign.center,
              style: AppTextStyles.displayMd
                  .copyWith(color: AppColors.white, fontSize: 26),
            ),
            const SizedBox(height: 10),
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 460),
              child: Text(
                'No account required. Upload and get results instantly — '
                    'free for up to 5 documents.',
                textAlign: TextAlign.center,
                style: AppTextStyles.body
                    .copyWith(color: AppColors.white.withOpacity(0.85)),
              ),
            ),
            const SizedBox(height: 28),
            SizedBox(
              height: 48,
              child: ElevatedButton(
                onPressed: onUploadNow,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.white,
                  foregroundColor: AppColors.primary,
                ),
                child: const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 12),
                  child: Text('Upload Now'),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// ---------- shared eyebrow label ----------
class _Eyebrow extends StatelessWidget {
  const _Eyebrow(this.text);
  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(
      text.toUpperCase(),
      style: AppTextStyles.label.copyWith(
        color: AppColors.primary,
        letterSpacing: 0.8,
      ),
    );
  }
}