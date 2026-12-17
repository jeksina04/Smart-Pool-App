import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../util/app_colors.dart';
import '../../../../../util/app_typography.dart';

class LegalDocumentContent extends StatelessWidget {
  final String content;

  const LegalDocumentContent({
    super.key,
    required this.content,
  });

  @override
  Widget build(BuildContext context) {
    final lines = content.split('\n');

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: lines.map((line) {
        final text = line.trim();

        if (text.isEmpty) {
          return SizedBox(height: 10.h);
        }

        // Heading 1
        if (text.startsWith('# ')) {
          return Padding(
            padding: EdgeInsets.only(bottom: 10.h, top: 8.h),
            child: Text(
              text.substring(2),
              style: AppTypography.sectionHeader,
            ),
          );
        }

        // Heading 2
        if (text.startsWith('## ')) {
          return Padding(
            padding: EdgeInsets.only(bottom: 8.h, top: 8.h),
            child: Text(
              text.substring(3),
              style: AppTypography.quickActionsHeading,
            ),
          );
        }

        // Heading 3
        if (text.startsWith('### ')) {
          return Padding(
            padding: EdgeInsets.only(bottom: 6.h, top: 6.h),
            child: Text(
              text.substring(4),
              style: AppTypography.inputLabel,
            ),
          );
        }

        // Bullet points
        if (text.startsWith('- ') || text.startsWith('* ')) {
          return Padding(
            padding: EdgeInsets.only(left: 12.w, bottom: 6.h),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('• '),
                Expanded(
                  child: Text(
                    _removeMarkdown(text.substring(2)),
                    style: AppTypography.infoLabel,
                  ),
                ),
              ],
            ),
          );
        }

        // Numbered lists
        final numberedMatch =
        RegExp(r'^(\d+)\.\s+(.*)$').firstMatch(text);

        if (numberedMatch != null) {
          return Padding(
            padding: EdgeInsets.only(left: 12.w, bottom: 6.h),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('${numberedMatch.group(1)}. '),
                Expanded(
                  child: Text(
                    _removeMarkdown(numberedMatch.group(2)!),
                    style: AppTypography.infoLabel,
                  ),
                ),
              ],
            ),
          );
        }

        // Normal paragraph
        return Padding(
          padding: EdgeInsets.only(bottom: 10.h),
          child: Text(
            _removeMarkdown(text),
            style: AppTypography.infoLabel.copyWith(
              color: AppColors.darkNavy,
              height: 1.6,
            ),
          ),
        );
      }).toList(),
    );
  }

  String _removeMarkdown(String text) {
    return text
        .replaceAll(RegExp(r'\*\*(.*?)\*\*'), r'$1')
        .replaceAll(RegExp(r'\*(.*?)\*'), r'$1')
        .replaceAll(RegExp(r'__(.*?)__'), r'$1')
        .replaceAll(RegExp(r'_(.*?)_'), r'$1')
        .replaceAll('~~', '')
        .replaceAll('`', '');
  }
}