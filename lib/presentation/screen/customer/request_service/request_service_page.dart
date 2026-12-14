import 'package:ez_localization/ez_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_skeleton/presentation/screen/customer/request_service/bloc/request_service_state.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get_it/get_it.dart';

import '../../../../domain/interactor/interactor.dart';
import '../../../../domain/model/customer_model/service_request_model.dart';
import '../../../../util/app_assets.dart';
import '../../../../util/app_colors.dart';
import '../../../../util/app_typography.dart';
import '../../../custom/custom_bloc_consumer.dart';
import '../../login/bloc/login_state.dart';
import 'bloc/request_service_bloc.dart';
import 'bloc/request_service_event.dart';
import 'widgets/service_request_form.dart';

class RequestServicePage extends StatefulWidget {
  const RequestServicePage({super.key});

  @override
  State<RequestServicePage> createState() => _RequestServicePageState();
}

class _RequestServicePageState extends State<RequestServicePage> {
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
          // Listen for successful service request submission
          if (state is ServiceRequestSubmittedState) {
            final msg = state.response.data?.message ??
                context.getString('service_request_sent_success');
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(msg)),
            );
            Navigator.pop(context);
          } else if (state is RequestServiceErrorState) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(state.message)),
            );
          }
        },
        builder: (context, state) {
          ServiceRequestOptionsData? optionsData;
          if (state is ServiceOptionsLoadedState) {
            optionsData = state.response.data;
          }

          // Show loading indicator on initial fetch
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
                                child: SvgPicture.asset(
                                  AppAssets.icBack,
                                ),
                              ),
                            ),
                          ),
                          Text(
                            context.getString('request_service'),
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

                          /// ServiceRequestForm
                          ServiceRequestForm(optionsData: optionsData),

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