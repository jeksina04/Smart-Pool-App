import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_skeleton/data/api/api_caller.dart';
import 'package:flutter_skeleton/data/api/api_service.dart';
import 'package:flutter_skeleton/domain/interactor/interactor.dart';
import 'package:flutter_skeleton/domain/model/technician_end_of_day_model.dart';
import 'package:flutter_skeleton/presentation/custom/full_screen_loader.dart';
import 'package:flutter_skeleton/presentation/service/technician_location_tracker.dart';
import 'package:flutter_skeleton/presentation/service/technician_sync_service.dart';
import 'package:flutter_skeleton/util/app_assets.dart';
import 'package:flutter_skeleton/util/app_colors.dart';
import 'package:flutter_skeleton/util/app_typography.dart';
import 'package:get_it/get_it.dart';
import 'package:intl/intl.dart';

import 'flagged_for_office_screen.dart';
import 'items_used_today_screen.dart';
import 'widgets/my_day_header_bar.dart';

/// Screen: "End of day"
/// Summary of stops completed, paid hours, miles, un-synced items notice,
/// and items/invoices raised before finishing.
class EndOfDayScreen extends StatefulWidget {
  final bool initialSynced;

  const EndOfDayScreen({
    super.key,
    this.initialSynced = false,
  });

  @override
  State<EndOfDayScreen> createState() => _EndOfDayScreenState();
}

class _EndOfDayScreenState extends State<EndOfDayScreen> {
  bool _isLoading = true;
  bool _isSyncing = false;
  bool _isClockingOut = false;
  String? _errorMessage;
  String? _pendingSyncIdempotencyKey;
  String? _pendingClockOutIdempotencyKey;
  TechnicianEndOfDayData? _data;

  @override
  void initState() {
    super.initState();
    _fetchEndOfDay();
  }

  Future<void> _fetchEndOfDay() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final res = await GetIt.I.get<Interactor>().getTechnicianEndOfDay();
      if (!mounted) return;

