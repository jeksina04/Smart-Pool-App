import 'dart:io';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:dotted_border/dotted_border.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_skeleton/data/api/api_caller.dart';
import 'package:flutter_skeleton/data/api/api_service.dart';
import 'package:flutter_skeleton/data/storage/storage.dart';
import 'package:flutter_skeleton/presentation/screen/technician/today_route/services/equipment_check_sync_service.dart';
import 'package:flutter_skeleton/util/app_colors.dart';
import 'package:flutter_skeleton/util/app_typography.dart';
import 'package:get_it/get_it.dart';
import 'package:image_picker/image_picker.dart';

class LogEquipmentCheckResult {
  final String? eventId;
  final String actionLabel;
  final String actionType;
  final String condition;
  final String readingText;
  final String? photoPath;
  final String notes;
  final bool isOfflineQueued;

  const LogEquipmentCheckResult({
    this.eventId,
    required this.actionLabel,
    required this.actionType,
    required this.condition,
    required this.readingText,
    required this.photoPath,
    required this.notes,
    this.isOfflineQueued = false,
  });
}

class _CheckActionOption {
  final String label;
  final String apiType;

  const _CheckActionOption({required this.label, required this.apiType});
}

class _ConditionOption {
  final String label;
  final String apiValue;

  const _ConditionOption({required this.label, required this.apiValue});
}

/// Bottom sheet ("T30 -> Log a check") opened from Equipment detail ("Photo" or
/// "Log a check" action) to capture action, condition, optional reading, photo & notes.
class LogEquipmentCheckBottomSheet extends StatefulWidget {
  final String? equipmentId;
  final String equipmentTitle;
  final String? equipmentType;
  final String? initialCondition;
  final bool autoOpenCamera;

  const LogEquipmentCheckBottomSheet({
    super.key,
    this.equipmentId,
    required this.equipmentTitle,
    this.equipmentType,
    this.initialCondition,
    this.autoOpenCamera = false,
  });

  static Future<LogEquipmentCheckResult?> show(
    BuildContext context, {
    String? equipmentId,
    required String equipmentTitle,
    String? equipmentType,
    String? initialCondition,
    bool autoOpenCamera = false,
  }) {
    return showModalBottomSheet<LogEquipmentCheckResult>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      builder: (_) => LogEquipmentCheckBottomSheet(
        equipmentId: equipmentId,
        equipmentTitle: equipmentTitle,
        equipmentType: equipmentType,
        initialCondition: initialCondition,
        autoOpenCamera: autoOpenCamera,
      ),
    );
  }

  @override
  State<LogEquipmentCheckBottomSheet> createState() =>
      _LogEquipmentCheckBottomSheetState();
}

