import 'package:ai_document_analyzer/core/theme/theme.dart';
import 'package:ai_document_analyzer/features/documents/data/models/document_model.dart';
import 'package:flutter/material.dart';

typedef _TypeStyle = ({IconData icon, Color color});
typedef _StatusStyle = ({Color color, Color background});

class DocumentListItem extends StatelessWidget {
  const DocumentListItem({
    super.key,
    required this.document,
    required this.onTap,
  });

  final Document document;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final typeStyle = _typeStyle(document.type);
    final statusStyle = _statusStyle(document.status);

    return Material(
      color: AppColors.white,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AppColors.slate200),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: typeStyle.color.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(typeStyle.icon, color: typeStyle.color, size: 22),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      document.title,
                      style: AppTextStyles.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      _subtitle(document),
                      style: AppTextStyles.bodySm,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 8),
                    _StatusBadge(status: document.status, style: statusStyle),
                  ],
                ),
              ),
              const SizedBox(width: 4),
              const Padding(
                padding: EdgeInsets.only(top: 10),
                child: Icon(Icons.chevron_right_rounded,
                    color: AppColors.slate400),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _subtitle(Document doc) {
    final parts = <String>[
      doc.type.toUpperCase(),
      _formatSize(doc.size),
      if (doc.pages != null) '${doc.pages} page${doc.pages == 1 ? '' : 's'}',
      _formatDate(doc.createdAt),
    ];
    return parts.join(' • ');
  }
}

class _StatusBadge extends StatelessWidget {
  const _StatusBadge({required this.status, required this.style});

  final String status;
  final _StatusStyle style;

  @override
  Widget build(BuildContext context) {
    final label = status.isEmpty
        ? status
        : status[0].toUpperCase() + status.substring(1);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: style.background,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        label,
        style: AppTextStyles.caption.copyWith(
          color: style.color,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

_TypeStyle _typeStyle(String type) {
  switch (type.toLowerCase()) {
    case 'pdf':
      return (icon: Icons.picture_as_pdf_rounded, color: AppColors.danger);
    case 'docx':
    case 'doc':
      return (icon: Icons.description_rounded, color: AppColors.primary);
    case 'png':
    case 'jpg':
    case 'jpeg':
      return (icon: Icons.image_rounded, color: AppColors.success);
    case 'txt':
      return (icon: Icons.article_outlined, color: AppColors.slate600);
    default:
      return (icon: Icons.insert_drive_file_rounded, color: AppColors.slate400);
  }
}

/// Status values assumed: "pending" (not yet processed), "ready" (analysed,
/// chat/summary/translate available), "failed" (extraction errored). Adjust
/// the cases here if your backend uses different status strings.
_StatusStyle _statusStyle(String status) {
  switch (status.toLowerCase()) {
    case 'ready':
      return (color: AppColors.success, background: AppColors.success.withOpacity(0.12));
    case 'failed':
    case 'error':
      return (color: AppColors.danger, background: AppColors.dangerSurface);
    case 'pending':
    default:
      return (color: AppColors.warning, background: AppColors.warning.withOpacity(0.12));
  }
}

String _formatSize(int bytes) {
  if (bytes < 1024) return '$bytes B';
  if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(1)} KB';
  return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
}

String _formatDate(DateTime date) {
  const months = [
    'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
    'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
  ];
  return '${months[date.month - 1]} ${date.day}, ${date.year}';
}