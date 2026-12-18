import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_skeleton/data/api/api_service.dart';
import 'package:flutter_skeleton/domain/interactor/interactor.dart';
import 'package:flutter_skeleton/domain/model/technician_help_model.dart';
import 'package:flutter_skeleton/domain/repo/technician_routes_repo.dart';
import 'package:flutter_skeleton/presentation/custom/full_screen_loader.dart';
import 'package:flutter_skeleton/presentation/screen/technician/dashboard/data_source/technician_routes_data_source_impl.dart';
import 'package:flutter_skeleton/presentation/service/navigation.dart';
import 'package:flutter_skeleton/presentation/service/technician_sync_service.dart';
import 'package:flutter_skeleton/util/app_assets.dart';
import 'package:flutter_skeleton/util/app_colors.dart';
import 'package:flutter_skeleton/util/app_typography.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get_it/get_it.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:url_launcher/url_launcher.dart';

/// Help & Support screen opened from Technician Drawer Menu or Settings -> Report a problem.
class TechnicianHelpSupportScreen extends StatefulWidget {
  const TechnicianHelpSupportScreen({super.key});

  @override
  State<TechnicianHelpSupportScreen> createState() =>
      _TechnicianHelpSupportScreenState();
}

class _TechnicianHelpSupportScreenState
    extends State<TechnicianHelpSupportScreen> {
  static const Color _bgColor = Color(0xFFF7FAFC);
  static const Color _cardBorder = Color(0xFFE8EDF3);
  static const Color _dividerColor = Color(0xFFF0F3F7);
  static const Color _mutedGrey = Color(0xFF6B7280);
  static const Color _chevronGrey = Color(0xFF7B8794);

  static const List<TechnicianHelpFaqItem> _fallbackFaqItems = [
    TechnicianHelpFaqItem(
      id: 'faq-cloudy',
      question: 'Why is my pool cloudy after a visit?',
      answer:
          'Shock treatments, brushing, and freshly balanced chemicals can temporarily suspend fine particles for a few hours while your filter clears the water.',
    ),
    TechnicianHelpFaqItem(
      id: 'faq-visit-day',
      question: 'How do I change my visit day?',
      answer:
          'Contact the office via Pool Care Support, phone, or email to reschedule recurring route days so dispatch can update your stop order.',
    ),
    TechnicianHelpFaqItem(
      id: 'faq-routine',
      question: 'What is included in a routine visit?',
      answer:
          'Routine visits cover skimming, brushing walls/steps, emptying baskets, testing water chemistry, dosing chemicals, and checking filtration equipment.',
    ),
    TechnicianHelpFaqItem(
      id: 'faq-bill',
      question: 'How is my bill calculated?',
      answer:
          'Billing includes your scheduled service plan plus any approved chemical additions, specialty treatments, or repair work orders completed during the period.',
    ),
    TechnicianHelpFaqItem(
      id: 'faq-entry',
      question: 'Who can enter my property?',
      answer:
          'Only assigned, verified technicians on the active company route can access your service details and gate/entry notes for scheduled visits.',
    ),
  ];

  final TextEditingController _problemController = TextEditingController();
  final FocusNode _problemFocusNode = FocusNode();
  final Set<String> _expandedFaqKeys = <String>{};

  TechnicianHelpData? _helpData;
  bool _isLoading = false;
  bool _isSubmittingReport = false;
  String _appVersion = '1.0.0';
  String? _pendingReportIdemKey;

  @override
  void initState() {
    super.initState();
    _loadAppVersion();
    _fetchHelpSupport(showFullLoader: true);
  }

  @override
  void dispose() {
    _problemController.dispose();
    _problemFocusNode.dispose();
    super.dispose();
  }

  Future<void> _loadAppVersion() async {
    try {
      final info = await PackageInfo.fromPlatform();
      final v = info.version.trim();
      if (v.isNotEmpty && mounted) {
        setState(() => _appVersion = v);
      }
    } catch (_) {}
  }

  Future<TechnicianHelpResModel> _callGetHelpSupport() {
    if (GetIt.I.isRegistered<Interactor>()) {
      return GetIt.I.get<Interactor>().getTechnicianHelp();
    }
    return TechnicianRoutesRepo(TechnicianRoutesDataSourceImpl())
        .getHelpSupport();
  }

  Future<TechnicianProblemReportResModel> _callReportProblem({
    required String description,
    required String appVersion,
    required String platform,
    required Map<String, dynamic> syncSnapshot,
    required String idempotencyKey,
  }) {
    if (GetIt.I.isRegistered<Interactor>()) {
      return GetIt.I.get<Interactor>().reportTechnicianProblem(
            description: description,
            appVersion: appVersion,
            platform: platform,
            syncSnapshot: syncSnapshot,
            idempotencyKey: idempotencyKey,
          );
    }
    return TechnicianRoutesRepo(TechnicianRoutesDataSourceImpl()).reportProblem(
      description: description,
      appVersion: appVersion,
      platform: platform,
      syncSnapshot: syncSnapshot,
      idempotencyKey: idempotencyKey,
    );
  }

  Future<void> _fetchHelpSupport({bool showFullLoader = false}) async {
    if (showFullLoader && mounted) {
      setState(() => _isLoading = true);
    }

    try {
      final res = await _callGetHelpSupport();
      if (!mounted) return;
      setState(() {
        _helpData = res.data ?? _helpData;
        _isLoading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() => _isLoading = false);
    }
  }

  Future<void> _launchContactUri(
    BuildContext context,
    Uri uri,
    String fallbackMessage,
  ) async {
    try {
      final launched = await launchUrl(
        uri,
        mode: LaunchMode.externalApplication,
      );
      if (launched || !context.mounted) return;
    } catch (_) {
      if (!context.mounted) return;
    }
    _showSnackBar(fallbackMessage, isError: true);
  }

  void _showSnackBar(String message, {bool isError = false}) {
    if (!mounted || message.trim().isEmpty) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          backgroundColor:
              isError ? const Color(0xFFC5221F) : const Color(0xFF1E2837),
          content: Text(message),
          duration: const Duration(seconds: 3),
        ),
      );
  }

  Future<void> _submitProblemReport() async {
    final description = _problemController.text.trim();
    if (description.isEmpty) {
      _showSnackBar('Please describe the problem first.', isError: true);
      _problemFocusNode.requestFocus();
      return;
    }
    if (_isSubmittingReport) return;

    _pendingReportIdemKey ??= ApiService.generateUuidV4();
    final counts = TechnicianSyncService.instance.getLocalQueueCounts();
    final platform = Platform.isIOS ? 'ios' : 'android';

    setState(() => _isSubmittingReport = true);

    try {
      final res = await _callReportProblem(
        description: description,
        appVersion: _appVersion,
        platform: platform,
        syncSnapshot: {
          'pendingJobs': counts.jobs,
          'pendingPhotos': counts.photos,
        },
        idempotencyKey: _pendingReportIdemKey!,
      );
      if (!mounted) return;
      _pendingReportIdemKey = null;
      _problemController.clear();
      _problemFocusNode.unfocus();
      setState(() => _isSubmittingReport = false);
      final toastMsg = res.data?.message?.trim().isNotEmpty == true
          ? res.data!.message!.trim()
          : (res.message?.trim().isNotEmpty == true
              ? res.message!.trim()
              : 'Sent to your office.');
      _showSnackBar(toastMsg);
      Navigator.of(context).pop(true);
    } catch (e) {
      if (!mounted) return;
      // Keep _pendingReportIdemKey so retry reuses the same Idempotency-Key.
      setState(() => _isSubmittingReport = false);
      final msg = e is HttpException
          ? e.message
          : 'Unable to send report. Please try again.';
      _showSnackBar(msg, isError: true);
    }
  }

  List<TechnicianHelpFaqItem> get _displayFaqs {
    final apiFaqs = _helpData?.faqs ?? const [];
    if (apiFaqs.isNotEmpty) return apiFaqs;
    return _fallbackFaqItems;
  }

  @override
  Widget build(BuildContext context) {
    final contact = _helpData?.companyContact;
    final phone = contact?.phone?.trim() ?? '';
    final email = contact?.email?.trim() ?? '';
    final hasPhone = phone.isNotEmpty;
    final hasEmail = email.isNotEmpty;

    return Scaffold(
      backgroundColor: _bgColor,
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(context),
            Expanded(
              child: _isLoading && _helpData == null
                  ? const FullScreenLoader()
                  : RefreshIndicator(
                      onRefresh: () => _fetchHelpSupport(showFullLoader: false),
                      child: SingleChildScrollView(
                        physics: const AlwaysScrollableScrollPhysics(
                          parent: BouncingScrollPhysics(),
                        ),
                        padding: EdgeInsets.fromLTRB(20.w, 10.h, 20.w, 28.h),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _buildPrimarySupportButton(context),
                            if (hasPhone || hasEmail) ...[
                              16.verticalSpace,
                              Row(
                                children: [
                                  if (hasPhone)
                                    Expanded(
                                      child: _buildSecondaryActionButton(
                                        iconAsset: AppAssets.icPhone,
                                        label: 'Call office',
                                        onTap: () => _launchContactUri(
                                          context,
                                          Uri(scheme: 'tel', path: phone),
                                          'Unable to open phone dialer on this device.',
                                        ),
                                      ),
                                    ),
                                  if (hasPhone && hasEmail) 12.horizontalSpace,
                                  if (hasEmail)
                                    Expanded(
                                      child: _buildSecondaryActionButton(
                                        iconAsset: AppAssets.icDocument,
                                        label: 'Email us',
                                        onTap: () => _launchContactUri(
                                          context,
                                          Uri(
                                            scheme: 'mailto',
                                            path: email,
                                            queryParameters: const {
                                              'subject': 'Pool Care Support',
                                            },
                                          ),
                                          'Unable to open email app on this device.',
                                        ),
                                      ),
                                    ),
                                ],
                              ),
                            ],
                            if (_hasCompanyCardContent(contact)) ...[
                              16.verticalSpace,
                              _buildCompanyContactCard(contact!),
                            ],
                            24.verticalSpace,
                            Text(
                              'Common questions',
                              style: TextStyle(
                                fontFamily: AppTypography.poppinsFont,
                                fontSize: 15.5.sp,
                                fontWeight: FontWeight.w700,
                                color: AppColors.darkNavy,
                              ),
                            ),
                            10.verticalSpace,
                            _buildFaqCard(),
                            24.verticalSpace,
                            Text(
                              'Still stuck?',
                              style: TextStyle(
                                fontFamily: AppTypography.poppinsFont,
                                fontSize: 15.5.sp,
                                fontWeight: FontWeight.w700,
                                color: AppColors.darkNavy,
                              ),
                            ),
                            10.verticalSpace,
                            _buildStillStuckCard(),
                            24.verticalSpace,
                            Text(
                              'Report a problem',
                              style: TextStyle(
                                fontFamily: AppTypography.poppinsFont,
                                fontSize: 15.5.sp,
                                fontWeight: FontWeight.w700,
                                color: AppColors.darkNavy,
                              ),
                            ),
                            10.verticalSpace,
                            _buildReportProblemCard(),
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

  bool _hasCompanyCardContent(TechnicianHelpCompanyContact? contact) {
    if (contact == null) return false;
    return (contact.companyName?.isNotEmpty ?? false) ||
        (contact.address?.isNotEmpty ?? false) ||
        (contact.licenseNumber?.isNotEmpty ?? false);
  }

  Widget _buildHeader(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 10.h),
      child: Row(
        children: [
          InkWell(
            onTap: () => Navigator.of(context).maybePop(),
            borderRadius: BorderRadius.circular(20.r),
            child: Container(
              width: 38.w,
              height: 38.w,
              decoration: BoxDecoration(
                color: AppColors.white,
                shape: BoxShape.circle,
                border: Border.all(color: _cardBorder),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.04),
                    blurRadius: 6,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Icon(
                Icons.chevron_left_rounded,
                size: 24.w,
                color: AppColors.darkNavy,
              ),
            ),
          ),
          Expanded(
            child: Text(
              'Help & Support',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: AppTypography.poppinsFont,
                fontSize: 16.sp,
                fontWeight: FontWeight.w700,
                color: AppColors.darkNavy,
              ),
            ),
          ),
          SizedBox(width: 38.w),
        ],
      ),
    );
  }

  Widget _buildPrimarySupportButton(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 54.h,
      child: ElevatedButton(
        onPressed: () {
          Navigator.of(context).pushNamed(Routes.poolCareSupport);
        },
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primaryBlue,
          foregroundColor: AppColors.white,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(27.r),
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            SvgPicture.asset(
              AppAssets.icDocument,
              width: 18.w,
              height: 18.w,
              colorFilter: const ColorFilter.mode(
                AppColors.white,
                BlendMode.srcIn,
              ),
            ),
            10.horizontalSpace,
            Text(
              'Message Pool Care Support',
              style: TextStyle(
                fontFamily: AppTypography.poppinsFont,
                fontSize: 14.5.sp,
                fontWeight: FontWeight.w700,
                color: AppColors.white,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSecondaryActionButton({
    required String iconAsset,
    required String label,
    required VoidCallback onTap,
  }) {
    return Material(
      color: AppColors.white,
      borderRadius: BorderRadius.circular(24.r),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(24.r),
        child: Container(
          height: 48.h,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(24.r),
            border: Border.all(color: _cardBorder),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.025),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              SvgPicture.asset(
                iconAsset,
                width: 17.w,
                height: 17.w,
                colorFilter: const ColorFilter.mode(
                  AppColors.darkNavy,
                  BlendMode.srcIn,
                ),
              ),
              8.horizontalSpace,
              Text(
                label,
                style: TextStyle(
                  fontFamily: AppTypography.poppinsFont,
                  fontSize: 13.5.sp,
                  fontWeight: FontWeight.w600,
                  color: AppColors.darkNavy,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCompanyContactCard(TechnicianHelpCompanyContact contact) {
    final name = contact.companyName?.trim() ?? '';
    final address = contact.address?.trim() ?? '';
    final license = contact.licenseNumber?.trim() ?? '';

    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 14.h),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: _cardBorder),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.025),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (name.isNotEmpty)
            Text(
              name,
              style: TextStyle(
                fontFamily: AppTypography.poppinsFont,
                fontSize: 14.5.sp,
                fontWeight: FontWeight.w700,
                color: AppColors.darkNavy,
              ),
            ),
          if (address.isNotEmpty) ...[
            4.verticalSpace,
            Text(
              address,
              style: TextStyle(
                fontFamily: AppTypography.poppinsFont,
                fontSize: 12.5.sp,
                color: _mutedGrey,
              ),
            ),
          ],
          if (license.isNotEmpty) ...[
            4.verticalSpace,
            Text(
              'Licence: $license',
              style: TextStyle(
                fontFamily: AppTypography.poppinsFont,
                fontSize: 12.sp,
                fontWeight: FontWeight.w500,
                color: _mutedGrey,
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildFaqCard() {
    final faqs = _displayFaqs;
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(18.r),
        border: Border.all(color: _cardBorder),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.025),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(18.r),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: List.generate(faqs.length, (index) {
            final item = faqs[index];
            final itemKey = item.id.isNotEmpty ? item.id : 'faq-$index';
            final isExpanded = _expandedFaqKeys.contains(itemKey);
            final isLast = index == faqs.length - 1;
            return Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                InkWell(
                  onTap: () {
                    setState(() {
                      if (isExpanded) {
                        _expandedFaqKeys.remove(itemKey);
                      } else {
                        _expandedFaqKeys.add(itemKey);
                      }
                    });
                  },
                  child: Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: 16.w,
                      vertical: 15.h,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                item.question,
                                style: TextStyle(
                                  fontFamily: AppTypography.poppinsFont,
                                  fontSize: 13.5.sp,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.darkNavy,
                                ),
                              ),
                            ),
                            8.horizontalSpace,
                            Icon(
                              isExpanded
                                  ? Icons.keyboard_arrow_down_rounded
                                  : Icons.chevron_right_rounded,
                              size: 20.w,
                              color: _chevronGrey,
                            ),
                          ],
                        ),
                        if (isExpanded && item.answer.isNotEmpty) ...[
                          10.verticalSpace,
                          Text(
                            item.answer,
                            style: TextStyle(
                              fontFamily: AppTypography.poppinsFont,
                              fontSize: 12.5.sp,
                              fontWeight: FontWeight.w400,
                              height: 1.5,
                              color: _mutedGrey,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
                if (!isLast)
                  const Divider(
                    height: 1,
                    thickness: 1,
                    color: _dividerColor,
                  ),
              ],
            );
          }),
        ),
      ),
    );
  }

  Widget _buildStillStuckCard() {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: _cardBorder),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.025),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Text(
        'Support replies in a few minutes during office hours (Mon–Sat, 8am–6pm). Outside those hours we answer the next working morning.',
        style: TextStyle(
          fontFamily: AppTypography.poppinsFont,
          fontSize: 12.5.sp,
          fontWeight: FontWeight.w400,
          height: 1.5,
          color: _mutedGrey,
        ),
      ),
    );
  }

  Widget _buildReportProblemCard() {
    final counts = TechnicianSyncService.instance.getLocalQueueCounts();
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: _cardBorder),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.025),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Describe the issue',
            style: TextStyle(
              fontFamily: AppTypography.poppinsFont,
              fontSize: 13.5.sp,
              fontWeight: FontWeight.w600,
              color: AppColors.darkNavy,
            ),
          ),
          4.verticalSpace,
          Text(
            'Goes to your office inbox with your sync log attached (${counts.jobs} pending jobs, ${counts.photos} pending photos).',
            style: TextStyle(
              fontFamily: AppTypography.poppinsFont,
              fontSize: 12.sp,
              height: 1.4,
              color: _mutedGrey,
            ),
          ),
          12.verticalSpace,
          TextField(
            controller: _problemController,
            focusNode: _problemFocusNode,
            maxLines: 4,
            textCapitalization: TextCapitalization.sentences,
            style: TextStyle(
              fontFamily: AppTypography.poppinsFont,
              fontSize: 13.5.sp,
              color: AppColors.darkNavy,
            ),
            decoration: InputDecoration(
              hintText: 'e.g. Photos stuck uploading since 9am.',
              hintStyle: TextStyle(
                fontFamily: AppTypography.poppinsFont,
                fontSize: 13.sp,
                color: const Color(0xFF9AA5B5),
              ),
              filled: true,
              fillColor: _bgColor,
              contentPadding: EdgeInsets.all(12.w),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12.r),
                borderSide: const BorderSide(color: _cardBorder),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12.r),
                borderSide: const BorderSide(color: _cardBorder),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12.r),
                borderSide: const BorderSide(color: AppColors.primaryBlue),
              ),
            ),
          ),
          14.verticalSpace,
          SizedBox(
            width: double.infinity,
            height: 48.h,
            child: ElevatedButton(
              onPressed: _isSubmittingReport ? null : _submitProblemReport,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primaryBlue,
                disabledBackgroundColor: const Color(0xFFD9E2EC),
                foregroundColor: AppColors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(24.r),
                ),
              ),
              child: _isSubmittingReport
                  ? SizedBox(
                      width: 18.w,
                      height: 18.w,
                      child: const CircularProgressIndicator(
                        strokeWidth: 2,
                        color: AppColors.white,
                      ),
                    )
                  : Text(
                      'Send to Office',
                      style: TextStyle(
                        fontFamily: AppTypography.poppinsFont,
                        fontSize: 14.sp,
                        fontWeight: FontWeight.w700,
                        color: AppColors.white,
                      ),
                    ),
            ),
          ),
        ],
      ),
    );
  }
}
