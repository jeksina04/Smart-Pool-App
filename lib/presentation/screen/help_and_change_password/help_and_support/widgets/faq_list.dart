import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../domain/model/customer_model/help_and_support_model.dart';
import '../../../../../util/app_colors.dart';
import '../../../../../util/app_typography.dart';
import '../../../../service/navigation.dart';

class FAQList extends StatefulWidget {
  final List<HelpFaqModel> faqs;

  const FAQList({super.key, required this.faqs,});

  @override
  State<FAQList> createState() => _FAQListState();
}

class _FAQListState extends State<FAQList> {
  String? expandedFaqId;

  void _openSupportChat() {
    Navigator.pushNamedAndRemoveUntil(
      context,
      Routes.dashboard,
          (route) => false,
      arguments: {
        'index': 3,
        'showSupport': true,
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    if (widget.faqs.isEmpty) {
      return const Text('No frequently asked questions available.');
    }

    return Container(
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(16.r),
        boxShadow: [
          BoxShadow(
            color: AppColors.cardShadow,
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: List.generate(widget.faqs.length, (index) {
          final faq = widget.faqs[index];
          final faqId = faq.id?.isNotEmpty == true
              ? faq.id!
              : 'faq-$index';

          final isExpanded = expandedFaqId == faqId;

          return Column(
            children: [
              ListTile(
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 4,
                ),
                title: Text(
                  faq.question ?? '',
                  style: AppTypography.sectionHeader,
                ),
                trailing: Icon(
                  isExpanded
                      ? Icons.keyboard_arrow_up
                      : Icons.keyboard_arrow_down,
                  color: AppColors.darkNavy,
                ),
                onTap: () {
                  setState(() {
                    expandedFaqId = isExpanded ? null : faqId;
                  });
                },
              ),

              if (isExpanded)
                Padding(
                  padding: EdgeInsets.fromLTRB(16.w, 0, 16.w, 16.h,),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        faq.answer ?? 'Answer unavailable.',
                        style: AppTypography.infoLabel,
                      ),

                      if (faq.id == 'faq-visit-day') ...[
                        12.verticalSpace,
                        TextButton(
                          onPressed: () {
                            Navigator.pushNamed(
                              context,
                              Routes.scheduledVisits,
                            );
                          },
                          child: const Text(
                            'View scheduled visits',
                          ),
                        ),
                        TextButton(
                          onPressed: _openSupportChat,
                          child: const Text(
                            'Contact the office',
                          ),
                        ),
                      ],
                    ],
                  ),
                ),

              if (index != widget.faqs.length - 1)
                const Divider(
                  height: 1,
                  color: AppColors.dividerColor,
                ),
            ],
          );
        }),
      ),
    );
  }
}