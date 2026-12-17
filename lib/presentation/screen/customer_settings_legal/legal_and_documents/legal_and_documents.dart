import 'package:ez_localization/ez_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get_it/get_it.dart';

import '../../../../util/app_assets.dart';
import '../../../../util/app_colors.dart';
import '../../../../util/app_typography.dart';
import '../../../service/navigation.dart';

import 'bloc/legal_documents_bloc.dart';
import 'bloc/legal_documents_event.dart';
import 'bloc/legal_documents_state.dart';

import 'widgets/legal_documents_card.dart';
import 'widgets/delete_account_card.dart';

class LegalAndDocumentsPage extends StatelessWidget {
  const LegalAndDocumentsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => GetIt.I<LegalDocumentsBloc>()
        ..add(const FetchLegalDocumentsEvent()),
      child: const _LegalAndDocumentsView(),
    );
  }
}

class _LegalAndDocumentsView extends StatelessWidget {
  const _LegalAndDocumentsView();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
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
                          boxShadow: [
                            BoxShadow(
                              color: AppColors.cardShadow,
                              blurRadius: 8,
                              offset: Offset(0, 2),
                            ),
                          ],
                        ),
                        padding: EdgeInsets.all(10.w),
                        child: SvgPicture.asset(AppAssets.icBack),
                      ),
                    ),
                  ),
                  Text(
                    context.getString('legal_and_documents'),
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
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    10.verticalSpace,

                    BlocBuilder<LegalDocumentsBloc,
                        LegalDocumentsState>(
                      builder: (context, state) {
                        if (state is LegalDocumentsLoadingState ||
                            state is LegalDocumentsInitialState) {
                          return const Center(
                            child: Padding(
                              padding: EdgeInsets.all(32),
                              child: CircularProgressIndicator(
                                color: AppColors.primaryBlue,
                              ),
                            ),
                          );
                        }

                        if (state is LegalDocumentsErrorState) {
                          return Center(
                            child: Column(
                              children: [
                                Text(state.message),
                                TextButton(
                                  onPressed: () {
                                    context
                                        .read<LegalDocumentsBloc>()
                                        .add(
                                      const FetchLegalDocumentsEvent(),
                                    );
                                  },
                                  child: const Text('Retry'),
                                ),
                              ],
                            ),
                          );
                        }

                        if (state is LegalDocumentsLoadedState) {
                          if (state.documents.isEmpty) {
                            return const Center(
                              child: Padding(
                                padding: EdgeInsets.all(24),
                                child: Text(
                                  'No legal documents available.',
                                ),
                              ),
                            );
                          }

                          return LegalDocumentsCard(
                            documents: state.documents,
                            onDocumentTap: (document) {
                              final id = document.id;

                              if (id == null || id.isEmpty) {
                                return;
                              }

                              Navigator.pushNamed(
                                context,
                                Routes.termsAndConditions,
                                arguments: id,
                              );
                            },
                          );
                        }

                        return const SizedBox.shrink();
                      },
                    ),

                    16.verticalSpace,

                    const DeleteAccountCard(),

                    16.verticalSpace,

                    Text(
                      context.getString(
                        'account_deletion_requirement',
                      ),
                      style: AppTypography.dividerText,
                    ),

                    8.verticalSpace,
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}