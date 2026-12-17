import 'package:ez_localization/ez_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get_it/get_it.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../../data/api/api_constants.dart';
import '../../../../../domain/model/customer_model/visit_detail_model.dart';
import '../../../../../util/app_assets.dart';
import '../../../../../util/app_colors.dart';
import '../../../../../util/app_typography.dart';
import '../../../../service/navigation.dart';
import '../../../../service/toast.dart';

class VisitActionButtons extends StatelessWidget {
  final VisitDetailData? data;
  final VoidCallback? onRefresh;

  const VisitActionButtons({super.key, this.data, this.onRefresh});

  @override
  Widget build(BuildContext context) {
    final bool canRate = data?.canRate == true;
    final int? ratingVal = data?.rating?.rating;
    final bool hasReport = (data?.report?.pdfUrl != null && data!.report!.pdfUrl!.isNotEmpty) ||
        (data?.report?.url != null && data!.report!.url!.isNotEmpty) ||
        (data?.id != null && data!.id!.isNotEmpty);

    return Column(
      children: [
        if (canRate)
          GestureDetector(
            onTap: () {
              Navigator.pushNamed(
                context,
                Routes.rateTechnician,
                arguments: {'visitId': data?.id},
              ).then((result) {
                if (result == true && onRefresh != null) {
                  onRefresh!();
                }
              });
            },
            child: Container(
              width: double.infinity,
              height: 56.h,
              decoration: BoxDecoration(
                color: AppColors.white,
                borderRadius: BorderRadius.circular(28.r),
                boxShadow: const [
                  BoxShadow(
                    color: AppColors.cardShadow,
                    blurRadius: 8,
                    offset: Offset(0, 2),
                  ),
                ],
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  SvgPicture.asset(
                    AppAssets.icStar,
                    width: 18.w,
                    colorFilter: const ColorFilter.mode(AppColors.darkNavy, BlendMode.srcIn),
                  ),
                  16.horizontalSpace,
                  Text(context.getString('rate_your_technician'), style: AppTypography.nextButton),
                ],
              ),
            ),
          )
        else if (ratingVal != null)
          Container(
            padding: EdgeInsets.symmetric(vertical: 12.h, horizontal: 16.w),
            decoration: BoxDecoration(
              color: AppColors.white,
              borderRadius: BorderRadius.circular(16.r),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                ...List.generate(
                  5,
                      (index) => Icon(
                    index < ratingVal ? Icons.star : Icons.star_border,
                    color: AppColors.rateTechnicianStar,
                    size: 20.w,
                  ),
                ),
                8.horizontalSpace,
                Text(
                  context.getString(
                    'rated_score_format',
                    {'rating': ratingVal.toString()},
                  ),
                  style: AppTypography.infoLabel,
                )],
            ),
          ),
        if (canRate || ratingVal != null) 16.verticalSpace,
        if (hasReport)
          _textLink(AppAssets.icDocument, 'Download PDF Report', () => _openPdfReport(context)),
      ],
    );
  }

  void _openPdfReport(BuildContext context) async {
    final String? visitId = data?.id;
    final String? pdfUrl = data?.report?.pdfUrl;
    final String? reportUrl = data?.report?.url;

    String targetUrl = '';
    if (pdfUrl != null && pdfUrl.isNotEmpty) {
      targetUrl = pdfUrl;
    } else if (reportUrl != null && reportUrl.isNotEmpty) {
      targetUrl = reportUrl;
    } else if (visitId != null && visitId.isNotEmpty) {
      targetUrl = '$baseUrl/api/mob/customer/visits/$visitId/pdf';
    }

    if (targetUrl.isEmpty) {
      GetIt.I.get<ToastService>().errorToast(context, context.getString('pdf_not_available'));
      return;
    }

    // Automatically prepends baseUrl if URL is relative
    if (!targetUrl.startsWith('http://') && !targetUrl.startsWith('https://')) {
      targetUrl = '$baseUrl${targetUrl.startsWith('/') ? '' : '/'}$targetUrl';
    }

    try {
      final Uri uri = Uri.parse(targetUrl);
      bool launched = await launchUrl(
        uri,
        mode: LaunchMode.externalApplication,
      );
      if (!launched) {
        launched = await launchUrl(
          uri,
          mode: LaunchMode.inAppWebView,
        );
      }
      if (!launched) {
        if (context.mounted) {
          GetIt.I.get<ToastService>().errorToast(context, context.getString('pdf_open_error'));
        }
      }
    } catch (_) {
      if (context.mounted) {
        GetIt.I.get<ToastService>().errorToast(context, context.getString('pdf_open_error'));
      }
    }
  }

  Widget _textLink(String icon, String text, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: SizedBox(
        width: double.infinity,
        height: 56.h,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            SvgPicture.asset(icon,
                width: 18.w,
                colorFilter: const ColorFilter.mode(
                    AppColors.primaryBlue, BlendMode.srcIn)),
            8.horizontalSpace,
            Text(text, style: AppTypography.requestTestText),
          ],
        ),
      ),
    );
  }
}