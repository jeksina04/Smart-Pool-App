import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_skeleton/data/api/api_caller.dart';
import 'package:flutter_skeleton/data/api/api_service.dart';
import 'package:flutter_skeleton/data/storage/storage.dart';
import 'package:flutter_skeleton/domain/interactor/technician_work_orders_interactor.dart';
import 'package:flutter_skeleton/domain/model/technician_customers_model.dart';
import 'package:flutter_skeleton/domain/repo/technician_routes_repo.dart';
import 'package:flutter_skeleton/presentation/screen/technician/dashboard/data_source/technician_routes_data_source_impl.dart';
import 'package:flutter_skeleton/presentation/service/toast.dart';
import 'package:flutter_skeleton/util/app_colors.dart';
import 'package:flutter_skeleton/util/app_typography.dart';
import 'package:get_it/get_it.dart';

import 'widgets/customer_picker_bottom_sheet.dart';
import 'widgets/new_work_order_header_bar.dart';
import 'widgets/quote_first_toggle_card.dart';
import 'widgets/selectable_field_tile.dart';
import 'widgets/work_type_picker_bottom_sheet.dart';

/// Screen for creating a "New work order"
class NewWorkOrderScreen extends StatefulWidget {
  final List<String> workTypes;

  const NewWorkOrderScreen({
    super.key,
    this.workTypes = const [],
  });

  @override
  State<NewWorkOrderScreen> createState() => _NewWorkOrderScreenState();
}

class _NewWorkOrderScreenState extends State<NewWorkOrderScreen> {
  TechnicianCustomerListItem? _selectedCustomer;
  String? _selectedWorkType;
  List<TechnicianCustomerListItem> _customers = const [];
  bool _hasLoadedCustomers = false;
  List<String> _workTypes = const [];
  bool _hasLoadedWorkTypes = false;
  Future<WorkTypeLoadResult>? _pendingWorkTypesLoad;
  final TextEditingController _descriptionController = TextEditingController();
  final TextEditingController _roughPriceController = TextEditingController();
  bool _needsQuoteFirst = true;

  bool _isSubmitting = false;
  String? _customerError;
  String? _workTypeError;
  String? _descriptionError;
  String? _roughPriceError;
  String? _pendingIdempotencyKey;
  String? _lastSubmitSignature;

  @override
  void initState() {
    super.initState();
    final initialTypes = widget.workTypes
        .map((e) => e.trim())
        .where((e) => e.isNotEmpty)
        .toList();
    if (initialTypes.isNotEmpty) {
      _workTypes = initialTypes;
      _hasLoadedWorkTypes = true;
    } else {
      if (GetIt.I.isRegistered<StorageService>()) {
        final cached = GetIt.I.get<StorageService>().workTypes;
        if (cached.isNotEmpty) {
          _workTypes = cached;
        }
      }
      _pendingWorkTypesLoad = _fetchWorkTypes();
    }
  }

  Future<WorkTypeLoadResult> _fetchWorkTypes() async {
    try {
      final res = GetIt.I.isRegistered<GetTechnicianWorkOrders>()
          ? await GetIt.I.get<GetTechnicianWorkOrders>()(tab: 'open')
          : await TechnicianRoutesRepo(TechnicianRoutesDataSourceImpl())
              .getWorkOrders(tab: 'open');

      final types = (res.data?.workTypes ?? const <String>[])
          .map((e) => e.trim())
          .where((e) => e.isNotEmpty)
          .toList();

      if (types.isNotEmpty && GetIt.I.isRegistered<StorageService>()) {
        GetIt.I.get<StorageService>().workTypes = types;
      }

      if (mounted) {
        setState(() {
          if (types.isNotEmpty) {
            _workTypes = types;
          }
          _hasLoadedWorkTypes = true;
          _pendingWorkTypesLoad = null;
        });
      }
      return WorkTypeLoadResult(
        workTypes: types.isNotEmpty ? types : _workTypes,
      );
    } catch (e) {
      if (mounted) {
        setState(() => _pendingWorkTypesLoad = null);
      }
      return WorkTypeLoadResult(
        workTypes: _workTypes,
        errorMessage: _extractApiError(
          e,
          fallback: 'Unable to load work types.',
        ),
      );
    }
  }