class _LogEquipmentCheckBottomSheetState
    extends State<LogEquipmentCheckBottomSheet> {
  static const List<_CheckActionOption> _actionOptions = [
    _CheckActionOption(label: 'Checked', apiType: 'checked'),
    _CheckActionOption(label: 'Cleaned', apiType: 'cleaned'),
    _CheckActionOption(label: 'Repaired', apiType: 'repaired'),
    _CheckActionOption(label: 'Replaced', apiType: 'replaced'),
    _CheckActionOption(label: 'Note only', apiType: 'note'),
  ];

  static const List<_ConditionOption> _conditionOptions = [
    _ConditionOption(label: 'Watch', apiValue: 'watch'),
    _ConditionOption(label: 'OK', apiValue: 'ok'),
    _ConditionOption(label: 'Replace', apiValue: 'replace'),
  ];

  final ImagePicker _imagePicker = ImagePicker();
  final TextEditingController _readingController = TextEditingController();
  final TextEditingController _notesController = TextEditingController();

  late _CheckActionOption _selectedAction;
  late _ConditionOption _selectedCondition;
  String? _photoPath;

  bool _isSaving = false;
  String? _uploadedStorageKey;
  String? _uploadedForPhotoPath;
  String? _photoClientUuid;
  String? _photoUploadIdempotencyKey;
  String? _pendingEventIdempotencyKey;
  String? _lastPayloadSignature;

  String? _typeError;
  String? _conditionError;
  String? _readingError;
  String? _photoError;
  String? _noteError;
  String? _generalError;

  @override
  void initState() {
    super.initState();
    _selectedAction = _actionOptions.first;
    _selectedCondition = _resolveInitialCondition(widget.initialCondition);
    if (widget.autoOpenCamera) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          _pickPhoto();
        }
      });
    }
  }

  _ConditionOption _resolveInitialCondition(String? raw) {
    final normalized = (raw ?? '').trim().toLowerCase();
    for (final option in _conditionOptions) {
      if (option.apiValue == normalized ||
          option.label.toLowerCase() == normalized) {
        return option;
      }
    }
    return _conditionOptions.firstWhere(
      (o) => o.apiValue == 'ok',
      orElse: () => _conditionOptions.first,
    );
  }

  @override
  void dispose() {
    _readingController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  String _defaultUnitForEquipmentType() {
    final raw = (widget.equipmentType ?? widget.equipmentTitle).toLowerCase();
    if (raw.contains('filter')) return 'psi';
    if (raw.contains('heater')) return '°F';
    return 'ppm';
  }

  String _readingHintText() {
    final raw = (widget.equipmentType ?? widget.equipmentTitle).toLowerCase();
    if (raw.contains('filter')) return '18 psi';
    if (raw.contains('heater')) return '84 °F';
    return '2.9 ppm';
  }

  ({Map<String, dynamic>? payload, String? error, String display})
      _parseReadingInput() {
    final raw = _readingController.text.trim();
    if (raw.isEmpty) {
      return (payload: null, error: null, display: '');
    }

    final match = RegExp(r'^\s*([+-]?\d+(?:\.\d+)?)\s*(.*)$').firstMatch(raw);
    if (match == null) {
      return (
        payload: null,
        error: 'Enter a valid reading (e.g. ${_readingHintText()}).',
        display: raw,
      );
    }

    final val = double.tryParse(match.group(1)!);
    if (val == null || !val.isFinite) {
      return (
        payload: null,
        error: 'Enter a valid numeric reading.',
        display: raw,
      );
    }

    final typedUnit = (match.group(2) ?? '').trim();
    final unit =
        typedUnit.isNotEmpty ? typedUnit : _defaultUnitForEquipmentType();
    final formattedNum = (val - val.roundToDouble()).abs() < 0.0001
        ? val.round().toString()
        : val.toString();
    final display = '$formattedNum $unit'.trim();

    return (
      payload: <String, dynamic>{
        'value': val,
        'unit': unit,
      },
      error: null,
      display: display,
    );
  }

  String _resolveAuthorName() {
    try {
      final first =
          GetIt.I.get<StorageService>().userInfo?.data?.person?.firstName?.trim();
      if (first != null && first.isNotEmpty) return first;
    } catch (_) {}
    return 'You';
  }

  Future<void> _pickPhoto() async {
    if (_isSaving) return;
    final messenger = ScaffoldMessenger.of(context);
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
      if (!mounted) return;
      messenger.showSnackBar(
        const SnackBar(
          content: Text('Unable to access camera.'),
          duration: Duration(seconds: 2),
        ),
      );
    } catch (_) {
      if (!mounted) return;
      messenger.showSnackBar(
        const SnackBar(
          content: Text('Unable to take photo.'),
          duration: Duration(seconds: 2),
        ),
      );
    }
  }

  void _setPhotoPath(String? newPath) {
    setState(() {
      _photoPath = newPath;
      _photoError = null;
      _generalError = null;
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

  void _clearErrors() {
    _typeError = null;
    _conditionError = null;
    _readingError = null;
    _photoError = null;
    _noteError = null;
    _generalError = null;
  }

  void _assign422FieldError(ApiException e) {
    final msg = e.message.trim().isNotEmpty
        ? e.message.trim()
        : 'Please check the highlighted field.';
    final rawField = e.details?['field']?.toString().trim().toLowerCase() ?? '';
    final codeUpper = (e.code ?? '').trim().toUpperCase();
    final msgLower = msg.toLowerCase();

    if (rawField == 'note' || rawField == 'notes' || msgLower.contains('note')) {
      _noteError = msg;
      return;
    }
    if (rawField == 'reading' ||
        rawField.startsWith('reading.') ||
        msgLower.contains('reading')) {
      _readingError = msg;
      return;
    }
    if (rawField == 'photokey' ||
        rawField == 'photo' ||
        codeUpper == 'INVALID_UPLOAD' ||
        msgLower.contains('photo') ||
        msgLower.contains('upload')) {
      _uploadedStorageKey = null;
      _uploadedForPhotoPath = null;
      _photoError = msg;
      return;
    }
    if (rawField == 'type' || msgLower.contains('type')) {
      _typeError = msg;
      return;
    }
    if (rawField == 'condition' || msgLower.contains('condition')) {
      _conditionError = msg;
      return;
    }
    _generalError = msg;
  }

  Future<void> _onSaveCheck() async {
    if (_isSaving) return;
    FocusScope.of(context).unfocus();

    final parsedReading = _parseReadingInput();
    final noteText = _notesController.text.trim();
    String? localNoteError;
    if (noteText.length > 1000) {
      localNoteError = 'Notes must be 1,000 characters or fewer.';
    }

    if (parsedReading.error != null || localNoteError != null) {
      setState(() {
        _clearErrors();
        _readingError = parsedReading.error;
        _noteError = localNoteError;
      });
      return;
    }

    final equipmentId = widget.equipmentId?.trim();
    if (equipmentId == null || equipmentId.isEmpty) {
      // Fallback preview mode when no server equipmentId exists.
      Navigator.of(context).pop(
        LogEquipmentCheckResult(
          actionLabel: _selectedAction.label,
          actionType: _selectedAction.apiType,
          condition: _selectedCondition.apiValue,
          readingText: parsedReading.display,
          photoPath: _photoPath,
          notes: noteText,
        ),
      );
      return;
    }

    final sig =
        '$equipmentId|${_selectedAction.apiType}|${_selectedCondition.apiValue}|${parsedReading.display}|$noteText|${_photoPath ?? ""}';
    if (_lastPayloadSignature != sig || _pendingEventIdempotencyKey == null) {
      _lastPayloadSignature = sig;
      _pendingEventIdempotencyKey = ApiService.generateUuidV4();
    }
    final eventIdempotencyKey = _pendingEventIdempotencyKey!;

    setState(() {
      _clearErrors();
      _isSaving = true;
    });

    Future<void> queueOfflineAndClose() async {
      final storage = GetIt.I.get<StorageService>();
      storage.enqueuePendingEquipmentCheck({
        'idempotencyKey': eventIdempotencyKey,
        'equipmentId': equipmentId,
        'equipmentTitle': widget.equipmentTitle,
        'type': _selectedAction.apiType,
        'actionLabel': _selectedAction.label,
        'condition': _selectedCondition.apiValue,
        if (parsedReading.payload != null) 'reading': parsedReading.payload,
        'readingText': parsedReading.display,
        if (noteText.isNotEmpty) 'note': noteText,
        if (_photoPath != null && _photoPath!.isNotEmpty) 'photoPath': _photoPath,
        if (_photoClientUuid != null) 'photoClientUuid': _photoClientUuid,
        if (_photoUploadIdempotencyKey != null)
          'photoUploadIdempotencyKey': _photoUploadIdempotencyKey,
        if (_uploadedStorageKey != null && _uploadedStorageKey!.isNotEmpty)
          'uploadedPhotoKey': _uploadedStorageKey,
        'author': _resolveAuthorName(),
        'queuedAt': DateTime.now().toUtc().toIso8601String(),
      });
      _pendingEventIdempotencyKey = null;
      if (!mounted) return;
      Navigator.of(context).pop(
        LogEquipmentCheckResult(
          actionLabel: _selectedAction.label,
          actionType: _selectedAction.apiType,
          condition: _selectedCondition.apiValue,
          readingText: parsedReading.display,
          photoPath: _photoPath,
          notes: noteText,
          isOfflineQueued: true,
        ),
      );
    }

    try {
      final connectivity = await Connectivity().checkConnectivity();
      if (!connectivity.any((r) => r != ConnectivityResult.none)) {
        await queueOfflineAndClose();
        return;
      }

      String? photoKey;
      final selectedPhoto = _photoPath;
      if (selectedPhoto != null && selectedPhoto.isNotEmpty) {
        if (_uploadedStorageKey != null &&
            _uploadedForPhotoPath == selectedPhoto) {
          photoKey = _uploadedStorageKey;
        } else {
          _photoClientUuid ??= ApiService.generateUuidV4();
          _photoUploadIdempotencyKey ??= ApiService.generateUuidV4();
          photoKey = await EquipmentCheckSyncService.instance.uploadEquipmentPhoto(
            photoPath: selectedPhoto,
            clientUuid: _photoClientUuid!,
            uploadIdempotencyKey: _photoUploadIdempotencyKey,
          );
          _uploadedStorageKey = photoKey;
          _uploadedForPhotoPath = selectedPhoto;
        }
      }

      final eventRes =
          await EquipmentCheckSyncService.instance.postEquipmentEvent(
        equipmentId: equipmentId,
        type: _selectedAction.apiType,
        condition: _selectedCondition.apiValue,
        reading: parsedReading.payload,
        note: noteText.isEmpty ? null : noteText,
        photoKey: photoKey,
        idempotencyKey: eventIdempotencyKey,
      );

      if (!mounted) return;
      _pendingEventIdempotencyKey = null;
      Navigator.of(context).pop(
        LogEquipmentCheckResult(
          eventId: eventRes.data?.eventId,
          actionLabel: _selectedAction.label,
          actionType: _selectedAction.apiType,
          condition: eventRes.data?.condition ?? _selectedCondition.apiValue,
          readingText: parsedReading.display,
          photoPath: _photoPath,
          notes: noteText,
          isOfflineQueued: false,
        ),
      );
    } catch (e) {
      if (!mounted) return;
      if (EquipmentCheckSyncService.isOfflineError(e)) {
        await queueOfflineAndClose();
        return;
      }

      setState(() {
        _isSaving = false;
        if (e is ApiException && e.statusCode == 422) {
          _assign422FieldError(e);
        } else if (e is ApiException) {
          _generalError = e.message.isNotEmpty
              ? e.message
              : 'Unable to save equipment check.';
        } else {
          _generalError = 'Unable to save equipment check. Please try again.';
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return PopScope(
      canPop: !_isSaving,
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24.r)),
        ),
        padding: EdgeInsets.only(bottom: bottomInset),
        child: SafeArea(
          top: false,
          child: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            padding: EdgeInsets.fromLTRB(20.w, 20.h, 20.w, 16.h),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Log a check — ${widget.equipmentTitle}',
                  style: TextStyle(
                    fontFamily: AppTypography.poppinsFont,
                    fontSize: 18.sp,
                    fontWeight: FontWeight.w700,
                    color: AppColors.darkNavy,
                  ),
                ),
                16.verticalSpace,

                _buildSectionLabel('WHAT DID YOU DO?'),
                8.verticalSpace,
                Wrap(
                  spacing: 8.w,
                  runSpacing: 8.h,
                  children: _actionOptions
                      .map(
                        (option) => _buildChoiceChip(
                          label: option.label,
                          isSelected: _selectedAction.apiType == option.apiType,
                          onTap: _isSaving
                              ? null
                              : () => setState(() {
                                    _selectedAction = option;
                                    _typeError = null;
                                  }),
                        ),
                      )
                      .toList(),
                ),
                if (_typeError != null) _buildFieldError(_typeError!),
                18.verticalSpace,

                _buildSectionLabel('CONDITION NOW'),
                8.verticalSpace,
                Wrap(
                  spacing: 8.w,
                  runSpacing: 8.h,
                  children: _conditionOptions
                      .map(
                        (option) => _buildChoiceChip(
                          label: option.label,
                          isSelected:
                              _selectedCondition.apiValue == option.apiValue,
                          onTap: _isSaving
                              ? null
                              : () => setState(() {
                                    _selectedCondition = option;
                                    _conditionError = null;
                                  }),
                        ),
                      )
                      .toList(),
                ),
                if (_conditionError != null) _buildFieldError(_conditionError!),
                18.verticalSpace,

                _buildSectionLabel('READING (OPTIONAL)'),
                8.verticalSpace,
                _buildTextField(
                  controller: _readingController,
                  hintText: _readingHintText(),
                  textInputAction: TextInputAction.next,
                  enabled: !_isSaving,
                  errorText: _readingError,
                  onChanged: (_) {
                    if (_readingError != null) {
                      setState(() => _readingError = null);
                    }
                  },
                ),
                18.verticalSpace,

                _buildSectionLabel('ADD PHOTO'),
                8.verticalSpace,
                _buildPhotoPickerBox(),
                if (_photoError != null) _buildFieldError(_photoError!),
                18.verticalSpace,

                _buildSectionLabel('NOTES'),
                8.verticalSpace,
                _buildTextField(
                  controller: _notesController,
                  hintText: 'Output checked, scale build-up starting',
                  minLines: 3,
                  maxLines: 5,
                  maxLength: 1000,
                  enabled: !_isSaving,
                  textInputAction: TextInputAction.newline,
                  errorText: _noteError,
                  onChanged: (_) {
                    if (_noteError != null) {
                      setState(() => _noteError = null);
                    }
                  },
                ),
                if (_generalError != null) ...[
                  12.verticalSpace,
                  Container(
                    width: double.infinity,
                    padding: EdgeInsets.symmetric(
                      horizontal: 12.w,
                      vertical: 10.h,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFDE8E8),
                      borderRadius: BorderRadius.circular(10.r),
                    ),
                    child: Text(
                      _generalError!,
                      style: TextStyle(
                        fontFamily: AppTypography.poppinsFont,
                        fontSize: 12.sp,
                        fontWeight: FontWeight.w500,
                        color: const Color(0xFFC62828),
                      ),
                    ),
                  ),
                ],
                20.verticalSpace,

                SizedBox(
                  width: double.infinity,
                  height: 50.h,
                  child: ElevatedButton(
                    onPressed: _isSaving ? null : _onSaveCheck,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primaryBlue,
                      disabledBackgroundColor: AppColors.primaryBlue,
                      foregroundColor: AppColors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(25.r),
                      ),
                    ),
                    child: _isSaving
                        ? SizedBox(
                            width: 20.w,
                            height: 20.w,
                            child: const CircularProgressIndicator(
                              strokeWidth: 2.2,
                              color: AppColors.white,
                            ),
                          )
                        : Text(
                            'Save check',
                            style: TextStyle(
                              fontFamily: AppTypography.poppinsFont,
                              fontSize: 15.5.sp,
                              fontWeight: FontWeight.w700,
                              color: AppColors.white,
                            ),
                          ),
                  ),
                ),
                8.verticalSpace,

                Center(
                  child: TextButton(
                    onPressed:
                        _isSaving ? null : () => Navigator.of(context).pop(),
                    style: TextButton.styleFrom(
                      padding: EdgeInsets.symmetric(
                        horizontal: 24.w,
                        vertical: 10.h,
                      ),
                    ),
                    child: Text(
                      'Cancel',
                      style: TextStyle(
                        fontFamily: AppTypography.poppinsFont,
                        fontSize: 15.sp,
                        fontWeight: FontWeight.w700,
                        color: AppColors.primaryBlue,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSectionLabel(String text) {
    return Text(
      text,
      style: TextStyle(
        fontFamily: AppTypography.poppinsFont,
        fontSize: 11.5.sp,
        fontWeight: FontWeight.w700,
        letterSpacing: 0.4,
        color: const Color(0xFF475569),
      ),
    );
  }

  Widget _buildFieldError(String message) {
    return Padding(
      padding: EdgeInsets.only(top: 6.h),
      child: Text(
        message,
        style: TextStyle(
          fontFamily: AppTypography.poppinsFont,
          fontSize: 12.sp,
          fontWeight: FontWeight.w500,
          color: const Color(0xFFC62828),
        ),
      ),
    );
  }

  Widget _buildChoiceChip({
    required String label,
    required bool isSelected,
    required VoidCallback? onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(22.r),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 140),
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.primaryBlue : AppColors.white,
          borderRadius: BorderRadius.circular(22.r),
          border: Border.all(
            color: isSelected
                ? AppColors.primaryBlue
                : const Color(0xFFE2E8F0),
            width: 1.2,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontFamily: AppTypography.poppinsFont,
            fontSize: 13.sp,
            fontWeight: isSelected ? FontWeight.w700 : FontWeight.w600,
            color: isSelected ? AppColors.white : AppColors.darkNavy,
          ),
        ),
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String hintText,
    int minLines = 1,
    int maxLines = 1,
    int? maxLength,
    bool enabled = true,
    TextInputAction? textInputAction,
    String? errorText,
    ValueChanged<String>? onChanged,
  }) {
    return TextField(
      controller: controller,
      minLines: minLines,
      maxLines: maxLines,
      maxLength: maxLength,
      enabled: enabled,
      textInputAction: textInputAction,
      onChanged: onChanged,
      style: TextStyle(
        fontFamily: AppTypography.poppinsFont,
        fontSize: 14.sp,
        fontWeight: FontWeight.w500,
        color: AppColors.darkNavy,
      ),
      decoration: InputDecoration(
        hintText: hintText,
        hintStyle: TextStyle(
          fontFamily: AppTypography.poppinsFont,
          fontSize: 13.5.sp,
          fontWeight: FontWeight.w400,
          color: const Color(0xFF9AA5B5),
        ),
        errorText: errorText,
        errorMaxLines: 2,
        counterText: maxLength != null ? '' : null,
        filled: true,
        fillColor: const Color(0xFFF8FAFC),
        contentPadding: EdgeInsets.symmetric(
          horizontal: 14.w,
          vertical: 12.h,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12.r),
          borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
        ),
        disabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12.r),
          borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12.r),
          borderSide: const BorderSide(color: AppColors.primaryBlue),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12.r),
          borderSide: const BorderSide(color: Color(0xFFC62828)),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12.r),
          borderSide: const BorderSide(color: Color(0xFFC62828), width: 1.4),
        ),
      ),
    );
  }

  Widget _buildPhotoPickerBox() {
    return DottedBorder(
      options: RoundedRectDottedBorderOptions(
        color: _photoError != null
            ? const Color(0xFFC62828)
            : const Color(0xFFCBD5E1),
        strokeWidth: 1.4,
        dashPattern: const [5, 4],
        radius: Radius.circular(14.r),
        padding: EdgeInsets.zero,
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: _isSaving ? null : _pickPhoto,
          borderRadius: BorderRadius.circular(14.r),
          child: SizedBox(
            width: double.infinity,
            height: 112.h,
            child: _photoPath == null
                ? Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.camera_alt_outlined,
                        size: 20.w,
                        color: AppColors.darkNavy,
                      ),
                      8.horizontalSpace,
                      Text(
                        'Tap to take a photo',
                        style: TextStyle(
                          fontFamily: AppTypography.poppinsFont,
                          fontSize: 13.5.sp,
                          fontWeight: FontWeight.w600,
                          color: AppColors.darkNavy,
                        ),
                      ),
                    ],
                  )
                : Stack(
                    fit: StackFit.expand,
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(14.r),
                        child: Image.file(
                          File(_photoPath!),
                          fit: BoxFit.cover,
                        ),
                      ),
                      if (!_isSaving)
                        Positioned(
                          top: 8.h,
                          right: 8.w,
                          child: GestureDetector(
                            onTap: () => _setPhotoPath(null),
                            child: Container(
                              padding: EdgeInsets.all(6.w),
                              decoration: const BoxDecoration(
                                color: Color(0xB30F172A),
                                shape: BoxShape.circle,
                              ),
                              child: Icon(
                                Icons.close_rounded,
                                size: 16.w,
                                color: AppColors.white,
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
          ),
        ),
      ),
    );
  }
}
