import 'dart:async';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get_it/get_it.dart';
import 'package:intl/intl.dart';

import 'package:flutter_skeleton/data/api/api_caller.dart';
import 'package:flutter_skeleton/data/api/api_service.dart';
import 'package:flutter_skeleton/data/storage/storage.dart';
import 'package:flutter_skeleton/domain/interactor/interactor.dart';
import 'package:flutter_skeleton/domain/model/technician_current_shift_model.dart';
import 'package:flutter_skeleton/domain/model/technician_today_routes_model.dart';
import 'package:flutter_skeleton/presentation/custom/full_screen_loader.dart';
import 'package:flutter_skeleton/presentation/service/navigation.dart';
import 'package:flutter_skeleton/presentation/service/technician_location_tracker.dart';
import 'package:flutter_skeleton/util/app_assets.dart';
import 'package:flutter_skeleton/util/app_colors.dart';
import 'package:flutter_skeleton/util/app_typography.dart';

import 'end_of_day_screen.dart';
import 'my_day_break_screen.dart';
import 'widgets/break_section_widgets.dart';
import 'widgets/my_day_header_bar.dart';

/// Screen: "My day"
/// Tracking technician hours, travel, customer site tasks, breaks, and state location.
/// Data is populated via GET /api/mob/technician/shifts/current and clock-in POST
class MyDayScreen extends StatefulWidget {
  final bool initialDayStarted;

  const MyDayScreen({
    super.key,
    this.initialDayStarted = false,
  });

  @override
  State<MyDayScreen> createState() => _MyDayScreenState();
}

class _MyDayScreenState extends State<MyDayScreen> {
  final ScrollController _scrollController = ScrollController();
  bool _isLoading = false;
  bool _isClockingIn = false;
  bool _isSubmittingBreak = false;
  String? _errorMessage;
  String? _pendingClockInIdempotencyKey;
  String? _pendingBreakIdempotencyKey;
  String? _pendingBreakAction;
  TechnicianCurrentShiftData? _shiftData;
  TechnicianTodayRoutesData? _routesData;

  // Local state toggles / overrides
  bool _localCrossedStateLine = false;

  // Break timer ticker
  Timer? _breakTimer;
  Duration _breakElapsed = Duration.zero;

  @override
  void initState() {
    super.initState();
    _routesData = GetIt.I.get<StorageService>().todayRoutes?.data;
    _fetchCurrentShift();
  }

  @override
  void dispose() {
    _breakTimer?.cancel();
    _scrollController.dispose();
    super.dispose();
  }

