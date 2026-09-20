import 'dart:async';

import 'package:ai_document_analyzer/core/theme/theme.dart';
import 'package:ai_document_analyzer/features/documents/provider/upload_provider.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// pubspec.yaml needs: file_picker: ^8.0.0 (or latest)

const _imageExtensions = ['png', 'jpg', 'jpeg'];
const _allowedExtensions = ['pdf', 'docx', 'txt', ..._imageExtensions];

bool _isImage(String fileName) {
  final ext = fileName.split('.').last.toLowerCase();
  return _imageExtensions.contains(ext);
}

class UploadPage extends ConsumerStatefulWidget {
  const UploadPage({super.key, this.onViewDocument});

  /// Called with the ready document's id once upload + extraction succeed,
  final void Function(int documentId)? onViewDocument;

  @override
  ConsumerState<UploadPage> createState() => _UploadPageState();
}

class _UploadPageState extends ConsumerState<UploadPage> {
  final _titleController = TextEditingController();

  PlatformFile? _pickedFile;
  Timer? _autoNavigateTimer;

  @override
  void dispose() {
    _titleController.dispose();
    _autoNavigateTimer?.cancel();
    super.dispose();
  }

  Future<void> _pickFile() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: _allowedExtensions,
      withData: true, // required cross-platform — bytes, not path, is now the source of truth
    );
    if (result == null || result.files.single.bytes == null) return;

    final file = result.files.single;
    setState(() {
      _pickedFile = file;
      if (_titleController.text.trim().isEmpty) {
        _titleController.text = _stripExtension(file.name);
      }
    });
    ref.read(uploadControllerProvider.notifier).reset();
  }

  void _clearFile() {
    _autoNavigateTimer?.cancel();
    setState(() => _pickedFile = null);
    _titleController.clear();
    ref.read(uploadControllerProvider.notifier).reset();
  }

  void _submit() {
    final file = _pickedFile;
    if (file == null || file.bytes == null) return;
    final title = _titleController.text.trim().isEmpty
        ? _stripExtension(file.name)
        : _titleController.text.trim();

    ref.read(uploadControllerProvider.notifier).uploadAndAnalyze(
      title: title,
      fileName: file.name,
      fileBytes: file.bytes!,
    );
  }

  static String _stripExtension(String name) {
    final dot = name.lastIndexOf('.');
    return dot == -1 ? name : name.substring(0, dot);
  }

  static String _formatBytes(int bytes) {
    if (bytes < 1024) return '$bytes B';
    if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(1)} KB';
    return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
  }

  @override
  Widget build(BuildContext context) {
    final uploadState = ref.watch(uploadControllerProvider);

    ref.listen<UploadState>(uploadControllerProvider, (previous, next) {
      if (next.status == UploadStatus.error &&
          next.errorMessage != null &&
          next.errorMessage != previous?.errorMessage) {
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(SnackBar(content: Text(next.errorMessage!)));
      }

      // Just landed on success (not already there) -> confirm, then hand
      // off to the results page automatically.
      if (next.status == UploadStatus.success &&
          previous?.status != UploadStatus.success) {
        final doc = next.document;
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(
            SnackBar(
              backgroundColor: AppColors.success,
              behavior: SnackBarBehavior.floating,
              content: Row(
                children: const [
                  Icon(Icons.check_circle_outline_rounded,
                      color: AppColors.white, size: 20),
                  SizedBox(width: 10),
                  Text('Document uploaded and analyzed successfully'),
                ],
              ),
            ),
          );

        if (doc != null && widget.onViewDocument != null) {
          _autoNavigateTimer?.cancel();
          _autoNavigateTimer = Timer(const Duration(milliseconds: 1100), () {
            if (mounted) widget.onViewDocument!(doc.id);
          });
        }
      }
    });

    return Scaffold(
      backgroundColor: AppColors.slate50,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 480),
              child: uploadState.status == UploadStatus.success
                  ? _SuccessCard(
                state: uploadState,
                onUploadAnother: () {
                  _clearFile();
                },
                onView: widget.onViewDocument,
              )
                  : _UploadForm(
                titleController: _titleController,
                pickedFile: _pickedFile,
                state: uploadState,
                onPickFile: _pickFile,
                onClearFile: _clearFile,
                onSubmit: _submit,
                formatBytes: _formatBytes,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _UploadForm extends StatelessWidget {
  const _UploadForm({
    required this.titleController,
    required this.pickedFile,
    required this.state,
    required this.onPickFile,
    required this.onClearFile,
    required this.onSubmit,
    required this.formatBytes,
  });

  final TextEditingController titleController;
  final PlatformFile? pickedFile;
  final UploadState state;
  final VoidCallback onPickFile;
  final VoidCallback onClearFile;
  final VoidCallback onSubmit;
  final String Function(int) formatBytes;

  @override
  Widget build(BuildContext context) {
    final isBusy = state.isBusy;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('Upload a document', style: AppTextStyles.displayMd),
        const SizedBox(height: 4),
        Text(
          'PDF, DOCX, TXT, PNG, or JPG — up to 100MB.',
          style: AppTextStyles.body,
        ),
        const SizedBox(height: 28),

        // ---------- drop / pick area ----------
        if (pickedFile == null)
          _PickArea(onTap: isBusy ? null : onPickFile)
        else
          _PickedFileCard(
            file: pickedFile!,
            onClear: isBusy ? null : onClearFile,
            formatBytes: formatBytes,
          ),

        const SizedBox(height: 20),

        // ---------- title field ----------
        TextField(
          controller: titleController,
          enabled: !isBusy,
          decoration: const InputDecoration(labelText: 'Title'),
        ),
        const SizedBox(height: 24),

        // ---------- submit ----------
        SizedBox(
          height: 48,
          child: ElevatedButton(
            onPressed: (pickedFile == null || isBusy) ? null : onSubmit,
            child: isBusy
                ? Row(
              mainAxisAlignment: MainAxisAlignment.center,
              mainAxisSize: MainAxisSize.min,
              children: [
                const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(
                    strokeWidth: 2.2,
                    valueColor: AlwaysStoppedAnimation(AppColors.white),
                  ),
                ),
                const SizedBox(width: 12),
                Text(
                  state.status == UploadStatus.uploading
                      ? 'Uploading…'
                      : 'Analyzing…',
                ),
              ],
            )
                : const Text('Upload & Analyze'),
          ),
        ),
      ],
    );
  }
}

