import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_skeleton/presentation/screen/customer_settings_legal/terms_and_conditions/widgets/legal_document_content.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get_it/get_it.dart';
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../data/api/api_constants.dart';
import '../../../../util/app_assets.dart';
import '../../../../util/app_colors.dart';
import '../../../../util/app_typography.dart';

import '../legal_and_documents/bloc/legal_documents_bloc.dart';
import '../legal_and_documents/bloc/legal_documents_event.dart';
import '../legal_and_documents/bloc/legal_documents_state.dart';

import 'widgets/download_pdf_button.dart';

class TermsAndConditionsPage extends StatelessWidget {
  final String? documentId;

  const TermsAndConditionsPage({
    super.key,
    this.documentId,
  });

  @override
  Widget build(BuildContext context) {
    final id = documentId?.isNotEmpty == true
        ? documentId!
        : 'terms_of_service';

    return BlocProvider(
      create: (_) => GetIt.I<LegalDocumentsBloc>()
        ..add(FetchLegalDocumentEvent(id)),
      child: const _LegalDocumentDetailView(),
    );
  }
}

class _LegalDocumentDetailView extends StatelessWidget {
  const _LegalDocumentDetailView();

  Future<void> _downloadPdf(
      BuildContext context,
      String? documentId,
      ) async {
    if (documentId == null || documentId.isEmpty) {
      return;
    }

    final url = Uri.parse(
      '$baseUrl$customerLegalDocuments/'
          '${Uri.encodeComponent(documentId)}/pdf',
    );

    final launched = await launchUrl(
      url,
      mode: LaunchMode.externalApplication,
    );

    if (!launched && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Unable to open the PDF document.'),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.dashboardBg,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: EdgeInsets.fromLTRB(20.w, 16.h, 20.w, 0),
              child: Row(
                children: [
                  GestureDetector(
                    onTap: () => Navigator.pop(context),
                    child: Container(
                      width: 36.w,
                      height: 36.w,
                      padding: EdgeInsets.all(10.w),
                      decoration: const BoxDecoration(
                        color: AppColors.white,
                        shape: BoxShape.circle,
                      ),
                      child: SvgPicture.asset(AppAssets.icBack),
                    ),
                  ),
                  Expanded(
                    child: BlocBuilder<LegalDocumentsBloc,
                        LegalDocumentsState>(
                      builder: (context, state) {
                        final title = state
                        is LegalDocumentDetailLoadedState
                            ? state.document.title ??
                            'Legal document'
                            : 'Legal document';

                        return Text(
                          title,
                          textAlign: TextAlign.center,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: AppTypography.sectionHeader,
                        );
                      },
                    ),
                  ),
                  SizedBox(width: 36.w),
                ],
              ),
            ),

            8.verticalSpace,

            Expanded(
              child: BlocBuilder<LegalDocumentsBloc,
                  LegalDocumentsState>(
                builder: (context, state) {
                  if (state is LegalDocumentsLoadingState ||
                      state is LegalDocumentsInitialState) {
                    return const Center(
                      child: CircularProgressIndicator(
                        color: AppColors.primaryBlue,
                      ),
                    );
                  }

                  if (state is LegalDocumentsErrorState) {
                    return Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(state.message),
                          TextButton(
                            onPressed: () {
                              context
                                  .read<LegalDocumentsBloc>()
                                  .add(
                                const FetchLegalDocumentEvent(
                                  'terms_of_service',
                                ),
                              );
                            },
                            child: const Text('Retry'),
                          ),
                        ],
                      ),
                    );
                  }

                  if (state is LegalDocumentDetailLoadedState) {
                    final document = state.document;

                    final date = document.updatedAt ??
                        document.publishedAt;

                    return Column(
                      children: [
                        Expanded(
                          child: SingleChildScrollView(
                            padding: EdgeInsets.symmetric(
                              horizontal: 20.w,
                              vertical: 16.h,
                            ),
                            child: Column(
                              crossAxisAlignment:
                              CrossAxisAlignment.start,
                              children: [
                                if (date != null)
                                  Text(
                                    'Last updated: ${DateFormat('MMM d, yyyy').format(date.toLocal())}',
                                    style: AppTypography.dayTitle,
                                  ),

                                if (document.version?.isNotEmpty ==
                                    true) ...[
                                  6.verticalSpace,
                                  Text(
                                    'Version ${document.version}',
                                    style: AppTypography.infoLabel,
                                  ),
                                ],

                                16.verticalSpace,

                                if (document.contentMarkdown?.isNotEmpty == true)
                                  LegalDocumentContent(
                                    content: document.contentMarkdown!,
                                  )
                                else
                                  const Text('Document content is unavailable.',),

                                20.verticalSpace,
                              ],
                            ),
                          ),
                        ),

                        Padding(
                          padding: EdgeInsets.symmetric(
                            horizontal: 20.w,
                            vertical: 12.h,
                          ),
                          child: DownloadPDFButton(
                            onTap: () => _downloadPdf(
                              context,
                              document.id,
                            ),
                          ),
                        ),
                      ],
                    );
                  }

                  return const SizedBox.shrink();
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}