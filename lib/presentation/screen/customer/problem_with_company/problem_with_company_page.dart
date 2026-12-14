import 'dart:io';
import 'dart:math';
import 'package:ez_localization/ez_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get_it/get_it.dart';

import '../../../../domain/model/customer_model/support_report_model.dart';
import '../../../../util/app_assets.dart';
import '../../../../util/app_colors.dart';
import '../../../../util/app_typography.dart';
import '../../../../util/uuid_util.dart';
import '../../login/bloc/login_state.dart';
import 'bloc/problem_with_company_bloc.dart';
import 'bloc/problem_with_company_event.dart';
import 'bloc/problem_with_company_state.dart';
import 'widgets/problem_photo_picker.dart';
import 'widgets/support_notice_card.dart';
import 'widgets/what_is_it_about_section.dart';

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
    _bloc = GetIt.I.get<ProblemWithCompanyBloc>()
      ..add(FetchSupportReportOptionsEvent());
  }

  @override
  void dispose() {
    _notesController.dispose();
    _bloc.close();
    super.dispose();
  }

  /*Future<void> _handlePhotoPicked(File photoFile) async {
    setState(() {
      _isUploadingPhoto = true;
    });

    try {
      final bytes = await photoFile.readAsBytes();
      final clientUuid = _generateUuidV4();

      final interactor = GetIt.I.get<Interactor>();
      final uploadRes = await interactor.getPhotoUploadUrl.invoke(clientUuid: clientUuid);

      final uploadData = uploadRes.dataOrNull?.data;
      final uploadUrl = uploadData?.uploadUrl;
      final storageKey = uploadData?.storageKey;

      if (uploadUrl != null && storageKey != null) {
        await interactor.uploadPhotoBytes.invoke(uploadUrl: uploadUrl, bytes: bytes);
        setState(() {
          _localPhotoFiles.add(photoFile);
          _uploadedPhotoKeys.add(storageKey);
        });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(context.getString('image_upload_failed'))),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isUploadingPhoto = false;
        });
      }
    }
  }*/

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
            /*listener: (context, state) {
              if (state is SupportReportSubmittedState) {
                final msg = state.response.data?.message ??
                    'Sent to Smart Pool support. We read every report and reply within one working day.';
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(msg),
                    backgroundColor: AppColors.primaryBlue,
                  ),
                );
                Navigator.pop(context);
              } else if (state is ErrorState) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(state.message),
                    backgroundColor: AppColors.notificationAlertText,
                  ),
                );
              }
            },*/
            listener: (context, state) {
              if (state is SupportReportOptionsLoadedState) {
                _optionsData = state.response.data;
              } else if (state is SupportPhotoUploadingState) {
                setState(() {
                  _isUploadingPhoto = true;
                });
              } else if (state is SupportPhotoUploadedState) {
                setState(() {
                  _isUploadingPhoto = false;
                  _localPhotoFiles.add(state.photoFile);
                  _uploadedPhotoKeys.add(state.storageKey);
                });
              } else if (state is SupportPhotoUploadFailedState) {
                setState(() {
                  _isUploadingPhoto = false;
                });

                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(context.getString('image_upload_failed')),
                  ),
                );
              } else if (state is SupportReportSubmittedState) {
                final msg = state.response.data?.message ??
                    'Sent to Smart Pool support. We read every report and reply within one working day.';

                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(msg),
                    backgroundColor: AppColors.primaryBlue,
                  ),
                );

                Navigator.pop(context);
              } else if (state is SupportReportErrorState) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(state.message),
                    backgroundColor: AppColors.notificationAlertText,
                  ),
                );
              }
            },

            /*builder: (context, state) {
              SupportReportOptionsData? optionsData;
              if (state is SuccessState<SupportReportOptionsResModel>) {
                optionsData = state.loginResponse.data;
              }

              final companyName = optionsData?.companyName ?? widget.companyName;
              final officePhone = optionsData?.officePhone;
              final topics = optionsData?.topics ?? [
                SupportTopicModel(key: 'visit', label: 'A visit'),
                SupportTopicModel(key: 'billing', label: 'Billing'),
                SupportTopicModel(key: 'technician', label: 'A technician'),
                SupportTopicModel(key: 'other', label: 'Something else'),
              ];

              final isSubmitting = state is LoadingState && !_isUploadingPhoto;
              */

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
                  /// Header
                  Padding(
                    padding: EdgeInsets.fromLTRB(20.w, 16.h, 20.w, 0),
                    child: SizedBox(
                      height: 40.h,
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
                            context.getString('report_problem_title'),
                            style: AppTypography.sectionHeader,
                          ),
                        ],
                      ),
                    ),
                  ),
                  8.verticalSpace,

                  /// Content Body
                  Expanded(
                    child: SingleChildScrollView(
                      physics: const BouncingScrollPhysics(),
                      padding: EdgeInsets.symmetric(horizontal: 20.w),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          10.verticalSpace,

                          /// Top Support Notice
                          SupportNoticeCard(companyName: companyName),
                          16.verticalSpace,

                          /// Category Selector
                          Text(
                            context.getString('what_is_it_about'),
                            style: AppTypography.inputLabel,
                          ),
                          8.verticalSpace,
                          WhatIsItAboutSection(
                            selectedIndex: _selectedTopicIndex,
                            topics: topics,
                            onTopicSelected: (index) {
                              setState(() {
                                _selectedTopicIndex = index;
                              });
                            },
                          ),
                          16.verticalSpace,

                          /// Problem Description
                          Text(
                            context.getString('what_happened'),
                            style: AppTypography.inputLabel,
                          ),
                          8.verticalSpace,
                          Container(
                            padding: EdgeInsets.fromLTRB(16.w, 16.h, 16.w, 16.h),
                            decoration: BoxDecoration(
                              color: AppColors.white,
                              borderRadius: BorderRadius.circular(16.r),
                              boxShadow: const [
                                BoxShadow(
                                  color: AppColors.cardShadow,
                                  blurRadius: 8,
                                  offset: Offset(0, 2),
                                ),
                              ],
                            ),
                            child: TextField(
                              controller: _notesController,
                              maxLines: 3,
                              style: AppTypography.inputText,
                              decoration: InputDecoration(
                                border: InputBorder.none,
                                hintText: context.getString('what_happened_hint'),
                                hintStyle: AppTypography.notesHint,
                                isDense: true,
                              ),
                            ),
                          ),
                          16.verticalSpace,

                          /// Photos Attachment
                          Text(
                            context.getString('photos_optional'),
                            style: AppTypography.inputLabel,
                          ),
                          8.verticalSpace,
                          ProblemPhotoPicker(
                            selectedPhotos: _localPhotoFiles,
                            isUploading: _isUploadingPhoto,
                            onPhotoPicked: _handlePhotoPicked,
                            onRemovePhoto: (index) {
                              setState(() {
                                _localPhotoFiles.removeAt(index);
                                if (index < _uploadedPhotoKeys.length) {
                                  _uploadedPhotoKeys.removeAt(index);
                                }
                              });
                            },
                          ),
                          16.verticalSpace,

                          /// Share Permission Checkbox
                          GestureDetector(
                            onTap: () {
                              setState(() {
                                _shareReportWithCompany = !_shareReportWithCompany;
                              });
                            },
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.center,
                              children: [
                                SizedBox(
                                  width: 22.w,
                                  height: 22.w,
                                  child: Checkbox(
                                    value: _shareReportWithCompany,
                                    onChanged: (value) {
                                      setState(() {
                                        _shareReportWithCompany = value ?? false;
                                      });
                                    },
                                    activeColor: AppColors.primaryBlue,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(6.r),
                                    ),
                                    side: BorderSide(
                                      color: AppColors.timerButtonText,
                                      width: 2.w,
                                    ),
                                  ),
                                ),
                                8.horizontalSpace,
                                Expanded(
                                  child: Padding(
                                    padding: EdgeInsets.only(top: 2.h),
                                    child: Text(
                                      context.getString(
                                        'share_report_with_company',
                                        {'company': companyName},
                                      ),
                                      style: AppTypography.infoLabel,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          16.verticalSpace,

                          /// Send Button
                          SizedBox(
                            width: double.infinity,
                            height: 56.h,
                            child: ElevatedButton(
                              onPressed: isSubmitting
                                  ? null
                                  : () {
                                final text = _notesController.text.trim();
                                if (text.isEmpty) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Text(context.getString('enter_description_error')),
                                    ),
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
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppColors.primaryBlue,
                                elevation: 0,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(28.r),
                                ),
                              ),
                              child: isSubmitting
                                  ? const CircularProgressIndicator(color: AppColors.white)
                                  : Text(
                                context.getString('send'),
                                style: AppTypography.signInButton,
                              ),
                            ),
                          ),
                          8.verticalSpace,

                          /// Urgent Notice Footer
                          if (officePhone != null && officePhone.isNotEmpty) ...[
                            Center(
                              child: Text(
                                context.getString(
                                  'urgent_safety_notice',
                                  {'phone': officePhone},
                                ),
                                textAlign: TextAlign.center,
                                style: AppTypography.dividerText,
                              ),
                            ),
                            8.verticalSpace,
                          ],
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