  void _scrollToTop() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && _scrollController.hasClients) {
        _scrollController.jumpTo(0);
      }
    });
  }

  void _startBreakTimerIfNeeded(DateTime? breakStart) {
    _breakTimer?.cancel();
    if (breakStart == null) {
      _breakElapsed = Duration.zero;
      return;
    }

    _breakElapsed = DateTime.now().difference(breakStart);
    if (_breakElapsed.isNegative) _breakElapsed = Duration.zero;

    _breakTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) {
        setState(() {
          _breakElapsed = DateTime.now().difference(breakStart);
          if (_breakElapsed.isNegative) _breakElapsed = Duration.zero;
        });
      }
    });
  }

  void _applyShiftData(TechnicianCurrentShiftData data) {
    _shiftData = data;
    _localCrossedStateLine = data.crossedStateLine ?? false;
    GetIt.I.get<TechnicianLocationTracker>().syncWithShift(data);

    if (_isOnBreak && data.onBreakSince != null) {
      try {
        final parsedBreak = DateTime.parse(data.onBreakSince!).toLocal();
        _startBreakTimerIfNeeded(parsedBreak);
      } catch (_) {}
    } else {
      _breakTimer?.cancel();
      _breakElapsed = Duration.zero;
    }
  }

  Future<void> _fetchCurrentShift() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final res = await GetIt.I.get<Interactor>().getTechnicianCurrentShift();
      if (!mounted) return;

      if (res.data != null) {
        _applyShiftData(res.data!);
      }
      setState(() {
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _errorMessage = e.toString();
      });
    }
  }

  Future<void> _clockIn() async {
    if (_isClockingIn) return;

    // Generate a new UUID per tap and reuse it on retry
    _pendingClockInIdempotencyKey ??= ApiService.generateUuidV4();
    final deviceModel = Platform.isIOS ? 'iPhone' : 'Android Device';

    setState(() {
      _isClockingIn = true;
    });

    try {
      final res = await GetIt.I.get<Interactor>().clockInTechnicianShift(
            deviceModel: deviceModel,
            idempotencyKey: _pendingClockInIdempotencyKey,
          );
      if (!mounted) return;

      _pendingClockInIdempotencyKey = null;
      if (res.data != null) {
        _applyShiftData(res.data!);
        _scrollToTop();
      }
      setState(() {
        _isClockingIn = false;
      });
    } catch (e) {
      if (!mounted) return;

      if (e is ApiException &&
          (e.statusCode == 409 ||
              (e.code?.toUpperCase() == 'ALREADY_ON_SHIFT') ||
              e.message.toUpperCase().contains('ALREADY_ON_SHIFT'))) {
        _pendingClockInIdempotencyKey = null;
        setState(() {
          _isClockingIn = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              e.message.isNotEmpty ? e.message : 'You are already on shift.',
            ),
            duration: const Duration(seconds: 2),
          ),
        );
        // Sync current active shift state from server
        _fetchCurrentShift();
        return;
      }

      // Keep _pendingClockInIdempotencyKey so retrying reuses the exact same key
      setState(() {
        _isClockingIn = false;
      });
      final msg = e is HttpException
          ? e.message
          : 'Failed to start your day. Please try again.';
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(msg),
          duration: const Duration(seconds: 3),
        ),
      );
    }
  }

  Future<void> _openBreakPage() async {
    final result = await Navigator.of(context).push<dynamic>(
      MaterialPageRoute(
        builder: (_) => MyDayBreakScreen(initialShiftData: _shiftData),
      ),
    );
    if (!mounted) return;
    _scrollToTop();
    if (result is TechnicianCurrentShiftData) {
      setState(() {
        _applyShiftData(result);
      });
    } else {
      _fetchCurrentShift();
    }
  }

  Future<void> _startBreak() => _submitBreakAction(action: 'start', reason: 'meal');

  Future<void> _endBreak() => _submitBreakAction(action: 'end');

  Future<void> _submitBreakAction({
    required String action,
    String? reason,
  }) async {
    if (_isSubmittingBreak) return;

    // Generate a new UUID per tap and reuse it on retry for the same action
    if (_pendingBreakIdempotencyKey == null || _pendingBreakAction != action) {
      _pendingBreakAction = action;
      _pendingBreakIdempotencyKey = ApiService.generateUuidV4();
    }

    setState(() {
      _isSubmittingBreak = true;
    });

    try {
      final res = await GetIt.I.get<Interactor>().technicianShiftBreak(
            action: action,
            reason: reason,
            idempotencyKey: _pendingBreakIdempotencyKey,
          );
      if (!mounted) return;

      _pendingBreakIdempotencyKey = null;
      _pendingBreakAction = null;
      if (res.data != null) {
        _applyShiftData(res.data!);
        _scrollToTop();
      }
      setState(() {
        _isSubmittingBreak = false;
      });
      if (action == 'start' && _isOnBreak) {
        _openBreakPage();
      }
    } catch (e) {
      if (!mounted) return;

      if (e is ApiException) {
        final codeUpper = (e.code ?? '').toUpperCase();
        final msgUpper = e.message.toUpperCase();
        final isNoActiveShift = codeUpper == 'NO_ACTIVE_SHIFT' ||
            msgUpper.contains('NO_ACTIVE_SHIFT');
        final isAlreadyOnBreak = codeUpper == 'ALREADY_ON_BREAK' ||
            msgUpper.contains('ALREADY_ON_BREAK');
        final isNoOpenBreak = codeUpper == 'NO_OPEN_BREAK' ||
            msgUpper.contains('NO_OPEN_BREAK');

        if (e.statusCode == 409 ||
            isNoActiveShift ||
            isAlreadyOnBreak ||
            isNoOpenBreak) {
          _pendingBreakIdempotencyKey = null;
          _pendingBreakAction = null;
          setState(() {
            _isSubmittingBreak = false;
          });
          final fallbackMsg = isNoOpenBreak
              ? 'No open break found.'
              : isNoActiveShift
                  ? 'No active shift found.'
                  : 'You are already on a break.';
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(e.message.isNotEmpty ? e.message : fallbackMsg),
              duration: const Duration(seconds: 2),
            ),
          );
          // Sync current shift state from server
          await _fetchCurrentShift();
          if (mounted && action == 'start' && _isOnBreak) {
            _scrollToTop();
            _openBreakPage();
          }
          return;
        }
      }

      // Keep _pendingBreakIdempotencyKey so retrying reuses the exact same key
      setState(() {
        _isSubmittingBreak = false;
      });
      final defaultErr = action == 'end'
          ? 'Failed to end break. Please try again.'
          : 'Failed to start break. Please try again.';
      final msg = e is HttpException ? e.message : defaultErr;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(msg),
          duration: const Duration(seconds: 3),
        ),
      );
    }
  }

  // Status helpers
  // "not_started" -> Start my day button only
  // "on_shift" / "started" -> the clock card
  // "on_break" -> break timer + End break
  String get _status {
    final s = _shiftData?.status?.toLowerCase();
    if (s != null && s.isNotEmpty) return s;
    return widget.initialDayStarted ? 'on_shift' : 'not_started';
  }

  bool get _isNotStarted => _status == 'not_started';
  bool get _isOnShift => _status == 'on_shift' || _status == 'started' || _status == 'active';
  bool get _isOnBreak => _status == 'on_break' || _shiftData?.onBreakSince != null;

  // Clocked in time
  String get _clockedInTimeFormatted {
    final raw = _shiftData?.clockedInAt;
    if (raw != null && raw.isNotEmpty) {
      try {
        final dt = DateTime.parse(raw).toLocal();
        return DateFormat('h:mm a').format(dt).toLowerCase();
      } catch (_) {
        return raw;
      }
    }
    return '6:54 am';
  }

  // Minutes -> "9h 18m"
  String _formatMinutes(num? minutes) {
    if (minutes == null) return '0h 0m';
    final total = minutes.toInt();
    final h = total ~/ 60;
    final m = total % 60;
    return '${h}h ${m}m';
  }

  // Minutes ÷ 60, one decimal -> e.g. "9.3 h"
  String _formatHours(num? minutes) {
    if (minutes == null) return '0.0 h';
    final hours = minutes / 60.0;
    return '${hours.toStringAsFixed(1)} h';
  }

  // Work state
  String get _stateName => _shiftData?.workState?.name ?? 'Arizona (AZ)';
  String get _stateCode => _shiftData?.workState?.code ?? 'AZ';
  String get _stateSource => _shiftData?.workState?.source ?? 'today\'s stops';

  @override
  Widget build(BuildContext context) {
    if (_isLoading && _shiftData == null) {
      return const FullScreenLoader();
    }

    return Scaffold(
      backgroundColor: const Color(0xFFF7FAFC),
      body: SafeArea(
        child: Column(
          children: [
            // Top Header Bar with back button & title "My day"
            MyDayHeaderBar(
              onBack: () => Navigator.of(context).maybePop(),
            ),

            Expanded(
              child: RefreshIndicator(
                onRefresh: _fetchCurrentShift,
                child: SingleChildScrollView(
                  controller: _scrollController,
                  physics: const AlwaysScrollableScrollPhysics(
                    parent: BouncingScrollPhysics(),
                  ),
                  padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 8.h),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // 1. Status Card:
                      // If on_break: break timer card
                      // If on_shift: the clock card ("On the clock since...")
                      // If not_started: "Not started" card
                      if (_isOnBreak) ...[
                        BreakSectionWidgets.buildBreakStatusCard(
                          onBreakSinceText: BreakSectionWidgets.formatBreakSince(
                              _shiftData?.onBreakSince),
                          timerText:
                              BreakSectionWidgets.formatElapsed(_breakElapsed),
                        ),
                        16.verticalSpace,
                        BreakSectionWidgets.buildPauseInfoBanner(),
                        16.verticalSpace,
                        BreakSectionWidgets.buildBreakStatsRow(
                          paidTodayText: BreakSectionWidgets.formatMinutes(
                              _shiftData?.paidTodayMinutes),
                          breaksToday: (_shiftData?.breaksToday ?? 0).toInt(),
                        ),
                        20.verticalSpace,
                        BreakSectionWidgets.buildEndBreakButton(
                          isLoading: _isSubmittingBreak,
                          onPressed: _endBreak,
                        ),
                        20.verticalSpace,
                      ] else ...[
                        _buildDayStatusCard(),
                        16.verticalSpace,

                        // 2. Primary button:
                        // not_started -> Start my day button
                        // on_shift -> End my day button
                        _buildStartDayButton(),
                        10.verticalSpace,

                        if (_isNotStarted) ...[
                          Text(
                            'Start when you leave the office, not when you reach the first pool — travel is paid time.',
                            style: TextStyle(
                              fontFamily: AppTypography.poppinsFont,
                              fontSize: 12.sp,
                              fontWeight: FontWeight.w400,
                              color: AppColors.textGrey,
                              height: 1.4,
                            ),
                          ),
                          18.verticalSpace,
                        ] else ...[
                          12.verticalSpace,
                        ],

                        // 3. Paid today & On customer sites stats
                        _buildStatsRow(),
                        14.verticalSpace,

                        // 4. Blue informative banner
                        _buildInfoBanner(),
                        20.verticalSpace,
                      ],

                      // 5. Section: "Today" list
                      _buildSectionHeader('Today'),
                      12.verticalSpace,
                      _buildTodayEventsCard(),
                      24.verticalSpace,

                      // 6. Section: "Where you worked"
                      _buildSectionHeader('Where you worked'),
                      12.verticalSpace,
                      _buildWhereYouWorkedCard(),
                      20.verticalSpace,

                      // 7. "Start a break" pill button (shown when on_shift and not on_break)
                      if (_isOnShift && !_isOnBreak) ...[
                        _buildStartBreakButton(),
                        16.verticalSpace,
                      ],

                      // 8. Warning notice banner (shown only if locationSharing == true)
                      if (_shiftData?.locationSharing == true ||
                          (_shiftData == null && !_isNotStarted)) ...[
                        _buildLocationTrackingNotice(),
                        20.verticalSpace,
                      ],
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

  // ─────────────────────────────────────────────────────────────────────────
  // SHIFT STATUS CARD
  // ─────────────────────────────────────────────────────────────────────────
  Widget _buildDayStatusCard() {
    final paidTodayText = _shiftData?.paidTodayMinutes != null
        ? _formatMinutes(_shiftData!.paidTodayMinutes)
        : '9h 18m';
    final paidWeekText = _shiftData?.paidWeekMinutes != null
        ? _formatMinutes(_shiftData!.paidWeekMinutes)
        : '32h 40m';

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
            _isOnShift ? 'On the clock since' : 'Not started',
            style: TextStyle(
              fontFamily: AppTypography.poppinsFont,
              fontSize: 13.5.sp,
              fontWeight: FontWeight.w500,
              color: AppColors.textGrey,
            ),
          ),
          8.verticalSpace,
          if (_isOnShift) ...[
            Text(
              _clockedInTimeFormatted,
              style: TextStyle(
                fontFamily: AppTypography.poppinsFont,
                fontSize: 28.sp,
                fontWeight: FontWeight.w800,
                color: AppColors.darkNavy,
                height: 1.2,
              ),
            ),
            8.verticalSpace,
            Text(
              '$paidTodayText paid today · $paidWeekText this week',
              style: TextStyle(
                fontFamily: AppTypography.poppinsFont,
                fontSize: 12.5.sp,
                fontWeight: FontWeight.w500,
                color: AppColors.textGrey,
              ),
              textAlign: TextAlign.center,
            ),
          ] else ...[
            Container(
              width: 24.w,
              height: 4.h,
              decoration: BoxDecoration(
                color: AppColors.darkNavy,
                borderRadius: BorderRadius.circular(2.r),
              ),
            ),
            12.verticalSpace,
            Text(
              'Your day starts when you leave the office',
              style: TextStyle(
                fontFamily: AppTypography.poppinsFont,
                fontSize: 13.sp,
                fontWeight: FontWeight.w400,
                color: AppColors.textGrey,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ],
      ),
    );
  }

  // ─────────────────────────────────────────────────────────────────────────
  // START / END DAY BUTTON
  // ─────────────────────────────────────────────────────────────────────────
  Widget _buildStartDayButton() {
    final isEndDay = _isOnShift;
    return Container(
      width: double.infinity,
      height: 52.h,
      decoration: BoxDecoration(
        color: isEndDay ? AppColors.white : AppColors.primaryBlue,
        borderRadius: BorderRadius.circular(26.r),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0A102A50),
            blurRadius: 10,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: _isClockingIn
              ? null
              : () async {
                  if (isEndDay) {
                    final ended = await Navigator.of(context).push<bool>(
                      MaterialPageRoute(
                        builder: (_) => const EndOfDayScreen(),
                      ),
                    );
                    if (!mounted) return;
                    if (ended == true) {
                      GetIt.I.get<TechnicianLocationTracker>().stop();
                    }
                    _fetchCurrentShift();
                  } else {
                    _clockIn();
                  }
                },
          borderRadius: BorderRadius.circular(26.r),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (!isEndDay && _isClockingIn) ...[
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
                  'Starting...',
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
                  colorFilter: ColorFilter.mode(
                    isEndDay ? AppColors.darkNavy : AppColors.white,
                    BlendMode.srcIn,
                  ),
                ),
                10.horizontalSpace,
                Text(
                  isEndDay ? 'End my day' : 'Start my day',
                  style: TextStyle(
                    fontFamily: AppTypography.poppinsFont,
                    fontSize: 15.5.sp,
                    fontWeight: FontWeight.w700,
                    color: isEndDay ? AppColors.darkNavy : AppColors.white,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  // ─────────────────────────────────────────────────────────────────────────
  // STATS TILES: Paid today & On customer sites
  // ─────────────────────────────────────────────────────────────────────────
  Widget _buildStatsRow() {
    final paidText = _shiftData?.paidTodayMinutes != null
        ? _formatHours(_shiftData!.paidTodayMinutes)
        : (_isOnShift ? '9.3 h' : '0.0 h');

    final onSiteText = _shiftData?.onSiteTodayMinutes != null
        ? _formatHours(_shiftData!.onSiteTodayMinutes)
        : (_isOnShift ? '7.4 h' : '0.0 h');

    return Row(
      children: [
        // Paid today (whole day)
        Expanded(
          child: Container(
            padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 16.h),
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
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  'Paid today',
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
                    paidText,
                    style: TextStyle(
                      fontFamily: AppTypography.poppinsFont,
                      fontSize: 24.sp,
                      fontWeight: FontWeight.w800,
                      color: AppColors.darkNavy,
                      height: 1.15,
                    ),
                  ),
                ),
                4.verticalSpace,
                Text(
                  'whole day',
                  style: TextStyle(
                    fontFamily: AppTypography.poppinsFont,
                    fontSize: 11.sp,
                    color: const Color(0xFF8A99AD),
                  ),
                ),
              ],
            ),
          ),
        ),
        14.horizontalSpace,

        // On customer sites (tasks only)
        Expanded(
          child: Container(
            padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 16.h),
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
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  'On customer sites',
                  style: TextStyle(
                    fontFamily: AppTypography.poppinsFont,
                    fontSize: 12.sp,
                    fontWeight: FontWeight.w500,
                    color: AppColors.textGrey,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                4.verticalSpace,
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    onSiteText,
                    style: TextStyle(
                      fontFamily: AppTypography.poppinsFont,
                      fontSize: 24.sp,
                      fontWeight: FontWeight.w800,
                      color: AppColors.darkNavy,
                      height: 1.15,
                    ),
                  ),
                ),
                4.verticalSpace,
                Text(
                  'tasks only',
                  style: TextStyle(
                    fontFamily: AppTypography.poppinsFont,
                    fontSize: 11.sp,
                    color: const Color(0xFF8A99AD),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildInfoBanner() {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
      decoration: BoxDecoration(
        color: const Color(0xFFE8F1FE),
        borderRadius: BorderRadius.circular(16.r),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: EdgeInsets.only(top: 2.h),
            child: Icon(
              Icons.change_history_rounded,
              size: 14.w,
              color: AppColors.primaryBlue,
            ),
          ),
          8.horizontalSpace,
          Expanded(
            child: RichText(
              text: TextSpan(
                style: TextStyle(
                  fontFamily: AppTypography.poppinsFont,
                  fontSize: 12.sp,
                  color: AppColors.primaryBlue,
                  height: 1.4,
                ),
                children: const [
                  TextSpan(
                    text: 'Both numbers are real. ',
                  ),
                  TextSpan(
                    text: 'You are paid for the day;',
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                  TextSpan(
                    text:
                        ' the office costs a job on the time spent at it. Travel is the difference.',
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Text(
      title,
      style: TextStyle(
        fontFamily: AppTypography.poppinsFont,
        fontSize: 18.sp,
        fontWeight: FontWeight.w800,
        color: AppColors.darkNavy,
      ),
    );
  }

  // ─────────────────────────────────────────────────────────────────────────
  // TODAY TIMELINE LIST
  // ─────────────────────────────────────────────────────────────────────────
  String _formatTimelineTime(String? iso) {
    if (iso == null || iso.isEmpty) return 'now';
    try {
      final dt = DateTime.parse(iso).toLocal();
      return DateFormat('h:mm a').format(dt).toLowerCase();
    } catch (_) {
      return iso;
    }
  }

  String _buildTimelineSubtitle(ShiftTimelineItemModel item) {
    // 7:22 – 8:00
    final fromStr = item.from != null ? _formatTimelineTime(item.from) : null;
    final toStr = item.to != null ? _formatTimelineTime(item.to) : 'now';

    final parts = <String>[];

    final kind = item.kind?.toLowerCase() ?? '';
    if (kind == 'day_started') {
      if (fromStr != null) parts.add(fromStr);
      parts.add('day started');
    } else if (kind.contains('task')) {
      parts.add('Task');
      if (fromStr != null) {
        parts.add('$fromStr – $toStr');
      }
      if (item.minutes != null && item.minutes! > 0) {
        parts.add('${item.minutes} min on site');
      }
    } else if (kind == 'travel') {
      if (fromStr != null) {
        parts.add('$fromStr – $toStr');
      }
      if (item.minutes != null && item.minutes! > 0) {
        parts.add('${item.minutes} min');
      }
    } else {
      if (fromStr != null) {
        parts.add('$fromStr – $toStr');
      }
      if (item.minutes != null && item.minutes! > 0) {
        parts.add('${item.minutes} min');
      }
    }

    return parts.join(' · ');
  }

  IconData _iconForKind(String? kind) {
    final k = kind?.toLowerCase() ?? '';
    if (k == 'day_started' || k == 'travel') {
      return Icons.alt_route_rounded;
    }
    if (k == 'task_done' || k == 'done') {
      return Icons.check_rounded;
    }
    if (k == 'task_open' || k == 'open' || k == 'task') {
      return Icons.access_time_rounded;
    }
    return Icons.alt_route_rounded;
  }

  Widget _buildTodayEventsCard() {
    final apiTimeline = _shiftData?.timeline;
    if (apiTimeline != null && apiTimeline.isNotEmpty) {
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
          children: List.generate(apiTimeline.length, (index) {
            final item = apiTimeline[index];
            final title = item.title ?? 'Event';
            final subtitle = _buildTimelineSubtitle(item);
            final rawTag = item.tag ?? (item.kind == 'task_open' ? 'Open' : 'Paid');
            final tag = rawTag.isNotEmpty
                ? '${rawTag[0].toUpperCase()}${rawTag.substring(1)}'
                : 'Paid';
            final icon = _iconForKind(item.kind);

            // Determine tag style
            Color tagBg = const Color(0xFFE2EDFE);
            Color tagTextColor = AppColors.primaryBlue;
            final lowerTag = tag.toLowerCase();
            if (lowerTag == 'done') {
              tagBg = const Color(0xFFE2F6EC);
              tagTextColor = const Color(0xFF0F7645);
            } else if (lowerTag == 'open') {
              tagBg = const Color(0xFFFEF3E2);
              tagTextColor = const Color(0xFFB57008);
            }

            final isCustomerClickable = item.customerName != null &&
                item.customerName!.isNotEmpty;

            return Column(
              children: [
                InkWell(
                  onTap: isCustomerClickable
                      ? () {
                          final linked = GetIt.I
                              .get<StorageService>()
                              .todayRoutes
                              ?.data
                              ?.resolveLinkIds(
                                customerName: item.customerName,
                              );
                          Navigator.of(context).pushNamed(
                            Routes.stopDetail,
                            arguments: {
                              'visitId': linked?.visitId,
                              'poolId': linked?.poolId,
                              'customerName': item.customerName,
                              'address': item.address ?? '',
                              'initialTab': 0,
                            },
                          );
                        }
                      : null,
                  borderRadius: BorderRadius.vertical(
                    top: index == 0 ? Radius.circular(20.r) : Radius.zero,
                    bottom: index == apiTimeline.length - 1
                        ? Radius.circular(20.r)
                        : Radius.zero,
                  ),
                  child: Padding(
                    padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 14.h),
                    child: Row(
                      children: [
                        // Icon Box
                        Container(
                          width: 40.w,
                          height: 40.w,
                          decoration: BoxDecoration(
                            color: const Color(0xFFEDF4FE),
                            borderRadius: BorderRadius.circular(12.r),
                          ),
                          child: Center(
                            child: Icon(
                              icon,
                              size: 20.w,
                              color: AppColors.primaryBlue,
                            ),
                          ),
                        ),
                        14.horizontalSpace,

                        // Title & Subtitle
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
                        10.horizontalSpace,

                        // Tag Badge
                        Container(
                          padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 4.h),
                          decoration: BoxDecoration(
                            color: tagBg,
                            borderRadius: BorderRadius.circular(12.r),
                          ),
                          child: Text(
                            tag,
                            style: TextStyle(
                              fontFamily: AppTypography.poppinsFont,
                              fontSize: 11.5.sp,
                              fontWeight: FontWeight.w700,
                              color: tagTextColor,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                if (index != apiTimeline.length - 1)
                  const Divider(height: 1, thickness: 1, color: Color(0xFFF0F3F6)),
              ],
            );
          }),
        ),
      );
    }

    // Show stops from routes array (GET /api/mob/technician/routes/today)
    final routes = _routesData?.routes;
    RouteModel? todayRoute;
    if (routes != null && routes.isNotEmpty) {
      final nowStr = DateFormat('yyyy-MM-dd').format(DateTime.now());
      todayRoute = routes.firstWhere(
        (r) => r.isToday == true || r.date == nowStr,
        orElse: () => routes.first,
      );
    }

    final routeStops = todayRoute?.stops ?? [];
    if (routeStops.isNotEmpty) {
      final customers = _routesData?.customers ?? [];
      final activeStops = <RouteStopModel>[];
      final skippedStops = <RouteStopModel>[];
      for (final s in routeStops) {
        final st = s.status?.toLowerCase() ?? '';
        final isSkipped = st == 'skipped' ||
            (s.skipReason != null && s.skipReason!.isNotEmpty) ||
            s.customerUnavailable == true;
        if (isSkipped) {
          skippedStops.add(s);
        } else {
          activeStops.add(s);
        }
      }
      final orderedStops = [...activeStops, ...skippedStops];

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
          children: List.generate(orderedStops.length, (index) {
            final stop = orderedStops[index];
            CustomerModel? customer;
            try {
              customer = customers.firstWhere(
                (c) =>
                    (stop.contractId != null && c.contractId == stop.contractId) ||
                    (stop.customerName != null && c.name == stop.customerName),
              );
            } catch (_) {
              customer = null;
            }

            final title = stop.customerName ?? customer?.name ?? 'Stop ${stop.sequence ?? index + 1}';
            final statusStr = stop.status?.toLowerCase() ?? '';
            final isDone = statusStr == 'done' || statusStr == 'completed';
            final isSkipped = statusStr == 'skipped' ||
                (stop.skipReason != null && stop.skipReason!.isNotEmpty) ||
                stop.customerUnavailable == true;
            final isNext = stop.id == todayRoute?.nextStopId || statusStr == 'next';

            final parts = <String>[];
            final jobLabel = stop.jobType?.label ?? 'Routine';
            parts.add(jobLabel);

            if (isSkipped) {
              parts.add('Not available: ${stop.skipReason ?? 'Customer unavailable'}');
            } else {
              if (stop.estimatedArrival != null && stop.estimatedArrival!.isNotEmpty) {
                parts.add(_formatTimelineTime(stop.estimatedArrival));
              }
              if (stop.estimatedDurationMinutes != null &&
                  stop.estimatedDurationMinutes! > 0) {
                parts.add('${stop.estimatedDurationMinutes} min');
              }
              if (stop.legMiles != null) {
                parts.add('${stop.legMiles} mi');
              }
            }

            final subtitle = parts.join(' · ');

            String tagText = isNext ? 'Next' : 'Open';
            Color tagBg = const Color(0xFFFEF3E2);
            Color tagTextColor = const Color(0xFFB57008);
            IconData icon = Icons.access_time_rounded;

            if (isDone) {
              tagText = 'Done';
              tagBg = const Color(0xFFE2F6EC);
              tagTextColor = const Color(0xFF0F7645);
              icon = Icons.check_rounded;
            } else if (isSkipped) {
              tagText = 'Skipped';
              tagBg = const Color(0xFFFDECEC);
              tagTextColor = const Color(0xFFC5221F);
              icon = Icons.close_rounded;
            } else if (isNext) {
              tagText = 'Next';
              tagBg = const Color(0xFFE2EDFE);
              tagTextColor = AppColors.primaryBlue;
              icon = Icons.alt_route_rounded;
            }

            return Column(
              children: [
                InkWell(
                  onTap: () {
                    if (stop.kind == 'work_order' || stop.workOrder != null) {
                      final wo = stop.workOrder;
                      final woNum = wo?.number != null && wo!.number!.isNotEmpty
                          ? (wo.number!.startsWith('WO') ? wo.number! : 'WO #${wo.number}')
                          : 'WO';
                      Navigator.of(context).pushNamed(
                        Routes.techWorkOrderDetail,
                        arguments: {
                          'workOrderId': wo?.id,
                          'orderNumber': woNum,
                          'customer': title,
                          'type': jobLabel,
                          'scopeOfWork': wo?.title ?? 'Scheduled work order',
                          'status': 'Approved',
                          'dueDate': 'Today',
                        },
                      );
                      return;
                    }

                    final addr = customer?.address?.fullAddress ??
                        customer?.address?.line1 ??
                        '';
                    Navigator.of(context).pushNamed(
                      Routes.stopDetail,
                      arguments: {
                        'visitId': stop.visitId,
                        'poolId': stop.poolId,
                        'customerName': title,
                        'address': addr,
                        'cityStateZip': customer?.address != null
                            ? '${customer!.address!.city ?? ''}, ${customer.address!.state ?? ''} ${customer.address!.zip ?? ''}'
                                .trim()
                            : '',
                        'gateCode': customer?.address?.gateCode != null &&
                                customer!.address!.gateCode!.isNotEmpty
                            ? 'Gate ${customer.address!.gateCode}'
                            : '',
                        'dogStatus': customer?.address?.dogsOnSite == true
                            ? 'Dog on site'
                            : 'No dog on site',
                        'accessNote': customer?.address?.accessNotes ?? '',
                        'initialTab': 0,
                      },
                    );
                  },
                  borderRadius: BorderRadius.vertical(
                    top: index == 0 ? Radius.circular(20.r) : Radius.zero,
                    bottom: index == orderedStops.length - 1
                        ? Radius.circular(20.r)
                        : Radius.zero,
                  ),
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
                            child: Icon(
                              icon,
                              size: 20.w,
                              color: AppColors.primaryBlue,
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
                        10.horizontalSpace,
                        Container(
                          padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 4.h),
                          decoration: BoxDecoration(
                            color: tagBg,
                            borderRadius: BorderRadius.circular(12.r),
                          ),
                          child: Text(
                            tagText,
                            style: TextStyle(
                              fontFamily: AppTypography.poppinsFont,
                              fontSize: 11.5.sp,
                              fontWeight: FontWeight.w700,
                              color: tagTextColor,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                if (index != orderedStops.length - 1)
                  const Divider(height: 1, thickness: 1, color: Color(0xFFF0F3F6)),
              ],
            );
          }),
        ),
      );
    }

    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 20.h),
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
      child: Center(
        child: Text(
          'No stops or activity recorded for today.',
          style: TextStyle(
            fontFamily: AppTypography.poppinsFont,
            fontSize: 13.sp,
            color: AppColors.textGrey,
          ),
        ),
      ),
    );
  }

  // ─────────────────────────────────────────────────────────────────────────
  // WHERE YOU WORKED CARD
  // ─────────────────────────────────────────────────────────────────────────
  Widget _buildWhereYouWorkedCard() {
    final stateLineText = _localCrossedStateLine ? 'Yes' : 'No';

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
          // 1. Work state
          InkWell(
            onTap: () {},
            borderRadius: BorderRadius.vertical(top: Radius.circular(20.r)),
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
                      child: Icon(
                        Icons.location_on_outlined,
                        size: 20.w,
                        color: AppColors.primaryBlue,
                      ),
                    ),
                  ),
                  14.horizontalSpace,
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Work state',
                          style: TextStyle(
                            fontFamily: AppTypography.poppinsFont,
                            fontSize: 14.5.sp,
                            fontWeight: FontWeight.w700,
                            color: AppColors.darkNavy,
                          ),
                        ),
                        3.verticalSpace,
                        Text(
                          _shiftData?.workState?.name != null || _isOnShift
                              ? '${_stateName.contains('($_stateCode)') ? _stateName : '$_stateName ($_stateCode)'} · from $_stateSource'
                              : 'set when you start your day',
                          style: TextStyle(
                            fontFamily: AppTypography.poppinsFont,
                            fontSize: 12.sp,
                            color: AppColors.textGrey,
                          ),
                        ),
                      ],
                    ),
                  ),
                  10.horizontalSpace,
                  // State badge tag (e.g. TX / AZ)
                  if (_shiftData?.workState?.code != null || _isOnShift)
                    Container(
                      padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 3.h),
                      decoration: BoxDecoration(
                        color: const Color(0xFFE2F6EC),
                        borderRadius: BorderRadius.circular(8.r),
                      ),
                      child: Text(
                        _stateCode,
                        style: TextStyle(
                          fontFamily: AppTypography.poppinsFont,
                          fontSize: 11.5.sp,
                          fontWeight: FontWeight.w700,
                          color: const Color(0xFF0F7645),
                        ),
                      ),
                    ),
                  6.horizontalSpace,
                  Icon(
                    Icons.chevron_right_rounded,
                    size: 20.w,
                    color: const Color(0xFF9AA5B5),
                  ),
                ],
              ),
            ),
          ),
          const Divider(height: 1, thickness: 1, color: Color(0xFFF0F3F6)),

          // 2. Crossed a state line today?
          InkWell(
            onTap: () {
              setState(() {
                _localCrossedStateLine = !_localCrossedStateLine;
              });
            },
            borderRadius: BorderRadius.vertical(bottom: Radius.circular(20.r)),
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
                      child: Icon(
                        Icons.alt_route_rounded,
                        size: 20.w,
                        color: AppColors.primaryBlue,
                      ),
                    ),
                  ),
                  14.horizontalSpace,
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Crossed a state line today?',
                          style: TextStyle(
                            fontFamily: AppTypography.poppinsFont,
                            fontSize: 14.5.sp,
                            fontWeight: FontWeight.w700,
                            color: AppColors.darkNavy,
                          ),
                        ),
                        3.verticalSpace,
                        Text(
                          'Tell us and the office splits the day',
                          style: TextStyle(
                            fontFamily: AppTypography.poppinsFont,
                            fontSize: 12.sp,
                            color: AppColors.textGrey,
                          ),
                        ),
                      ],
                    ),
                  ),
                  10.horizontalSpace,
                  Text(
                    stateLineText,
                    style: TextStyle(
                      fontFamily: AppTypography.poppinsFont,
                      fontSize: 13.sp,
                      color: AppColors.textGrey,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  6.horizontalSpace,
                  Icon(
                    Icons.chevron_right_rounded,
                    size: 20.w,
                    color: const Color(0xFF9AA5B5),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStartBreakButton() {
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
          onTap: _isSubmittingBreak ? null : _startBreak,
          borderRadius: BorderRadius.circular(26.r),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (_isSubmittingBreak) ...[
                SizedBox(
                  width: 18.w,
                  height: 18.w,
                  child: const CircularProgressIndicator(
                    strokeWidth: 2,
                    color: AppColors.darkNavy,
                  ),
                ),
                10.horizontalSpace,
                Text(
                  'Starting break...',
                  style: TextStyle(
                    fontFamily: AppTypography.poppinsFont,
                    fontSize: 15.sp,
                    fontWeight: FontWeight.w700,
                    color: AppColors.darkNavy,
                  ),
                ),
              ] else ...[
                SvgPicture.asset(
                  AppAssets.icClock,
                  width: 18.w,
                  height: 18.w,
                  colorFilter: const ColorFilter.mode(
                    AppColors.darkNavy,
                    BlendMode.srcIn,
                  ),
                ),
                10.horizontalSpace,
                Text(
                  'Start a break',
                  style: TextStyle(
                    fontFamily: AppTypography.poppinsFont,
                    fontSize: 15.sp,
                    fontWeight: FontWeight.w700,
                    color: AppColors.darkNavy,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLocationTrackingNotice() {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 14.h),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF9EE),
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: const Color(0xFFFFECCC), width: 1),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: EdgeInsets.only(top: 2.h),
            child: Text(
              '✦',
              style: TextStyle(
                fontSize: 12.sp,
                color: const Color(0xFFB57008),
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
                  color: const Color(0xFF7A4D05),
                  height: 1.45,
                ),
                children: const [
                  TextSpan(
                    text: 'While you are on the clock the office can see your ',
                  ),
                  TextSpan(
                    text: 'approximate',
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                  TextSpan(
                    text:
                        ' position. It stops the moment you end your day.',
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
