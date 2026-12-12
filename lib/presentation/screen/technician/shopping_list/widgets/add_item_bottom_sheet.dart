import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_skeleton/data/api/api_caller.dart';
import 'package:flutter_skeleton/data/api/api_service.dart';
import 'package:flutter_skeleton/domain/interactor/technician_shopping_list_interactor.dart';
import 'package:flutter_skeleton/domain/model/technician_shopping_list_model.dart';
import 'package:flutter_skeleton/domain/repo/technician_routes_repo.dart';
import 'package:flutter_skeleton/presentation/screen/technician/dashboard/data_source/technician_routes_data_source_impl.dart';
import 'package:flutter_skeleton/presentation/service/toast.dart';
import 'package:flutter_skeleton/util/app_colors.dart';
import 'package:flutter_skeleton/util/app_typography.dart';
import 'package:get_it/get_it.dart';

/// T15 · Add item bottom sheet integrating GET /api/mob/technician/catalog-items
/// and POST /api/mob/technician/shopping-list.
class AddItemBottomSheet extends StatefulWidget {
  final String? stopId;
  final ValueChanged<ShoppingListItemDto>? onItemAdded;

  const AddItemBottomSheet({
    super.key,
    this.stopId,
    this.onItemAdded,
  });

  static Future<void> show(
    BuildContext context, {
    String? stopId,
    ValueChanged<ShoppingListItemDto>? onItemAdded,
  }) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => AddItemBottomSheet(
        stopId: stopId,
        onItemAdded: onItemAdded,
      ),
    );
  }

  @override
  State<AddItemBottomSheet> createState() => _AddItemBottomSheetState();
}

class _AddItemBottomSheetState extends State<AddItemBottomSheet> {
  final TextEditingController _searchController = TextEditingController();
  Timer? _debounce;
  int _searchSeq = 0;

  List<CatalogItemDto> _catalogProducts = const [];
  String? _priceNote;
  bool _isSearchingCatalog = true;
  bool _isSaving = false;

  int _quantity = 1;
  bool _notBilled = false;
  int? _selectedIndex;

  String? _pendingIdempotencyKey;
  String? _lastSignature;

  @override
  void initState() {
    super.initState();
    _loadCatalog('');
    _searchController.addListener(_onSearchChanged);
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _searchController.removeListener(_onSearchChanged);
    _searchController.dispose();
    super.dispose();
  }

