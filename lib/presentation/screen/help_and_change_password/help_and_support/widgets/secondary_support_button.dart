import 'package:ez_localization/ez_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_skeleton/util/app_assets.dart';
import 'package:flutter_skeleton/util/app_typography.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../../util/app_colors.dart';

class SecondarySupportButtons extends StatelessWidget {
  final String? phone;
  final String? email;

  const SecondarySupportButtons({
    super.key,
    this.phone,
    this.email,
  });

  Future<void> _launch(BuildContext context, Uri uri,) async {
    try {
      final launched = await launchUrl(
        uri,
        mode: LaunchMode.externalApplication,
      );

      if (!launched && context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Unable to open this application.'),
          ),
        );
      }
    } catch (_) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Unable to open this application.'),
          ),
        );
      }
    }
  }

  Widget _buildButton({
    required String icon,
    required String label,
    required VoidCallback? onTap,
  }) {
    return Container(
      height: 48.h,
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(24.r),
        boxShadow: [
          BoxShadow(
            color: AppColors.cardShadow,
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(24.r),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            SvgPicture.asset(
              icon,
              width: 18.w,
              height: 18.h,
              colorFilter: const ColorFilter.mode(
                AppColors.darkNavy,
                BlendMode.srcIn,
              ),
            ),
            const SizedBox(width: 8),
            Text(
              label,
              style: AppTypography.quoteDetailInfo,
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _buildButton(
            icon: AppAssets.icPhone,
            label: context.getString('call_office'),
            onTap: phone == null || phone!.trim().isEmpty
                ? null
                : () => _launch(
              context,
              Uri(scheme: 'tel', path: phone),
            ),
          ),
        ),
        12.horizontalSpace,
        Expanded(
          child: _buildButton(
            icon: AppAssets.icDocument,
            label: context.getString('email_us'),
            onTap: email == null || email!.trim().isEmpty
                ? null
                : () => _launch(context, Uri(scheme: 'mailto', path: email),),
          ),
        ),
      ],
    );
  }
}