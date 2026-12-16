import 'dart:io';

import 'package:ez_localization/ez_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_skeleton/data/api/api_constants.dart' as api_constants;
import 'package:flutter_skeleton/domain/interactor/interactor.dart';
import 'package:flutter_skeleton/domain/model/legal_documents_model.dart';
import 'package:flutter_skeleton/domain/repo/technician_routes_repo.dart';
import 'package:flutter_skeleton/presentation/custom/full_screen_loader.dart';
import 'package:flutter_skeleton/presentation/screen/customer_settings_legal/terms_and_conditions/widgets/download_pdf_button.dart';
import 'package:flutter_skeleton/presentation/screen/technician/dashboard/data_source/technician_routes_data_source_impl.dart';
import 'package:flutter_skeleton/util/app_colors.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get_it/get_it.dart';
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../util/app_assets.dart';
import '../../../../util/app_typography.dart';

class _MarkdownSection {
  final String? heading;
  final List<String> lines;

  const _MarkdownSection({this.heading, required this.lines});
}

class TermsAndConditionsPage extends StatefulWidget {
  final String documentIdOrType;
  final String? initialTitle;
  final String? initialVersion;
  final String? initialPublishedAt;

  const TermsAndConditionsPage({
    super.key,
    this.documentIdOrType = 'terms_of_service',
    this.initialTitle,
    this.initialVersion,
    this.initialPublishedAt,
  });

  @override
  State<TermsAndConditionsPage> createState() => _TermsAndConditionsPageState();
}

