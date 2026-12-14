import 'package:ez_localization/ez_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get_it/get_it.dart';

import '../../../../domain/interactor/interactor.dart';
import '../../../../domain/model/customer_model/add_ons_model.dart';
import '../../../../util/app_assets.dart';
import '../../../../util/app_colors.dart';
import '../../../../util/app_typography.dart';
import '../../../service/navigation.dart';
import '../../login/bloc/login_state.dart';
import 'bloc/services_bloc.dart';
import 'bloc/services_event.dart';
import 'bloc/services_state.dart';
import 'widgets/add_ons_section.dart';
import 'widgets/service_list_card.dart';
import 'package:flutter_svg/svg.dart';

class ServicesPage extends StatefulWidget {
  final bool hideRequestService;

  const ServicesPage({
    super.key,
    this.hideRequestService = false,
  });

  @override
  State<ServicesPage> createState() => _ServicesPageState();
}

class _ServicesPageState extends State<ServicesPage> {
  late ServicesBloc _servicesBloc;

  @override
  void initState() {
    super.initState();
    _servicesBloc = GetIt.I.get<ServicesBloc>()
      ..add(FetchServicesDataEvent());
  }

  @override
  void dispose() {
    _servicesBloc.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider.value(
      value: _servicesBloc,
      child: Scaffold(
        backgroundColor: AppColors.dashboardBg,
        body: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: EdgeInsets.fromLTRB(20.w, 16.h, 20.w, 0),
                child: Text(
                  context.getString('services_title'),
                  style: AppTypography.sectionHeader,
                ),
              ),
              8.verticalSpace,
              Expanded(
                child: BlocBuilder<ServicesBloc, ServicesState>(
                  builder: (context, state) {
                    if (state is ServicesLoadingState) {
                      return const Center(child: CircularProgressIndicator());
                    }

                    /*ServicesDataModel? servicesData;
                    if (state is SuccessState<ServicesDataModel>) {
                      servicesData = state.loginResponse;
                    }*/

                    AddOnsData? addOnsData;
                    if (state is ServicesLoadedState) {
                      addOnsData = state.response.data;
                    }

                    return RefreshIndicator(
                      onRefresh: () async {
                        _servicesBloc.add(FetchServicesDataEvent());
                      },
                      child: SingleChildScrollView(
                        physics: const AlwaysScrollableScrollPhysics(),
                        padding: EdgeInsets.symmetric(horizontal: 20.w),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            10.verticalSpace,
                            if (!widget.hideRequestService) ...[
                              SizedBox(
                                width: double.infinity,
                                height: 56.h,
                                child: ElevatedButton(
                                  onPressed: () {
                                    Navigator.pushNamed(context, Routes.requestService,);
                                  },
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: AppColors.primaryBlue,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(28.r),
                                    ),
                                    elevation: 0,
                                  ),
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      SvgPicture.asset(AppAssets.icAdd),
                                      8.horizontalSpace,
                                      Text(
                                        context.getString('request_service'),
                                        style: AppTypography.signInButton,
                                      )
                                    ])
                                )
                              ),
                              16.verticalSpace,
                            ],

                            ServiceListCard(
                              //nextVisit: servicesData?.scheduledVisitsData?.nextVisit,
                              nextVisit: null,
                              companyName: addOnsData?.companyName,
                            ),

                            16.verticalSpace,

                            AddOnsSection(
                              addOnsData: addOnsData,
                            ),

                            16.verticalSpace
                          ])
                      )
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}