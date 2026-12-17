import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_skeleton/data/api/api_caller.dart';
import 'package:flutter_skeleton/data/api/api_service.dart';
import 'package:flutter_skeleton/data/storage/storage.dart';
import 'package:flutter_skeleton/domain/interactor/technician_pool_equipment_interactor.dart';
import 'package:flutter_skeleton/domain/model/technician_pool_equipment_model.dart';
import 'package:flutter_skeleton/domain/repo/technician_routes_repo.dart';
import 'package:flutter_skeleton/presentation/screen/technician/dashboard/data_source/technician_routes_data_source_impl.dart';
import 'package:flutter_skeleton/presentation/screen/technician/today_route/services/equipment_check_sync_service.dart';
import 'package:flutter_skeleton/presentation/service/toast.dart';
import 'package:flutter_skeleton/util/app_assets.dart';
import 'package:flutter_skeleton/util/app_colors.dart';
import 'package:flutter_skeleton/util/app_typography.dart';
import 'package:get_it/get_it.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';

import 'widgets/equipment_type_picker_bottom_sheet.dart';

/// Screen: "T · Add equipment"
/// Form allowing technicians to add pool equipment with type, manufacturer, model,
/// serial number, installed date, warranty expires, photo upload, info banner, and save button.
class TechAddEquipmentScreen extends StatefulWidget {
  final String? poolId;
  final List<EquipmentTypeOptionModel>? equipmentTypes;

  const TechAddEquipmentScreen({
    super.key,
    this.poolId,
    this.equipmentTypes,
  });

  @override
  State<TechAddEquipmentScreen> createState() => _TechAddEquipmentScreenState();
}

class _TechAddEquipmentScreenState extends State<TechAddEquipmentScreen> {
  final TextEditingController _manufacturerController = TextEditingController();
  final TextEditingController _modelController = TextEditingController();
  final TextEditingController _serialController = TextEditingController();
  final TextEditingController _installedController = TextEditingController();
  final TextEditingController _warrantyController = TextEditingController();

  final ImagePicker _imagePicker = ImagePicker();

  EquipmentTypeOptionModel? _selectedEquipmentType;
  List<EquipmentTypeOptionModel> _equipmentTypes = const [];
  bool _hasLoadedEquipmentTypes = false;
  Future<EquipmentTypeLoadResult>? _pendingTypesLoad;

  DateTime? _installedDate;
  DateTime? _warrantyExpiresDate;

  String? _photoPath;
  String? _photoClientUuid;
  String? _photoUploadIdempotencyKey;
  String? _uploadedStorageKey;
  String? _uploadedForPhotoPath;

  bool _isSaving = false;
  String? _pendingIdempotencyKey;
  String? _lastSubmitSignature;

  String? _equipmentTypeError;
  String? _manufacturerError;
  String? _modelError;
  String? _serialError;
  String? _installedError;
  String? _warrantyError;
  String? _photoError;

  @override
  void initState() {
    super.initState();
    final initialTypes = (widget.equipmentTypes ?? const [])
        .where((e) => e.displayLabel.isNotEmpty)
        .toList();
    if (initialTypes.isNotEmpty) {
      _equipmentTypes = initialTypes;
      _hasLoadedEquipmentTypes = true;
      if (GetIt.I.isRegistered<StorageService>()) {
        GetIt.I.get<StorageService>().equipmentTypes = initialTypes;
      }
    } else {
      if (GetIt.I.isRegistered<StorageService>()) {
        final cached = GetIt.I.get<StorageService>().equipmentTypes;
        if (cached.isNotEmpty) {
          _equipmentTypes = cached;
        }
      }
      final poolId = _resolvePoolId();
      if (poolId != null && poolId.isNotEmpty) {
        _pendingTypesLoad = _fetchEquipmentTypes();
      }
    }
  }

