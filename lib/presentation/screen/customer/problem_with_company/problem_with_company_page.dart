import 'dart:io';
import 'package:ez_localization/ez_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get_it/get_it.dart';

import '../../../../domain/model/customer_model/support_report_model.dart';
import '../../../../util/app_colors.dart';
import '../../../../util/uuid_util.dart';
import '../../../service/toast.dart';
import '../../auth/login/bloc/login_state.dart';
import 'bloc/problem_with_company_bloc.dart';
import 'bloc/problem_with_company_event.dart';
import 'bloc/problem_with_company_state.dart';

// Extracted Sub-Widgets
import 'widgets/problem_header.dart';
import 'widgets/support_notice_card.dart';
import 'widgets/what_is_it_about_section.dart';
import 'widgets/problem_description_section.dart';
import 'widgets/problem_photo_picker.dart';
import 'widgets/share_permission_checkbox.dart';
import 'widgets/problem_submit_button.dart';

class ProblemWithCompanyPage extends StatefulWidget {
  final String companyName;

  const ProblemWithCompanyPage({
    super.key,
    this.companyName = '',
  });

  @override
  State<ProblemWithCompanyPage> createState() => _ProblemWithCompanyPageState();
}

class _ProblemWithCompanyPageState extends State<ProblemWithCompanyPage> {
  late ProblemWithCompanyBloc _bloc;
  int _selectedTopicIndex = 0;
  bool _shareReportWithCompany = false;
  final TextEditingController _notesController = TextEditingController();
  final List<File> _localPhotoFiles = [];
  final List<String> _uploadedPhotoKeys = [];
  bool _isUploadingPhoto = false;
  SupportReportOptionsData? _optionsData;

  @override
  void initState() {
    super.initState();
    _bloc = GetIt.I.get<ProblemWithCompanyBloc>()..add(FetchSupportReportOptionsEvent());
  }

  @override
  void dispose() {
    _notesController.dispose();
    _bloc.close();
    super.dispose();
  }

  Future<void> _handlePhotoPicked(File photoFile) async {
    _bloc.add(UploadSupportPhotoEvent(
      photoFile: photoFile,
      clientUuid: UuidUtil.generateV4(),
    ));
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider.value(
      value: _bloc,
      child: Scaffold(
        backgroundColor: AppColors.dashboardBg,
        body: SafeArea(
          child: BlocConsumer<ProblemWithCompanyBloc, SupportReportState>(
            listener: (context, state) {
              if (state is SupportReportOptionsLoadedState) {
                _optionsData = state.response.data;
              } else if (state is SupportPhotoUploadingState) {
                setState(() => _isUploadingPhoto = true);
              } else if (state is SupportPhotoUploadedState) {
                setState(() {
                  _isUploadingPhoto = false;
                  _localPhotoFiles.add(state.photoFile);
                  _uploadedPhotoKeys.add(state.storageKey);
                });
                GetIt.I.get<ToastService>().successToast(context, 'Photo uploaded successfully.');
              } else if (state is SupportPhotoUploadFailedState) {
                setState(() => _isUploadingPhoto = false);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text(context.getString('image_upload_failed'))),
                );
              } else if (state is SupportReportSubmittedState) {
                final msg = state.response.data?.message ??
                    'Sent to Smart Pool support. We read every report and reply within one working day.';
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text(msg), backgroundColor: AppColors.primaryBlue),
                );
                Navigator.pop(context);
              } else if (state is SupportReportErrorState) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text(state.message), backgroundColor: AppColors.notificationAlertText),
                );
              }
            },
            builder: (context, state) {
              final optionsData = _optionsData;
              final companyName = optionsData?.companyName ?? widget.companyName;
              final officePhone = optionsData?.officePhone;
              final topics = optionsData?.topics ?? [
                SupportTopicModel(key: 'visit', label: 'A visit'),
                SupportTopicModel(key: 'billing', label: 'Billing'),
                SupportTopicModel(key: 'technician', label: 'A technician'),
                SupportTopicModel(key: 'other', label: 'Something else'),
              ];

              final isSubmitting = state is LoadingState;

              return Column(
                children: [
                  const ProblemHeader(),
                  8.verticalSpace,
                  Expanded(
                    child: SingleChildScrollView(
                      physics: const BouncingScrollPhysics(),
                      padding: EdgeInsets.symmetric(horizontal: 20.w),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          10.verticalSpace,
                          SupportNoticeCard(companyName: companyName),
                          16.verticalSpace,
                          WhatIsItAboutSection(
                            selectedIndex: _selectedTopicIndex,
                            topics: topics,
                            onTopicSelected: (index) => setState(() => _selectedTopicIndex = index),
                          ),
                          16.verticalSpace,
                          ProblemDescriptionSection(controller: _notesController),
                          16.verticalSpace,
                          ProblemPhotoPicker(
                            selectedPhotos: _localPhotoFiles,
                            isUploading: _isUploadingPhoto,
                            onPhotoPicked: _handlePhotoPicked,
                            onRemovePhoto: (index) {
                              setState(() {
                                _localPhotoFiles.removeAt(index);
                                if (index < _uploadedPhotoKeys.length) _uploadedPhotoKeys.removeAt(index);
                              });
                            },
                          ),
                          16.verticalSpace,
                          SharePermissionCheckbox(
                            companyName: companyName,
                            isChecked: _shareReportWithCompany,
                            onChanged: (val) => setState(() => _shareReportWithCompany = val),
                          ),
                          16.verticalSpace,
                          ProblemSubmitButton(
                            isSubmitting: isSubmitting,
                            officePhone: officePhone,
                            onSubmit: () {
                              final text = _notesController.text.trim();
                              if (text.isEmpty) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(content: Text(context.getString('enter_description_error'))),
                                );
                                return;
                              }
                              final selectedTopicKey = (topics.isNotEmpty && _selectedTopicIndex < topics.length)
                                  ? (topics[_selectedTopicIndex].key ?? 'visit')
                                  : 'visit';

                              _bloc.add(
                                SubmitSupportReportEvent(
                                  topic: selectedTopicKey,
                                  text: text,
                                  shareWithCompany: _shareReportWithCompany,
                                  photoKeys: _uploadedPhotoKeys,
                                  idempotencyKey: UuidUtil.generateV4(),
                                ),
                              );
                            },
                          ),
                          8.verticalSpace,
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