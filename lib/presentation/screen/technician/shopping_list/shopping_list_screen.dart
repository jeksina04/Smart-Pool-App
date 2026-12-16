import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_skeleton/data/api/api_caller.dart';
import 'package:flutter_skeleton/data/api/api_service.dart';
import 'package:flutter_skeleton/data/storage/storage.dart';
import 'package:flutter_skeleton/domain/interactor/technician_shopping_list_interactor.dart';
import 'package:flutter_skeleton/domain/model/technician_shopping_list_model.dart';
import 'package:flutter_skeleton/domain/repo/technician_routes_repo.dart';
import 'package:flutter_skeleton/presentation/custom/full_screen_loader.dart';
import 'package:flutter_skeleton/presentation/screen/technician/dashboard/data_source/technician_routes_data_source_impl.dart';
import 'package:flutter_skeleton/presentation/service/toast.dart';
import 'package:flutter_skeleton/util/app_assets.dart';
import 'package:flutter_skeleton/util/app_colors.dart';
import 'package:flutter_skeleton/util/app_typography.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get_it/get_it.dart';

import 'widgets/add_item_bottom_sheet.dart';
import 'widgets/shopping_item_row.dart';
import 'widgets/shopping_list_header_bar.dart';

class ShoppingListPopResult {
  final String? stopId;
  final List<ShoppingListItemDto> items;
  final Set<String> toggledItemIds;

  const ShoppingListPopResult({
    this.stopId,
    this.items = const [],
    this.toggledItemIds = const {},
  });
}

/// Screen: "T14 · Items needed / Shopping List"
/// Loads GET /api/mob/technician/shopping-list(?stopId=...), toggles installed
/// status via PATCH /api/mob/technician/shopping-list/{id}, and opens T15
/// AddItemBottomSheet to search catalog items and add new lines.
class ShoppingListScreen extends StatefulWidget {
  final String? stopId;
  final String? visitId;
  final String? workOrderId;
  final String? customerName;
  final List<ShoppingListItemDto> initialSelectedItems;

  const ShoppingListScreen({
    super.key,
    this.stopId,
    this.visitId,
    this.workOrderId,
    this.customerName,
    this.initialSelectedItems = const [],
  });

  @override
  State<ShoppingListScreen> createState() => _ShoppingListScreenState();
}

class _ShoppingListScreenState extends State<ShoppingListScreen> {
  List<ShoppingListItemDto> _items = [];
  List<ShoppingListItemDto> _notes = [];
  String? _resolvedStopId;
  int? _billedInstalledTotalInCents;

  bool _isLoading = true;
  String? _errorMessage;
  final Set<String> _updatingItemIds = {};
  final Set<String> _sessionToggledIds = {};

  @override
  void initState() {
    super.initState();
    for (final selected in widget.initialSelectedItems) {
      final id = selected.id?.trim() ?? '';
      if (id.isNotEmpty && selected.installed) {
        _sessionToggledIds.add(id);
      }
    }
    _resolvedStopId = _resolveInitialStopId();
    _loadShoppingList();
  }

  String? _resolveInitialStopId() {
    final direct = widget.stopId?.trim();
    if (direct != null && direct.isNotEmpty) return direct;

    final visit = widget.visitId?.trim();
    final name = widget.customerName?.trim();
    if ((visit == null || visit.isEmpty) && (name == null || name.isEmpty)) {
      return null;
    }
    try {
      if (GetIt.I.isRegistered<StorageService>()) {
        return GetIt.I
            .get<StorageService>()
            .todayRoutes
            ?.data
            ?.resolveLinkIds(visitId: visit, customerName: name)
            .stopId;
      }
    } catch (_) {}
    return null;
  }

  Future<ShoppingListResModel> _fetchShoppingListApi() {
    final stopId = _resolvedStopId;
    if (GetIt.I.isRegistered<GetTechnicianShoppingList>()) {
      return GetIt.I.get<GetTechnicianShoppingList>()(
        stopId: (stopId != null && stopId.isNotEmpty) ? stopId : null,
      );
    }
    return TechnicianRoutesRepo(TechnicianRoutesDataSourceImpl())
        .getShoppingList(
      stopId: (stopId != null && stopId.isNotEmpty) ? stopId : null,
    );
  }

