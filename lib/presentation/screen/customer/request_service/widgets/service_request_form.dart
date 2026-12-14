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
import '../../../../service/navigation.dart';
import '../bloc/request_service_bloc.dart';
import '../bloc/request_service_event.dart';
import 'photo_upload_section.dart';
import 'service_type_bottom_sheet.dart';

class ServiceRequestForm extends StatefulWidget {
  final ServiceRequestOptionsData? optionsData;

  const ServiceRequestForm({super.key, this.optionsData});

  @override
  State<ServiceRequestForm> createState() => _ServiceRequestFormState();
}

class _ServiceRequestFormState extends State<ServiceRequestForm> {
  late String _selectedServiceType;
  DateTime? _selectedDate;
  final TextEditingController _notesController = TextEditingController();

  final List<File> _localPhotos = [];
  bool _isUploadingPhoto = false;

  bool _isInitialized = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    if (!_isInitialized) {
      _selectedServiceType = _getDefaultLabel();
      _isInitialized = true;
    }
  }

  @override
  void didUpdateWidget(covariant ServiceRequestForm oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (widget.optionsData != oldWidget.optionsData &&
        widget.optionsData != null) {
      _selectedServiceType = _getDefaultLabel();
    }
  }

  /// Helper to resolve default label from API defaultServiceType key
  String _getDefaultLabel() {
    final defaultKey = widget.optionsData?.defaultServiceType;
    if (defaultKey == null || widget.optionsData?.serviceTypes == null) {
      return context.getString('routine_clean_default');
    }

    final match = widget.optionsData!.serviceTypes.firstWhere(
          (opt) => opt.key == defaultKey || opt.serviceType == defaultKey,
      orElse: () => ServiceTypeOption(label: context.getString('routine_clean_default'), serviceType: context.getString('routine_clean_default')),
    );

    return match.label ?? match.serviceType ?? context.getString('routine_clean_default');
  }

  @override
  void dispose() {
    _notesController.dispose();
    super.dispose();
  }

  void _showServiceTypeSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        return ServiceTypeBottomSheet(
          options: widget.optionsData?.serviceTypes ?? [],
          selectedServiceType: _selectedServiceType,
          serviceTypeNote: widget.optionsData?.serviceTypeNote,
          onServiceTypeSelected: (option) {
            Navigator.pop(ctx);
            if (option.quotedFirst) {
              Navigator.pushNamed(context, Routes.greenPoolRecovery, arguments: {
                'addOnId': option.addOnId,
              });
              return;
            }

            setState(() {
              _selectedServiceType = option.label ?? option.serviceType ?? context.getString('routine_clean_default');
            });
          },
        );
      },
    );
  }

  Future<void> _pickDate(BuildContext context) async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate ?? now.add(const Duration(days: 1)),
      firstDate: now,
      lastDate: now.add(const Duration(days: 90)),
    );
    if (picked != null) {
      setState(() {
        _selectedDate = picked;
      });
    }
  }

  String _generateUuidV4() {
    final Random random = Random.secure();
    final List<int> values = List<int>.generate(16, (_) => random.nextInt(256));

    values[6] = (values[6] & 0x0f) | 0x40; // Version 4
    values[8] = (values[8] & 0x3f) | 0x80; // Variant RFC 4122

    final StringBuffer buffer = StringBuffer();
    for (int i = 0; i < 16; i++) {
      if (i == 4 || i == 6 || i == 8 || i == 10) {
        buffer.write('-');
      }
      buffer.write(values[i].toRadixString(16).padLeft(2, '0'));
    }
    return buffer.toString();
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
    final formattedDateText = _selectedDate != null
        ? DateFormat('EEE, d MMM yyyy').format(_selectedDate!)
        : context.getString('select_date_hint');

    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildLabel(context, 'service_type_label'),
          _buildDropdownField(context),
          16.verticalSpace,
          _buildLabel(context, 'preferred_date_label'),
          _buildDatePickerField(context, formattedDateText),
          16.verticalSpace,
          _buildLabel(context, 'notes_label'),
          _buildNotesField(context),
          16.verticalSpace,
          _buildLabel(context, 'photos_optional_label'),
          PhotoUploadSection(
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
          _buildBookingNotice(context),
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
      onTap: () => _showServiceTypeSheet(context),
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 14.h),
        decoration: _inputDecoration(),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              _selectedServiceType,
              style: AppTypography.inputText.copyWith(
                fontWeight: FontWeight.w600,
                color: AppColors.darkNavy,
              ),
            ),
            Icon(Icons.chevron_right, color: AppColors.textGrey, size: 20.sp),
          ],
        ),
      ),
    );
  }

  Widget _buildDatePickerField(BuildContext context, String displayText) {
    return GestureDetector(
      onTap: () => _pickDate(context),
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
        decoration: _inputDecoration(),
        child: Row(
          children: [
            Icon(Icons.calendar_today_outlined, color: AppColors.textGrey, size: 18.sp),
            12.horizontalSpace,
            Text(
              displayText,
              style: _selectedDate != null
                  ? AppTypography.inputText.copyWith(fontWeight: FontWeight.w600)
                  : AppTypography.inputHint.copyWith(color: AppColors.darkNavy),
            ),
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
        boxShadow: [BoxShadow(color: AppColors.cardShadow, blurRadius: 8, offset: Offset(0, 2))],
      ),
      child: TextField(
        controller: _notesController,
        maxLines: 4,
        decoration: InputDecoration(
          hintText: context.getString('notes_hint'),
          hintStyle: AppTypography.notesHint,
          border: InputBorder.none,
          isDense: true,
        ),
      ),
    );
  }

  Widget _buildBookingNotice(BuildContext context) {
    return Container(
      padding: EdgeInsets.fromLTRB(16.w, 8.h, 8.w, 8.h),
      decoration: BoxDecoration(
        color: AppColors.infoBannerBg,
        borderRadius: BorderRadius.circular(10.r),
      ),
      child: Row(
        children: [
          SvgPicture.asset(
            AppAssets.icBell,
            colorFilter: const ColorFilter.mode(AppColors.infoBannerText, BlendMode.srcIn),
          ),
          8.horizontalSpace,
          Expanded(
            child: Text(
              widget.optionsData?.serviceTypeNote ?? context.getString('booking_notice'),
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
          if (_selectedDate == null) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(context.getString('select_preferred_date_error'))),
            );
            return;
          }

          final dateStr = DateFormat('yyyy-MM-dd').format(_selectedDate!);
          bloc.add(
            SubmitServiceRequestEvent(
              serviceType: _selectedServiceType,
              preferredDate: dateStr,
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
        child: Text(context.getString('send_request_button'), style: AppTypography.signInButton),
      ),
    );
  }

  BoxDecoration _inputDecoration() {
    return BoxDecoration(
      color: AppColors.white,
      borderRadius: BorderRadius.circular(28.r),
      boxShadow: [BoxShadow(color: AppColors.cardShadow, blurRadius: 8, offset: Offset(0, 2))],
    );
  }
}