import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_skeleton/domain/model/customer_model/customer_legal_documents_model.dart';
import 'package:flutter_skeleton/presentation/screen/customer_settings_legal/legal_and_documents/widgets/legal_document_list_item.dart';
import 'package:flutter_skeleton/util/app_assets.dart';
import 'package:flutter_skeleton/util/app_colors.dart';
import 'package:intl/intl.dart';

class LegalDocumentsCard extends StatelessWidget {
  final List<CustomerLegalDocumentModel> documents;
  final ValueChanged<CustomerLegalDocumentModel> onDocumentTap;

  const LegalDocumentsCard({
    super.key,
    required this.documents,
    required this.onDocumentTap,
  });

  String _getIcon(String? type) {
    switch (type) {
      case 'terms_of_service':
        return AppAssets.icLegalDocuments;

      case 'privacy_policy':
        return AppAssets.icPrivacyPolicy;

      case 'ai_disclaimer':
        return AppAssets.icAlert;

      case 'service_agreement':
        return AppAssets.icDocument;

      default:
        return AppAssets.icDocument;
    }
  }

  String? _getSubtitle(CustomerLegalDocumentModel document) {
    final parts = <String>[];

    if (document.version?.isNotEmpty == true) {
      parts.add('Version ${document.version}');
    }

    if (document.publishedAt != null) {
      parts.add(
        DateFormat('MMM d, yyyy').format(
          document.publishedAt!.toLocal(),
        ),
      );
    }

    return parts.isEmpty ? null : parts.join(' • ');
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(16.r),
        boxShadow: [
          BoxShadow(
            color: AppColors.cardShadow,
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          for (int index = 0;
          index < documents.length;
          index++)
            LegalDocumentListItem(
              icon: _getIcon(documents[index].type),
              title: documents[index].title?.isNotEmpty == true
                  ? documents[index].title!
                  : 'Legal document',
              subtitle: _getSubtitle(documents[index]),
              isLast: index == documents.length - 1,
              onTap: () => onDocumentTap(documents[index]),
            ),
        ],
      ),
    );
  }
}