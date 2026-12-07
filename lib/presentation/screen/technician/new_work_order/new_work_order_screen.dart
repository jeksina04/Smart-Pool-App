import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_skeleton/data/storage/storage.dart';
import 'package:flutter_skeleton/util/app_colors.dart';
import 'package:flutter_skeleton/util/app_typography.dart';
import 'package:get_it/get_it.dart';

import 'widgets/new_work_order_header_bar.dart';
import 'widgets/selectable_field_tile.dart';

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
  String? _selectedCustomer;
  String? _selectedWorkType;
  final TextEditingController _descriptionController = TextEditingController();

  List<String> get _resolvedWorkTypes {
    if (widget.workTypes.isNotEmpty) return widget.workTypes;
    if (GetIt.I.isRegistered<StorageService>()) {
      final cached = GetIt.I.get<StorageService>().workTypes;
      if (cached.isNotEmpty) return cached;
    }
    return const ['Repair'];
  }

  List<String> get _availableCustomers {
    if (GetIt.I.isRegistered<StorageService>()) {
      final customers = GetIt.I.get<StorageService>().todayRoutes?.data?.customers;
      if (customers != null && customers.isNotEmpty) {
        final names = customers
            .map((c) => c.name?.trim() ?? '')
            .where((n) => n.isNotEmpty)
            .toSet()
            .toList();
        if (names.isNotEmpty) return names;
      }
    }
    return const [];
  }

  void _showOptionPicker({
    required String title,
    required List<String> options,
    required String? selectedValue,
    required ValueChanged<String> onSelected,
  }) {
    if (options.isEmpty) return;
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24.r)),
      ),
      builder: (ctx) {
        return SafeArea(
          child: Padding(
            padding: EdgeInsets.fromLTRB(20.w, 16.h, 20.w, 20.h),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontFamily: AppTypography.poppinsFont,
                    fontSize: 16.sp,
                    fontWeight: FontWeight.w700,
                    color: AppColors.darkNavy,
                  ),
                ),
                12.verticalSpace,
                Flexible(
                  child: ListView.separated(
                    shrinkWrap: true,
                    itemCount: options.length,
                    separatorBuilder: (_, __) => const Divider(
                      height: 1,
                      thickness: 1,
                      color: Color(0xFFF0F3F6),
                    ),
                    itemBuilder: (_, index) {
                      final option = options[index];
                      final isSelected = option == selectedValue;
                      return ListTile(
                        contentPadding: EdgeInsets.zero,
                        title: Text(
                          option,
                          style: TextStyle(
                            fontFamily: AppTypography.poppinsFont,
                            fontSize: 14.sp,
                            fontWeight: isSelected
                                ? FontWeight.w700
                                : FontWeight.w500,
                            color: AppColors.darkNavy,
                          ),
                        ),
                        trailing: isSelected
                            ? const Icon(
                                Icons.check_rounded,
                                color: AppColors.primaryBlue,
                              )
                            : null,
                        onTap: () {
                          Navigator.pop(ctx);
                          onSelected(option);
                        },
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  void dispose() {
    _descriptionController.dispose();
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
              onBack: () => Navigator.of(context).maybePop(),
            ),

            /// Scrollable Form Content
            Expanded(
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 8.h),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    /// 1. Customer selector
                    SelectableFieldTile(
                      label: 'Customer',
                      value: _selectedCustomer,
                      placeholder: 'Select customer',
                      onTap: () {
                        _showOptionPicker(
                          title: 'Select customer',
                          options: _availableCustomers,
                          selectedValue: _selectedCustomer,
                          onSelected: (val) =>
                              setState(() => _selectedCustomer = val),
                        );
                      },
                    ),
                    18.verticalSpace,

                    /// 2. Type of work selector
                    SelectableFieldTile(
                      label: 'Type of work',
                      value: _selectedWorkType,
                      placeholder: 'Select type of work',
                      onTap: () {
                        _showOptionPicker(
                          title: 'Select type of work',
                          options: _resolvedWorkTypes,
                          selectedValue: _selectedWorkType,
                          onSelected: (val) =>
                              setState(() => _selectedWorkType = val),
                        );
                      },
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
                      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
                      decoration: BoxDecoration(
                        color: AppColors.white,
                        borderRadius: BorderRadius.circular(20.r),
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
                        maxLines: 5,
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
                    18.verticalSpace,

                    /// 4. Info banner callout
                    _buildInfoBanner(),
                    24.verticalSpace,

                    /// 5. Primary Action Button: "Send to office"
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
                  fontWeight: FontWeight.w400,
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
                    text: '. Numbering, pricing, invoicing and scheduling all stay with the office.',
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
        onPressed: () {
          // Submit work order to office
          Navigator.of(context).maybePop();
        },
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primaryBlue,
          foregroundColor: AppColors.white,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(27.r),
          ),
        ),
        child: Text(
          'Create work order',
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
