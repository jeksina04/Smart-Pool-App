import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../../util/app_colors.dart';
import '../../../../../util/app_typography.dart';

class ChatBubble extends StatelessWidget {
  final String message;
  final bool isUser;
  final String? time;
  final bool? isAutomated;
  final String? attachmentUrl;

  const ChatBubble({
    super.key,
    required this.message,
    required this.isUser,
    this.time,
    this.isAutomated,
    this.attachmentUrl,
  });

  String _formatTime(String? raw) {
    if (raw == null || raw.isEmpty) return '';
    try {
      final dt = DateTime.parse(raw).toLocal();
      final hour = dt.hour % 12 == 0 ? 12 : dt.hour % 12;
      final minute = dt.minute.toString().padLeft(2, '0');
      final amPm = dt.hour >= 12 ? 'PM' : 'AM';
      return '$hour:$minute $amPm';
    } catch (_) {
      return '';
    }
  }

  @override
  Widget build(BuildContext context) {
    final formattedTime = _formatTime(time);
    final autoMessage = isAutomated ?? false;

    return Column(
      crossAxisAlignment: isUser ? CrossAxisAlignment.end : CrossAxisAlignment.start,
      children: [
        Align(
          alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
          child: Container(
            constraints: BoxConstraints(maxWidth: 0.75.sw),
            padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 10.h),
            decoration: BoxDecoration(
              color: isUser ? AppColors.primaryBlue : (autoMessage ? AppColors.white : AppColors.recurringQuoteBg),
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(20.r),
                topRight: Radius.circular(20.r),
                bottomLeft: Radius.circular(isUser ? 20.r : 6.r),
                bottomRight: Radius.circular(isUser ? 6.r : 20.r),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (attachmentUrl != null && attachmentUrl!.isNotEmpty) ...[
                  ClipRRect(
                    borderRadius: BorderRadius.circular(12.r),
                    child: Image.network(
                      attachmentUrl!,
                      width: double.infinity,
                      height: 160.h,
                      fit: BoxFit.cover,
                      loadingBuilder: (context, child, loadingProgress) {
                        if (loadingProgress == null) return child;
                        return Container(
                          width: double.infinity,
                          height: 160.h,
                          color: AppColors.newUserMetricPlaceholder,
                          child: const Center(
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: AppColors.primaryBlue,
                            ),
                          ),
                        );
                      },
                      errorBuilder: (context, error, stackTrace) => const SizedBox(),
                    ),
                  ),
                  8.verticalSpace,
                ],
                Text(
                  message,
                  style: isUser
                      ? AppTypography.onboardingSubtitle.copyWith(color: AppColors.white)
                      : AppTypography.onboardingSubtitle.copyWith(
                    fontStyle: autoMessage ? FontStyle.italic : FontStyle.normal,
                  ),
                ),
              ],
            ),
          ),
        ),
        if (formattedTime.isNotEmpty) ...[
          6.verticalSpace,
          Text(formattedTime, style: AppTypography.dayTitle),
        ]
      ],
    );
  }
}