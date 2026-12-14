import 'package:ez_localization/ez_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_skeleton/presentation/screen/customer/rate_technician/bloc/rate_visit_state.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get_it/get_it.dart';

import '../../../../domain/interactor/interactor.dart';
import '../../../../domain/model/customer_model/rate_visit_model.dart';
import '../../../../util/app_assets.dart';
import '../../../../util/app_colors.dart';
import '../../../../util/app_typography.dart';
import '../../../service/toast.dart';
import '../../login/bloc/login_state.dart';
import 'bloc/rate_visit_bloc.dart';
import 'bloc/rate_visit_event.dart';
import 'widgets/rate_visit_info_banner.dart';
import 'widgets/rating_stars.dart';
import 'widgets/technician_info_card.dart';

class RateTechnicianPage extends StatefulWidget {
  const RateTechnicianPage({super.key});

  @override
  State<RateTechnicianPage> createState() => _RateTechnicianPageState();
}

class _RateTechnicianPageState extends State<RateTechnicianPage> {
  int _currentRating = 0;
  final TextEditingController _feedbackController = TextEditingController();
  late RateVisitBloc _bloc;
  bool _submitted = false;

  @override
  void initState() {
    super.initState();
    _bloc = GetIt.I.get<RateVisitBloc>();
  }

  @override
  void dispose() {
    _feedbackController.dispose();
    super.dispose();
  }

  void _submitRating(String visitId) {
    if (_currentRating <= 0) return;
    final feedback = _feedbackController.text.trim();
    _bloc.add(SubmitVisitRatingEvent(
      visitId: visitId,
      rating: _currentRating,
      feedback: feedback.isNotEmpty ? feedback : null,
    ));
  }

  @override
  Widget build(BuildContext context) {
    final args = ModalRoute.of(context)?.settings.arguments;
    String visitId = '';
    String techName = '';
    String dateStr = '';

    if (args is Map<String, dynamic>) {
      visitId = args['visitId']?.toString() ?? args['id']?.toString() ?? '';
      if (args['technicianName'] != null && args['technicianName'].toString().isNotEmpty) {
        techName = args['technicianName'].toString();
      }
      if (args['date'] != null && args['date'].toString().isNotEmpty) {
        dateStr = args['date'].toString();
      }
    } else if (args is String) {
      visitId = args;
    }

    final displayName = techName.isNotEmpty ? techName : 'Technician';
    final initials = displayName
        .split(' ')
        .map((e) => e.isNotEmpty ? e[0] : '')
        .take(2)
        .join()
        .toUpperCase();

    final dateText = dateStr.isNotEmpty
        ? context.getString('serviced_your_pool_on', {'date': dateStr})
        : '';

    return BlocProvider.value(
      value: _bloc,
      child: Scaffold(
        backgroundColor: AppColors.dashboardBg,
        body: SafeArea(
          child: BlocConsumer<RateVisitBloc, RateVisitState>(
            listener: (context, state) {
              if (state is RateVisitSuccessState) {
                setState(() => _submitted = true);
                GetIt.I.get<ToastService>().successToast(
                  context,
                  'Thank you for rating your visit!',
                );
                Future.delayed(const Duration(milliseconds: 1200), () {
                  if (context.mounted) {
                    Navigator.pop(context, true);
                  }
                });
              } else if (state is RateVisitErrorState) {
                final isAlreadyRated = state.message.contains('409') ||
                    state.message.toLowerCase().contains('already rated');
                final msg = isAlreadyRated
                    ? 'You have already rated this visit.'
                    : state.message;
                GetIt.I.get<ToastService>().errorToast(context, msg);
              }
            },
            builder: (context, state) {
              final isLoading = state is LoadingState;

              return Column(
                children: [
                  Padding(
                    padding: EdgeInsets.fromLTRB(20.w, 16.h, 20.w, 0),
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        Align(
                          alignment: Alignment.centerLeft,
                          child: GestureDetector(
                            onTap: () => Navigator.pop(context),
                            child: Container(
                              width: 36.w,
                              height: 36.w,
                              decoration: const BoxDecoration(
                                color: AppColors.white,
                                shape: BoxShape.circle,
                                boxShadow: [
                                  BoxShadow(
                                      color: AppColors.cardShadow,
                                      blurRadius: 8,
                                      offset: Offset(0, 2))
                                ],
                              ),
                              padding: EdgeInsets.all(10.w),
                              child: SvgPicture.asset(AppAssets.icBack),
                            ),
                          ),
                        ),
                        Text(
                          context.getString('rate_visit_title'),
                          style: AppTypography.sectionHeader,
                        ),
                      ],
                    ),
                  ),
                  8.verticalSpace,
                  Expanded(
                    child: SingleChildScrollView(
                      padding: EdgeInsets.symmetric(horizontal: 20.w),
                      child: Column(
                        children: [
                          10.verticalSpace,
                          TechnicianRatingCard(
                            initials: initials.isNotEmpty ? initials : 'T',
                            name: displayName,
                            dateText: dateText,
                            ratingWidget: RatingStars(
                              rating: _currentRating,
                              onRatingChanged: _submitted || isLoading
                                  ? (_) {}
                                  : (rating) {
                                setState(() => _currentRating = rating);
                              },
                            ),
                          ),
                          16.verticalSpace,
                          if (!_submitted) ...[
                            Container(
                              padding: EdgeInsets.symmetric(
                                  horizontal: 16.w, vertical: 12.h),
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
                              child: TextField(
                                controller: _feedbackController,
                                maxLines: 3,
                                style: AppTypography.infoLabel,
                                decoration: InputDecoration(
                                  hintText: context.getString('add_optional_notes_or_comments'),
                                  border: InputBorder.none,
                                ),
                              ),
                            ),
                            20.verticalSpace,
                            SizedBox(
                              width: double.infinity,
                              height: 52.h,
                              child: ElevatedButton(
                                onPressed: (_currentRating > 0 && !isLoading)
                                    ? () => _submitRating(visitId)
                                    : null,
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: AppColors.primaryBlue,
                                  disabledBackgroundColor:
                                  AppColors.primaryBlue.withValues(alpha: 0.4),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(26.r),
                                  ),
                                ),
                                child: isLoading
                                    ? SizedBox(
                                  width: 24.w,
                                  height: 24.w,
                                  child: const CircularProgressIndicator(
                                    color: AppColors.white,
                                    strokeWidth: 2,
                                  ),
                                )
                                    : Text(
                                  context.getString('submit_rating'),
                                  style: TextStyle(
                                    color: AppColors.white,
                                    fontSize: 16.sp,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ),
                            16.verticalSpace,
                          ],
                          const RatingInfoBanner(),
                          16.verticalSpace,
                        ],
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}