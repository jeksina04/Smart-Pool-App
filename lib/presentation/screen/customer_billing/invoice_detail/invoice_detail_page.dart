import 'package:ez_localization/ez_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import '../../../../domain/model/customer_model/invoice_detail_model.dart';
import '../../../../util/app_assets.dart';
import '../../../../util/app_colors.dart';
import '../../../../util/app_typography.dart';
import '../../../service/navigation.dart';
import 'bloc/invoice_detail_bloc.dart';
import 'bloc/invoice_detail_event.dart';
import 'bloc/invoice_detail_state.dart';
import 'widgets/invoice_detail_footer.dart';
import 'widgets/invoice_detail_payment_section_widget.dart';
import 'widgets/invoice_detail_summary_card.dart';
import 'widgets/item_card_widget.dart';

class InvoiceDetailPage extends StatefulWidget {
  final Map<String, dynamic> invoice;

  const InvoiceDetailPage({
    super.key,
    required this.invoice,
  });

  @override
  State<InvoiceDetailPage> createState() => _InvoiceDetailPageState();
}

class _InvoiceDetailPageState extends State<InvoiceDetailPage> {

  @override
  Widget build(BuildContext context) {
    final invoiceId = widget.invoice['invoiceId']?.toString() ??
        widget.invoice['id']?.toString() ?? '';

    return Scaffold(
      backgroundColor: AppColors.dashboardBg,
      body: SafeArea(
        child: BlocConsumer<InvoiceDetailBloc, InvoiceDetailState>(
          listener: (context, state) {
            if (state is InvoicePdfDownloadedState) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('Downloaded ${state.fileName}')),
              );
            } else if (state is InvoiceDetailErrorState) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text(state.message)),
              );
            }
          },
          builder: (context, state) {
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
                            padding: EdgeInsets.all(10.w),
                            decoration: const BoxDecoration(
                              color: AppColors.white,
                              shape: BoxShape.circle,
                              boxShadow: [
                                BoxShadow(
                                  color: AppColors.cardShadow,
                                  blurRadius: 8,
                                  offset: Offset(0, 2),
                                )
                              ],
                            ),
                            child: SvgPicture.asset(AppAssets.icBack),
                          ),
                        ),
                      ),
                      Text(
                        "Invoice ${widget.invoice['id'] ?? ''}",
                        style: AppTypography.sectionHeader,
                      ),
                      Align(
                        alignment: Alignment.centerRight,
                        child: GestureDetector(
                          onTap: () {
                            if (invoiceId.isNotEmpty) {
                              context.read<InvoiceDetailBloc>().add(
                                DownloadInvoicePdfEvent(
                                  invoiceId: invoiceId,
                                ),
                              );
                            }
                          },
                          child: Container(
                            padding: EdgeInsets.all(10.w),
                            decoration: const BoxDecoration(
                              color: AppColors.white,
                              shape: BoxShape.circle,
                              boxShadow: [
                                BoxShadow(
                                  color: AppColors.cardShadow,
                                  blurRadius: 8,
                                  offset: Offset(0, 2),
                                )
                              ],
                            ),
                            child: SvgPicture.asset(
                              AppAssets.icDocument,
                              width: 18.w,
                              height: 18.w,
                              colorFilter: const ColorFilter.mode(
                                AppColors.darkNavy,
                                BlendMode.srcIn,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                8.verticalSpace,
                Expanded(
                  child: _buildBody(context, state),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildBody(BuildContext context, InvoiceDetailState state) {
    if (state is InvoiceDetailLoadingState ||
        state is InvoicePdfDownloadingState) {
      return const Center(child: CircularProgressIndicator());
    }

    if (state is InvoiceDetailErrorState) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(state.message, style: AppTypography.infoLabel),
            12.verticalSpace,
            ElevatedButton(
              onPressed: () {
                final id = widget.invoice['invoiceId']?.toString() ??
                    widget.invoice['id']?.toString() ?? '';

                context.read<InvoiceDetailBloc>().add(
                  FetchInvoiceDetailEvent(invoiceId: id),
                );
              },
              child: const Text('Retry'),
            ),
          ],
        ),
      );
    }

    if (state is InvoiceDetailLoadedState) {
      final data = state.data;
      final info = data.invoice;
      final lines = data.lines ?? [];
      final visit = data.linkedVisit;

      return SingleChildScrollView(
        padding: EdgeInsets.symmetric(horizontal: 20.w),
        child: Column(
          children: [
            10.verticalSpace,
            InvoiceDetailSummaryCard(info: info),
            16.verticalSpace,
            InvoiceDetailItemsCard(lines: lines, info: info),
            16.verticalSpace,
            if (visit != null) ...[
              _buildVisitLink(context, visit),
              16.verticalSpace,
            ],
            InvoiceDetailPaymentSection(
              invoice: widget.invoice,
              paymentOptions: data.paymentOptions,
            ),
            16.verticalSpace,
            InvoiceDetailFooter(
              invoice: widget.invoice,
              payable: data.paymentOptions?.payable ?? true,
            ),
            16.verticalSpace,
          ],
        ),
      );
    }

    return const SizedBox.shrink();
  }

  Widget _buildVisitLink(BuildContext context, InvoiceLinkedVisit visit) {
    return Row(
      children: [
        Text(
          context.getString(
            'linked_to_visit',
            {'date': visit.formattedDate},
          ),
          style: AppTypography.infoLabel,
        ),
        8.horizontalSpace,
        GestureDetector(
          onTap: () {
            if (visit.id != null) {
              Navigator.pushNamed(
                context,
                Routes.visitDetail,
                arguments: {
                  'id': visit.id,
                  'visitId': visit.id,
                },
              );
            }
          },
          child: Text(
            context.getString('view_visit'),
            style: AppTypography.bottomTextHighlight,
          ),
        ),
      ],
    );
  }
}