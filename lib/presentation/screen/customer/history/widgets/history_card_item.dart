import 'package:ez_localization/ez_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';

import '../../../../../domain/model/customer_model/customer_history_model.dart';
import '../../../../../util/app_assets.dart';
import '../../../../../util/app_colors.dart';
import '../../../../../util/app_typography.dart';
import '../../../../service/navigation.dart';

class HistoryCardItem extends StatelessWidget {
  final CustomerHistoryItem item;
  final String date;
  final String description;
  final VoidCallback? onRefresh;

  const HistoryCardItem({
    super.key,
    required this.item,
    required this.date,
    required this.description,
    this.onRefresh,
  });

  @override
  Widget build(BuildContext context) {
    final bool isRepair = item.isRepair;
    final bool canRate = item.canRate == true && item.rating == null;

    return ListTile(
      contentPadding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 4.h),
      leading: Container(
        padding: EdgeInsets.all(10.w),
        decoration: BoxDecoration(
          color: AppColors.infoBannerBg,
          borderRadius: BorderRadius.circular(12.r),
        ),
        child: SvgPicture.asset(
          isRepair ? AppAssets.icWrench : AppAssets.icCheck,
          width: 20.w,
          colorFilter: const ColorFilter.mode(AppColors.primaryBlue, BlendMode.srcIn),
        ),
      ),
      title: Text(
          date,
          style: AppTypography.sectionHeader
      ),
      subtitle: Text(
          description,
          style: AppTypography.infoLabel
      ),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (canRate)
            Padding(
              padding: EdgeInsets.only(right: 8.w),
              child: GestureDetector(
                /*onTap: () {
                  Navigator.pushNamed(
                    context,
                    Routes.rateTechnician,
                    arguments: {
                      'visitId': item.id ?? item.visitId,
                      'technicianName': item.technicianName,
                      'date': date,
                    },
                  ).then((result) {
                    if (result == true && onRefresh != null) {
                      onRefresh!();
                    }
                  });
                },*/
                onTap: () {
                  final actualVisitId = (item.visitId != null && item.visitId!.isNotEmpty)
                      ? item.visitId!
                      : (item.id ?? '');
                  Navigator.pushNamed(
                    context,
                    Routes.rateTechnician,
                    arguments: {
                      'visitId': actualVisitId,
                      'technicianName': item.technicianName,
                      'date': date,
                    },
                  ).then((result) {
                    if (result == true && onRefresh != null) {
                      onRefresh!();
                    }
                  });
                },
                child: Text(
                  context.getString('rate'),
                  style: AppTypography.bottomTextHighlight
                ),
              ),
            ),
          SvgPicture.asset(AppAssets.icChevronRight),
        ],
      ),
      /*onTap: () => Navigator.pushNamed(
        context,
        Routes.visitDetail,
        arguments: {
          'id': item.id ?? item.visitId,
          'visitId': item.visitId ?? item.id,
          'date': date,
          'desc': description,
          'isRepair': isRepair,
          'canRate': canRate,
        },
      ).then((result) {
        if (result == true && onRefresh != null) {
          onRefresh!();
        }
      }),*/

      onTap: () {
        final actualVisitId = (item.visitId != null && item.visitId!.isNotEmpty)
            ? item.visitId!
            : (item.id ?? '');
        Navigator.pushNamed(
          context,
          Routes.visitDetail,
          arguments: {
            'visitId': actualVisitId,
            'id': actualVisitId,
            'date': date,
            'desc': description,
            'isRepair': isRepair,
            'canRate': canRate,
          },
        ).then((result) {
          if (result == true && onRefresh != null) {
            onRefresh!();
          }
        });
      },
    );
  }
}