      setState(() {
        _data = res.data;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _errorMessage = e is HttpException
            ? e.message
            : 'Unable to load End of day summary.';
      });
    }
  }

  TechnicianLocalQueueCounts get _localCounts =>
      TechnicianSyncService.instance.getLocalQueueCounts();

  int get _pendingCount => _localCounts.total;

  bool get _hasPendingWork => _pendingCount > 0;

  bool get _canEndDay =>
      !_isLoading &&
      _data != null &&
      !_hasPendingWork &&
      !_isSyncing &&
      !_isClockingOut;

  Future<void> _flushSyncQueue() async {
    if (_isSyncing) return;

    _pendingSyncIdempotencyKey ??= ApiService.generateUuidV4();

    setState(() {
      _isSyncing = true;
    });

    try {
      final outcome = await TechnicianSyncService.instance.syncNow(
        idempotencyKey: _pendingSyncIdempotencyKey,
      );
      if (!mounted) return;

      _pendingSyncIdempotencyKey = null;
      setState(() {
        if (outcome.allCleared) {
          _data?.serverSeesPending = 0;
        }
        _isSyncing = false;
      });

      final String toastMsg;
      if (outcome.rejectedMessages.isNotEmpty) {
        toastMsg = outcome.rejectedMessages.first;
      } else if (outcome.retryMessages.isNotEmpty) {
        toastMsg = outcome.retryMessages.first;
      } else if (outcome.allCleared) {
        toastMsg = 'Everything is synced with the office.';
      } else {
        toastMsg = 'Could not sync — try again when you have signal.';
      }

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(toastMsg),
          duration: const Duration(seconds: 3),
        ),
      );
      if (outcome.allCleared) {
        _fetchEndOfDay();
      }
    } catch (e) {
      if (!mounted) return;
      // Retain _pendingSyncIdempotencyKey so retries reuse the same UUID.
      setState(() {
        _isSyncing = false;
      });
      final msg = e is HttpException
          ? e.message
          : 'Could not sync — try again when you have signal.';
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(msg),
          duration: const Duration(seconds: 3),
        ),
      );
    }
  }

  Future<void> _clockOut() async {
    if (!_canEndDay) return;

    _pendingClockOutIdempotencyKey ??= ApiService.generateUuidV4();

    setState(() {
      _isClockingOut = true;
    });

    try {
      final res = await GetIt.I.get<Interactor>().clockOutTechnicianShift(
            idempotencyKey: _pendingClockOutIdempotencyKey,
          );
      if (!mounted) return;

      _pendingClockOutIdempotencyKey = null;
      GetIt.I.get<TechnicianLocationTracker>().stop();

      setState(() {
        if (res.data != null) {
          _data = res.data;
        }
        _isClockingOut = false;
      });

      if (res.data?.isOnShift == false || res.data == null) {
        Navigator.of(context).pop(true);
      }
    } catch (e) {
      if (!mounted) return;

      if (e is ApiException) {
        final codeUpper = (e.code ?? '').toUpperCase();
        final msgUpper = e.message.toUpperCase();
        if (e.statusCode == 409 ||
            codeUpper == 'NO_ACTIVE_SHIFT' ||
            msgUpper.contains('NO_ACTIVE_SHIFT')) {
          _pendingClockOutIdempotencyKey = null;
          GetIt.I.get<TechnicianLocationTracker>().stop();
          setState(() {
            _isClockingOut = false;
          });
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                e.message.isNotEmpty ? e.message : 'No active shift found.',
              ),
              duration: const Duration(seconds: 2),
            ),
          );
          Navigator.of(context).pop(true);
          return;
        }
      }

      // Retain _pendingClockOutIdempotencyKey so retries reuse the same UUID.
      setState(() {
        _isClockingOut = false;
      });
      final msg = e is HttpException
          ? e.message
          : 'Failed to end your day. Please try again.';
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(msg),
          duration: const Duration(seconds: 3),
        ),
      );
    }
  }

  String _formatDateLabel(String? rawDate) {
    if (rawDate == null || rawDate.isEmpty) {
      return DateFormat('EEEE d MMMM').format(DateTime.now());
    }
    try {
      final dateOnlyMatch =
          RegExp(r'^(\d{4})-(\d{2})-(\d{2})$').firstMatch(rawDate.trim());
      if (dateOnlyMatch != null) {
        final dt = DateTime(
          int.parse(dateOnlyMatch.group(1)!),
          int.parse(dateOnlyMatch.group(2)!),
          int.parse(dateOnlyMatch.group(3)!),
        );
        return DateFormat('EEEE d MMMM').format(dt);
      }
      return DateFormat('EEEE d MMMM').format(DateTime.parse(rawDate).toLocal());
    } catch (_) {
      return rawDate;
    }
  }

  String _formatHours(num? minutes) {
    final hours = (minutes ?? 0) / 60.0;
    return '${hours.toStringAsFixed(1)} h';
  }

  String _formatMiles(num? miles) {
    final value = miles ?? 0;
    return value.toStringAsFixed(1);
  }

  String _formatQty(num? quantity) {
    if (quantity == null) return '×0';
    final text =
        quantity % 1 == 0 ? quantity.toInt().toString() : quantity.toString();
    return '×$text';
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading && _data == null) {
      return const FullScreenLoader();
    }

    final dateLabel = _formatDateLabel(_data?.date);

    return Scaffold(
      backgroundColor: const Color(0xFFF7FAFC),
      body: SafeArea(
        child: Column(
          children: [
            // Top Header Bar with circular back button & title "End of day"
            MyDayHeaderBar(
              title: 'End of day',
              onBack: () => Navigator.of(context).maybePop(),
            ),

            Expanded(
              child: RefreshIndicator(
                onRefresh: _fetchEndOfDay,
                child: SingleChildScrollView(
                  physics: const AlwaysScrollableScrollPhysics(
                    parent: BouncingScrollPhysics(),
                  ),
                  padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 8.h),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (_errorMessage != null && _data == null) ...[
                        _buildErrorCard(),
                      ] else ...[
                        // 1. Top Card: Date & Stops completed
                        _buildStopsCompletedCard(dateLabel),
                        16.verticalSpace,

                        // 2. Three Stat Cards (Paid, On site, Miles)
                        _buildMetricsRow(),
                        24.verticalSpace,

                        // 3. Section Title: "Before you finish"
                        Text(
                          'Before you finish',
                          style: TextStyle(
                            fontFamily: AppTypography.poppinsFont,
                            fontSize: 18.sp,
                            fontWeight: FontWeight.w800,
                            color: AppColors.darkNavy,
                          ),
                        ),
                        14.verticalSpace,

                        // 4. Red pending warning or green synced banner + Sync now
                        if (_hasPendingWork) ...[
                          _buildSyncWarningBanner(_pendingCount),
                          14.verticalSpace,
                          _buildSyncNowButton(isPrimary: true),
                        ] else ...[
                          _buildSyncedSuccessBanner(),
                          14.verticalSpace,
                          _buildSyncNowButton(isPrimary: false),
                        ],
                        16.verticalSpace,

                        // 6. Action items card (Flagged for office, Items used today, Invoices raised)
                        _buildActionItemsCard(dateLabel),
                        24.verticalSpace,

                        // 7. "End my day" button (Disabled while pending work exists or active syncing)
                        _buildEndMyDayButton(),

                        // 8. Bottom explanation text (only when pending work exists)
                        if (_hasPendingWork) ...[
                          12.verticalSpace,
                          Padding(
                            padding: EdgeInsets.symmetric(horizontal: 4.w),
                            child: Text(
                              'Sync first. This is deliberate — a day of work stranded on a handset is the one thing that cannot be recovered from the office.',
                              style: TextStyle(
                                fontFamily: AppTypography.poppinsFont,
                                fontSize: 12.sp,
                                fontWeight: FontWeight.w400,
                                color: AppColors.textGrey,
                                height: 1.45,
                              ),
                            ),
                          ),
                        ],
                      ],
                      20.verticalSpace,
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildErrorCard() {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(20.w),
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
      child: Column(
        children: [
          Text(
            _errorMessage ?? 'Something went wrong',
            style: TextStyle(
              fontFamily: AppTypography.poppinsFont,
              fontSize: 13.5.sp,
              color: AppColors.darkNavy,
            ),
            textAlign: TextAlign.center,
          ),
          14.verticalSpace,
          ElevatedButton(
            onPressed: _fetchEndOfDay,
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primaryBlue,
              foregroundColor: AppColors.white,
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20.r),
              ),
            ),
            child: const Text('Retry'),
          ),
        ],
      ),
    );
  }

  Widget _buildStopsCompletedCard(String dateLabel) {
    final completed = _data?.stopsCompleted ?? 0;
    final total = _data?.stopsTotal ?? 0;

    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 24.h),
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
      child: Column(
        children: [
          Text(
            dateLabel,
            style: TextStyle(
              fontFamily: AppTypography.poppinsFont,
              fontSize: 13.5.sp,
              fontWeight: FontWeight.w500,
              color: AppColors.textGrey,
            ),
          ),
          8.verticalSpace,
          Text(
            '$completed of $total',
            style: TextStyle(
              fontFamily: AppTypography.poppinsFont,
              fontSize: 32.sp,
              fontWeight: FontWeight.w800,
              color: AppColors.darkNavy,
              height: 1.2,
            ),
          ),
          8.verticalSpace,
          Text(
            'stops completed',
            style: TextStyle(
              fontFamily: AppTypography.poppinsFont,
              fontSize: 13.sp,
              fontWeight: FontWeight.w400,
              color: AppColors.textGrey,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildMetricsRow() {
    return Row(
      children: [
        _buildMetricItem(
          label: 'Paid',
          value: _formatHours(_data?.paidMinutes),
        ),
        12.horizontalSpace,
        _buildMetricItem(
          label: 'On site',
          value: _formatHours(_data?.onSiteMinutes),
        ),
        12.horizontalSpace,
        _buildMetricItem(
          label: 'Miles',
          value: _formatMiles(_data?.miles),
        ),
      ],
    );
  }

  Widget _buildMetricItem({required String label, required String value}) {
    return Expanded(
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 14.h),
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(18.r),
          boxShadow: const [
            BoxShadow(
              color: Color(0x08102A50),
              blurRadius: 10,
              offset: Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              label,
              style: TextStyle(
                fontFamily: AppTypography.poppinsFont,
                fontSize: 12.sp,
                fontWeight: FontWeight.w500,
                color: AppColors.textGrey,
              ),
            ),
            4.verticalSpace,
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                value,
                style: TextStyle(
                  fontFamily: AppTypography.poppinsFont,
                  fontSize: 21.sp,
                  fontWeight: FontWeight.w800,
                  color: AppColors.darkNavy,
                  height: 1.15,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSyncedSuccessBanner() {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 14.h),
      decoration: BoxDecoration(
        color: const Color(0xFFE8F6EE),
        borderRadius: BorderRadius.circular(16.r),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: EdgeInsets.only(top: 2.h),
            child: Icon(
              Icons.check_rounded,
              size: 16.w,
              color: const Color(0xFF0F7645),
            ),
          ),
          10.horizontalSpace,
          Expanded(
            child: Text(
              'Everything is synced. Nothing is left on this phone.',
              style: TextStyle(
                fontFamily: AppTypography.poppinsFont,
                fontSize: 12.5.sp,
                fontWeight: FontWeight.w600,
                color: const Color(0xFF0F7645),
                height: 1.4,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSyncWarningBanner(int pendingCount) {
    final counts = _localCounts;
    final parts = <String>[
      if (counts.jobs > 0) '${counts.jobs} ${counts.jobs == 1 ? 'job' : 'jobs'}',
      if (counts.photos > 0)
        '${counts.photos} ${counts.photos == 1 ? 'photo' : 'photos'}',
      if (counts.items > 0)
        '${counts.items} ${counts.items == 1 ? 'item' : 'items'}',
    ];
    final summary = parts.isNotEmpty
        ? '${parts.join(' and ')} ${pendingCount == 1 ? 'is' : 'are'} still on this phone. '
        : '$pendingCount pending ${pendingCount == 1 ? 'item is' : 'items are'} still on this phone. ';

    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 14.h),
      decoration: BoxDecoration(
        color: const Color(0xFFFDF0F0),
        borderRadius: BorderRadius.circular(16.r),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: EdgeInsets.only(top: 2.h),
            child: Text(
              '⌂',
              style: TextStyle(
                fontSize: 11.sp,
                color: const Color(0xFFC5221F),
              ),
            ),
          ),
          8.horizontalSpace,
          Expanded(
            child: RichText(
              text: TextSpan(
                style: TextStyle(
                  fontFamily: AppTypography.poppinsFont,
                  fontSize: 12.sp,
                  color: const Color(0xFF901815),
                  height: 1.45,
                ),
                children: [
                  TextSpan(
                    text: summary,
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                  const TextSpan(
                    text:
                        'If you end your day now they stay here until you are next online — and nobody in the office can see today’s work.',
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSyncNowButton({required bool isPrimary}) {
    final bgColor = isPrimary ? AppColors.primaryBlue : AppColors.white;
    final fgColor = isPrimary ? AppColors.white : AppColors.primaryBlue;

    return SizedBox(
      width: double.infinity,
      height: 52.h,
      child: OutlinedButton(
        onPressed: _isSyncing ? null : _flushSyncQueue,
        style: OutlinedButton.styleFrom(
          backgroundColor: bgColor,
          foregroundColor: fgColor,
          side: isPrimary
              ? BorderSide.none
              : const BorderSide(color: AppColors.primaryBlue, width: 1.5),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(26.r),
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (_isSyncing) ...[
              SizedBox(
                width: 18.w,
                height: 18.w,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: fgColor,
                ),
              ),
              10.horizontalSpace,
              Text(
                'Syncing...',
                style: TextStyle(
                  fontFamily: AppTypography.poppinsFont,
                  fontSize: 16.sp,
                  fontWeight: FontWeight.w700,
                  color: fgColor,
                ),
              ),
            ] else ...[
              SvgPicture.asset(
                AppAssets.icSync,
                width: 19.w,
                height: 19.w,
                colorFilter: ColorFilter.mode(fgColor, BlendMode.srcIn),
              ),
              10.horizontalSpace,
              Text(
                'Sync now',
                style: TextStyle(
                  fontFamily: AppTypography.poppinsFont,
                  fontSize: 16.sp,
                  fontWeight: FontWeight.w700,
                  color: fgColor,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildActionItemsCard(String dateLabel) {
    final flaggedList = _data?.flaggedForOffice ?? const [];
    final flaggedSubtitle = flaggedList.isEmpty
        ? '0 — None today'
        : () {
            final first = flaggedList.first;
            final who = first.customerName ?? 'Issue';
            final note = (first.text != null && first.text!.isNotEmpty)
                ? ', ${first.text}'
                : '';
            return '${flaggedList.length} — $who$note';
          }();

    final itemsUsed = _data?.itemsUsedToday ?? const [];
    final itemsSubtitle = itemsUsed.isEmpty
        ? 'None today'
        : itemsUsed
            .map((e) => '${e.name ?? 'Item'} ${_formatQty(e.quantity)}')
            .join(' · ');

    final draftsCount = _data?.invoicesRaised?.drafts ?? 0;
    final invoicesSubtitle =
        '$draftsCount ${draftsCount == 1 ? 'draft' : 'drafts'} sent to the office';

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
      child: Column(
        children: [
          // 1. Flagged for the office
          _buildActionItemRow(
            iconAsset: AppAssets.icAlert,
            title: 'Flagged for the office',
            subtitle: flaggedSubtitle,
            showChevron: true,
            onTap: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => FlaggedForOfficeScreen(
                    dateLabel: dateLabel,
                    items: flaggedList,
                  ),
                ),
              );
            },
          ),
          const Divider(height: 1, thickness: 1, color: Color(0xFFF0F3F6)),

          // 2. Items used today
          _buildActionItemRow(
            iconAsset: AppAssets.icShoppingList,
            title: 'Items used today',
            subtitle: itemsSubtitle,
            showChevron: true,
            onTap: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => ItemsUsedTodayScreen(
                    dateLabel: dateLabel,
                    stopsCount: _data?.stopsCompleted,
                    itemsByCustomer: _data?.itemsUsedByCustomer,
                    itemsUsedToday: itemsUsed,
                  ),
                ),
              );
            },
          ),
          const Divider(height: 1, thickness: 1, color: Color(0xFFF0F3F6)),

          // 3. Invoices raised
          _buildActionItemRow(
            iconAsset: AppAssets.icDocument,
            title: 'Invoices raised',
            subtitle: invoicesSubtitle,
            showChevron: false,
          ),
        ],
      ),
    );
  }

  Widget _buildActionItemRow({
    required String iconAsset,
    required String title,
    required String subtitle,
    required bool showChevron,
    VoidCallback? onTap,
  }) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 14.h),
        child: Row(
          children: [
            Container(
              width: 40.w,
              height: 40.w,
              decoration: BoxDecoration(
                color: const Color(0xFFEDF4FE),
                borderRadius: BorderRadius.circular(12.r),
              ),
              child: Center(
                child: SvgPicture.asset(
                  iconAsset,
                  width: 20.w,
                  height: 20.w,
                  colorFilter: const ColorFilter.mode(
                    AppColors.primaryBlue,
                    BlendMode.srcIn,
                  ),
                ),
              ),
            ),
            14.horizontalSpace,
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontFamily: AppTypography.poppinsFont,
                      fontSize: 14.5.sp,
                      fontWeight: FontWeight.w700,
                      color: AppColors.darkNavy,
                    ),
                  ),
                  3.verticalSpace,
                  Text(
                    subtitle,
                    style: TextStyle(
                      fontFamily: AppTypography.poppinsFont,
                      fontSize: 12.sp,
                      fontWeight: FontWeight.w400,
                      color: AppColors.textGrey,
                    ),
                  ),
                ],
              ),
            ),
            if (showChevron) ...[
              6.horizontalSpace,
              Icon(
                Icons.chevron_right_rounded,
                size: 20.w,
                color: const Color(0xFF9AA5B5),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildEndMyDayButton() {
    final enabled = _canEndDay;
    final fgColor = enabled ? AppColors.white : const Color(0xFF98A6B8);

    return Container(
      width: double.infinity,
      height: 52.h,
      decoration: BoxDecoration(
        color: enabled ? AppColors.primaryBlue : const Color(0xFFD9E2EC),
        borderRadius: BorderRadius.circular(26.r),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: enabled ? _clockOut : null,
          borderRadius: BorderRadius.circular(26.r),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (_isClockingOut) ...[
                SizedBox(
                  width: 18.w,
                  height: 18.w,
                  child: const CircularProgressIndicator(
                    strokeWidth: 2,
                    color: AppColors.white,
                  ),
                ),
                10.horizontalSpace,
                Text(
                  'Ending day...',
                  style: TextStyle(
                    fontFamily: AppTypography.poppinsFont,
                    fontSize: 15.5.sp,
                    fontWeight: FontWeight.w700,
                    color: AppColors.white,
                  ),
                ),
              ] else ...[
                SvgPicture.asset(
                  AppAssets.icClock,
                  width: 18.w,
                  height: 18.w,
                  colorFilter: ColorFilter.mode(fgColor, BlendMode.srcIn),
                ),
                10.horizontalSpace,
                Text(
                  'End my day',
                  style: TextStyle(
                    fontFamily: AppTypography.poppinsFont,
                    fontSize: 15.5.sp,
                    fontWeight: FontWeight.w700,
                    color: fgColor,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
