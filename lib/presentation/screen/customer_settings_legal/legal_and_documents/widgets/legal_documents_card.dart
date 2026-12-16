import 'package:ez_localization/ez_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_skeleton/domain/model/legal_documents_model.dart';
import 'package:flutter_skeleton/presentation/screen/customer_settings_legal/legal_and_documents/widgets/legal_document_list_item.dart';
import 'package:intl/intl.dart';

import '../../../../../util/app_assets.dart';
import '../../../../../util/app_colors.dart';
import '../../../../service/navigation.dart';

class LegalDocumentsCard extends StatelessWidget {
  final List<LegalDocumentSummary> documents;

  const LegalDocumentsCard({
    super.key,
    this.documents = const [],
  });

  String _iconForType(String? type) {
    switch ((type ?? '').trim().toLowerCase()) {
      case 'privacy_policy':
        return AppAssets.icPrivacyPolicy;
      case 'ai_disclaimer':
        return AppAssets.icAlert;
      case 'service_agreement':
        return AppAssets.icDocument;
      default:
        return AppAssets.icLegalDocuments;
    }
  }

  String? _formatSubtitle(LegalDocumentSummary doc) {
    final version = doc.version?.trim() ?? '';
    final rawDate = doc.publishedAt?.trim() ?? '';
    String dateText = '';
    if (rawDate.isNotEmpty) {
      final parsed = DateTime.tryParse(rawDate);
      dateText = parsed != null
          ? DateFormat('d MMM yyyy').format(parsed.toLocal())
          : rawDate;
    }
    final parts = <String>[
      if (version.isNotEmpty) version,
      if (dateText.isNotEmpty) dateText,
    ];
    if (parts.isEmpty) return null;
    return parts.join(' · ');
  }

  void _openDoc(
    BuildContext context, {
    required String idOrType,
    String? title,
    String? version,
    String? publishedAt,
  }) {
    Navigator.pushNamed(
      context,
      Routes.termsAndConditions,
      arguments: {
        'documentIdOrType': idOrType,
        if (title != null && title.isNotEmpty) 'title': title,
        if (version != null && version.isNotEmpty) 'version': version,
        if (publishedAt != null && publishedAt.isNotEmpty)
          'publishedAt': publishedAt,
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    if (documents.isNotEmpty) {
      return Container(
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(16.r),
          boxShadow: const [
            BoxShadow(
              color: AppColors.cardShadow,
              blurRadius: 8,
              offset: Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          children: List.generate(documents.length, (index) {
            final doc = documents[index];
            final target = (doc.id?.isNotEmpty == true ? doc.id! : doc.type) ??
                'terms_of_service';
            return LegalDocumentListItem(
              icon: _iconForType(doc.type),
              title: doc.title.isNotEmpty ? doc.title : 'Legal Document',
              subtitle: _formatSubtitle(doc),
              isLast: index == documents.length - 1,
              onTap: () => _openDoc(
                context,
                idOrType: target,
                title: doc.title,
                version: doc.version,
                publishedAt: doc.publishedAt,
              ),
            );
          }),
        ),
      );
    }

    return Container(
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(16.r),
        boxShadow: const [
          BoxShadow(
            color: AppColors.cardShadow,
            blurRadius: 8,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          LegalDocumentListItem(
            icon: AppAssets.icLegalDocuments,
            title: context.getString('terms_and_conditions_title'),
            onTap: () => _openDoc(
              context,
              idOrType: 'terms_of_service',
              title: context.getString('terms_and_conditions_title'),
            ),
          ),
          LegalDocumentListItem(
            icon: AppAssets.icAlert,
            title: context.getString('ai_advisory_disclaimer'),
            subtitle: context.getString('recommendations_are_advisory_only'),
            onTap: () => _openDoc(
              context,
              idOrType: 'ai_disclaimer',
              title: context.getString('ai_advisory_disclaimer'),
            ),
          ),
          LegalDocumentListItem(
            icon: AppAssets.icPrivacyPolicy,
            title: context.getString('privacy_policy'),
            subtitle: context.getString('what_we_collect_and_why'),
            onTap: () => _openDoc(
              context,
              idOrType: 'privacy_policy',
              title: context.getString('privacy_policy'),
            ),
          ),
          LegalDocumentListItem(
            icon: AppAssets.icDocument,
            title: context.getString('service_agreement'),
            isLast: true,
            onTap: () => _openDoc(
              context,
              idOrType: 'service_agreement',
              title: context.getString('service_agreement'),
            ),
          ),
        ],
      ),
    );
  }
}