class _TermsAndConditionsPageState extends State<TermsAndConditionsPage> {
  LegalDocumentDetailData? _document;
  bool _isLoading = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _fetchDocument(showFullLoader: true);
  }

  Future<LegalDocumentDetailResModel> _callGetLegalDocumentDetail(
    String idOrType,
  ) {
    if (GetIt.I.isRegistered<Interactor>()) {
      return GetIt.I.get<Interactor>().getLegalDocumentDetail(idOrType);
    }
    return TechnicianRoutesRepo(TechnicianRoutesDataSourceImpl())
        .getLegalDocumentDetail(idOrType);
  }

  Future<void> _fetchDocument({bool showFullLoader = false}) async {
    if (showFullLoader && mounted) {
      setState(() {
        _isLoading = true;
        _errorMessage = null;
      });
    }

    try {
      final res = await _callGetLegalDocumentDetail(widget.documentIdOrType);
      if (!mounted) return;
      setState(() {
        _document = res.data ?? _document;
        _isLoading = false;
        _errorMessage = null;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _errorMessage =
            e is HttpException ? e.message : 'Unable to load document.';
      });
    }
  }

  String get _displayTitle {
    final apiTitle = _document?.title.trim() ?? '';
    if (apiTitle.isNotEmpty) return apiTitle;
    final initial = widget.initialTitle?.trim() ?? '';
    if (initial.isNotEmpty) return initial;
    if (widget.documentIdOrType == 'privacy_policy') return 'Privacy Policy';
    return context.getString('terms_and_conditions_title');
  }

  String? get _formattedUpdatedLine {
    final rawDate = _document?.updatedAt ??
        _document?.publishedAt ??
        widget.initialPublishedAt;
    String? dateLabel;
    if (rawDate != null && rawDate.trim().isNotEmpty) {
      final parsed = DateTime.tryParse(rawDate.trim());
      dateLabel = parsed != null
          ? DateFormat('d MMM yyyy').format(parsed.toLocal())
          : rawDate.trim();
    }
    final version =
        (_document?.version ?? widget.initialVersion)?.trim() ?? '';
    final parts = <String>[
      if (dateLabel != null && dateLabel.isNotEmpty) 'Last updated $dateLabel',
      if (version.isNotEmpty) 'Version $version',
    ];
    if (parts.isEmpty) return null;
    return parts.join(' · ');
  }

  Future<void> _downloadPdf() async {
    final docId = _document?.id?.trim().isNotEmpty == true
        ? _document!.id!.trim()
        : widget.documentIdOrType.trim();
    if (docId.isEmpty) return;

    final url =
        '${api_constants.baseUrl}${api_constants.legalDocuments}/${Uri.encodeComponent(docId)}/pdf';
    final uri = Uri.tryParse(url);
    if (uri == null) return;

    try {
      final launched = await launchUrl(
        uri,
        mode: LaunchMode.externalApplication,
      );
      if (launched || !mounted) return;
    } catch (_) {
      if (!mounted) return;
    }
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        const SnackBar(
          behavior: SnackBarBehavior.floating,
          content: Text('Unable to open PDF on this device.'),
        ),
      );
  }

  List<_MarkdownSection> _parseMarkdownSections(String markdown) {
    final normalized = markdown
        .replaceAll('\r\n', '\n')
        .replaceAll(r'\n', '\n')
        .trim();
    if (normalized.isEmpty) return const [];

    final sections = <_MarkdownSection>[];
    String? currentHeading;
    var currentLines = <String>[];

    for (final rawLine in normalized.split('\n')) {
      final trimmed = rawLine.trim();
      final headingMatch = RegExp(r'^#{1,3}\s+(.*)$').firstMatch(trimmed);
      if (headingMatch != null) {
        if (currentHeading != null || currentLines.isNotEmpty) {
          sections.add(_MarkdownSection(
            heading: currentHeading,
            lines: List<String>.from(currentLines),
          ));
        }
        currentHeading = headingMatch.group(1)?.trim();
        currentLines = <String>[];
      } else {
        currentLines.add(rawLine);
      }
    }

    if (currentHeading != null || currentLines.isNotEmpty) {
      sections.add(_MarkdownSection(
        heading: currentHeading,
        lines: currentLines,
      ));
    }
    return sections;
  }

  List<InlineSpan> _buildInlineMarkdownSpans(
    String text,
    TextStyle baseStyle,
  ) {
    final spans = <InlineSpan>[];
    final pattern = RegExp(r'\*\*(.+?)\*\*');
    var cursor = 0;

    for (final match in pattern.allMatches(text)) {
      if (match.start > cursor) {
        spans.add(
          TextSpan(text: text.substring(cursor, match.start), style: baseStyle),
        );
      }
      spans.add(
        TextSpan(
          text: match.group(1) ?? '',
          style: baseStyle.copyWith(
            fontWeight: FontWeight.w700,
            color: AppColors.darkNavy,
          ),
        ),
      );
      cursor = match.end;
    }
    if (cursor < text.length) {
      spans.add(TextSpan(text: text.substring(cursor), style: baseStyle));
    }
    return spans;
  }

  Widget _buildMarkdownSectionCard(_MarkdownSection section) {
    final bodyWidgets = <Widget>[];
    final baseStyle = AppTypography.infoLabel.copyWith(height: 1.5);

    for (final rawLine in section.lines) {
      final trimmed = rawLine.trim();
      if (trimmed.isEmpty) continue;

      if (trimmed.startsWith('- ') || trimmed.startsWith('* ')) {
        final bulletText = trimmed.substring(2).trim();
        bodyWidgets.add(
          Padding(
            padding: EdgeInsets.only(bottom: 6.h),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '•',
                  style: baseStyle.copyWith(
                    fontWeight: FontWeight.w700,
                    color: AppColors.darkNavy,
                  ),
                ),
                8.horizontalSpace,
                Expanded(
                  child: Text.rich(
                    TextSpan(
                      children: _buildInlineMarkdownSpans(bulletText, baseStyle),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      } else {
        bodyWidgets.add(
          Padding(
            padding: EdgeInsets.only(bottom: 6.h),
            child: Text.rich(
              TextSpan(
                children: _buildInlineMarkdownSpans(trimmed, baseStyle),
              ),
            ),
          ),
        );
      }
    }

    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(20.w),
      margin: EdgeInsets.only(bottom: 10.h),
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
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (section.heading != null && section.heading!.isNotEmpty) ...[
            Text(
              section.heading!,
              style: AppTypography.tabTextUnselected,
            ),
            if (bodyWidgets.isNotEmpty) 8.verticalSpace,
          ],
          ...bodyWidgets,
        ],
      ),
    );
  }

  Widget _buildErrorState() {
    return Center(
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 24.w),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              _errorMessage ?? 'Unable to load document.',
              textAlign: TextAlign.center,
              style: AppTypography.infoLabel,
            ),
            16.verticalSpace,
            ElevatedButton(
              onPressed: () => _fetchDocument(showFullLoader: true),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primaryBlue,
                foregroundColor: AppColors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20.r),
                ),
              ),
              child: const Text('Retry'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final updatedLine = _formattedUpdatedLine;
    final sections = _parseMarkdownSections(_document?.contentMarkdown ?? '');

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
                      decoration: const BoxDecoration(
                        color: AppColors.white,
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.cardShadow,
                            blurRadius: 8,
                            offset: Offset(0, 2),
                          ),
                        ],
                      ),
                      padding: EdgeInsets.all(10.w),
                      child: SvgPicture.asset(AppAssets.icBack),
                    ),
                  ),
                  Expanded(
                    child: Text(
                      _displayTitle,
                      textAlign: TextAlign.center,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.sectionHeader,
                    ),
                  ),
                  SizedBox(width: 36.w),
                ],
              ),
            ),
            8.verticalSpace,
            Expanded(
              child: _isLoading && _document == null
                  ? const FullScreenLoader()
                  : _errorMessage != null && _document == null
                      ? _buildErrorState()
                      : RefreshIndicator(
                          onRefresh: () => _fetchDocument(showFullLoader: false),
                          child: SingleChildScrollView(
                            physics: const AlwaysScrollableScrollPhysics(
                              parent: BouncingScrollPhysics(),
                            ),
                            padding: EdgeInsets.symmetric(horizontal: 20.w),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                if (updatedLine != null) ...[
                                  Text(
                                    updatedLine,
                                    style: AppTypography.dayTitle,
                                  ),
                                  10.verticalSpace,
                                ],
                                if (sections.isEmpty)
                                  Container(
                                    width: double.infinity,
                                    padding: EdgeInsets.all(20.w),
                                    margin: EdgeInsets.only(bottom: 10.h),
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
                                    child: Text(
                                      'No document content available.',
                                      style: AppTypography.infoLabel,
                                    ),
                                  )
                                else
                                  ...sections.map(_buildMarkdownSectionCard),
                                12.verticalSpace,
                                DownloadPDFButton(
                                  onTap: _downloadPdf,
                                ),
                                20.verticalSpace,
                              ],
                            ),
                          ),
                        ),
            ),
          ],
        ),
      ),
    );
  }
}