class _PickArea extends StatelessWidget {
  const _PickArea({required this.onTap});
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: DottedBorderBox(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 40, horizontal: 20),
          child: Column(
            children: [
              Container(
                width: 44,
                height: 44,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: AppColors.primarySurface,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.upload_rounded,
                  color: AppColors.primary,
                  size: 22,
                ),
              ),
              const SizedBox(height: 14),
              Text(
                'Click to choose a file',
                style: AppTextStyles.title,
              ),
              const SizedBox(height: 4),
              Text(
                'or drag and drop',
                style: AppTextStyles.bodySm,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Simple dashed-border container (no extra package required).
class DottedBorderBox extends StatelessWidget {
  const DottedBorderBox({required this.child, super.key});
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _DashedBorderPainter(),
      child: child,
    );
  }
}

class _DashedBorderPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = AppColors.slate300
      ..strokeWidth = 1.4
      ..style = PaintingStyle.stroke;

    final rrect = RRect.fromRectAndRadius(
      Rect.fromLTWH(0.7, 0.7, size.width - 1.4, size.height - 1.4),
      const Radius.circular(16),
    );

    const dashWidth = 6.0;
    const gapWidth = 5.0;
    final path = Path()..addRRect(rrect);

    for (final metric in path.computeMetrics()) {
      var distance = 0.0;
      while (distance < metric.length) {
        final next = distance + dashWidth;
        canvas.drawPath(
          metric.extractPath(distance, next.clamp(0, metric.length)),
          paint,
        );
        distance = next + gapWidth;
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _PickedFileCard extends StatelessWidget {
  const _PickedFileCard({
    required this.file,
    required this.onClear,
    required this.formatBytes,
  });

  final PlatformFile file;
  final VoidCallback? onClear;
  final String Function(int) formatBytes;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.slate200),
      ),
      child: Row(
        children: [
          _isImage(file.name) && file.bytes != null
              ? ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: Image.memory(
              file.bytes!,
              width: 40,
              height: 40,
              fit: BoxFit.cover,
            ),
          )
              : Container(
            width: 40,
            height: 40,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: AppColors.primarySurface,
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(
              Icons.insert_drive_file_outlined,
              color: AppColors.primary,
              size: 20,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  file.name,
                  style: AppTextStyles.title.copyWith(fontSize: 14),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 2),
                Text(formatBytes(file.size), style: AppTextStyles.bodySm),
              ],
            ),
          ),
          if (onClear != null)
            IconButton(
              icon: const Icon(Icons.close_rounded, size: 18),
              color: AppColors.slate400,
              onPressed: onClear,
            ),
        ],
      ),
    );
  }
}

class _SuccessCard extends StatelessWidget {
  const _SuccessCard({
    required this.state,
    required this.onUploadAnother,
    this.onView,
  });

  final UploadState state;
  final VoidCallback onUploadAnother;
  final void Function(int documentId)? onView;

  @override
  Widget build(BuildContext context) {
    final doc = state.document;

    return Container(
      padding: const EdgeInsets.all(28),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.slate200),
      ),
      child: Column(
        children: [
          Container(
            width: 52,
            height: 52,
            alignment: Alignment.center,
            decoration: const BoxDecoration(
              color: AppColors.success,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.check_rounded,
              color: AppColors.white,
              size: 26,
            ),
          ),
          const SizedBox(height: 18),
          Text('Document ready', style: AppTextStyles.headline),
          const SizedBox(height: 6),
          if (doc != null)
            Text(
              doc.title,
              textAlign: TextAlign.center,
              style: AppTextStyles.body,
            ),
          if (onView != null) ...[
            const SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const SizedBox(
                  width: 12,
                  height: 12,
                  child: CircularProgressIndicator(
                    strokeWidth: 1.8,
                    valueColor: AlwaysStoppedAnimation(AppColors.slate400),
                  ),
                ),
                const SizedBox(width: 8),
                Text('Opening analysis…', style: AppTextStyles.bodySm),
              ],
            ),
          ],
          const SizedBox(height: 24),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: onUploadAnother,
                  child: const Text('Upload another'),
                ),
              ),
              if (onView != null && doc != null) ...[
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton(
                    onPressed: () => onView!(doc.id),
                    child: const Text('View now'),
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}