import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_skeleton/domain/model/technician_end_of_day_model.dart';
import 'package:flutter_skeleton/presentation/service/navigation.dart';
import 'package:flutter_skeleton/util/app_colors.dart';
import 'package:flutter_skeleton/util/app_typography.dart';
import 'package:intl/intl.dart';

import 'widgets/my_day_header_bar.dart';

/// Screen: "Flagged for the office"
/// Displays issues flagged during technician stops to notify the office.
class FlaggedForOfficeScreen extends StatelessWidget {
  final String? dateLabel;
  final List<EndOfDayFlaggedItemModel>? items;

  const FlaggedForOfficeScreen({
    super.key,
    this.dateLabel,
    this.items,
  });

  String _formatFlaggedTime(String? iso) {
    if (iso == null || iso.isEmpty) return '';
    try {
      final dt = DateTime.parse(iso).toLocal();
      return DateFormat('h:mm a').format(dt).toLowerCase();
    } catch (_) {
      return iso;
    }
  }

  @override
  Widget build(BuildContext context) {
    final flaggedList = items ?? const <EndOfDayFlaggedItemModel>[];
    final headerDate = (dateLabel != null && dateLabel!.isNotEmpty)
        ? dateLabel!
        : DateFormat('EEEE d MMMM').format(DateTime.now());
    final count = flaggedList.length;

    return Scaffold(
      backgroundColor: const Color(0xFFF7FAFC),
      body: SafeArea(
        child: Column(
          children: [
            // Top Header Bar with circular back button & title "Flagged for the office"
            MyDayHeaderBar(
              title: 'Flagged for the office',
              onBack: () => Navigator.of(context).maybePop(),
            ),

            Expanded(
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 8.h),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Date & Flag count subtitle
                    Text(
                      '$headerDate · $count ${count == 1 ? 'flag' : 'flags'}',
                      style: TextStyle(
                        fontFamily: AppTypography.poppinsFont,
                        fontSize: 13.sp,
                        fontWeight: FontWeight.w500,
                        color: AppColors.textGrey,
                      ),
                    ),
                    14.verticalSpace,

                    if (flaggedList.isEmpty)
                      Container(
                        width: double.infinity,
                        padding: EdgeInsets.symmetric(
                            horizontal: 18.w, vertical: 24.h),
                        decoration: BoxDecoration(
                          color: AppColors.white,
                          borderRadius: BorderRadius.circular(20.r),
                          boxShadow: const [
                            BoxShadow(
                              color: Color(0x08102A50),
                              blurRadius: 10,
                              offset: Offset(0, 2),
                            ),
                          ],
                        ),
                        child: Center(
                          child: Text(
                            'Nothing flagged for the office today.',
                            style: TextStyle(
                              fontFamily: AppTypography.poppinsFont,
                              fontSize: 13.sp,
                              color: AppColors.textGrey,
                            ),
                          ),
                        ),
                      )
                    else
                      ...flaggedList.map(
                        (item) => Padding(
                          padding: EdgeInsets.only(bottom: 14.h),
                          child: _buildFlaggedCard(context, item),
                        ),
                      ),

                    4.verticalSpace,

                    // Bottom info text
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 4.w),
                      child: Text(
                        'The office sees every flag as soon as your phone syncs.',
                        style: TextStyle(
                          fontFamily: AppTypography.poppinsFont,
                          fontSize: 12.sp,
                          fontWeight: FontWeight.w400,
                          color: AppColors.textGrey,
                          height: 1.4,
                        ),
                      ),
                    ),
                    20.verticalSpace,
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFlaggedCard(
    BuildContext context,
    EndOfDayFlaggedItemModel item,
  ) {
    final customerName = item.customerName ?? 'Customer';
    final address = item.address ?? '';
    final timeStr = _formatFlaggedTime(item.flaggedAt);
    final metaParts = <String>[
      if (timeStr.isNotEmpty) timeStr,
      if (address.isNotEmpty) address,
    ];
    final metaSubtitle = metaParts.join(' · ');
    final description = item.text ?? '';
    final photoUrl = item.photoUrl ?? '';

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(20.r),
        boxShadow: const [
          BoxShadow(
            color: Color(0x08102A50),
            blurRadius: 10,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(20.r),
        child: InkWell(
          onTap: item.customerName != null
              ? () {
                  Navigator.of(context).pushNamed(
                    Routes.techCustomerDetail,
                    arguments: {
                      'name': customerName,
                      'address': address,
                    },
                  );
                }
              : null,
          borderRadius: BorderRadius.circular(20.r),
          child: Padding(
            padding: EdgeInsets.all(16.w),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header Row: Customer Name & Address + "Flagged" pill badge
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            customerName,
                            style: TextStyle(
                              fontFamily: AppTypography.poppinsFont,
                              fontSize: 15.5.sp,
                              fontWeight: FontWeight.w700,
                              color: AppColors.darkNavy,
                            ),
                          ),
                          if (metaSubtitle.isNotEmpty) ...[
                            3.verticalSpace,
                            Text(
                              metaSubtitle,
                              style: TextStyle(
                                fontFamily: AppTypography.poppinsFont,
                                fontSize: 12.5.sp,
                                fontWeight: FontWeight.w400,
                                color: AppColors.textGrey,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                    10.horizontalSpace,

                    // Flagged Badge (Light orange/amber pill)
                    Container(
                      padding: EdgeInsets.symmetric(
                          horizontal: 10.w, vertical: 4.h),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFEF3E2),
                        borderRadius: BorderRadius.circular(12.r),
                      ),
                      child: Text(
                        'Flagged',
                        style: TextStyle(
                          fontFamily: AppTypography.poppinsFont,
                          fontSize: 11.5.sp,
                          fontWeight: FontWeight.w700,
                          color: const Color(0xFFB57008),
                        ),
                      ),
                    ),
                  ],
                ),
                if (photoUrl.isNotEmpty) ...[
                  14.verticalSpace,
                  ClipRRect(
                    borderRadius: BorderRadius.circular(16.r),
                    child: SizedBox(
                      width: double.infinity,
                      height: 140.h,
                      child: Image.network(
                        photoUrl,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => _buildPhotoFallback(),
                      ),
                    ),
                  ),
                ],
                if (description.isNotEmpty) ...[
                  14.verticalSpace,
                  Text(
                    description,
                    style: TextStyle(
                      fontFamily: AppTypography.poppinsFont,
                      fontSize: 13.sp,
                      color: const Color(0xFF5F6C7A),
                      height: 1.45,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildPhotoFallback() {
    return Container(
      width: double.infinity,
      height: 140.h,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16.r),
        gradient: const RadialGradient(
          center: Alignment.center,
          radius: 0.9,
          colors: [
            Color(0xFF90B9EA),
            Color(0xFF6B9ED9),
          ],
        ),
      ),
      child: Center(
        child: Text(
          'photo',
          style: TextStyle(
            fontFamily: AppTypography.poppinsFont,
            fontSize: 13.sp,
            fontWeight: FontWeight.w600,
            color: AppColors.white,
          ),
        ),
      ),
    );
  }
}
