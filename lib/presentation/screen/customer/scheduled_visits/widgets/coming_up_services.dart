import 'package:ez_localization/ez_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../util/app_colors.dart';
import '../../../../../util/app_typography.dart';
import 'coming_up_service_item.dart';

class ComingUpServices extends StatelessWidget {
  final List<Map<String, dynamic>> items;
  final ValueChanged<String>? onMarkNotAvailable;
  final ValueChanged<String>? onUndo;

  const ComingUpServices({
    super.key,
    required this.items,
    this.onMarkNotAvailable,
    this.onUndo,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
            context.getString('coming_up'),
            style: AppTypography.quickActionsHeading,
          ),
        16.verticalSpace,
        Container(
          decoration: BoxDecoration(
            color: AppColors.white,
            borderRadius: BorderRadius.circular(16.r),
            boxShadow: const [
              BoxShadow(
                color: AppColors.cardShadow,
                blurRadius: 8,
                offset: Offset(0, 2),
              )
            ],
          ),
          child: Column(
            children: List.generate(items.length, (index) {
              final item = items[index];
              final visitId = item['id'] as String?;

              return Column(
                children: [
                  ComingUpServiceItem(
                    visitId: visitId,
                    date: item['date'] ?? '',
                    description: item['desc'] ?? '',
                    canMarkNotAvailable: item['canMarkNotAvailable'] ?? false,
                    notAvailable: item['notAvailable'],
                    onMarkNotAvailable: () {
                      if (visitId != null && onMarkNotAvailable != null) {
                        onMarkNotAvailable!(visitId);
                      }
                    },
                    onUndo: () {
                      if (visitId != null && onUndo != null) {
                        onUndo!(visitId);
                      }
                    },
                  ),
                  if (index != items.length - 1)
                    const Divider(height: 1, color: AppColors.dividerColor),
                ],
              );
            }),
          ),
        ),
      ],
    );
  }
}