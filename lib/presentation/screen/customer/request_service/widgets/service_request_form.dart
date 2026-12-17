import 'dart:io';
import 'package:ez_localization/ez_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl/intl.dart';

import '../../../../../domain/model/customer_model/service_request_model.dart';
import '../../../../../util/app_colors.dart';
import '../../../../../util/app_typography.dart';
import '../../../../../util/uuid_util.dart';
import '../../../../service/navigation.dart';
import '../bloc/request_service_bloc.dart';
import '../bloc/request_service_event.dart';
import 'photo_upload_section.dart';
import 'service_type_bottom_sheet.dart';

// Extracted Sub-Widgets
import 'service_type_dropdown_field.dart';
import 'service_date_picker_field.dart';
import 'service_notes_field.dart';
import 'service_booking_notice_card.dart';
import 'service_submit_button.dart';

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
    if (widget.optionsData != oldWidget.optionsData && widget.optionsData != null) {
      _selectedServiceType = _getDefaultLabel();
    }
  }

  String _getDefaultLabel() {
    final defaultKey = widget.optionsData?.defaultServiceType;
    if (defaultKey == null || widget.optionsData?.serviceTypes == null) {
      return context.getString('routine_clean_default');
    }

    final match = widget.optionsData!.serviceTypes.firstWhere(
          (opt) => opt.key == defaultKey || opt.serviceType == defaultKey,
      orElse: () => ServiceTypeOption(
        label: context.getString('routine_clean_default'),
        serviceType: context.getString('routine_clean_default'),
      ),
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
      setState(() => _selectedDate = picked);
    }
  }

  String _generateUuidV4() {
    final random = DateTime.now().microsecondsSinceEpoch.toString();
    return random;
  }

  Future<void> _handlePhotoPicked(File photoFile, RequestServiceBloc bloc) async {
    setState(() => _isUploadingPhoto = true);
    final bytes = await photoFile.readAsBytes();
    final clientUuid = UuidUtil.generateV4(); // Use correct UUID v4 generator

    bloc.add(UploadPhotoEvent(imageBytes: bytes, clientUuid: clientUuid));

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
          ServiceTypeDropdownField(
            selectedServiceType: _selectedServiceType,
            onTap: () => _showServiceTypeSheet(context),
          ),
          16.verticalSpace,
          _buildLabel(context, 'preferred_date_label'),
          ServiceDatePickerField(
            displayText: formattedDateText,
            isSelected: _selectedDate != null,
            onTap: () => _pickDate(context),
          ),
          16.verticalSpace,
          _buildLabel(context, 'notes_label'),
          ServiceNotesField(controller: _notesController),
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
          ServiceBookingNoticeCard(noticeText: widget.optionsData?.serviceTypeNote),
          16.verticalSpace,
          ServiceSubmitButton(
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
          ),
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
}