  String? _resolvePoolId() {
    final direct = widget.poolId?.trim();
    if (direct != null && direct.isNotEmpty) return direct;
    try {
      if (GetIt.I.isRegistered<StorageService>()) {
        return GetIt.I
            .get<StorageService>()
            .todayRoutes
            ?.data
            ?.resolveLinkIds()
            .poolId;
      }
    } catch (_) {}
    return null;
  }

  Future<EquipmentTypeLoadResult> _fetchEquipmentTypes() async {
    final poolId = _resolvePoolId();
    if (poolId == null || poolId.isEmpty) {
      if (mounted) {
        setState(() => _pendingTypesLoad = null);
      }
      return EquipmentTypeLoadResult(
        equipmentTypes: _equipmentTypes,
        errorMessage: 'Pool ID unavailable.',
      );
    }

    try {
      final res = GetIt.I.isRegistered<GetTechnicianPoolEquipment>()
          ? await GetIt.I.get<GetTechnicianPoolEquipment>()(poolId)
          : await TechnicianRoutesRepo(TechnicianRoutesDataSourceImpl())
              .getPoolEquipment(poolId);

      final types = (res.data?.equipmentTypes ?? const [])
          .where((e) => e.displayLabel.isNotEmpty)
          .toList();

      if (types.isNotEmpty && GetIt.I.isRegistered<StorageService>()) {
        GetIt.I.get<StorageService>().equipmentTypes = types;
      }

      if (mounted) {
        setState(() {
          if (types.isNotEmpty) {
            _equipmentTypes = types;
          }
          _hasLoadedEquipmentTypes = true;
          _pendingTypesLoad = null;
        });
      }
      return EquipmentTypeLoadResult(
        equipmentTypes: types.isNotEmpty ? types : _equipmentTypes,
      );
    } catch (e) {
      if (mounted) {
        setState(() => _pendingTypesLoad = null);
      }
      return EquipmentTypeLoadResult(
        equipmentTypes: _equipmentTypes,
        errorMessage: _extractErrorMessage(
          e,
          fallback: 'Unable to load equipment types.',
        ),
      );
    }
  }

  String _extractErrorMessage(Object error, {required String fallback}) {
    if (error is ApiException && error.message.trim().isNotEmpty) {
      return error.message.trim();
    }
    if (error is HttpException && error.message.trim().isNotEmpty) {
      return error.message.trim();
    }
    if (error is SocketException) return 'Internet not connected';
    return fallback;
  }

