import 'package:ez_localization/ez_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_skeleton/presentation/screen/customer/report_issue/widgets/report_issue_form.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get_it/get_it.dart';

import '../../../../domain/model/customer_model/service_request_model.dart';
import '../../../../util/app_assets.dart';
import '../../../../util/app_colors.dart';
import '../../../../util/app_typography.dart';
import '../../../custom/custom_bloc_consumer.dart';
import '../../../service/navigation.dart';
import '../../../service/toast.dart';
import '../../auth/login/bloc/login_state.dart';
import '../request_service/bloc/request_service_bloc.dart';
import '../request_service/bloc/request_service_event.dart';
import '../request_service/bloc/request_service_state.dart';

class ReportIssuePage extends StatefulWidget {
  const ReportIssuePage({super.key});

  @override
  State<ReportIssuePage> createState() => _ReportIssuePageState();
}

class _ReportIssuePageState extends State<ReportIssuePage> {
  late final RequestServiceBloc _requestServiceBloc;

  @override
  void initState() {
    super.initState();
    _requestServiceBloc = GetIt.I.get<RequestServiceBloc>()
      ..add(const FetchServiceRequestOptionsEvent());
  }

  @override
  void dispose() {
    _requestServiceBloc.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider<RequestServiceBloc>.value(
      value: _requestServiceBloc,
      child: CustomBlocConsumer<RequestServiceBloc, RequestServiceState>(
        listener: (context, state) {
          if (state is PhotoUploadedSuccessState) {
            GetIt.I.get<ToastService>().successToast(context, state.message);
          } else if (state is ServiceRequestSubmittedState) {
            final res = state.response.data;
            final msg = res?.message ?? 'Issue reported successfully.';

            GetIt.I.get<ToastService>().successToast(context, msg);

            if (res?.supportThreadOpened ?? false) {
              Navigator.pushNamedAndRemoveUntil(
                context,
                Routes.dashboard,
                    (route) => false,
                arguments: {
                  'index': 3,
                  'showSupport': true,
                },
              );
            } else {
              Navigator.pop(context);
            }
          } else if (state is RequestServiceErrorState) {
            GetIt.I.get<ToastService>().errorToast(context, state.message);
          }
        },
        builder: (context, state) {
          ServiceRequestOptionsData? optionsData;
          if (state is ServiceOptionsLoadedState) {
            optionsData = state.response.data;
          }

          if (state is LoadingState && optionsData == null) {
            return const Scaffold(
              backgroundColor: AppColors.dashboardBg,
              body: Center(child: CircularProgressIndicator()),
            );
          }

          return Scaffold(
            backgroundColor: AppColors.dashboardBg,
            body: SafeArea(
              child: Column(
                children: [
                  Padding(
                    padding: EdgeInsets.fromLTRB(20.w, 16.h, 20.w, 0),
                    child: SizedBox(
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
                                ),
                                padding: EdgeInsets.all(10.w),
                                child: SvgPicture.asset(AppAssets.icBack),
                              ),
                            ),
                          ),
                          Text(
                            context.getString('report_an_issue'),
                            style: AppTypography.sectionHeader,
                          ),
                        ],
                      ),
                    ),
                  ),
                  8.verticalSpace,
                  Expanded(
                    child: SingleChildScrollView(
                      padding: EdgeInsets.symmetric(horizontal: 20.w),
                      child: Column(
                        children: [
                          10.verticalSpace,
                          ReportIssueForm(optionsData: optionsData),
                          8.verticalSpace,
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}