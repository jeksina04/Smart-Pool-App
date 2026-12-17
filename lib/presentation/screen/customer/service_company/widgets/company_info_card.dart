import 'package:ez_localization/ez_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../../data/api/api_constants.dart';
import '../../../../../domain/model/customer_model/customer_company_model.dart';
import '../../../../../util/app_assets.dart';
import '../../../../../util/app_colors.dart';
import '../../../../../util/app_typography.dart';
import '../../../../service/navigation.dart';

class CompanyInfoCard extends StatelessWidget {
  final CompanyDetailModel? company;

  const CompanyInfoCard({super.key, this.company,});

  @override
  Widget build(BuildContext context) {
    final companyName = company?.name ?? '';

    final sinceDate = _formatDate(company?.customerSince) ?? '';

    final visits = company?.visitsCount ?? 0;

    final status = company?.status;

    final statusText = status != null && status.isNotEmpty
        ? '${status[0].toUpperCase()}${status.substring(1)}'
        : context.getString('active');

    // Construct complete company logo URL
    final String logoUrl = _getFullLogoUrl(company?.logoUrl);

    return Container(
      padding: EdgeInsets.all(20.w),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(16.r),
        boxShadow: [BoxShadow(color: AppColors.cardShadow, blurRadius: 8, offset: Offset(0, 2))],
      ),
      child: Column(
        children: [
          Row(
            children: [
              // Company Logo
              Container(
                width: 44.w,
                height: 44.w,
                decoration: BoxDecoration(
                  color: AppColors.primaryBlue,
                  borderRadius: BorderRadius.circular(14.r),
                ),
                child: logoUrl.isNotEmpty
                    ? ClipRRect(
                  borderRadius:
                  BorderRadius.circular(14.r),
                  child: Image.network(
                    logoUrl,
                    width: 44.w,
                    height: 44.w,
                    fit: BoxFit.contain,
                    loadingBuilder:
                        (context, child, progress) {
                      if (progress == null) {
                        return child;
                      }

                      return _buildInitials();
                    },
                    errorBuilder:
                        (context, error, stackTrace) {
                      debugPrint(
                        'Company logo error: $error',
                      );
                      return _buildInitials();
                    },
                  ),
                )
                    : _buildInitials(),
              ),

              16.horizontalSpace,
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(companyName, style: AppTypography.userNameText,),
                    Text(
                      context.getString('provider_since', {
                        'date': sinceDate,
                        'count': '$visits',
                      }),
                      style: AppTypography.infoLabel,
                    ),
                  ],
                ),
              ),
              Container(
                padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
                decoration: BoxDecoration(
                  color: AppColors.statusGreenBg,
                  borderRadius:
                  BorderRadius.circular(12.r),
                ),
                child: Text(statusText, style: AppTypography.badgeText,),
              ),
            ],
          ),

          8.verticalSpace,
          const Divider(height: 1, color: AppColors.dividerColor, indent: 2, endIndent: 2,),
          16.verticalSpace,
          Row(
            children: [
              Expanded(
                child: _buildActionButton(
                  context,
                  AppAssets.icDocument,
                  'message',
                  isPrimary: true,
                ),
              ),

              if (company?.phone != null &&
                  company!.phone!.isNotEmpty) ...[
                12.horizontalSpace,
                Expanded(
                  child: _buildActionButton(
                    context,
                    AppAssets.icPhone,
                    'call',
                    isPrimary: false,
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }

  // Convert relative logo path into complete URL
  String _getFullLogoUrl(String? logo) {
    if (logo == null || logo.isEmpty) {
      return '';
    }

    if (logo.startsWith('http://') ||
        logo.startsWith('https://')) {
      return logo;
    }

    return '$baseUrl${logo.startsWith('/') ? '' : '/'}$logo';
  }

  // Company initials fallback
  Widget _buildInitials() {
    return Center(
      child: Text(
        company?.companyInitials ?? '',
        style: TextStyle(
          color: AppColors.white,
          fontSize: 17.sp,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }

  // Message and Call Buttons
  Widget _buildActionButton(
      BuildContext context,
      String iconAsset,
      String labelKey, {
        required bool isPrimary
      }) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24.r),
        boxShadow: isPrimary
            ? []
            : [
          BoxShadow(
            color: AppColors.cardShadow,
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: ElevatedButton.icon(
        onPressed: () {
          if (labelKey == 'message') {
            Navigator.pushNamed(
              context,
              Routes.dashboard,
              arguments: {
                'index': 3,
                'showSupport': true,
              },
            );
          } else if (labelKey == 'call') {
            _makePhoneCall(company?.phone);
          }
        },
        icon: SvgPicture.asset(
          iconAsset,
          width: 16.w,
          height: 16.h,
          colorFilter: ColorFilter.mode(
            isPrimary ? AppColors.white : AppColors.darkNavy,
            BlendMode.srcIn,
          ),
        ),
        label: Text(context.getString(labelKey),
            style: isPrimary
                ? AppTypography.buttonText
                : AppTypography.buttonText.copyWith(color: AppColors.darkNavy)
        ),
        style: ElevatedButton.styleFrom(
          backgroundColor: isPrimary ? AppColors.primaryBlue : AppColors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24.r),
          ),
          padding: EdgeInsets.symmetric(vertical: 12.h),
        ),
      ),
    );
  }

  // Phone Call
  Future<void> _makePhoneCall(String? phone) async {
    if (phone == null || phone.isEmpty) return;

    final cleanPhone =
    phone.replaceAll(RegExp(r'[^\d+]'), '');

    final uri = Uri.parse('tel:$cleanPhone');

    try {
      await launchUrl(uri);
    } catch (e) {
      debugPrint('Phone call error: $e');
    }
  }

  // Format Customer Since Date
  String? _formatDate(String? raw) {
    if (raw == null || raw.isEmpty) return null;

    try {
      final dt = DateTime.parse(raw).toLocal();

      final months = [
        'Jan', 'Feb', 'Mar', 'Apr',
        'May', 'Jun', 'Jul', 'Aug',
        'Sep', 'Oct', 'Nov', 'Dec',
      ];

      return '${dt.day} ${months[dt.month - 1]} ${dt.year}';
    } catch (_) {
      return raw;
    }
  }
}
