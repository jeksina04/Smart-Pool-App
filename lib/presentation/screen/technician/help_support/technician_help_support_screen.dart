import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_skeleton/presentation/service/navigation.dart';
import 'package:flutter_skeleton/util/app_assets.dart';
import 'package:flutter_skeleton/util/app_colors.dart';
import 'package:flutter_skeleton/util/app_typography.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:url_launcher/url_launcher.dart';

class _FaqEntry {
  final String question;
  final String answer;

  const _FaqEntry({
    required this.question,
    required this.answer,
  });
}

/// Help & Support screen opened from the Technician Drawer Menu.
class TechnicianHelpSupportScreen extends StatelessWidget {
  const TechnicianHelpSupportScreen({super.key});

  static const Color _bgColor = Color(0xFFF7FAFC);
  static const Color _cardBorder = Color(0xFFE8EDF3);
  static const Color _dividerColor = Color(0xFFF0F3F7);
  static const Color _mutedGrey = Color(0xFF6B7280);
  static const Color _chevronGrey = Color(0xFF7B8794);

  static const String _supportEmail = 'support@smartpool.app';
  static const String _officePhone = '+18005550199';

  static const List<_FaqEntry> _faqItems = [
    _FaqEntry(
      question: 'Why is my pool cloudy after a visit?',
      answer:
          'Shock treatments, brushing, and freshly balanced chemicals can temporarily suspend fine particles for a few hours while your filter clears the water.',
    ),
    _FaqEntry(
      question: 'How do I change my visit day?',
      answer:
          'Contact the office via Pool Care Support, phone, or email to reschedule recurring route days so dispatch can update your stop order.',
    ),
    _FaqEntry(
      question: 'What is included in a routine visit?',
      answer:
          'Routine visits cover skimming, brushing walls/steps, emptying baskets, testing water chemistry, dosing chemicals, and checking filtration equipment.',
    ),
    _FaqEntry(
      question: 'How is my bill calculated?',
      answer:
          'Billing includes your scheduled service plan plus any approved chemical additions, specialty treatments, or repair work orders completed during the period.',
    ),
    _FaqEntry(
      question: 'Who can enter my property?',
      answer:
          'Only assigned, verified technicians on the active company route can access your service details and gate/entry notes for scheduled visits.',
    ),
  ];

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
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        content: Text(fallbackMessage),
      ),
    );
  }

  void _showFaqSheet(BuildContext context, _FaqEntry item) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20.r)),
      ),
      builder: (sheetContext) {
        return SafeArea(
          child: Padding(
            padding: EdgeInsets.fromLTRB(20.w, 12.h, 20.w, 20.h),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 36.w,
                    height: 4.h,
                    decoration: BoxDecoration(
                      color: const Color(0xFFD6DEE8),
                      borderRadius: BorderRadius.circular(2.r),
                    ),
                  ),
                ),
                16.verticalSpace,
                Text(
                  item.question,
                  style: TextStyle(
                    fontFamily: AppTypography.poppinsFont,
                    fontSize: 15.sp,
                    fontWeight: FontWeight.w700,
                    color: AppColors.darkNavy,
                  ),
                ),
                10.verticalSpace,
                Text(
                  item.answer,
                  style: TextStyle(
                    fontFamily: AppTypography.poppinsFont,
                    fontSize: 13.sp,
                    fontWeight: FontWeight.w400,
                    height: 1.5,
                    color: _mutedGrey,
                  ),
                ),
                18.verticalSpace,
                SizedBox(
                  width: double.infinity,
                  height: 46.h,
                  child: ElevatedButton(
                    onPressed: () => Navigator.of(sheetContext).pop(),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primaryBlue,
                      foregroundColor: AppColors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(23.r),
                      ),
                    ),
                    child: Text(
                      'Got it',
                      style: TextStyle(
                        fontFamily: AppTypography.poppinsFont,
                        fontSize: 14.sp,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bgColor,
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(context),
            Expanded(
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                padding: EdgeInsets.fromLTRB(20.w, 10.h, 20.w, 24.h),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildPrimarySupportButton(context),
                    16.verticalSpace,
                    Row(
                      children: [
                        Expanded(
                          child: _buildSecondaryActionButton(
                            iconAsset: AppAssets.icPhone,
                            label: 'Call office',
                            onTap: () => _launchContactUri(
                              context,
                              Uri(scheme: 'tel', path: _officePhone),
                              'Unable to open phone dialer on this device.',
                            ),
                          ),
                        ),
                        12.horizontalSpace,
                        Expanded(
                          child: _buildSecondaryActionButton(
                            iconAsset: AppAssets.icDocument,
                            label: 'Email us',
                            onTap: () => _launchContactUri(
                              context,
                              Uri(
                                scheme: 'mailto',
                                path: _supportEmail,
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
                    _buildFaqCard(context),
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
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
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

  Widget _buildFaqCard(BuildContext context) {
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
          children: List.generate(_faqItems.length, (index) {
            final item = _faqItems[index];
            final isLast = index == _faqItems.length - 1;
            return Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                InkWell(
                  onTap: () => _showFaqSheet(context, item),
                  child: Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: 16.w,
                      vertical: 15.h,
                    ),
                    child: Row(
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
                          Icons.chevron_right_rounded,
                          size: 20.w,
                          color: _chevronGrey,
                        ),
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
}
