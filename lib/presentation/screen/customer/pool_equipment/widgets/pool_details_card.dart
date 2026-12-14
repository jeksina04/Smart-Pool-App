import 'package:ez_localization/ez_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../domain/model/customer_model/customer_pools_model.dart';
import '../../../../../util/app_colors.dart';
import '../../../../../util/app_typography.dart';

class PoolDetailsCard extends StatelessWidget {
  final PoolDetailModel? pool;

  const PoolDetailsCard({super.key, this.pool});

  String _formatVolume(num? gallons) {
    if (gallons == null) return '—';
    final str = gallons.toInt().toString();
    final reg = RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))');
    final formatted = str.replaceAllMapped(reg, (m) => '${m[1]},');
    return '$formatted gal';
  }

  String _capitalize(String? raw) {
    if (raw == null || raw.isEmpty) return '—';
    return '${raw[0].toUpperCase()}${raw.substring(1).toLowerCase()}';
  }

  @override
  Widget build(BuildContext context) {
    final volumeText = _formatVolume(pool?.volumeGallons);
    final sanitizerText = _capitalize(pool?.sanitizerType);
    final surfaceText = _capitalize(pool?.surfaceType);
    final installType = pool?.installType;

    return Container(
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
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
          _buildDetailRow(context, 'volume', volumeText),
          16.verticalSpace,
          _buildDetailRow(context, 'sanitiser', sanitizerText),
          16.verticalSpace,
          _buildDetailRow(context, 'surface', surfaceText),

          /// Render Type ONLY if installType is not null/empty
          if (installType != null && installType.trim().isNotEmpty) ...[
            16.verticalSpace,
            _buildDetailRow(context, 'type', _capitalize(installType)),
          ],
        ],
      ),
    );
  }

  Widget _buildDetailRow(BuildContext context, String labelKey, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          context.getString(labelKey),
          style: AppTypography.quoteDetail,
        ),
        Text(
          value,
          style: AppTypography.quoteDetailInfo,
        ),
      ],
    );
  }
}