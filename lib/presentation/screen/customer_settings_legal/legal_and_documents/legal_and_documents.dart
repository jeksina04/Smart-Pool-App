import 'package:ez_localization/ez_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_skeleton/domain/interactor/interactor.dart';
import 'package:flutter_skeleton/domain/model/legal_documents_model.dart';
import 'package:flutter_skeleton/domain/repo/technician_routes_repo.dart';
import 'package:flutter_skeleton/presentation/custom/full_screen_loader.dart';
import 'package:flutter_skeleton/presentation/screen/customer_settings_legal/legal_and_documents/widgets/delete_account_card.dart';
import 'package:flutter_skeleton/presentation/screen/customer_settings_legal/legal_and_documents/widgets/legal_documents_card.dart';
import 'package:flutter_skeleton/presentation/screen/technician/dashboard/data_source/technician_routes_data_source_impl.dart';
import 'package:flutter_skeleton/util/app_colors.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get_it/get_it.dart';

import '../../../../util/app_assets.dart';
import '../../../../util/app_typography.dart';

class LegalAndDocumentsPage extends StatefulWidget {
  const LegalAndDocumentsPage({super.key});

  @override
  State<LegalAndDocumentsPage> createState() => _LegalAndDocumentsPageState();
}

class _LegalAndDocumentsPageState extends State<LegalAndDocumentsPage> {
  List<LegalDocumentSummary> _documents = const [];
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _fetchLegalDocuments(showLoader: true);
  }

  Future<LegalDocumentsResModel> _callGetLegalDocuments() {
    if (GetIt.I.isRegistered<Interactor>()) {
      return GetIt.I.get<Interactor>().getLegalDocuments();
    }
    return TechnicianRoutesRepo(TechnicianRoutesDataSourceImpl())
        .getLegalDocuments();
  }

  Future<void> _fetchLegalDocuments({bool showLoader = false}) async {
    if (showLoader && mounted) {
      setState(() => _isLoading = true);
    }
    try {
      final res = await _callGetLegalDocuments();
      if (!mounted) return;
      setState(() {
        _documents = res.data?.documents ?? _documents;
        _isLoading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() => _isLoading = false);
    }
  }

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
              child: _isLoading && _documents.isEmpty
                  ? const FullScreenLoader()
                  : RefreshIndicator(
                      onRefresh: () =>
                          _fetchLegalDocuments(showLoader: false),
                      child: SingleChildScrollView(
                        physics: const AlwaysScrollableScrollPhysics(
                          parent: BouncingScrollPhysics(),
                        ),
                        padding: EdgeInsets.symmetric(horizontal: 20.w),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            10.verticalSpace,
                            LegalDocumentsCard(documents: _documents),
                            16.verticalSpace,
                            const DeleteAccountCard(),
                            16.verticalSpace,
                            Text(
                              context.getString('account_deletion_requirement'),
                              style: AppTypography.dividerText,
                            ),
                            8.verticalSpace,
                          ],
                        ),
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