  String _extractApiError(Object error, {required String fallback}) {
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

  Future<void> _openCustomerPicker() async {
    if (_isSubmitting) return;
    final picked = await CustomerPickerBottomSheet.show(
      context,
      initialCustomers: _customers,
      hasLoadedOnce: _hasLoadedCustomers && _customers.isNotEmpty,
      selectedCustomer: _selectedCustomer,
      onCustomersLoaded: (items) {
        if (!mounted) return;
        setState(() {
          _customers = items;
          _hasLoadedCustomers = true;
        });
      },
    );
    if (!mounted || picked == null) return;
    setState(() {
      _selectedCustomer = picked;
      _customerError = null;
    });
  }

  Future<void> _openWorkTypePicker() async {
    if (_isSubmitting) return;
    final picked = await WorkTypePickerBottomSheet.show(
      context,
      initialWorkTypes: _workTypes,
      hasLoadedOnce: _hasLoadedWorkTypes && _workTypes.isNotEmpty,
      selectedWorkType: _selectedWorkType,
      pendingLoad: _pendingWorkTypesLoad,
      onLoadWorkTypes: _fetchWorkTypes,
    );
    if (!mounted || picked == null) return;
    setState(() {
      _selectedWorkType = picked;
      _workTypeError = null;
    });
  }

  ({int? cents, String? error}) _parseRoughPriceInCents() {
    final raw = _roughPriceController.text.trim();
    if (raw.isEmpty) {
      return (cents: null, error: null);
    }
    final cleaned = raw.replaceAll(RegExp(r'[\$,\s]'), '');
    final parsed = double.tryParse(cleaned);
    if (parsed == null || !parsed.isFinite || parsed < 0) {
      return (cents: null, error: 'Enter a valid rough price.');
    }
    return (cents: (parsed * 100).round(), error: null);
  }

  void _assignSubmitFieldError(ApiException e) {
    final msg = _extractApiError(e, fallback: 'Unable to send work order.');
    final rawField = e.details?['field']?.toString().trim().toLowerCase() ?? '';

    if (rawField == 'customerid' ||
        rawField == 'customer_id' ||
        rawField == 'customer') {
      setState(() => _customerError = msg);
    } else if (rawField == 'worktype' ||
        rawField == 'work_type' ||
        rawField == 'type') {
      setState(() => _workTypeError = msg);
    } else if (rawField == 'description' ||
        rawField == 'scopeofwork' ||
        rawField == 'scope_of_work') {
      setState(() => _descriptionError = msg);
    } else if (rawField == 'roughpriceincents' ||
        rawField == 'rough_price_in_cents' ||
        rawField == 'roughprice') {
      setState(() => _roughPriceError = msg);
    }
    _showToast(msg, isError: true);
  }

  Future<void> _onSendToOfficePressed() async {
    if (_isSubmitting) return;
    FocusScope.of(context).unfocus();

    final customerId = _selectedCustomer?.resolvedCustomerId?.trim() ?? '';
    final workType = _selectedWorkType?.trim() ?? '';
    final description = _descriptionController.text.trim();
    final parsedPrice = _parseRoughPriceInCents();

    final customerErr =
        customerId.isEmpty ? 'Please select a customer.' : null;
    final workTypeErr =
        workType.isEmpty ? 'Please select a type of work.' : null;
    final descriptionErr =
        description.isEmpty ? 'Please describe what needs doing.' : null;
    final priceErr = parsedPrice.error;

    if (customerErr != null ||
        workTypeErr != null ||
        descriptionErr != null ||
        priceErr != null) {
      setState(() {
        _customerError = customerErr;
        _workTypeError = workTypeErr;
        _descriptionError = descriptionErr;
        _roughPriceError = priceErr;
      });
      return;
    }

    final signature =
        '$customerId|$workType|$description|${parsedPrice.cents ?? ""}|$_needsQuoteFirst';
    if (_lastSubmitSignature != signature || _pendingIdempotencyKey == null) {
      _lastSubmitSignature = signature;
      _pendingIdempotencyKey = ApiService.generateUuidV4();
    }
    final keyUuid = _pendingIdempotencyKey!;

    setState(() {
      _isSubmitting = true;
      _customerError = null;
      _workTypeError = null;
      _descriptionError = null;
      _roughPriceError = null;
    });

    try {
      final res = GetIt.I.isRegistered<CreateTechnicianWorkOrder>()
          ? await GetIt.I.get<CreateTechnicianWorkOrder>()(
              customerId: customerId,
              workType: workType,
              description: description,
              roughPriceInCents: parsedPrice.cents,
              needsQuoteFirst: _needsQuoteFirst,
              idempotencyKey: keyUuid,
            )
          : await TechnicianRoutesRepo(TechnicianRoutesDataSourceImpl())
              .createWorkOrder(
              customerId: customerId,
              workType: workType,
              description: description,
              roughPriceInCents: parsedPrice.cents,
              needsQuoteFirst: _needsQuoteFirst,
              idempotencyKey: keyUuid,
            );

      if (!mounted) return;

      if (res.success == false || res.workOrder == null) {
        final msg = res.message?.trim().isNotEmpty == true
            ? res.message!.trim()
            : 'Unable to send work order.';
        setState(() => _isSubmitting = false);
        _showToast(msg, isError: true);
        return;
      }

      _pendingIdempotencyKey = null;
      _lastSubmitSignature = null;
      setState(() => _isSubmitting = false);

      final successMessage = res.message?.trim().isNotEmpty == true
          ? res.message!.trim()
          : 'Sent to the office as a draft.';
      _showToast(successMessage, isError: false);
      Navigator.of(context).pop(res.workOrder);
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() => _isSubmitting = false);
      if (e.statusCode == 422 || e.details != null) {
        _assignSubmitFieldError(e);
      } else {
        _showToast(
          _extractApiError(e, fallback: 'Unable to send work order.'),
          isError: true,
        );
      }
    } catch (e) {
      if (!mounted) return;
      setState(() => _isSubmitting = false);
      _showToast(
        _extractApiError(e, fallback: 'Unable to send work order.'),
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
      padding: EdgeInsets.only(top: 6.h, left: 4.w),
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
    _descriptionController.dispose();
    _roughPriceController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7FAFC),
      body: SafeArea(
        child: Column(
          children: [
            /// Header bar with back button and title
            NewWorkOrderHeaderBar(
              onBack: () {
                if (!_isSubmitting) Navigator.of(context).maybePop();
              },
            ),

            /// Scrollable Form Content
            Expanded(
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                keyboardDismissBehavior:
                    ScrollViewKeyboardDismissBehavior.onDrag,
                padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 8.h),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    /// 1. Customer selector
                    SelectableFieldTile(
                      label: 'Customer',
                      value: _selectedCustomer?.name,
                      errorText: _customerError,
                      onTap: _openCustomerPicker,
                    ),
                    18.verticalSpace,

                    /// 2. Type of work selector
                    SelectableFieldTile(
                      label: 'Type of work',
                      value: _selectedWorkType,
                      errorText: _workTypeError,
                      onTap: _openWorkTypePicker,
                    ),
                    18.verticalSpace,

                    /// 3. What needs doing (Multiline description)
                    Text(
                      'What needs doing',
                      style: TextStyle(
                        fontFamily: AppTypography.poppinsFont,
                        fontSize: 14.sp,
                        fontWeight: FontWeight.w700,
                        color: AppColors.darkNavy,
                      ),
                    ),
                    8.verticalSpace,
                    Container(
                      width: double.infinity,
                      height: 120.h,
                      padding: EdgeInsets.symmetric(
                        horizontal: 18.w,
                        vertical: 16.h,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.white,
                        borderRadius: BorderRadius.circular(20.r),
                        border: _descriptionError != null
                            ? Border.all(
                                color: const Color(0xFFD93025),
                                width: 1.2,
                              )
                            : null,
                        boxShadow: const [
                          BoxShadow(
                            color: Color(0x08102A50),
                            blurRadius: 8,
                            offset: Offset(0, 2),
                          ),
                        ],
                      ),
                      child: TextField(
                        controller: _descriptionController,
                        enabled: !_isSubmitting,
                        maxLines: 5,
                        onChanged: (_) {
                          if (_descriptionError != null) {
                            setState(() => _descriptionError = null);
                          }
                        },
                        style: TextStyle(
                          fontFamily: AppTypography.poppinsFont,
                          fontSize: 14.sp,
                          color: AppColors.darkNavy,
                        ),
                        decoration: InputDecoration(
                          hintText: 'Describe it for the office',
                          hintStyle: TextStyle(
                            fontFamily: AppTypography.poppinsFont,
                            fontSize: 14.sp,
                            fontWeight: FontWeight.w400,
                            color: const Color(0xFF9AA5B5),
                          ),
                          border: InputBorder.none,
                          isDense: true,
                          contentPadding: EdgeInsets.zero,
                        ),
                      ),
                    ),
                    _buildFieldErrorText(_descriptionError),
                    18.verticalSpace,

                    /// 4. Rough price input
                    Text(
                      'Rough price',
                      style: TextStyle(
                        fontFamily: AppTypography.poppinsFont,
                        fontSize: 14.sp,
                        fontWeight: FontWeight.w700,
                        color: AppColors.darkNavy,
                      ),
                    ),
                    8.verticalSpace,
                    Container(
                      width: double.infinity,
                      constraints: BoxConstraints(minHeight: 54.h),
                      padding: EdgeInsets.symmetric(
                        horizontal: 18.w,
                        vertical: 14.h,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.white,
                        borderRadius: BorderRadius.circular(27.r),
                        border: _roughPriceError != null
                            ? Border.all(
                                color: const Color(0xFFD93025),
                                width: 1.2,
                              )
                            : null,
                        boxShadow: const [
                          BoxShadow(
                            color: Color(0x08102A50),
                            blurRadius: 8,
                            offset: Offset(0, 2),
                          ),
                        ],
                      ),
                      child: Row(
                        children: [
                          Icon(
                            Icons.credit_card_outlined,
                            size: 20.w,
                            color: const Color(0xFF9AA5B5),
                          ),
                          12.horizontalSpace,
                          Expanded(
                            child: TextField(
                              controller: _roughPriceController,
                              enabled: !_isSubmitting,
                              keyboardType:
                                  const TextInputType.numberWithOptions(
                                decimal: true,
                              ),
                              textInputAction: TextInputAction.done,
                              onChanged: (_) {
                                if (_roughPriceError != null) {
                                  setState(() => _roughPriceError = null);
                                }
                              },
                              style: TextStyle(
                                fontFamily: AppTypography.poppinsFont,
                                fontSize: 14.sp,
                                fontWeight: FontWeight.w500,
                                color: AppColors.darkNavy,
                              ),
                              decoration: InputDecoration(
                                hintText:
                                    'Leave blank if the office should quote it',
                                hintStyle: TextStyle(
                                  fontFamily: AppTypography.poppinsFont,
                                  fontSize: 12.5.sp,
                                  fontWeight: FontWeight.w400,
                                  color: const Color(0xFF9AA5B5),
                                ),
                                border: InputBorder.none,
                                isDense: true,
                                contentPadding: EdgeInsets.zero,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    _buildFieldErrorText(_roughPriceError),
                    18.verticalSpace,

                    /// 5. Needs a quote first toggle card
                    QuoteFirstToggleCard(
                      value: _needsQuoteFirst,
                      onChanged: (val) {
                        if (!_isSubmitting) {
                          setState(() => _needsQuoteFirst = val);
                        }
                      },
                    ),
                    18.verticalSpace,

                    /// 6. Info banner callout
                    _buildInfoBanner(),
                    22.verticalSpace,

                    /// 7. Primary Action Button: "Send to office"
                    _buildSendToOfficeButton(),
                    16.verticalSpace,
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoBanner() {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 14.h),
      decoration: BoxDecoration(
        color: const Color(0xFFEBF2FD),
        borderRadius: BorderRadius.circular(16.r),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: EdgeInsets.only(top: 2.h),
            child: Icon(
              Icons.article_outlined,
              size: 16.w,
              color: const Color(0xFF1B6BD8),
            ),
          ),
          10.horizontalSpace,
          Expanded(
            child: RichText(
              text: TextSpan(
                style: TextStyle(
                  fontFamily: AppTypography.poppinsFont,
                  fontSize: 12.sp,
                  fontWeight: FontWeight.w500,
                  color: const Color(0xFF1B6BD8),
                  height: 1.35,
                ),
                children: const [
                  TextSpan(
                    text: 'Raised from the field, this arrives in the office as a ',
                  ),
                  TextSpan(
                    text: 'draft',
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                  TextSpan(
                    text:
                        '. Numbering, pricing, invoicing and scheduling all stay with the office.',
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSendToOfficeButton() {
    return SizedBox(
      width: double.infinity,
      height: 54.h,
      child: ElevatedButton(
        onPressed: _isSubmitting ? () {} : _onSendToOfficePressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primaryBlue,
          foregroundColor: AppColors.white,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(27.r),
          ),
        ),
        child: _isSubmitting
            ? SizedBox(
                width: 22.w,
                height: 22.w,
                child: const CircularProgressIndicator(
                  strokeWidth: 2.4,
                  color: AppColors.white,
                ),
              )
            : Text(
                'Send to office',
                style: TextStyle(
                  fontFamily: AppTypography.poppinsFont,
                  fontSize: 16.sp,
                  fontWeight: FontWeight.w700,
                  color: AppColors.white,
                ),
              ),
      ),
    );
  }
}
