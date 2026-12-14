import 'package:ez_localization/ez_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_skeleton/presentation/screen/customer/history/bloc/history_state.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get_it/get_it.dart';

import '../../../../domain/interactor/interactor.dart';
import '../../../../domain/model/customer_model/customer_history_model.dart';
import '../../../../util/app_assets.dart';
import '../../../../util/app_colors.dart';
import '../../../../util/app_typography.dart';
import '../../login/bloc/login_state.dart';
import 'bloc/history_bloc.dart';
import 'bloc/history_event.dart';
import 'widgets/history_filter_tabs.dart';
import 'widgets/history_section.dart';

class HistoryPage extends StatefulWidget {
  const HistoryPage({super.key});

  @override
  State<HistoryPage> createState() => _HistoryPageState();
}

class _HistoryPageState extends State<HistoryPage> {
  int _selectedFilterIndex = 0;
  late CustomerHistoryBloc _bloc;

  final List<String> _kinds = ['all', 'cleans', 'repairs'];

  @override
  void initState() {
    super.initState();
    _bloc = GetIt.I.get<CustomerHistoryBloc>();
    _fetchHistory();
  }

  void _fetchHistory() {
    _bloc.add(FetchCustomerHistoryEvent(
      kind: _kinds[_selectedFilterIndex],
      limit: 20,
    ));
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider.value(
      value: _bloc,
      child: Scaffold(
        backgroundColor: AppColors.dashboardBg,
        body: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: EdgeInsets.fromLTRB(20.w, 16.h, 20.w, 0),
                child: Text(
                  context.getString('service_history_title'),
                  style: AppTypography.sectionHeader,
                ),
              ),
              8.verticalSpace,
              Expanded(
                child: BlocBuilder<CustomerHistoryBloc, HistoryState>( //UiState
                  builder: (context, state) {
                    if (state is HistoryLoadingState) {
                      return const Center(
                        child: CircularProgressIndicator(color: AppColors.primaryBlue),
                      );
                    } else if (state is HistoryErrorState) {
                      return Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              state.message,
                              style: AppTypography.infoLabel,
                              textAlign: TextAlign.center,
                            ),
                            12.verticalSpace,
                            ElevatedButton(
                              onPressed: _fetchHistory,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppColors.primaryBlue,
                              ),
                              child: Text(context.getString('retry'), style: AppTypography.signInButton),
                            ),
                          ],
                        ),
                      );
                    } else if (state is HistoryLoadedState) {
                      final historyItems = state.response.data?.history ?? [];
                      return _buildContent(context, historyItems);
                    }
                    return const SizedBox.shrink();
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildContent(BuildContext context, List<CustomerHistoryItem> historyItems) {
    final Map<String, List<CustomerHistoryItem>> groupedByCompany = {};
    final Map<String, String> companyHeaderTitles = {};
    String? currentCompanyName;

    for (var item in historyItems) {
      final comp = item.company;
      final compId = comp?.id ?? comp?.name ?? '';
      final headerTitle = comp?.displayHeader ?? '';

      if (comp?.current == true) {
        currentCompanyName = comp?.name;
      }

      if (!groupedByCompany.containsKey(compId)) {
        groupedByCompany[compId] = [];
        companyHeaderTitles[compId] = headerTitle;
      }
      groupedByCompany[compId]!.add(item);
    }

    final companyKeys = groupedByCompany.keys.toList();

    return SingleChildScrollView(
      padding: EdgeInsets.symmetric(horizontal: 20.w),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          10.verticalSpace,
          HistoryFilterTabs(
            selectedIndex: _selectedFilterIndex,
            onChanged: (index) {
              if (_selectedFilterIndex != index) {
                setState(() => _selectedFilterIndex = index);
                _fetchHistory();
              }
            },
          ),
          16.verticalSpace,
          if (historyItems.isEmpty)
            Padding(
              padding: EdgeInsets.symmetric(vertical: 40.h),
              child: Center(
                child: Text(
                  context.getString('no_history_found'),
                  style: AppTypography.infoLabel,),
              ),
            )
          else
            ...companyKeys.map((compId) {
              final headerTitle = companyHeaderTitles[compId] ?? '';
              final items = groupedByCompany[compId] ?? [];
              return Padding(
                padding: EdgeInsets.only(bottom: 24.h),
                child: HistorySection(
                  header: headerTitle,
                  items: items,
                  onRefresh: _fetchHistory,
                ),
              );
            }),
          Container(
            padding: EdgeInsets.fromLTRB(16.w, 8.h, 8.w, 8.h),
            decoration: BoxDecoration(
              color: AppColors.primaryBlue.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(10.r),
              boxShadow: [
                BoxShadow(
                  color: AppColors.cardShadow,
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                )
              ],
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: EdgeInsets.only(top: 4.h),
                  child: SvgPicture.asset(
                    AppAssets.icNavHistory,
                    height: 16.w,
                    colorFilter: const ColorFilter.mode(
                      AppColors.primaryBlue,
                      BlendMode.srcIn,
                    ),
                  ),
                ),
                8.horizontalSpace,
                Expanded(
                  child: Text(
                    context.getString('previous_visits_info', {
                      'company_name': currentCompanyName ?? context.getString('your_company'),
                    }),
                    style: AppTypography.bannerNormalText.copyWith(fontSize: 12.5.sp),
                  ),
                ),
              ],
            ),
          ),
          16.verticalSpace
        ],
      ),
    );
  }
}