import 'dart:async';
import 'dart:math';

import 'package:flutter/widgets.dart';
import 'package:flutter_skeleton/data/api/api_caller.dart';
import 'package:flutter_skeleton/data/api/api_service.dart';
import 'package:flutter_skeleton/domain/interactor/interactor.dart';
import 'package:flutter_skeleton/domain/model/technician_current_shift_model.dart';
import 'package:flutter_skeleton/presentation/service/location.dart';
import 'package:get_it/get_it.dart';

class _PendingLocationPing {
  final double lat;
  final double lng;
  final num accuracyMeters;
  final String capturedAt;
  final String idempotencyKey;

  const _PendingLocationPing({
    required this.lat,
    required this.lng,
    required this.accuracyMeters,
    required this.capturedAt,
    required this.idempotencyKey,
  });
}

class TechnicianLocationTracker with WidgetsBindingObserver {
  static const int _defaultIntervalSeconds = 120;
  static const int _retryDelaySeconds = 30;

  Timer? _timer;
  bool _isActive = false;
  bool _isSending = false;
  bool _observerRegistered = false;
  bool _permissionDenied = false;
  int _nextInSeconds = _defaultIntervalSeconds;
  DateTime? _nextScheduledAt;
  _PendingLocationPing? _pendingPing;

  bool get isActive => _isActive;

  void syncWithShift(TechnicianCurrentShiftData? data) {
    final status = data?.status?.toLowerCase().trim() ?? '';
    final isShiftActive = status == 'on_shift' ||
        status == 'on_break' ||
        status == 'started' ||
        status == 'active';
    final sharingEnabled = data?.locationSharing == true;

    if (isShiftActive && sharingEnabled) {
      _permissionDenied = false;
      startIfNeeded();
    } else {
      stop();
    }
  }

  void startIfNeeded() {
    _ensureObserver();
    if (_isActive) {
      if (_timer == null && !_isSending) {
        _sendLocationPing();
      }
      return;
    }

    _isActive = true;
    _permissionDenied = false;
    _nextInSeconds = _defaultIntervalSeconds;
    _sendLocationPing();
  }

  void stop() {
    _isActive = false;
    _timer?.cancel();
    _timer = null;
    _nextScheduledAt = null;
    _pendingPing = null;
  }

  void _ensureObserver() {
    if (_observerRegistered) return;
    try {
      WidgetsBinding.instance.addObserver(this);
      _observerRegistered = true;
    } catch (_) {}
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed && _isActive && !_permissionDenied) {
      final now = DateTime.now();
      if (_nextScheduledAt == null || !now.isBefore(_nextScheduledAt!)) {
        _timer?.cancel();
        _timer = null;
        _sendLocationPing();
      }
    }
  }

  void _scheduleNext(int seconds) {
    _timer?.cancel();
    _timer = null;
    if (!_isActive || _permissionDenied) return;

    final delaySeconds = seconds > 0 ? seconds : _defaultIntervalSeconds;
    _nextScheduledAt = DateTime.now().add(Duration(seconds: delaySeconds));
    _timer = Timer(Duration(seconds: delaySeconds), _sendLocationPing);
  }

  Future<void> _sendLocationPing() async {
    if (!_isActive || _isSending || _permissionDenied) return;
    _isSending = true;
    _timer?.cancel();
    _timer = null;

    try {
      if (_pendingPing == null) {
        final locationService = GetIt.I<LocationService>();
        final position = await locationService.getCurrentLocation();
        if (!_isActive) return;

        if (position == null) {
          _scheduleNext(_nextInSeconds);
          return;
        }

        _pendingPing = _PendingLocationPing(
          lat: position.lat,
          lng: position.lng,
          accuracyMeters: position.accuracyMeters,
          capturedAt: position.capturedAt,
          idempotencyKey: ApiService.generateUuidV4(),
        );
      }

      final ping = _pendingPing!;
      final res = await GetIt.I<Interactor>().sendTechnicianLocation(
        lat: ping.lat,
        lng: ping.lng,
        accuracyMeters: ping.accuracyMeters,
        capturedAt: ping.capturedAt,
        idempotencyKey: ping.idempotencyKey,
      );

      // Clear pending reading on 200 regardless of stored true/false.
      _pendingPing = null;
      if (!_isActive) return;

      final serverNext = res.data?.nextInSeconds;
      if (serverNext != null && serverNext > 0) {
        _nextInSeconds = serverNext;
      }
      _scheduleNext(_nextInSeconds);
    } on LocationPermissionDeniedException {
      _permissionDenied = true;
      _pendingPing = null;
      _timer?.cancel();
      _timer = null;
    } catch (e) {
      if (e is ApiException) {
        final codeUpper = (e.code ?? '').toUpperCase();
        final msgUpper = e.message.toUpperCase();
        final shouldStop = e.statusCode == 409 ||
            e.statusCode == 401 ||
            codeUpper == 'NO_ACTIVE_SHIFT' ||
            codeUpper == 'LOCATION_SHARING_OFF' ||
            msgUpper.contains('NO_ACTIVE_SHIFT') ||
            msgUpper.contains('LOCATION_SHARING_OFF');
        if (shouldStop) {
          stop();
          return;
        }
      }

      // Transient failure: retain _pendingPing (same capturedAt & Idempotency-Key)
      // and retry cleanly.
      if (_isActive) {
        _scheduleNext(min(_retryDelaySeconds, _nextInSeconds));
      }
    } finally {
      _isSending = false;
    }
  }
}