  void _onSearchChanged() {
    if (_selectedIndex != null) {
      setState(() => _selectedIndex = null);
    } else {
      setState(() {});
    }
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 250), () {
      _loadCatalog(_searchController.text);
    });
  }

  Future<void> _loadCatalog(String query) async {
    final seq = ++_searchSeq;
    setState(() => _isSearchingCatalog = true);
    try {
      final trimmed = query.trim();
      final res = GetIt.I.isRegistered<SearchCatalogItems>()
          ? await GetIt.I.get<SearchCatalogItems>()(
              search: trimmed.isEmpty ? null : trimmed,
            )
          : await TechnicianRoutesRepo(TechnicianRoutesDataSourceImpl())
              .searchCatalogItems(
              search: trimmed.isEmpty ? null : trimmed,
            );
      if (!mounted || seq != _searchSeq) return;
      setState(() {
        _catalogProducts = res.data?.items ?? const [];
        _priceNote = res.data?.note ?? _priceNote;
        _isSearchingCatalog = false;
        _selectedIndex = null;
      });
    } catch (_) {
      if (!mounted || seq != _searchSeq) return;
      setState(() => _isSearchingCatalog = false);
    }
  }

  void _increment() {
    if (_isSaving) return;
    setState(() => _quantity++);
  }

  void _decrement() {
    if (_isSaving) return;
    if (_quantity > 1) {
      setState(() => _quantity--);
    }
  }

  void _showError(String msg) {
    if (GetIt.I.isRegistered<ToastService>()) {
      GetIt.I.get<ToastService>().errorToast(context, msg);
      return;
    }
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: const Color(0xFFDD5A5A),
        behavior: SnackBarBehavior.floating,
        content: Text(msg),
      ),
    );
  }

  Future<void> _onSavePressed() async {
    if (_isSaving) return;

    final selected = (_selectedIndex != null &&
            _selectedIndex! >= 0 &&
            _selectedIndex! < _catalogProducts.length)
        ? _catalogProducts[_selectedIndex!]
        : null;
    final customTitle = _searchController.text.trim();

    final name = selected?.name.trim().isNotEmpty == true
        ? selected!.name.trim()
        : customTitle;
    if (name.isEmpty) {
      _showError('Select a product or enter an item name.');
      return;
    }

    final productId = selected?.id?.trim();
    final isBilled = !_notBilled;
    final stopId = widget.stopId?.trim();

    final signature =
        '$name|${productId ?? ""}|$_quantity|$isBilled|${stopId ?? ""}';
    if (_lastSignature != signature || _pendingIdempotencyKey == null) {
      _lastSignature = signature;
      _pendingIdempotencyKey = ApiService.generateUuidV4();
    }
    final keyUuid = _pendingIdempotencyKey!;

    FocusScope.of(context).unfocus();
    setState(() => _isSaving = true);

    try {
      final res = GetIt.I.isRegistered<AddShoppingListItem>()
          ? await GetIt.I.get<AddShoppingListItem>()(
                name: name,
                productId: productId,
                quantity: _quantity,
                isBilled: isBilled,
                stopId: stopId,
                idempotencyKey: keyUuid,
              )
          : await TechnicianRoutesRepo(TechnicianRoutesDataSourceImpl())
              .addShoppingListItem(
                name: name,
                productId: productId,
                quantity: _quantity,
                isBilled: isBilled,
                stopId: stopId,
                idempotencyKey: keyUuid,
              );

      if (!mounted) return;

      if (res.success == false || res.item == null) {
        final msg = (res.message?.trim().isNotEmpty == true)
            ? res.message!.trim()
            : 'Unable to add item.';
        setState(() => _isSaving = false);
        _showError(msg);
        return;
      }

      _pendingIdempotencyKey = null;
      _lastSignature = null;
      setState(() => _isSaving = false);
      widget.onItemAdded?.call(res.item!);
      Navigator.of(context).maybePop();
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() => _isSaving = false);
      _showError(
        e.message.trim().isNotEmpty ? e.message.trim() : 'Unable to add item.',
      );
    } catch (_) {
      if (!mounted) return;
      setState(() => _isSaving = false);
      _showError('Something went wrong while adding the item.');
    }
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return Container(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.of(context).size.height * 0.88,
      ),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(28.r)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: EdgeInsets.only(bottom: bottomInset),
          child: SingleChildScrollView(
            physics: const ClampingScrollPhysics(),
            padding: EdgeInsets.fromLTRB(20.w, 12.h, 20.w, 24.h),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                /// Top Grey Drag Handle Pill
                Center(
                  child: Container(
                    width: 38.w,
                    height: 4.h,
                    decoration: BoxDecoration(
                      color: const Color(0xFFD8DFE7),
                      borderRadius: BorderRadius.circular(2.r),
                    ),
                  ),
                ),
                16.verticalSpace,

                /// Title "Add item" + circular close button (X)
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Add item',
                      style: TextStyle(
                        fontFamily: AppTypography.poppinsFont,
                        fontSize: 18.sp,
                        fontWeight: FontWeight.w800,
                        color: AppColors.darkNavy,
                      ),
                    ),
                    InkWell(
                      onTap: () => Navigator.of(context).maybePop(),
                      borderRadius: BorderRadius.circular(18.r),
                      child: Container(
                        width: 32.w,
                        height: 32.w,
                        decoration: const BoxDecoration(
                          color: Color(0xFFF1F4F8),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          Icons.close_rounded,
                          size: 18.w,
                          color: AppColors.darkNavy,
                        ),
                      ),
                    ),
                  ],
                ),
                16.verticalSpace,

                /// Search Field: "Search the product catalog"
                Container(
                  height: 48.h,
                  padding: EdgeInsets.symmetric(horizontal: 14.w),
                  decoration: BoxDecoration(
                    color: AppColors.white,
                    borderRadius: BorderRadius.circular(24.r),
                    border: Border.all(color: const Color(0xFFE5E9F0)),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.search_rounded,
                        size: 20.w,
                        color: const Color(0xFF9AA5B5),
                      ),
                      10.horizontalSpace,
                      Expanded(
                        child: TextField(
                          controller: _searchController,
                          enabled: !_isSaving,
                          style: TextStyle(
                            fontFamily: AppTypography.poppinsFont,
                            fontSize: 14.sp,
                            color: AppColors.darkNavy,
                          ),
                          decoration: InputDecoration(
                            hintText: 'Search the product catalog',
                            hintStyle: TextStyle(
                              fontFamily: AppTypography.poppinsFont,
                              fontSize: 13.sp,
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
                16.verticalSpace,

                /// Product Catalog Card with Dividers
                Container(
                  decoration: BoxDecoration(
                    color: AppColors.white,
                    borderRadius: BorderRadius.circular(18.r),
                    border: Border.all(color: const Color(0xFFEFF2F6)),
                  ),
                  child: _isSearchingCatalog
                      ? Padding(
                          padding: EdgeInsets.symmetric(vertical: 24.h),
                          child: const Center(
                            child: CircularProgressIndicator(
                              color: AppColors.primaryBlue,
                              strokeWidth: 2.2,
                            ),
                          ),
                        )
                      : _catalogProducts.isEmpty
                          ? Padding(
                              padding: EdgeInsets.symmetric(
                                horizontal: 16.w,
                                vertical: 20.h,
                              ),
                              child: Center(
                                child: Text(
                                  _searchController.text.trim().isEmpty
                                      ? 'Type a product or custom item name.'
                                      : 'No matching products in catalog.\nTap "Save" to add "${_searchController.text.trim()}".',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    fontFamily: AppTypography.poppinsFont,
                                    fontSize: 13.sp,
                                    color: const Color(0xFF7D8A99),
                                    height: 1.4,
                                  ),
                                ),
                              ),
                            )
                          : Column(
                              children: List.generate(
                                  _catalogProducts.length, (index) {
                                final product = _catalogProducts[index];
                                final isSelected = _selectedIndex == index;

                                return Column(
                                  children: [
                                    InkWell(
                                      onTap: _isSaving
                                          ? null
                                          : () {
                                              setState(() {
                                                _selectedIndex =
                                                    isSelected ? null : index;
                                              });
                                            },
                                      borderRadius: BorderRadius.vertical(
                                        top: index == 0
                                            ? Radius.circular(18.r)
                                            : Radius.zero,
                                        bottom: index ==
                                                _catalogProducts.length - 1
                                            ? Radius.circular(18.r)
                                            : Radius.zero,
                                      ),
                                      child: Container(
                                        color: isSelected
                                            ? AppColors.primaryBlue
                                                .withValues(alpha: 0.08)
                                            : Colors.transparent,
                                        padding: EdgeInsets.symmetric(
                                          horizontal: 16.w,
                                          vertical: 14.h,
                                        ),
                                        child: Row(
                                          mainAxisAlignment:
                                              MainAxisAlignment.spaceBetween,
                                          children: [
                                            Expanded(
                                              child: Text(
                                                product.name,
                                                style: TextStyle(
                                                  fontFamily: AppTypography
                                                      .poppinsFont,
                                                  fontSize: 14.sp,
                                                  fontWeight: FontWeight.w700,
                                                  color: isSelected
                                                      ? AppColors.primaryBlue
                                                      : AppColors.darkNavy,
                                                ),
                                              ),
                                            ),
                                            10.horizontalSpace,
                                            Text(
                                              product.formattedPrice,
                                              style: TextStyle(
                                                fontFamily:
                                                    AppTypography.poppinsFont,
                                                fontSize: 14.sp,
                                                fontWeight: FontWeight.w700,
                                                color: isSelected
                                                    ? AppColors.primaryBlue
                                                    : AppColors.darkNavy,
                                              ),
                                            ),
                                            if (isSelected) ...[
                                              8.horizontalSpace,
                                              Icon(
                                                Icons.check_circle_rounded,
                                                size: 18.w,
                                                color: AppColors.primaryBlue,
                                              ),
                                            ],
                                          ],
                                        ),
                                      ),
                                    ),
                                    if (index != _catalogProducts.length - 1)
                                      const Divider(
                                        height: 1,
                                        thickness: 1,
                                        color: Color(0xFFEFF2F6),
                                      ),
                                  ],
                                );
                              }),
                            ),
                ),

                if (_priceNote != null && _priceNote!.isNotEmpty) ...[
                  10.verticalSpace,
                  Text(
                    _priceNote!,
                    style: TextStyle(
                      fontFamily: AppTypography.poppinsFont,
                      fontSize: 11.5.sp,
                      color: const Color(0xFF7D8A99),
                    ),
                  ),
                ],
                20.verticalSpace,

                /// Quantity Row: "Quantity" with [-] count [+]
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Quantity',
                      style: TextStyle(
                        fontFamily: AppTypography.poppinsFont,
                        fontSize: 14.sp,
                        fontWeight: FontWeight.w700,
                        color: AppColors.darkNavy,
                      ),
                    ),
                    Row(
                      children: [
                        _buildCircleButton(
                          icon: Icons.remove_rounded,
                          onTap: _decrement,
                        ),
                        Padding(
                          padding: EdgeInsets.symmetric(horizontal: 16.w),
                          child: Text(
                            '$_quantity',
                            style: TextStyle(
                              fontFamily: AppTypography.poppinsFont,
                              fontSize: 16.sp,
                              fontWeight: FontWeight.w800,
                              color: AppColors.darkNavy,
                            ),
                          ),
                        ),
                        _buildCircleButton(
                          icon: Icons.add_rounded,
                          onTap: _increment,
                        ),
                      ],
                    ),
                  ],
                ),
                16.verticalSpace,

                /// Checkbox: "Add to shopping list only (not billed)"
                GestureDetector(
                  onTap: _isSaving
                      ? null
                      : () => setState(() => _notBilled = !_notBilled),
                  behavior: HitTestBehavior.opaque,
                  child: Row(
                    children: [
                      Container(
                        width: 22.w,
                        height: 22.w,
                        decoration: BoxDecoration(
                          color: _notBilled
                              ? AppColors.primaryBlue
                              : AppColors.white,
                          borderRadius: BorderRadius.circular(6.r),
                          border: Border.all(
                            color: _notBilled
                                ? AppColors.primaryBlue
                                : const Color(0xFFCBD5E1),
                            width: 1.8,
                          ),
                        ),
                        child: _notBilled
                            ? Icon(
                                Icons.check_rounded,
                                size: 16.w,
                                color: AppColors.white,
                              )
                            : null,
                      ),
                      12.horizontalSpace,
                      Text(
                        'Add to shopping list only (not billed)',
                        style: TextStyle(
                          fontFamily: AppTypography.poppinsFont,
                          fontSize: 13.sp,
                          fontWeight: FontWeight.w500,
                          color: AppColors.textGrey,
                        ),
                      ),
                    ],
                  ),
                ),
                24.verticalSpace,

                /// Blue Primary Button: "Save"
                SizedBox(
                  width: double.infinity,
                  height: 52.h,
                  child: ElevatedButton(
                    onPressed: _isSaving ? null : _onSavePressed,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primaryBlue,
                      disabledBackgroundColor:
                          AppColors.primaryBlue.withValues(alpha: 0.7),
                      foregroundColor: AppColors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(26.r),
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
                            'Save',
                            style: TextStyle(
                              fontFamily: AppTypography.poppinsFont,
                              fontSize: 16.sp,
                              fontWeight: FontWeight.w700,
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

  Widget _buildCircleButton({
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16.r),
      child: Container(
        width: 32.w,
        height: 32.w,
        decoration: const BoxDecoration(
          color: Color(0xFFF7FAFC),
          shape: BoxShape.circle,
        ),
        child: Center(
          child: Icon(
            icon,
            size: 16.w,
            color: AppColors.darkNavy,
          ),
        ),
      ),
    );
  }
}
