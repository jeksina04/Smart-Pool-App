import 'package:ez_localization/ez_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_skeleton/presentation/screen/customer/approve_quote/bloc/quotes_state.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get_it/get_it.dart';

import '../../../../domain/interactor/interactor.dart';
import '../../../../domain/model/customer_model/quote_model.dart';
import '../../../../util/app_assets.dart';
import '../../../../util/app_colors.dart';
import '../../../../util/app_typography.dart';
import '../../../service/navigation.dart';
import '../../../service/toast.dart';
import '../../login/bloc/login_state.dart';
import 'bloc/quotes_bloc.dart';
import 'bloc/quotes_event.dart';
import 'widgets/approve_quote_action_buttons.dart';
import 'widgets/approve_quote_info_banner.dart';
import 'widgets/approve_quote_price_card.dart';
import 'widgets/approve_quote_summary_card.dart';
import 'widgets/approve_quote_tab_selector.dart';
import 'widgets/approve_quote_task_card.dart';

class ApproveQuotePage extends StatefulWidget {
  const ApproveQuotePage({super.key});

  @override
  State<ApproveQuotePage> createState() => _ApproveQuotePageState();
}

class _ApproveQuotePageState extends State<ApproveQuotePage> {
  late QuotesBloc _bloc;
  int _selectedTabIndex = 0;
  List<QuoteModel> _openQuotes = [];

  @override
  void initState() {
    super.initState();
    _bloc = GetIt.I.get<QuotesBloc>()..add(const FetchQuotesEvent());
  }

  @override
  void dispose() {
    _bloc.close();
    super.dispose();
  }

  void _showDeclineDialog(BuildContext context, QuoteModel quote) {
    final TextEditingController reasonController = TextEditingController();

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(context.getString('decline')),
        content: TextField(
          controller: reasonController,
          decoration: const InputDecoration(
            hintText: 'Reason for declining (optional)',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(context.getString('cancel')),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(ctx);
              if (quote.id != null) {
                _bloc.add(DeclineQuoteEvent(
                  quote.id!,
                  reason: reasonController.text.trim().isNotEmpty
                      ? reasonController.text.trim()
                      : "Going to wait until spring.",
                ));
              }
            },
            child: Text(context.getString('decline')),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider.value(
      value: _bloc,
      child: Scaffold(
        backgroundColor: AppColors.dashboardBg,
        body: SafeArea(
          child: BlocConsumer<QuotesBloc, QuotesState>(
            listener: (context, state) {
              if (state is QuotesLoadedState) {
                final allQuotes = state.response.data?.quotes ?? [];
                // Filter open quotes awaiting customer decision (status == 'sent')
                final filtered = allQuotes.where((q) => q.status == 'sent').toList();

                setState(() {
                  _openQuotes = filtered.isNotEmpty ? filtered : allQuotes;
                  if (_selectedTabIndex >= _openQuotes.length) {
                    _selectedTabIndex = 0;
                  }
                });
              } else if (state is QuoteApproveSuccessState) {
                GetIt.I.get<ToastService>().successToast(context, context.getString('quote_approved_success'));
                Navigator.pushNamed(context, Routes.scheduledVisits);
              } else if (state is QuoteDeclineSuccessState) {
                GetIt.I.get<ToastService>().successToast(context, context.getString('quote_declined_success'));
                _bloc.add(const FetchQuotesEvent());
              } else if (state is QuotesErrorState) {
                GetIt.I.get<ToastService>().errorToast(context, state.message);
              }
            },
            builder: (context, state) {
              if (state is LoadingState && _openQuotes.isEmpty) {
                return const Center(child: CircularProgressIndicator());
              }

              if (_openQuotes.isEmpty) {
                return Center(
                  child: Padding(
                    padding: EdgeInsets.all(20.w),
                    child: Text(context.getString('no_active_quotes'), style: AppTypography.sectionHeader),
                  ),
                );
              }

              final activeQuote = _openQuotes[_selectedTabIndex];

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
                              padding: EdgeInsets.all(10.w),
                              decoration: const BoxDecoration(
                                color: AppColors.white,
                                shape: BoxShape.circle,
                              ),
                              child: SvgPicture.asset(AppAssets.icBack),
                            ),
                          ),
                        ),
                        Text(context.getString('your_quote_title'), style: AppTypography.sectionHeader),
                      ],
                    ),
                  ),
                  8.verticalSpace,
                  Expanded(
                    child: SingleChildScrollView(
                      padding: EdgeInsets.symmetric(horizontal: 20.w),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          10.verticalSpace,

                          if (_openQuotes.length > 1) ...[
                            ApproveQuoteTabSelector(
                              quotes: _openQuotes,
                              selectedIndex: _selectedTabIndex,
                              onTabChanged: (index) => setState(() => _selectedTabIndex = index),
                            ),
                            16.verticalSpace,
                          ],

                          ApproveQuoteSummaryCard(quote: activeQuote),

                          if (activeQuote.scope.isNotEmpty) ...[
                            16.verticalSpace,
                            Text(context.getString('what_they_will_do'), style: AppTypography.quickActionsHeading),
                            16.verticalSpace,
                            ApproveQuoteTasksCard(tasks: activeQuote.scope),
                          ],

                          if (activeQuote.lineItems.isNotEmpty) ...[
                            16.verticalSpace,
                            Text(context.getString('price_section_title'), style: AppTypography.quickActionsHeading),
                            16.verticalSpace,
                            ApproveQuotePriceCard(quote: activeQuote),
                          ] else ...[
                            16.verticalSpace,
                            Text(context.getString('price_section_title'), style: AppTypography.quickActionsHeading),
                          ],

                          if (!activeQuote.isRecurring) ...[
                            8.verticalSpace,
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(context.getString('total_label'), style: AppTypography.quickActionsHeading),
                                Text(activeQuote.formattedTotal, style: AppTypography.totalPriceValue),
                              ],
                            ),
                          ],

                          12.verticalSpace,
                          ApproveQuoteInfoBanner(
                            text: 'Nothing is charged now. Payment is due per payment terms.',
                          ),

                          8.verticalSpace,
                          RichText(
                            text: TextSpan(
                              style: AppTypography.disclaimerText,
                              children: [
                                TextSpan(
                                  text: context
                                      .getString('quote_fee_disclaimer')
                                      .split('{cardFee}')[0],),
                                const TextSpan(
                                  text: "2.99%",
                                  style: TextStyle(
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.darkNavy,
                                  ),),
                                TextSpan(
                                  text: context
                                      .getString('quote_fee_disclaimer')
                                      .split('{cardFee}')[1]
                                      .split('{bankFee}')[0]),
                                const TextSpan(
                                  text: "1%",
                                  style: TextStyle(
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.darkNavy,
                                  ),),
                                TextSpan(
                                  text: context
                                      .getString('quote_fee_disclaimer')
                                      .split('{bankFee}')[1])
                                ],
                            ),
                          ),
                          16.verticalSpace,

                          ApproveQuoteActionButtons(
                            total: activeQuote.formattedTotal,
                            isRecurring: activeQuote.isRecurring,
                            onApprovePressed: () {
                              if (activeQuote.id != null) {
                                _bloc.add(ApproveQuoteEvent(activeQuote.id!));
                              }
                            },
                            onDeclinePressed: () => _showDeclineDialog(context, activeQuote),
                          ),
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