  void _showToast(String message, {required bool isError}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    if (GetIt.I.isRegistered<ToastService>()) {
      final toast = GetIt.I.get<ToastService>();
      if (isError) {
        toast.errorToast(context, message);
      } else {
        toast.successToast(context, message);
      }
      return;
    }
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor:
            isError ? const Color(0xFFDD5A5A) : const Color(0xFF87CC6C),
        behavior: SnackBarBehavior.floating,
        content: Text(message),
      ),
    );
  }

  void _setPhotoPath(String? newPath) {
    setState(() {
      _photoPath = newPath;
      _photoError = null;
      if (newPath == null || newPath != _uploadedForPhotoPath) {
        _uploadedStorageKey = null;
        _uploadedForPhotoPath = null;
        _photoClientUuid =
            newPath != null ? ApiService.generateUuidV4() : null;
        _photoUploadIdempotencyKey =
            newPath != null ? ApiService.generateUuidV4() : null;
      }
    });
  }

  Future<void> _pickDataPlatePhoto() async {
    if (_isSaving) return;
    try {
      final XFile? photo = await _imagePicker.pickImage(
        source: ImageSource.camera,
        imageQuality: 85,
        maxWidth: 1920,
        maxHeight: 1080,
      );
      if (photo != null && mounted) {
        _setPhotoPath(photo.path);
      }
    } on PlatformException catch (e) {
      if (!mounted) return;
      if (e.code == 'no_available_camera') {
        try {
          final XFile? galleryPhoto = await _imagePicker.pickImage(
            source: ImageSource.gallery,
            imageQuality: 85,
            maxWidth: 1920,
            maxHeight: 1080,
          );
          if (galleryPhoto != null && mounted) {
            _setPhotoPath(galleryPhoto.path);
          }
          return;
        } catch (_) {}
      }
      _showToast('Unable to access camera.', isError: true);
    } catch (_) {
      _showToast('Unable to select photo.', isError: true);
    }
  }

  void _assignFieldError(ApiException e) {
    final msg = _extractErrorMessage(
      e,
      fallback: 'Unable to save equipment.',
    );
    final rawField = e.details?['field']?.toString().trim().toLowerCase() ?? '';
    final codeUpper = (e.code ?? '').trim().toUpperCase();

    if (rawField == 'equipmenttype' ||
        rawField == 'equipment_type' ||
        rawField == 'type') {
      setState(() => _equipmentTypeError = msg);
    } else if (rawField == 'manufacturer' || rawField == 'brand') {
      setState(() => _manufacturerError = msg);
    } else if (rawField == 'model') {
      setState(() => _modelError = msg);
    } else if (rawField == 'serialnumber' ||
        rawField == 'serial_number' ||
        rawField == 'serial') {
      setState(() => _serialError = msg);
    } else if (rawField == 'installeddate' || rawField == 'installed_date') {
      setState(() => _installedError = msg);
    } else if (rawField == 'warrantyexpiresdate' ||
        rawField == 'warranty_expires_date' ||
        rawField == 'warrantyexpirydate' ||
        rawField == 'warranty_expiry_date') {
      setState(() => _warrantyError = msg);
    } else if (rawField == 'dataplatephotokey' ||
        rawField == 'data_plate_photo_key' ||
        rawField == 'photokey' ||
        rawField == 'photo' ||
        codeUpper == 'INVALID_UPLOAD') {
      _uploadedStorageKey = null;
      _uploadedForPhotoPath = null;
      setState(() => _photoError = msg);
    }
    _showToast(msg, isError: true);
  }

  Future<void> _onSaveEquipmentPressed() async {
    if (_isSaving) return;
    FocusScope.of(context).unfocus();

    final poolId = _resolvePoolId();
    if (poolId == null || poolId.isEmpty) {
      _showToast('Pool ID unavailable for this stop.', isError: true);
      return;
    }

    final typeKey = (_selectedEquipmentType?.key?.trim().isNotEmpty == true)
        ? _selectedEquipmentType!.key!.trim()
        : (_selectedEquipmentType?.displayLabel ?? '');

    if (typeKey.isEmpty) {
      setState(() {
        _equipmentTypeError = 'Please select an equipment type.';
      });
      _showToast('Please select an equipment type.', isError: true);
      return;
    }

    final manufacturer = _manufacturerController.text.trim();
    final model = _modelController.text.trim();
    final serialNumber = _serialController.text.trim();
    final installedDate = _installedDate != null
        ? DateFormat('yyyy-MM-dd').format(_installedDate!)
        : null;
    final warrantyExpiresDate = _warrantyExpiresDate != null
        ? DateFormat('yyyy-MM-dd').format(_warrantyExpiresDate!)
        : null;

    final signature =
        '$poolId|$typeKey|$manufacturer|$model|$serialNumber|${installedDate ?? ""}|${warrantyExpiresDate ?? ""}|${_photoPath ?? ""}';
    if (_lastSubmitSignature != signature || _pendingIdempotencyKey == null) {
      _lastSubmitSignature = signature;
      _pendingIdempotencyKey = ApiService.generateUuidV4();
    }
    final keyUuid = _pendingIdempotencyKey!;

    setState(() {
      _isSaving = true;
      _equipmentTypeError = null;
      _manufacturerError = null;
      _modelError = null;
      _serialError = null;
      _installedError = null;
      _warrantyError = null;
      _photoError = null;
    });

    try {
      String? dataPlatePhotoKey;
      final selectedPhoto = _photoPath;
      if (selectedPhoto != null && selectedPhoto.isNotEmpty) {
        if (_uploadedStorageKey != null &&
            _uploadedForPhotoPath == selectedPhoto) {
          dataPlatePhotoKey = _uploadedStorageKey;
        } else {
          _photoClientUuid ??= ApiService.generateUuidV4();
          _photoUploadIdempotencyKey ??= ApiService.generateUuidV4();
          dataPlatePhotoKey =
              await EquipmentCheckSyncService.instance.uploadEquipmentPhoto(
            photoPath: selectedPhoto,
            clientUuid: _photoClientUuid!,
            uploadIdempotencyKey: _photoUploadIdempotencyKey,
          );
          _uploadedStorageKey = dataPlatePhotoKey;
          _uploadedForPhotoPath = selectedPhoto;
        }
      }

      final res = GetIt.I.isRegistered<AddTechnicianPoolEquipment>()
          ? await GetIt.I.get<AddTechnicianPoolEquipment>()(
              poolId: poolId,
              equipmentType: typeKey,
              manufacturer: manufacturer.isEmpty ? null : manufacturer,
              model: model.isEmpty ? null : model,
              serialNumber: serialNumber.isEmpty ? null : serialNumber,
              installedDate: installedDate,
              warrantyExpiresDate: warrantyExpiresDate,
              dataPlatePhotoKey: dataPlatePhotoKey,
              idempotencyKey: keyUuid,
            )
          : await TechnicianRoutesRepo(TechnicianRoutesDataSourceImpl())
              .addPoolEquipment(
              poolId: poolId,
              equipmentType: typeKey,
              manufacturer: manufacturer.isEmpty ? null : manufacturer,
              model: model.isEmpty ? null : model,
              serialNumber: serialNumber.isEmpty ? null : serialNumber,
              installedDate: installedDate,
              warrantyExpiresDate: warrantyExpiresDate,
              dataPlatePhotoKey: dataPlatePhotoKey,
              idempotencyKey: keyUuid,
            );

      if (!mounted) return;

      if (res.success == false || res.equipment == null) {
        final msg = res.message?.trim().isNotEmpty == true
            ? res.message!.trim()
            : 'Unable to save equipment.';
        setState(() => _isSaving = false);
        _showToast(msg, isError: true);
        return;
      }

      _pendingIdempotencyKey = null;
      _lastSubmitSignature = null;
      setState(() => _isSaving = false);

      final successMessage = res.message?.trim().isNotEmpty == true
          ? res.message!.trim()
          : 'Equipment saved.';
      _showToast(successMessage, isError: false);
      Navigator.of(context).pop(res.equipment);
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() => _isSaving = false);
      _assignFieldError(e);
    } catch (e) {
      if (!mounted) return;
      setState(() => _isSaving = false);
      _showToast(
        _extractErrorMessage(e, fallback: 'Unable to save equipment.'),
        isError: true,
      );
    }
  }

  Widget _buildFieldErrorText(String? error) {
    final trimmed = error?.trim();
    if (trimmed == null || trimmed.isEmpty) {
      return const SizedBox.shrink();
    }
    return Padding(
      padding: EdgeInsets.only(top: 6.h, left: 6.w),
      child: Text(
        trimmed,
        style: TextStyle(
          fontFamily: AppTypography.poppinsFont,
          fontSize: 12.sp,
          fontWeight: FontWeight.w500,
          color: const Color(0xFFD93025),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _manufacturerController.dispose();
    _modelController.dispose();
    _serialController.dispose();
    _installedController.dispose();
    _warrantyController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7FAFC),
      body: SafeArea(
        child: Column(
          children: [
            // Header Bar with circular back button and "Add equipment" title
            _buildHeaderBar(),

            Expanded(
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                keyboardDismissBehavior:
                    ScrollViewKeyboardDismissBehavior.onDrag,
                padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 8.h),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // 1. Equipment type
                    _buildFieldLabel('Equipment type'),
                    8.verticalSpace,
                    _buildDropdownOrPickerField(
                      hint: _selectedEquipmentType?.displayLabel ?? '',
                      onTap: _openEquipmentTypePicker,
                      hasChevron: true,
                      hasError: _equipmentTypeError != null,
                    ),
                    _buildFieldErrorText(_equipmentTypeError),
                    18.verticalSpace,

                    // 2. Manufacturer
                    _buildFieldLabel('Manufacturer'),
                    8.verticalSpace,
                    _buildTextInputField(
                      controller: _manufacturerController,
                      hintText: 'Pentair, Hayward, Jandy...',
                      hasError: _manufacturerError != null,
                      onChanged: (_) {
                        if (_manufacturerError != null) {
                          setState(() => _manufacturerError = null);
                        }
                      },
                    ),
                    _buildFieldErrorText(_manufacturerError),
                    18.verticalSpace,

                    // 3. Model
                    _buildFieldLabel('Model'),
                    8.verticalSpace,
                    _buildTextInputField(
                      controller: _modelController,
                      hintText: 'As printed on the label',
                      hasError: _modelError != null,
                      onChanged: (_) {
                        if (_modelError != null) {
                          setState(() => _modelError = null);
                        }
                      },
                    ),
                    _buildFieldErrorText(_modelError),
                    18.verticalSpace,

                    // 4. Serial number
                    _buildFieldLabel('Serial number'),
                    8.verticalSpace,
                    _buildIconInputField(
                      controller: _serialController,
                      hintText: 'Scan or type',
                      prefixIcon: Icons.camera_alt_outlined,
                      hasError: _serialError != null,
                      onChanged: (_) {
                        if (_serialError != null) {
                          setState(() => _serialError = null);
                        }
                      },
                    ),
                    _buildFieldErrorText(_serialError),
                    18.verticalSpace,

                    // 5. Installed
                    _buildFieldLabel('Installed'),
                    8.verticalSpace,
                    _buildDatePickerField(
                      controller: _installedController,
                      hintText: 'Approximate is fine',
                      selectedDate: _installedDate,
                      allowFutureDates: false,
                      hasError: _installedError != null,
                      onDateSelected: (date) {
                        setState(() {
                          _installedDate = date;
                          _installedError = null;
                          _installedController.text = date != null
                              ? '${date.day} ${_monthName(date.month)} ${date.year}'
                              : '';
                        });
                      },
                    ),
                    _buildFieldErrorText(_installedError),
                    18.verticalSpace,

                    // 6. Warranty expires
                    _buildFieldLabel('Warranty expires'),
                    8.verticalSpace,
                    _buildDatePickerField(
                      controller: _warrantyController,
                      hintText: 'If known',
                      selectedDate: _warrantyExpiresDate,
                      hasError: _warrantyError != null,
                      onDateSelected: (date) {
                        setState(() {
                          _warrantyExpiresDate = date;
                          _warrantyError = null;
                          _warrantyController.text = date != null
                              ? '${date.day} ${_monthName(date.month)} ${date.year}'
                              : '';
                        });
                      },
                    ),
                    _buildFieldErrorText(_warrantyError),
                    20.verticalSpace,

                    // 7. Photo of the data plate
                    _buildFieldLabel('Photo of the data plate'),
                    10.verticalSpace,
                    _buildPhotoUploadBox(),
                    _buildFieldErrorText(_photoError),
                    18.verticalSpace,

                    // 8. Info Banner
                    _buildInfoBanner(),
                    24.verticalSpace,

                    // 9. Save equipment Button
                    _buildSaveButton(),
                    24.verticalSpace,
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeaderBar() {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 10.h),
      child: Stack(
        alignment: Alignment.center,
        children: [
          Align(
            alignment: Alignment.centerLeft,
            child: InkWell(
              onTap: () {
                if (!_isSaving) Navigator.of(context).maybePop();
              },
              borderRadius: BorderRadius.circular(20.r),
              child: Container(
                width: 40.w,
                height: 40.w,
                decoration: const BoxDecoration(
                  color: AppColors.white,
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: Color(0x0C102A50),
                      blurRadius: 8,
                      offset: Offset(0, 2),
                    ),
                  ],
                ),
                child: Center(
                  child: Icon(
                    Icons.arrow_back_ios_new_rounded,
                    size: 18.w,
                    color: AppColors.darkNavy,
                  ),
                ),
              ),
            ),
          ),
          Text(
            'Add equipment',
            style: TextStyle(
              fontFamily: AppTypography.poppinsFont,
              fontSize: 17.5.sp,
              fontWeight: FontWeight.w700,
              color: AppColors.darkNavy,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFieldLabel(String label) {
    return Text(
      label,
      style: TextStyle(
        fontFamily: AppTypography.poppinsFont,
        fontSize: 14.5.sp,
        fontWeight: FontWeight.w700,
        color: AppColors.darkNavy,
      ),
    );
  }

  Widget _buildDropdownOrPickerField({
    required String hint,
    required VoidCallback onTap,
    bool hasChevron = false,
    bool hasError = false,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(24.r),
      child: Container(
        width: double.infinity,
        height: 52.h,
        padding: EdgeInsets.symmetric(horizontal: 20.w),
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(26.r),
          border: hasError
              ? Border.all(color: const Color(0xFFD93025), width: 1.2)
              : null,
          boxShadow: const [
            BoxShadow(
              color: Color(0x06102A50),
              blurRadius: 8,
              offset: Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Text(
                hint.isEmpty ? 'Select equipment type' : hint,
                style: TextStyle(
                  fontFamily: AppTypography.poppinsFont,
                  fontSize: 14.sp,
                  color: hint.isEmpty
                      ? const Color(0xFF9AA5B5)
                      : AppColors.darkNavy,
                  fontWeight:
                      hint.isEmpty ? FontWeight.w400 : FontWeight.w600,
                ),
              ),
            ),
            if (hasChevron)
              Icon(
                Icons.chevron_right_rounded,
                size: 22.w,
                color: const Color(0xFF9AA5B5),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildTextInputField({
    required TextEditingController controller,
    required String hintText,
    bool hasError = false,
    ValueChanged<String>? onChanged,
  }) {
    return Container(
      width: double.infinity,
      height: 52.h,
      padding: EdgeInsets.symmetric(horizontal: 20.w),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(26.r),
        border: hasError
            ? Border.all(color: const Color(0xFFD93025), width: 1.2)
            : null,
        boxShadow: const [
          BoxShadow(
            color: Color(0x06102A50),
            blurRadius: 8,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Center(
        child: TextField(
          controller: controller,
          enabled: !_isSaving,
          onChanged: onChanged,
          style: TextStyle(
            fontFamily: AppTypography.poppinsFont,
            fontSize: 14.sp,
            color: AppColors.darkNavy,
            fontWeight: FontWeight.w600,
          ),
          decoration: InputDecoration(
            hintText: hintText,
            hintStyle: TextStyle(
              fontFamily: AppTypography.poppinsFont,
              fontSize: 14.sp,
              color: const Color(0xFF9AA5B5),
              fontWeight: FontWeight.w400,
            ),
            border: InputBorder.none,
            isDense: true,
            contentPadding: EdgeInsets.zero,
          ),
        ),
      ),
    );
  }

  Widget _buildIconInputField({
    required TextEditingController controller,
    required String hintText,
    required IconData prefixIcon,
    bool hasError = false,
    ValueChanged<String>? onChanged,
  }) {
    return Container(
      width: double.infinity,
      height: 52.h,
      padding: EdgeInsets.symmetric(horizontal: 18.w),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(26.r),
        border: hasError
            ? Border.all(color: const Color(0xFFD93025), width: 1.2)
            : null,
        boxShadow: const [
          BoxShadow(
            color: Color(0x06102A50),
            blurRadius: 8,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          Icon(
            prefixIcon,
            size: 20.w,
            color: const Color(0xFF7D8A99),
          ),
          12.horizontalSpace,
          Expanded(
            child: TextField(
              controller: controller,
              enabled: !_isSaving,
              onChanged: onChanged,
              style: TextStyle(
                fontFamily: AppTypography.poppinsFont,
                fontSize: 14.sp,
                color: AppColors.darkNavy,
                fontWeight: FontWeight.w600,
              ),
              decoration: InputDecoration(
                hintText: hintText,
                hintStyle: TextStyle(
                  fontFamily: AppTypography.poppinsFont,
                  fontSize: 14.sp,
                  color: const Color(0xFF7D8A99),
                  fontWeight: FontWeight.w400,
                ),
                border: InputBorder.none,
                isDense: true,
                contentPadding: EdgeInsets.zero,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDatePickerField({
    required TextEditingController controller,
    required String hintText,
    DateTime? selectedDate,
    bool allowFutureDates = true,
    bool hasError = false,
    required ValueChanged<DateTime?> onDateSelected,
  }) {
    return InkWell(
      onTap: _isSaving
          ? null
          : () async {
              final now = DateTime.now();
              final firstDate = DateTime(2000);
              final lastDate = allowFutureDates
                  ? DateTime(2050)
                  : DateTime(now.year, now.month, now.day);
              final candidate = selectedDate ?? now;
              final initialDate = candidate.isAfter(lastDate)
                  ? lastDate
                  : (candidate.isBefore(firstDate) ? firstDate : candidate);
              final date = await showDatePicker(
                context: context,
                initialDate: initialDate,
                firstDate: firstDate,
                lastDate: lastDate,
              );
              if (date != null) {
                onDateSelected(date);
              }
            },
      borderRadius: BorderRadius.circular(26.r),
      child: Container(
        width: double.infinity,
        height: 52.h,
        padding: EdgeInsets.symmetric(horizontal: 18.w),
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(26.r),
          border: hasError
              ? Border.all(color: const Color(0xFFD93025), width: 1.2)
              : null,
          boxShadow: const [
            BoxShadow(
              color: Color(0x06102A50),
              blurRadius: 8,
              offset: Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          children: [
            SvgPicture.asset(
              AppAssets.icInstall,
              width: 19.w,
              height: 19.w,
              colorFilter: const ColorFilter.mode(
                Color(0xFF7D8A99),
                BlendMode.srcIn,
              ),
            ),
            12.horizontalSpace,
            Expanded(
              child: Text(
                controller.text.isEmpty ? hintText : controller.text,
                style: TextStyle(
                  fontFamily: AppTypography.poppinsFont,
                  fontSize: 14.sp,
                  color: controller.text.isEmpty
                      ? const Color(0xFF7D8A99)
                      : AppColors.darkNavy,
                  fontWeight: controller.text.isEmpty
                      ? FontWeight.w400
                      : FontWeight.w600,
                ),
              ),
            ),
            if (controller.text.isNotEmpty && !_isSaving)
              GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => onDateSelected(null),
                child: Padding(
                  padding: EdgeInsets.all(4.w),
                  child: Icon(
                    Icons.close_rounded,
                    size: 18.w,
                    color: const Color(0xFF7D8A99),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildPhotoUploadBox() {
    if (_photoPath != null && _photoPath!.isNotEmpty) {
      return Stack(
        clipBehavior: Clip.none,
        children: [
          InkWell(
            onTap: _pickDataPlatePhoto,
            borderRadius: BorderRadius.circular(16.r),
            child: Container(
              width: 76.w,
              height: 76.w,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16.r),
                border: _photoError != null
                    ? Border.all(color: const Color(0xFFD93025), width: 1.4)
                    : null,
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x14102A50),
                    blurRadius: 8,
                    offset: Offset(0, 3),
                  ),
                ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(16.r),
                child: Image.file(
                  File(_photoPath!),
                  fit: BoxFit.cover,
                ),
              ),
            ),
          ),
          if (!_isSaving)
            Positioned(
              top: -6.w,
              right: -6.w,
              child: GestureDetector(
                onTap: () => _setPhotoPath(null),
                child: Container(
                  width: 22.w,
                  height: 22.w,
                  decoration: const BoxDecoration(
                    color: AppColors.darkNavy,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.close_rounded,
                    size: 14.w,
                    color: AppColors.white,
                  ),
                ),
              ),
            ),
        ],
      );
    }

    return Container(
      width: 76.w,
      height: 76.w,
      decoration: BoxDecoration(
        color: const Color(0xFF90B9F7),
        borderRadius: BorderRadius.circular(16.r),
        border: _photoError != null
            ? Border.all(color: const Color(0xFFD93025), width: 1.4)
            : null,
        boxShadow: const [
          BoxShadow(
            color: Color(0x14102A50),
            blurRadius: 8,
            offset: Offset(0, 3),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: _pickDataPlatePhoto,
          borderRadius: BorderRadius.circular(16.r),
          child: Center(
            child: Icon(
              Icons.camera_alt_outlined,
              size: 26.w,
              color: AppColors.white,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildInfoBanner() {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(14.w),
      decoration: BoxDecoration(
        color: const Color(0xFFEEF4FF),
        borderRadius: BorderRadius.circular(14.r),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: EdgeInsets.only(top: 2.h),
            child: SvgPicture.asset(
              AppAssets.icLock,
              width: 14.w,
              height: 14.w,
              colorFilter: const ColorFilter.mode(
                AppColors.primaryBlue,
                BlendMode.srcIn,
              ),
            ),
          ),
          10.horizontalSpace,
          Expanded(
            child: RichText(
              text: TextSpan(
                style: TextStyle(
                  fontFamily: AppTypography.poppinsFont,
                  fontSize: 12.sp,
                  color: AppColors.primaryBlue,
                  height: 1.45,
                ),
                children: const [
                  TextSpan(text: 'Equipment belongs to the '),
                  TextSpan(
                    text: 'pool',
                    style: TextStyle(fontWeight: FontWeight.w800),
                  ),
                  TextSpan(
                    text:
                        ', not to the contract. If this customer changes company, the serial, install date and warranty go with the pool — which is exactly what makes a warranty claim survive a switch.',
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSaveButton() {
    return SizedBox(
      width: double.infinity,
      height: 52.h,
      child: ElevatedButton(
        onPressed: _isSaving ? () {} : _onSaveEquipmentPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primaryBlue,
          foregroundColor: AppColors.white,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(26.r),
          ),
        ),
        child: _isSaving
            ? SizedBox(
                width: 22.w,
                height: 22.w,
                child: const CircularProgressIndicator(
                  strokeWidth: 2.4,
                  color: AppColors.white,
                ),
              )
            : Text(
                'Save equipment',
                style: TextStyle(
                  fontFamily: AppTypography.poppinsFont,
                  fontSize: 15.5.sp,
                  fontWeight: FontWeight.w700,
                  color: AppColors.white,
                ),
              ),
      ),
    );
  }

  Future<void> _openEquipmentTypePicker() async {
    if (_isSaving) return;
    final picked = await EquipmentTypePickerBottomSheet.show(
      context,
      initialEquipmentTypes: _equipmentTypes,
      hasLoadedOnce: _hasLoadedEquipmentTypes && _equipmentTypes.isNotEmpty,
      selectedEquipmentType: _selectedEquipmentType,
      pendingLoad: _pendingTypesLoad,
      onLoadEquipmentTypes:
          _resolvePoolId() != null ? _fetchEquipmentTypes : null,
    );
    if (!mounted || picked == null) return;
    setState(() {
      _selectedEquipmentType = picked;
      _equipmentTypeError = null;
    });
  }

  String _monthName(int month) {
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec'
    ];
    return months[month - 1];
  }
}
