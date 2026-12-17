import 'package:ez_localization/ez_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get_it/get_it.dart';
import '../../../../domain/model/customer_model/customer_invoices_model.dart';
import '../../../../util/app_assets.dart';
import '../../../../util/app_colors.dart';
import '../../../../util/app_typography.dart';
import 'bloc/invoices_bloc.dart';
import 'bloc/invoices_event.dart';
import 'bloc/invoices_state.dart';
import 'widgets/invoice_footer.dart';
import 'widgets/invoice_list.dart';
import 'widgets/invoice_paid_fee_disclaimer.dart';
import 'widgets/invoice_paid_list.dart';
import 'widgets/invoice_receipts_notice_card.dart';
import 'widgets/invoice_tab_selector.dart';

class InvoicesPage extends StatefulWidget {
  final int initialTabIndex;

  const InvoicesPage({
    super.key,
    this.initialTabIndex = 0,
  });

  @override
  State<InvoicesPage> createState() => _InvoicesPageState();
}

class _InvoicesPageState extends State<InvoicesPage> {
  late int _selectedTabIndex;
  late InvoicesBloc _invoicesBloc;

  @override
  void initState() {
    super.initState();
    _selectedTabIndex = widget.initialTabIndex;
    _invoicesBloc = GetIt.I.get<InvoicesBloc>()
      ..add(const FetchInvoicesEvent());
  }

  @override
  void dispose() {
    _invoicesBloc.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider.value(
      value: _invoicesBloc,
      child: Scaffold(
        backgroundColor: AppColors.dashboardBg,
        body: SafeArea(
          child: Column(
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
                          ),
                          child: Center(
                            child: SvgPicture.asset(
                              AppAssets.icBack,
                              width: 20.w,
                            ),
                          ),
                        ),
                      ),
                    ),
                    Text(
                      context.getString('invoices_title'),
                      style: AppTypography.sectionHeader,
                    ),
                  ],
                ),
              ),
              8.verticalSpace,
              Expanded(
                child: BlocBuilder<InvoicesBloc, InvoicesState>(
                  builder: (context, state) {
                    if (state is InvoicesLoadingState) {
                      return const Center(
                        child: CircularProgressIndicator(),
                      );
                    }

                    if (state is InvoicesErrorState) {
                      return Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              state.message,
                              style: AppTypography.infoLabel,
                              textAlign: TextAlign.center,
                            ),
                            16.verticalSpace,
                            ElevatedButton(
                              onPressed: () {
                                _invoicesBloc.add(const FetchInvoicesEvent());
                              },
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppColors.primaryBlue,
                              ),
                              child: const Text('Retry'),
                            ),
                          ],
                        ),
                      );
                    }

                    if (state is InvoicesLoadedState) {
                      return _buildContent(context, state.data);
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

  Widget _buildContent(BuildContext context, CustomerInvoicesData data) {
    final dueInvoices = (data.due ?? []).map((e) => e.toUiMap()).toList();
    final paidInvoices = (data.paid ?? []).map((e) => e.toUiMap()).toList();

    return SingleChildScrollView(
      padding: EdgeInsets.symmetric(horizontal: 20.w),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          10.verticalSpace,
          /// Tab Selector
          InvoiceTabSelector(
            selectedIndex: _selectedTabIndex,
            onTabChanged: (index) => setState(() => _selectedTabIndex = index),
          ),
          16.verticalSpace,

          /// Active Tab View Content
          if (_selectedTabIndex == 0) ...[
            /// Due Tab Content
            if (dueInvoices.isEmpty)
              Padding(
                padding: EdgeInsets.symmetric(vertical: 32.h),
                child: Center(
                  child: Text(
                    'No outstanding due invoices.',
                    style: AppTypography.infoLabel,
                  ),
                ),
              )
            else ...[
              InvoiceList(items: dueInvoices),
              16.verticalSpace,
              InvoiceFooter(
                totalDue: data.formattedTotalBalanceDue,
                invoice: dueInvoices.first,
              ),
            ],
          ] else ...[
            /// Paid Tab Content
            if (paidInvoices.isEmpty)
              Padding(
                padding: EdgeInsets.symmetric(vertical: 32.h),
                child: Center(
                  child: Text(
                    'No paid invoices found.',
                    style: AppTypography.infoLabel,
                  ),
                ),
              )
            else ...[
              InvoicePaidList(items: paidInvoices),
              8.verticalSpace,
              const InvoicePaidFeeDisclaimer(),
              8.verticalSpace,
              const InvoiceReceiptsNoticeCard(),
              8.verticalSpace,
            ],
          ],
        ],
      ),
    );
  }
}