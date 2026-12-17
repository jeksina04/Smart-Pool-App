import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_skeleton/data/api/api_caller.dart';
import 'package:flutter_skeleton/data/api/api_service.dart';
import 'package:flutter_skeleton/domain/interactor/interactor.dart';
import 'package:flutter_skeleton/domain/model/technician_current_shift_model.dart';
import 'package:flutter_skeleton/presentation/custom/full_screen_loader.dart';
import 'package:flutter_skeleton/presentation/service/technician_location_tracker.dart';
import 'package:get_it/get_it.dart';

import 'widgets/break_section_widgets.dart';
import 'widgets/my_day_header_bar.dart';

/// Screen: "T33_break · My day · on break"
/// Displays live technician status while on a break and triggers POST /shifts/break (end).
class MyDayBreakScreen extends StatefulWidget {
  final TechnicianCurrentShiftData? initialShiftData;
  final VoidCallback? onEndBreak;

  const MyDayBreakScreen({
    super.key,
    this.initialShiftData,
    this.onEndBreak,
  });

  @override
  State<MyDayBreakScreen> createState() => _MyDayBreakScreenState();
}

class _MyDayBreakScreenState extends State<MyDayBreakScreen> {
  TechnicianCurrentShiftData? _shiftData;
  Timer? _breakTimer;
  Duration _breakElapsed = Duration.zero;
  bool _isLoading = false;
  bool _isEndingBreak = false;
  String? _pendingEndBreakIdempotencyKey;

  @override
  void initState() {
    super.initState();
    _shiftData = widget.initialShiftData;
    _initTimerFromShift();
    if (_shiftData == null) {
      _isLoading = true;
      _fetchCurrentShift();
    }
  }

  @override
  void dispose() {
    _breakTimer?.cancel();
    super.dispose();
  }

  void _initTimerFromShift() {
    _breakTimer?.cancel();
    final raw = _shiftData?.onBreakSince;
    if (raw == null || raw.isEmpty) {
      _breakElapsed = Duration.zero;
      return;
    }

    try {
      final breakStart = DateTime.parse(raw).toLocal();
      _breakElapsed = DateTime.now().difference(breakStart);
      if (_breakElapsed.isNegative) _breakElapsed = Duration.zero;

      _breakTimer = Timer.periodic(const Duration(seconds: 1), (_) {
        if (!mounted) return;
        setState(() {
          _breakElapsed = DateTime.now().difference(breakStart);
          if (_breakElapsed.isNegative) _breakElapsed = Duration.zero;
        });
      });
    } catch (_) {
      _breakElapsed = Duration.zero;
    }
  }

  Future<void> _fetchCurrentShift() async {
    if (mounted) {
      setState(() => _isLoading = true);
    }
    try {
      final res = await GetIt.I.get<Interactor>().getTechnicianCurrentShift();
      if (!mounted) return;
      setState(() {
        if (res.data != null) {
          _shiftData = res.data;
        }
        _isLoading = false;
      });
      if (_shiftData != null) {
        GetIt.I.get<TechnicianLocationTracker>().syncWithShift(_shiftData);
        _initTimerFromShift();
      }
    } catch (_) {
      if (!mounted) return;
      setState(() => _isLoading = false);
    }
  }

  Future<void> _endBreak() async {
    if (_isEndingBreak) return;

    _pendingEndBreakIdempotencyKey ??= ApiService.generateUuidV4();
    setState(() {
      _isEndingBreak = true;
    });

    try {
      final res = await GetIt.I.get<Interactor>().technicianShiftBreak(
            action: 'end',
            idempotencyKey: _pendingEndBreakIdempotencyKey,
          );
      if (!mounted) return;

      _pendingEndBreakIdempotencyKey = null;
      if (res.data != null) {
        _shiftData = res.data;
        GetIt.I.get<TechnicianLocationTracker>().syncWithShift(res.data);
      }
      setState(() {
        _isEndingBreak = false;
      });

      if (widget.onEndBreak != null) {
        widget.onEndBreak!();
      } else {
        Navigator.of(context).pop(res.data);
      }
    } catch (e) {
      if (!mounted) return;

      if (e is ApiException) {
        final codeUpper = (e.code ?? '').toUpperCase();
        final msgUpper = e.message.toUpperCase();
        final isNoOpenBreak = codeUpper == 'NO_OPEN_BREAK' ||
            msgUpper.contains('NO_OPEN_BREAK');
        final isNoActiveShift = codeUpper == 'NO_ACTIVE_SHIFT' ||
            msgUpper.contains('NO_ACTIVE_SHIFT');
        if (e.statusCode == 409 || isNoOpenBreak || isNoActiveShift) {
          _pendingEndBreakIdempotencyKey = null;
          setState(() {
            _isEndingBreak = false;
          });
          final fallbackMsg = isNoOpenBreak
              ? 'No open break found.'
              : 'No active shift found.';
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(e.message.isNotEmpty ? e.message : fallbackMsg),
              duration: const Duration(seconds: 2),
            ),
          );
          if (widget.onEndBreak != null) {
            widget.onEndBreak!();
          } else {
            Navigator.of(context).pop();
          }
          return;
        }
      }

      // Retain _pendingEndBreakIdempotencyKey so retries reuse the same UUID.
      setState(() {
        _isEndingBreak = false;
      });
      final msg = e is HttpException
          ? e.message
          : 'Failed to end break. Please try again.';
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(msg),
          duration: const Duration(seconds: 3),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading && _shiftData == null) {
      return const FullScreenLoader();
    }
    final onBreakSinceText =
        BreakSectionWidgets.formatBreakSince(_shiftData?.onBreakSince);
    final timerText = BreakSectionWidgets.formatElapsed(_breakElapsed);
    final paidTodayText =
        BreakSectionWidgets.formatMinutes(_shiftData?.paidTodayMinutes);
    final breaksToday = (_shiftData?.breaksToday ?? 0).toInt();

    return Scaffold(
      backgroundColor: const Color(0xFFF7FAFC),
      body: SafeArea(
        child: Column(
          children: [
            // Top Header Bar with back button & title "My day"
            MyDayHeaderBar(
              onBack: () => Navigator.of(context).maybePop(_shiftData),
            ),

            Expanded(
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 8.h),
                child: Column(
                  children: [
                    // 1. Break Status Card (Light amber/cream background)
                    BreakSectionWidgets.buildBreakStatusCard(
                      onBreakSinceText: onBreakSinceText,
                      timerText: timerText,
                    ),
                    16.verticalSpace,

                    // 2. Amber Info Banner: "Paid time is paused..."
                    BreakSectionWidgets.buildPauseInfoBanner(),
                    16.verticalSpace,

                    // 3. Stats Row: "Paid today" & "Breaks today"
                    BreakSectionWidgets.buildBreakStatsRow(
                      paidTodayText: paidTodayText,
                      breaksToday: breaksToday,
                    ),
                    20.verticalSpace,

                    // 4. Primary "End break" blue button
                    BreakSectionWidgets.buildEndBreakButton(
                      isLoading: _isEndingBreak,
                      onPressed: _endBreak,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
