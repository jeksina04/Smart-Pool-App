import 'dart:io';
import 'dart:math';
import 'package:ez_localization/ez_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:intl/intl.dart';

import '../../../../../domain/model/customer_model/service_request_model.dart';
import '../../../../../util/app_assets.dart';
import '../../../../../util/app_colors.dart';
import '../../../../../util/app_typography.dart';
import '../../request_service/bloc/request_service_bloc.dart';
import '../../request_service/bloc/request_service_event.dart';
import '../../request_service/widgets/service_type_bottom_sheet.dart';
import 'issue_photo_upload_section.dart';

class ReportIssueForm extends StatefulWidget {
  final ServiceRequestOptionsData? optionsData;

  const ReportIssueForm({super.key, this.optionsData});

  @override
  State<ReportIssueForm> createState() => _ReportIssueFormState();
}

class _ReportIssueFormState extends State<ReportIssueForm> {
  String? _selectedIssueType;
  final TextEditingController _notesController = TextEditingController();

  final List<File> _localPhotos = [];
  bool _isUploadingPhoto = false;

  @override
  void initState() {
    super.initState();
    //_selectedIssueType = _getDefaultIssueType();
  }


  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Safely initialize inherited widget dependencies (localizations)
    _selectedIssueType ??= _getDefaultIssueType();
  }

  @override
  void didUpdateWidget(covariant ReportIssueForm oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.optionsData != oldWidget.optionsData && widget.optionsData != null) {
      setState(() {
        _selectedIssueType = _getDefaultIssueType();
      });
    }
  }

  @override
  void dispose() {
    _notesController.dispose();
    super.dispose();
  }

  String _getDefaultIssueType() {
    if (widget.optionsData?.serviceTypes.isNotEmpty ?? false) {
      return widget.optionsData!.serviceTypes.first.label ??
          widget.optionsData!.serviceTypes.first.serviceType ??
          context.getString('equipment_issue_default');
    }
    return context.getString('equipment_issue_default');
  }

  String _generateUuidV4() {
    final Random random = Random.secure();
    final List<int> values = List<int>.generate(16, (_) => random.nextInt(256));
    values[6] = (values[6] & 0x0f) | 0x40;
    values[8] = (values[8] & 0x3f) | 0x80;
    final StringBuffer buffer = StringBuffer();
    for (int i = 0; i < 16; i++) {
      if (i == 4 || i == 6 || i == 8 || i == 10) buffer.write('-');
      buffer.write(values[i].toRadixString(16).padLeft(2, '0'));
    }
    return buffer.toString();
  }

  void _showIssueTypeSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        return ServiceTypeBottomSheet(
          options: widget.optionsData?.serviceTypes ?? [],
          selectedServiceType: _selectedIssueType!,
          serviceTypeNote: widget.optionsData?.serviceTypeNote,
          onServiceTypeSelected: (option) {
            Navigator.pop(ctx);
            setState(() {
              _selectedIssueType = option.label ?? option.serviceType ?? 'Equipment Issue';
            });
          },
        );
      },
    );
  }

  Future<void> _handlePhotoPicked(File photoFile, RequestServiceBloc bloc) async {
    setState(() {
      _isUploadingPhoto = true;
    });

    final bytes = await photoFile.readAsBytes();
    final clientUuid = _generateUuidV4();

    bloc.add(UploadPhotoEvent(
      imageBytes: bytes,
      clientUuid: clientUuid,
    ));

    setState(() {
      _localPhotos.add(photoFile);
      _isUploadingPhoto = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final bloc = context.read<RequestServiceBloc>();

    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildLabel(context, 'issue_type_label'),
          _buildDropdownField(context),
          16.verticalSpace,
          _buildLabel(context, 'describe_problem_label'),
          _buildNotesField(context),
          16.verticalSpace,
          _buildLabel(context, 'photos_label'),
          IssuePhotoUploadSection(
            selectedPhotos: _localPhotos,
            isUploading: _isUploadingPhoto,
            onPhotoPicked: (file) => _handlePhotoPicked(file, bloc),
            onRemovePhoto: (index) {
              setState(() {
                _localPhotos.removeAt(index);
                bloc.removePhotoKeyAt(index);
              });
            },
          ),
          16.verticalSpace,
          _buildTicketNotice(context),
          16.verticalSpace,
          _buildSubmitButton(context, bloc),
          8.verticalSpace,
        ],
      ),
    );
  }

  Widget _buildLabel(BuildContext context, String key) {
    return Padding(
      padding: EdgeInsets.only(bottom: 8.h),
      child: Text(context.getString(key), style: AppTypography.inputLabel),
    );
  }

  Widget _buildDropdownField(BuildContext context) {
    return GestureDetector(
      onTap: () => _showIssueTypeSheet(context),
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 14.h),
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(28.r),
          boxShadow: const [BoxShadow(color: AppColors.cardShadow, blurRadius: 8, offset: Offset(0, 2))],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              _selectedIssueType ?? _getDefaultIssueType(),
              style: AppTypography.inputText.copyWith(
                fontWeight: FontWeight.w600,
                color: AppColors.darkNavy,
              ),
            ),
            SvgPicture.asset(AppAssets.icChevronRight),
          ],
        ),
      ),
    );
  }

  Widget _buildNotesField(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(16.r),
        boxShadow: const [BoxShadow(color: AppColors.cardShadow, blurRadius: 8, offset: Offset(0, 2))],
      ),
      child: TextField(
        controller: _notesController,
        maxLines: 4,
        decoration: InputDecoration(
          hintText: context.getString('describe_problem_hint'),
          hintStyle: AppTypography.notesHint,
          border: InputBorder.none,
          isDense: true,
        ),
      ),
    );
  }

  Widget _buildTicketNotice(BuildContext context) {
    return Container(
      padding: EdgeInsets.fromLTRB(16.w, 8.h, 8.w, 8.h),
      decoration: BoxDecoration(
        color: AppColors.infoBannerBg,
        borderRadius: BorderRadius.circular(10.r),
      ),
      child: Row(
        children: [
          SvgPicture.asset(
            AppAssets.icDocument,
            colorFilter: const ColorFilter.mode(AppColors.infoBannerText, BlendMode.srcIn),
          ),
          8.horizontalSpace,
          Expanded(
            child: Text(
              context.getString('ticket_notice'),
              style: AppTypography.stripText,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSubmitButton(BuildContext context, RequestServiceBloc bloc) {
    return SizedBox(
      width: double.infinity,
      height: 56.h,
      child: ElevatedButton(
        onPressed: () {
          bloc.add(
            SubmitServiceRequestEvent(
              kind: 'issue',
              serviceType: _selectedIssueType!,
              preferredDate: null,
              notes: _notesController.text.trim(),
              photoKeys: bloc.uploadedPhotoKeys,
            ),
          );
        },
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primaryBlue,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28.r)),
          elevation: 0,
        ),
        child: Text(context.getString('submit_button'), style: AppTypography.signInButton),
      ),
    );
  }
}