  Future<void> _loadShoppingList({bool showFullLoader = true}) async {
    if (showFullLoader && _items.isEmpty && _notes.isEmpty) {
      setState(() {
        _isLoading = true;
        _errorMessage = null;
      });
    }

    try {
      final res = await _fetchShoppingListApi();
      if (!mounted) return;

      final data = res.data;
      if (data == null) {
        setState(() {
          _isLoading = false;
          _errorMessage = res.message?.trim().isNotEmpty == true
              ? res.message!.trim()
              : 'Unable to load items needed.';
        });
        return;
      }

      final mergedItems = List<ShoppingListItemDto>.from(data.items);
      final prepended = <ShoppingListItemDto>[];
      for (final selected in widget.initialSelectedItems) {
        final selectedId = selected.id?.trim() ?? '';
        if (selectedId.isEmpty) continue;
        final existingIdx =
            mergedItems.indexWhere((e) => e.id?.trim() == selectedId);
        if (existingIdx < 0) {
          prepended.add(
            selected.installed
                ? selected
                : selected.copyWith(installed: true, status: 'used'),
          );
        } else if (!mergedItems[existingIdx].installed &&
            _sessionToggledIds.contains(selectedId)) {
          mergedItems[existingIdx] = mergedItems[existingIdx]
              .copyWith(installed: true, status: 'used');
        }
      }
      if (prepended.isNotEmpty) {
        mergedItems.insertAll(0, prepended);
      }

      setState(() {
        _resolvedStopId = data.stopId?.trim().isNotEmpty == true
            ? data.stopId!.trim()
            : _resolvedStopId;
        _items = mergedItems;
        _notes = List<ShoppingListItemDto>.from(data.notes);
        _billedInstalledTotalInCents = data.billedInstalledTotalInCents ??
            _computeBilledInstalledTotal(_items);
        _isLoading = false;
        _errorMessage = null;
      });
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _errorMessage = e.message.trim().isNotEmpty
            ? e.message.trim()
            : 'Unable to load items needed.';
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _errorMessage = 'Something went wrong while loading items.';
      });
    }
  }

  int _computeBilledInstalledTotal(List<ShoppingListItemDto> items) {
    return items.fold<int>(
      0,
      (sum, item) =>
          sum +
          ((item.installed && item.isBilled)
              ? (item.resolvedAmountInCents ?? 0)
              : 0),
    );
  }

  void _showErrorToast(String message) {
    if (GetIt.I.isRegistered<ToastService>()) {
      GetIt.I.get<ToastService>().errorToast(context, message);
      return;
    }
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: const Color(0xFFDD5A5A),
        behavior: SnackBarBehavior.floating,
        content: Text(message),
      ),
    );
  }

  Future<void> _toggleItem(int index, bool newValue) async {
    if (index < 0 || index >= _items.length) return;
    final current = _items[index];
    final itemId = current.id?.trim();

    if (itemId == null || itemId.isEmpty) return;
    if (_updatingItemIds.contains(itemId)) return;

    final nextStatus = newValue
        ? 'used'
        : (current.status != 'used' ? current.status : 'needed');
    final idempotencyKey = ApiService.generateUuidV4();

    // Optimistic update
    final previousItems = List<ShoppingListItemDto>.from(_items);
    final previousTotal = _billedInstalledTotalInCents;
    setState(() {
      _updatingItemIds.add(itemId);
      _items[index] = current.copyWith(
        installed: newValue,
        status: nextStatus,
      );
      _billedInstalledTotalInCents = _computeBilledInstalledTotal(_items);
    });

    try {
      final res = GetIt.I.isRegistered<UpdateShoppingListItemStatus>()
          ? await GetIt.I.get<UpdateShoppingListItemStatus>()(
                itemId: itemId,
                status: nextStatus,
                idempotencyKey: idempotencyKey,
              )
          : await TechnicianRoutesRepo(TechnicianRoutesDataSourceImpl())
              .updateShoppingListItemStatus(
                itemId: itemId,
                status: nextStatus,
                idempotencyKey: idempotencyKey,
              );

      if (!mounted) return;
      final updated = res.item;
      setState(() {
        _updatingItemIds.remove(itemId);
        _sessionToggledIds.add(itemId);
        if (updated != null) {
          final currentIndex =
              _items.indexWhere((element) => element.id == itemId);
          if (currentIndex >= 0) {
            _items[currentIndex] = updated;
          }
          _billedInstalledTotalInCents = _computeBilledInstalledTotal(_items);
        }
      });
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() {
        _updatingItemIds.remove(itemId);
        _items = previousItems;
        _billedInstalledTotalInCents = previousTotal;
      });
      _showErrorToast(
        e.message.trim().isNotEmpty
            ? e.message.trim()
            : 'Unable to update item status.',
      );
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _updatingItemIds.remove(itemId);
        _items = previousItems;
        _billedInstalledTotalInCents = previousTotal;
      });
      _showErrorToast('Something went wrong while updating item status.');
    }
  }

  void _onItemAdded(ShoppingListItemDto item) {
    setState(() {
      if (item.isNoteOnly) {
        _notes = [..._notes, item];
      } else {
        final addedId = item.id?.trim() ?? '';
        if (addedId.isNotEmpty) {
          _sessionToggledIds.add(addedId);
        }
        _items = [..._items, item];
        _billedInstalledTotalInCents = _computeBilledInstalledTotal(_items);
      }
    });
  }

  ShoppingListPopResult _buildPopResult() {
    return ShoppingListPopResult(
      stopId: _resolvedStopId,
      items: List<ShoppingListItemDto>.from(_items),
      toggledItemIds: Set<String>.from(_sessionToggledIds),
    );
  }

  void _showAddItemDialog() {
    AddItemBottomSheet.show(
      context,
      stopId: _resolvedStopId,
      onItemAdded: _onItemAdded,
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading && _items.isEmpty && _notes.isEmpty) {
      return const FullScreenLoader();
    }

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) {
          Navigator.of(context).pop(_buildPopResult());
        }
      },
      child: Scaffold(
        backgroundColor: const Color(0xFFF7FAFC),
        body: SafeArea(
          child: Column(
            children: [
              /// Header bar with back button, title, and + button
              ShoppingListHeaderBar(
                onBack: () => Navigator.of(context).pop(_buildPopResult()),
                onAdd: _showAddItemDialog,
              ),

            /// Body Content
            Expanded(
              child: _errorMessage != null && _items.isEmpty && _notes.isEmpty
                  ? _buildErrorState()
                  : RefreshIndicator(
                      color: AppColors.primaryBlue,
                      onRefresh: () =>
                          _loadShoppingList(showFullLoader: false),
                      child: SingleChildScrollView(
                        physics: const AlwaysScrollableScrollPhysics(
                          parent: BouncingScrollPhysics(),
                        ),
                        padding: EdgeInsets.symmetric(
                          horizontal: 20.w,
                          vertical: 8.h,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            /// Explanation hint row
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Expanded(
                                  child: Text(
                                    'Mark an item installed and it joins this visit\'s bill.',
                                    style: TextStyle(
                                      fontFamily: AppTypography.poppinsFont,
                                      fontSize: 13.sp,
                                      fontWeight: FontWeight.w400,
                                      color: AppColors.textGrey,
                                      height: 1.35,
                                    ),
                                  ),
                                ),
                                12.horizontalSpace,
                                Padding(
                                  padding: EdgeInsets.only(top: 2.h),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(
                                        Icons.chevron_right_rounded,
                                        size: 14.w,
                                        color: const Color(0xFF9AA5B5),
                                      ),
                                      2.horizontalSpace,
                                      Text(
                                        'swipe or\ntap',
                                        textAlign: TextAlign.start,
                                        style: TextStyle(
                                          fontFamily: AppTypography.poppinsFont,
                                          fontSize: 11.sp,
                                          fontWeight: FontWeight.w400,
                                          color: AppColors.textGrey,
                                          height: 1.15,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            16.verticalSpace,

                            /// Billable items card container
                            _buildItemsCard(),
                            24.verticalSpace,

                            /// Section Title: "Notes (non-billable)"
                            Text(
                              'Notes (non-billable)',
                              style: TextStyle(
                                fontFamily: AppTypography.poppinsFont,
                                fontSize: 18.sp,
                                fontWeight: FontWeight.w800,
                                color: AppColors.darkNavy,
                              ),
                            ),
                            12.verticalSpace,

                            /// Non-billable Notes List
                            _buildNotesSection(),
                            14.verticalSpace,

                            /// Read-only price note pill banner
                            Container(
                              width: double.infinity,
                              padding: EdgeInsets.all(14.w),
                              decoration: BoxDecoration(
                                color: const Color(0xFFEBF2FD),
                                borderRadius: BorderRadius.circular(12.r),
                              ),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.center,
                                children: [
                                  SvgPicture.asset(
                                    AppAssets.icLock,
                                    width: 15.w,
                                    height: 15.w,
                                    colorFilter: const ColorFilter.mode(
                                      Color(0xFF1B6BD8),
                                      BlendMode.srcIn,
                                    ),
                                  ),
                                  8.horizontalSpace,
                                  Expanded(
                                    child: Text(
                                      'Prices are set by the owner and read-only for technicians.',
                                      style: TextStyle(
                                        fontFamily: AppTypography.poppinsFont,
                                        fontSize: 12.sp,
                                        fontWeight: FontWeight.w600,
                                        color: const Color(0xFF1B6BD8),
                                        height: 1.3,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            32.verticalSpace,

                            /// Bottom "+ Add Item" pill button (opens T15)
                            _buildAddItemButton(),
                            16.verticalSpace,
                          ],
                        ),
                      ),
                    ),
            ),
          ],
        ),
      ),
    ),
    );
  }

  Widget _buildErrorState() {
    return Center(
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 24.w),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SvgPicture.asset(
              AppAssets.icShoppingList,
              width: 38.w,
              height: 38.w,
              colorFilter: const ColorFilter.mode(
                Color(0xFF9AA5B5),
                BlendMode.srcIn,
              ),
            ),
            12.verticalSpace,
            Text(
              _errorMessage ?? 'Unable to load items needed.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: AppTypography.poppinsFont,
                fontSize: 13.5.sp,
                color: AppColors.textGrey,
              ),
            ),
            16.verticalSpace,
            ElevatedButton(
              onPressed: () => _loadShoppingList(),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primaryBlue,
                foregroundColor: AppColors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12.r),
                ),
                padding: EdgeInsets.symmetric(
                  horizontal: 22.w,
                  vertical: 10.h,
                ),
              ),
              child: Text(
                'Retry',
                style: TextStyle(
                  fontFamily: AppTypography.poppinsFont,
                  fontSize: 13.5.sp,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildItemsCard() {
    final totalCents = _billedInstalledTotalInCents;

    return Container(
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(20.r),
        boxShadow: const [
          BoxShadow(
            color: Color(0x08102A50),
            blurRadius: 10,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20.r),
        child: Column(
          children: [
            if (_items.isEmpty)
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 20.h),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    'No items needed yet.',
                    style: TextStyle(
                      fontFamily: AppTypography.poppinsFont,
                      fontSize: 13.5.sp,
                      color: AppColors.textGrey,
                    ),
                  ),
                ),
              )
            else
              ...List.generate(_items.length, (index) {
                final item = _items[index];
                final itemId = item.id?.trim() ?? '';
                return Column(
                  children: [
                    ShoppingItemRow(
                      item: item,
                      isUpdating: _updatingItemIds.contains(itemId),
                      onToggle: (val) => _toggleItem(index, val),
                    ),
                    if (index != _items.length - 1 || totalCents != null)
                      const Divider(
                        height: 1,
                        thickness: 1,
                        color: Color(0xFFF0F3F6),
                      ),
                  ],
                );
              }),
            if (totalCents != null && (_items.isNotEmpty || totalCents > 0))
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 13.h),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Visit total of installed items',
                      style: TextStyle(
                        fontFamily: AppTypography.poppinsFont,
                        fontSize: 12.5.sp,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textGrey,
                      ),
                    ),
                    Text(
                      formatCentsAsDollars(totalCents),
                      style: TextStyle(
                        fontFamily: AppTypography.poppinsFont,
                        fontSize: 14.sp,
                        fontWeight: FontWeight.w700,
                        color: AppColors.darkNavy,
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildNotesSection() {
    if (_notes.isEmpty) {
      return Container(
        width: double.infinity,
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 14.h),
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(18.r),
          boxShadow: const [
            BoxShadow(
              color: Color(0x08102A50),
              blurRadius: 8,
              offset: Offset(0, 2),
            ),
          ],
        ),
        child: Text(
          'No non-billable notes.',
          style: TextStyle(
            fontFamily: AppTypography.poppinsFont,
            fontSize: 13.sp,
            color: AppColors.textGrey,
          ),
        ),
      );
    }

    return Column(
      children: List.generate(_notes.length, (index) {
        final note = _notes[index];
        return Padding(
          padding: EdgeInsets.only(
            bottom: index == _notes.length - 1 ? 0 : 10.h,
          ),
          child: Container(
            width: double.infinity,
            padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 14.h),
            decoration: BoxDecoration(
              color: AppColors.white,
              borderRadius: BorderRadius.circular(18.r),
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
                Container(
                  width: 38.w,
                  height: 38.w,
                  decoration: BoxDecoration(
                    color: const Color(0xFFE9F1FE),
                    borderRadius: BorderRadius.circular(10.r),
                  ),
                  child: Center(
                    child: SvgPicture.asset(
                      AppAssets.icRepair,
                      width: 18.w,
                      height: 18.w,
                      colorFilter: const ColorFilter.mode(
                        AppColors.primaryBlue,
                        BlendMode.srcIn,
                      ),
                    ),
                  ),
                ),
                14.horizontalSpace,
                Expanded(
                  child: Text(
                    note.displayTitle,
                    style: TextStyle(
                      fontFamily: AppTypography.poppinsFont,
                      fontSize: 14.sp,
                      fontWeight: FontWeight.w700,
                      color: AppColors.darkNavy,
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      }),
    );
  }

  Widget _buildAddItemButton() {
    return Container(
      width: double.infinity,
      height: 52.h,
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(26.r),
        boxShadow: const [
          BoxShadow(
            color: Color(0x08102A50),
            blurRadius: 8,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: _showAddItemDialog,
          borderRadius: BorderRadius.circular(26.r),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.add_rounded,
                size: 20.w,
                color: AppColors.darkNavy,
              ),
              8.horizontalSpace,
              Text(
                'Add Item',
                style: TextStyle(
                  fontFamily: AppTypography.poppinsFont,
                  fontSize: 15.sp,
                  fontWeight: FontWeight.w700,
                  color: AppColors.darkNavy,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
