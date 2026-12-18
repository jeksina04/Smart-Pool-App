import 'dart:async';
import 'dart:io';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_skeleton/data/api/api_caller.dart';
import 'package:flutter_skeleton/data/api/api_service.dart';
import 'package:flutter_skeleton/data/storage/storage.dart';
import 'package:flutter_skeleton/domain/interactor/technician_water_lsi_interactor.dart';
import 'package:flutter_skeleton/domain/model/technician_today_routes_model.dart';
import 'package:flutter_skeleton/domain/model/technician_visit_detail_model.dart';
import 'package:flutter_skeleton/domain/model/technician_visit_tools_model.dart';
import 'package:flutter_skeleton/domain/repo/technician_routes_repo.dart';
import 'package:flutter_skeleton/presentation/screen/technician/dashboard/data_source/technician_routes_data_source_impl.dart';
import 'package:flutter_skeleton/presentation/service/navigation.dart';
import 'package:flutter_skeleton/util/app_assets.dart';
import 'package:flutter_skeleton/util/app_colors.dart';
import 'package:flutter_skeleton/util/app_typography.dart';
import 'package:get_it/get_it.dart';

/// Screen: "T9 · Water readings"
/// Reads data.readings from in-memory Stop detail fetched on T6 / main page
/// (no GET API call on this screen), falling back to Today route readingConfig
/// and previousVisits when needed.
/// Keeps typed values in memory for Complete (T19) & Dosage (T10).
/// Calls POST /api/mob/technician/tools/lsi once pH, temperature, calcium,
/// alkalinity and CYA are typed in.
class TechWaterReadingsScreen extends StatefulWidget {
  final String? visitId;
  final String? etag;
  final String? customerName;
  final TechnicianVisitDetailData? visitData;

  const TechWaterReadingsScreen({
    super.key,
    this.visitId,
    this.etag,
    this.customerName,
    this.visitData,
  });

  @override
  State<TechWaterReadingsScreen> createState() =>
      _TechWaterReadingsScreenState();
}

class _TechWaterReadingsScreenState extends State<TechWaterReadingsScreen> {
  String? _visitId;
  TechnicianVisitDetailData? _visitDetail;
  final Map<String, double> _typedValues = <String, double>{};
  TechnicianWaterLsiData? _lsiResult;
  bool _isCalculatingLsi = false;
  String? _lsiError;
  String? _lastLsiSignature;
  String? _pendingLsiSignature;
  String? _pendingLsiIdempotencyKey;
  bool _isOnline = true;
  StreamSubscription<List<ConnectivityResult>>? _connectivitySub;

  @override
  void initState() {
    super.initState();
    _initVisitReadings();
    _initConnectivity();
  }

  @override
  void dispose() {
    _connectivitySub?.cancel();
    super.dispose();
  }

  void _initConnectivity() {
    final connectivity = Connectivity();
    connectivity.checkConnectivity().then(_updateOnlineState);
    _connectivitySub = connectivity.onConnectivityChanged.listen(_updateOnlineState);
  }

  void _updateOnlineState(List<ConnectivityResult> results) {
    final connected = results.any((r) => r != ConnectivityResult.none);
    if (!mounted) return;
    final becameOnline = !_isOnline && connected;
    if (_isOnline != connected) {
      setState(() {
        _isOnline = connected;
      });
    }
    if (becameOnline) {
      _maybeCalculateLsi();
    }
  }

  String? _resolveVisitId() {
    final direct = widget.visitId?.trim();
    if (direct != null && direct.isNotEmpty) return direct;
    final dataId = widget.visitData?.id?.trim();
    if (dataId != null && dataId.isNotEmpty) return dataId;
    final name = widget.customerName?.trim();
    if (name != null && name.isNotEmpty) {
      try {
        return GetIt.I
            .get<StorageService>()
            .todayRoutes
            ?.data
            ?.resolveLinkIds(customerName: name)
            .visitId;
      } catch (_) {}
    }
    return null;
  }

  void _initVisitReadings() {
    _visitId = _resolveVisitId();
    final storage = GetIt.I.get<StorageService>();
    final id = _visitId;

    TechnicianVisitDetailData? detail;
    if (id != null && id.isNotEmpty) {
      if (widget.visitData != null) {
        final session = storage.saveVisitDetailSession(
          id,
          widget.visitData,
          etag: widget.etag,
        );
        detail = session.visitDetail ?? widget.visitData;
      } else {
        detail = storage.getVisitSession(id)?.visitDetail;
      }
      final resolvedSession = storage.getVisitSession(id);
      if (resolvedSession != null) {
        _typedValues.addAll(resolvedSession.readingValues);
        _lsiResult = resolvedSession.lsiResult;
        if (_lsiResult != null) {
          _lastLsiSignature = _currentLsiSignature();
        }
      }
    } else {
      detail = widget.visitData;
      for (final reading in detail?.readings ?? const <VisitReadingModel>[]) {
        final code = reading.code?.trim();
        final value = reading.value?.toDouble();
        if (code != null && code.isNotEmpty && value != null) {
          _typedValues[code] = value;
        }
      }
    }

    if (detail == null || (detail.readings?.isEmpty ?? true)) {
      detail = _buildVisitDetailFromTodayRoutes(base: detail);
    }
    _visitDetail = detail;

    if (id != null && id.isNotEmpty && _visitDetail != null) {
      storage.saveVisitDetailSession(id, _visitDetail, etag: widget.etag);
    }

    if (_lsiResult == null) {
      _maybeCalculateLsi();
    }
  }

  String? _inferReadingGroup(String? rawCode) {
    final code = (rawCode ?? '').trim().toLowerCase();
    switch (code) {
      case 'free_chlorine':
      case 'total_chlorine':
      case 'combined_chlorine':
      case 'fc':
      case 'tc':
      case 'cc':
        return 'Sanitiser';
      case 'ph':
      case 'total_alkalinity':
      case 'alkalinity':
      case 'ta':
      case 'calcium_hardness':
      case 'hardness':
      case 'ch':
      case 'cya':
      case 'cyanuric_acid':
        return 'Balance';
      case 'salt':
      case 'salinity':
      case 'tds':
      case 'phosphates':
      case 'phosphate':
        return 'Minerals';
      default:
        return 'Equipment';
    }
  }

  TechnicianVisitDetailData? _buildVisitDetailFromTodayRoutes({
    TechnicianVisitDetailData? base,
  }) {
    try {
      final todayData = GetIt.I.get<StorageService>().todayRoutes?.data;
      final params = todayData?.readingConfig?.parameters ??
          const <ReadingConfigParamModel>[];
      if (params.isEmpty) return base;

      final link = todayData?.resolveLinkIds(
        visitId: _visitId ?? base?.id,
        poolId: base?.pool?.id ?? base?.poolId,
        customerName: widget.customerName ?? base?.customer?.name,
      );
      final poolId = base?.pool?.id ?? base?.poolId ?? link?.poolId;
      final lastValues = <String, num>{};
      if (poolId != null && poolId.isNotEmpty) {
        for (final prev in todayData?.previousVisits ?? const <PreviousVisitModel>[]) {
          if (prev.poolId == poolId) {
            for (final r in prev.readings ?? const <ReadingItemModel>[]) {
              final code = r.parameter?.trim();
              if (code != null && code.isNotEmpty && r.value != null) {
                lastValues[code] = r.value!;
              }
            }
            break;
          }
        }
      }

      final fallbackReadings = params.map((p) {
        final code = p.code?.trim();
        return VisitReadingModel(
          code: p.code,
          label: p.label,
          group: _inferReadingGroup(code),
          unit: p.unit,
          target: (p.minNormal != null || p.maxNormal != null)
              ? VisitRangeModel(min: p.minNormal, max: p.maxNormal)
              : null,
          allowed: (p.minAllowed != null || p.maxAllowed != null)
              ? VisitRangeModel(min: p.minAllowed, max: p.maxAllowed)
              : null,
          step: p.step,
          requiredField: p.required,
          lastValue: code != null ? lastValues[code] : null,
        );
      }).toList();

      if (base != null) {
        return TechnicianVisitDetailData(
          id: base.id ?? _visitId,
          status: base.status,
          scheduledDate: base.scheduledDate,
          arrivedAt: base.arrivedAt,
          completedAt: base.completedAt,
          stop: base.stop,
          customer: base.customer,
          address: base.address,
          access: base.access,
          pool: base.pool,
          poolId: poolId,
          healthScore: base.healthScore,
          counts: base.counts,
          checklist: base.checklist,
          readings: fallbackReadings,
          media: base.media,
          customerNotes: base.customerNotes,
          officeNotes: base.officeNotes,
          signature: base.signature,
          charges: base.charges,
          etag: base.etag,
        );
      }

      return TechnicianVisitDetailData(
        id: _visitId,
        poolId: poolId,
        readings: fallbackReadings,
      );
    } catch (_) {
      return base;
    }
  }

  TechnicianRoutesRepo _createRepo() =>
      TechnicianRoutesRepo(TechnicianRoutesDataSourceImpl());

  void _persistTypedValuesToSession() {
    final id = _visitId;
    if (id == null || id.isEmpty) return;
    final session = GetIt.I.get<StorageService>().getOrCreateVisitSession(id);
    session.readingValues
      ..clear()
      ..addAll(_typedValues);
    session.lsiResult = _lsiResult;
  }

  double? _findReadingValue(bool Function(String code, String label) matcher) {
    for (final reading in _visitDetail?.readings ?? const <VisitReadingModel>[]) {
      final code = reading.code?.trim().toLowerCase() ?? '';
      final label = reading.label?.trim().toLowerCase() ?? '';
      if (matcher(code, label)) {
        final rawCode = reading.code?.trim();
        if (rawCode != null && _typedValues.containsKey(rawCode)) {
          return _typedValues[rawCode];
        }
        return reading.value?.toDouble();
      }
    }
    return null;
  }

  double? get _phValue => _findReadingValue(
        (code, label) =>
            code == 'ph' ||
            code == 'ph_level' ||
            label == 'ph' ||
            label.startsWith('ph ') ||
            label.startsWith('ph('),
      );

  double? get _temperatureFValue => _findReadingValue(
        (code, label) =>
            code == 'temperaturef' ||
            code == 'temperature_f' ||
            code == 'water_temp_f' ||
            code == 'temp_f' ||
            code.contains('temp') ||
            label.contains('temp'),
      );

  double? get _calciumValue => _findReadingValue(
        (code, label) =>
            code == 'calciumhardness' ||
            code == 'calcium_hardness' ||
            code == 'ch' ||
            code.contains('calcium') ||
            code.contains('hardness') ||
            label.contains('calcium') ||
            label.contains('hardness'),
      );

  double? get _alkalinityValue => _findReadingValue(
        (code, label) =>
            code == 'totalalkalinity' ||
            code == 'total_alkalinity' ||
            code.contains('alkalin') ||
            label.contains('alkalin'),
      );

  double? get _cyaValue => _findReadingValue(
        (code, label) =>
            code == 'cya' ||
            code == 'cyanuric_acid' ||
            code == 'stabilizer' ||
            code.contains('cya') ||
            code.contains('stabilizer') ||
            label.contains('cya') ||
            label.contains('cyanuric') ||
            label.contains('stabilizer'),
      );

  List<String> _missingLsiInputs() {
    final missing = <String>[];
    if (_phValue == null) missing.add('pH');
    if (_temperatureFValue == null) missing.add('Temperature (°F)');
    if (_calciumValue == null) missing.add('Calcium hardness');
    if (_alkalinityValue == null) missing.add('Total alkalinity');
    if (_cyaValue == null) missing.add('CYA');
    return missing;
  }

  double? get _saltValue =>
      _findReadingValue(
        (code, label) => code == 'salt' || label.contains('salt'),
      ) ??
      _findReadingValue(
        (code, label) => code == 'tds' || label.contains('tds'),
      );

  String? _currentLsiSignature() {
    final ph = _phValue;
    final temp = _temperatureFValue;
    final calcium = _calciumValue;
    final alk = _alkalinityValue;
    final cya = _cyaValue;
    if (ph == null ||
        temp == null ||
        calcium == null ||
        alk == null ||
        cya == null) {
      return null;
    }
    return '$ph|$temp|$calcium|$alk|$cya|${_saltValue ?? ''}';
  }

  bool get _hasAllRequiredLsiInputs => _currentLsiSignature() != null;

  Future<void> _maybeCalculateLsi({bool forceRetry = false}) async {
    final ph = _phValue;
    final temp = _temperatureFValue;
    final calcium = _calciumValue;
    final alk = _alkalinityValue;
    final cya = _cyaValue;
    final salt = _saltValue;
    final sig = _currentLsiSignature();

    if (ph == null ||
        temp == null ||
        calcium == null ||
        alk == null ||
        cya == null ||
        sig == null) {
      if (_lsiResult != null || _lsiError != null || _lastLsiSignature != null) {
        if (mounted) {
          setState(() {
            _lsiResult = null;
            _lsiError = null;
          });
        } else {
          _lsiResult = null;
          _lsiError = null;
        }
        _lastLsiSignature = null;
        _pendingLsiSignature = null;
        _pendingLsiIdempotencyKey = null;
        _persistTypedValuesToSession();
      }
      return;
    }

    if (!forceRetry && sig == _lastLsiSignature && _lsiResult != null) return;

    if (!_isOnline) {
      if (mounted) {
        setState(() {
          _lsiResult = null;
          _lsiError =
              'Water balance requires an internet connection — readings stay saved on your phone.';
          _isCalculatingLsi = false;
        });
      }
      _lastLsiSignature = null;
      _persistTypedValuesToSession();
      return;
    }

    if (_pendingLsiSignature != sig || _pendingLsiIdempotencyKey == null) {
      _pendingLsiSignature = sig;
      _pendingLsiIdempotencyKey = ApiService.generateUuidV4();
    }

    setState(() {
      _isCalculatingLsi = true;
      _lsiError = null;
    });

    try {
      final res = GetIt.I.isRegistered<CalculateWaterLsi>()
          ? await GetIt.I.get<CalculateWaterLsi>()(
              ph: ph,
              temperatureF: temp,
              calciumHardness: calcium,
              totalAlkalinity: alk,
              cya: cya,
              salt: salt,
              idempotencyKey: _pendingLsiIdempotencyKey,
            )
          : await _createRepo().calculateWaterLsi(
              ph: ph,
              temperatureF: temp,
              calciumHardness: calcium,
              totalAlkalinity: alk,
              cya: cya,
              salt: salt,
              idempotencyKey: _pendingLsiIdempotencyKey,
            );
      if (!mounted || _currentLsiSignature() != sig) return;

      _pendingLsiSignature = null;
      _pendingLsiIdempotencyKey = null;
      _lastLsiSignature = sig;
      setState(() {
        _lsiResult = res.data;
        _isCalculatingLsi = false;
        _lsiError = null;
      });
      _persistTypedValuesToSession();
    } catch (e) {
      if (!mounted || _currentLsiSignature() != sig) return;
      final isValidation = e is ApiException && e.statusCode == 422;
      if (isValidation) {
        _pendingLsiSignature = null;
        _pendingLsiIdempotencyKey = null;
      }
      setState(() {
        _isCalculatingLsi = false;
        _lsiResult = null;
        _lsiError = isValidation
            ? (e.message.isNotEmpty
                ? e.message
                : 'Water balance reading missing or out of range.')
            : (e is HttpException
                ? e.message
                : 'Unable to calculate water balance.');
      });
      _persistTypedValuesToSession();
    }
  }

  _ReadingStatus _evaluateStatus(VisitReadingModel reading, double? val) {
    if (val == null) return _ReadingStatus.empty;
    final min = reading.target?.min?.toDouble();
    final max = reading.target?.max?.toDouble();
    if (min != null && val < min) return _ReadingStatus.low;
    if (max != null && val > max) return _ReadingStatus.high;
    return _ReadingStatus.ok;
  }

  String _formatNumber(num value) {
    final d = value.toDouble();
    if ((d - d.roundToDouble()).abs() < 0.0001) {
      return d.round().toString();
    }
    final rounded = double.parse(d.toStringAsFixed(3));
    return rounded.toString();
  }

  String _formatTargetLine(VisitReadingModel reading) {
    final unit = reading.unit?.trim() ?? '';
    final min = reading.target?.min;
    final max = reading.target?.max;
    String targetPart = '';
    if (min != null && max != null) {
      targetPart = 'target ${_formatNumber(min)}–${_formatNumber(max)}';
    } else if (min != null) {
      targetPart = 'target ≥${_formatNumber(min)}';
    } else if (max != null) {
      targetPart = 'target under ${_formatNumber(max)}';
    }
    if (unit.isNotEmpty && targetPart.isNotEmpty) {
      return '$unit · $targetPart';
    }
    return unit.isNotEmpty ? unit : targetPart;
  }

  Future<void> _editReading(VisitReadingModel reading) async {
    final code = reading.code?.trim();
    if (code == null || code.isEmpty) return;

    final current = _typedValues[code] ?? reading.value?.toDouble();
    final unit = reading.unit?.trim() ?? '';
    final minAllowed = reading.allowed?.min?.toDouble();
    final maxAllowed = reading.allowed?.max?.toDouble();

    final targetLine = _formatTargetLine(reading);
    final subtitleParts = <String>[
      if (targetLine.isNotEmpty) targetLine,
      if (reading.lastValue != null)
        'last visit ${_formatNumber(reading.lastValue!)}',
    ];
    final subtitle = subtitleParts.join(' · ');

    final allowedNote = (minAllowed != null && maxAllowed != null)
        ? 'Allowed range: ${_formatNumber(minAllowed)}–${_formatNumber(maxAllowed)}. Values outside the allowed range are refused. Outside the target the card shows Low / High.'
        : 'Values outside the allowed range are refused. Outside the target the card shows Low / High.';

    final result = await showModalBottomSheet<_EditReadingResult>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24.r)),
      ),
      builder: (_) => _EditReadingBottomSheet(
        title: reading.label ?? code,
        unit: unit,
        initialText: current != null ? _formatNumber(current) : '',
        subtitle: subtitle,
        allowedNote: allowedNote,
        minAllowed: minAllowed,
        maxAllowed: maxAllowed,
        formatNumber: _formatNumber,
      ),
    );

    if (!mounted || result == null) return;

    setState(() {
      if (result.cleared) {
        _typedValues.remove(code);
      } else if (result.value != null) {
        _typedValues[code] = result.value!;
      }
    });
    _persistTypedValuesToSession();
    _maybeCalculateLsi();
  }

  List<_ReadingGroupSection> _groupReadings(List<VisitReadingModel> readings) {
    final map = <String, List<VisitReadingModel>>{};
    for (final reading in readings) {
      final raw = reading.group?.trim();
      final key = (raw != null && raw.isNotEmpty) ? raw : 'Other';
      map.putIfAbsent(key, () => <VisitReadingModel>[]).add(reading);
    }
    return map.entries
        .map((e) => _ReadingGroupSection(title: e.key, items: e.value))
        .toList();
  }

  String? _effectiveEtag() {
    final id = _visitId;
    if (id != null && id.isNotEmpty) {
      final storage = GetIt.I.get<StorageService>();
      final sessionEtag = storage.getVisitSession(id)?.etag?.trim();
      if (sessionEtag != null && sessionEtag.isNotEmpty) return sessionEtag;
      final stored = storage.getVisitEtag(id)?.trim();
      if (stored != null && stored.isNotEmpty) return stored;
    }
    return _visitDetail?.etag ?? widget.etag;
  }

  void _openPhotos() {
    _persistTypedValuesToSession();
    Navigator.of(context).pushNamed(
      Routes.techPhotosVideo,
      arguments: <String, dynamic>{
        'visitId': _visitId,
        'etag': _effectiveEtag(),
        'visitData': _visitDetail,
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final readings = _visitDetail?.readings ?? const <VisitReadingModel>[];
    final groups = _groupReadings(readings);
    final outOfRangeReadings = <({String label, _ReadingStatus status})>[];
    for (final r in readings) {
      final code = r.code?.trim();
      final val = code != null ? _typedValues[code] : null;
      final status = _evaluateStatus(r, val);
      if (status == _ReadingStatus.low || status == _ReadingStatus.high) {
        outOfRangeReadings.add((
          label: r.label ?? code ?? 'Reading',
          status: status,
        ));
      }
    }

    return Scaffold(
      backgroundColor: const Color(0xFFF7FAFC),
      body: SafeArea(
        child: Column(
          children: [
            _buildHeaderBar(),
            Expanded(
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                padding: EdgeInsets.symmetric(
                  horizontal: 20.w,
                  vertical: 8.h,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Last visit shown in grey — tap a value to edit.',
                      style: TextStyle(
                        fontFamily: AppTypography.poppinsFont,
                        fontSize: 13.sp,
                        fontWeight: FontWeight.w400,
                        color: const Color(0xFF7D8A99),
                      ),
                    ),
                    18.verticalSpace,
                    if (groups.isEmpty)
                      Container(
                        width: double.infinity,
                        padding: EdgeInsets.all(20.w),
                        decoration: BoxDecoration(
                          color: AppColors.white,
                          borderRadius: BorderRadius.circular(16.r),
                        ),
                        child: Text(
                          'No water readings configured for this stop.',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontFamily: AppTypography.poppinsFont,
                            fontSize: 14.sp,
                            color: const Color(0xFF7D8A99),
                          ),
                        ),
                      )
                    else
                      ...groups.map(_buildGroupWidget),
                    if (outOfRangeReadings.isNotEmpty) ...[
                      _buildWarningBanner(outOfRangeReadings),
                      12.verticalSpace,
                    ],
                    _buildLsiWaterBalanceCard(),
                    12.verticalSpace,
                    _buildTemperatureNoticeBanner(),
                    20.verticalSpace,
                    _buildContinueToPhotosButton(),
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

  Widget _buildGroupWidget(_ReadingGroupSection group) {
    final rows = <Widget>[];
    for (int i = 0; i < group.items.length; i += 2) {
      final first = group.items[i];
      final second = (i + 1 < group.items.length) ? group.items[i + 1] : null;
      rows.add(
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(child: _buildDynamicReadingCard(first)),
              12.horizontalSpace,
              Expanded(
                child: second != null
                    ? _buildDynamicReadingCard(second)
                    : const SizedBox(),
              ),
            ],
          ),
        ),
      );
      if (i + 2 < group.items.length) {
        rows.add(12.verticalSpace);
      }
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionTitle(group.title),
        10.verticalSpace,
        ...rows,
        22.verticalSpace,
      ],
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
              onTap: () => Navigator.of(context).maybePop(),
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
            'Water readings',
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

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: TextStyle(
        fontFamily: AppTypography.poppinsFont,
        fontSize: 17.sp,
        fontWeight: FontWeight.w800,
        color: AppColors.darkNavy,
      ),
    );
  }

  Widget _buildDynamicReadingCard(VisitReadingModel reading) {
    final code = reading.code?.trim() ?? '';
    final typedVal = _typedValues[code];
    final status = _evaluateStatus(reading, typedVal);

    late final String badgeText;
    late final Color badgeColor;
    late final Color badgeTextColor;
    late final Color valueColor;

    switch (status) {
      case _ReadingStatus.low:
        badgeText = 'Low';
        badgeColor = const Color(0xFFFDE8E8);
        badgeTextColor = const Color(0xFFE53935);
        valueColor = const Color(0xFFC62828);
        break;
      case _ReadingStatus.high:
        badgeText = 'High';
        badgeColor = const Color(0xFFFDE8E8);
        badgeTextColor = const Color(0xFFE53935);
        valueColor = const Color(0xFFC62828);
        break;
      case _ReadingStatus.ok:
        badgeText = 'OK';
        badgeColor = const Color(0xFFE2F6EC);
        badgeTextColor = const Color(0xFF0F7645);
        valueColor = AppColors.darkNavy;
        break;
      case _ReadingStatus.empty:
        badgeText = '—';
        badgeColor = const Color(0xFFEBF1F8);
        badgeTextColor = const Color(0xFF7D8A99);
        valueColor = AppColors.darkNavy;
        break;
    }

    final displayValue = typedVal != null ? _formatNumber(typedVal) : '—';
    final lastVal = reading.lastValue;

    return GestureDetector(
      onTap: () => _editReading(reading),
      child: Container(
        padding: EdgeInsets.all(14.w),
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(16.r),
          boxShadow: const [
            BoxShadow(
              color: Color(0x08102A50),
              blurRadius: 8,
              offset: Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Text(
                    reading.label ?? code,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontFamily: AppTypography.poppinsFont,
                      fontSize: 12.5.sp,
                      color: const Color(0xFF7D8A99),
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
                4.horizontalSpace,
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 3.h),
                  decoration: BoxDecoration(
                    color: badgeColor,
                    borderRadius: BorderRadius.circular(10.r),
                  ),
                  child: Text(
                    badgeText,
                    style: TextStyle(
                      fontFamily: AppTypography.poppinsFont,
                      fontSize: 11.sp,
                      fontWeight: FontWeight.w700,
                      color: badgeTextColor,
                    ),
                  ),
                ),
              ],
            ),
            8.verticalSpace,
            Text(
              displayValue,
              style: TextStyle(
                fontFamily: AppTypography.poppinsFont,
                fontSize: 24.sp,
                fontWeight: FontWeight.w800,
                color: valueColor,
                height: 1.1,
              ),
            ),
            6.verticalSpace,
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _formatTargetLine(reading),
                  style: TextStyle(
                    fontFamily: AppTypography.poppinsFont,
                    fontSize: 11.5.sp,
                    color: const Color(0xFF526071),
                    fontWeight: FontWeight.w600,
                  ),
                ),
                if (lastVal != null) ...[
                  2.verticalSpace,
                  Text(
                    'Last: ${_formatNumber(lastVal)}',
                    style: TextStyle(
                      fontFamily: AppTypography.poppinsFont,
                      fontSize: 11.sp,
                      color: const Color(0xFF9AA5B5),
                      fontWeight: FontWeight.w400,
                    ),
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildWarningBanner(
    List<({String label, _ReadingStatus status})> outOfRangeReadings,
  ) {
    final String text;
    if (outOfRangeReadings.length == 1) {
      final item = outOfRangeReadings.first;
      final dir = item.status == _ReadingStatus.low ? 'below' : 'above';
      text = '${item.label} is $dir target — dosage needed';
    } else {
      final names = outOfRangeReadings.take(2).map((e) => e.label).join(', ');
      final extra = outOfRangeReadings.length > 2
          ? ' (+${outOfRangeReadings.length - 2} more)'
          : '';
      text = '$names$extra outside target — dosage needed';
    }

    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 12.h),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF2F2),
        borderRadius: BorderRadius.circular(14.r),
        border: Border.all(color: const Color(0xFFFFDEDE), width: 1),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: EdgeInsets.only(top: 2.h),
            child: SvgPicture.asset(
              AppAssets.icAlert,
              width: 14.w,
              height: 14.w,
              colorFilter: const ColorFilter.mode(
                Color(0xFFE53935),
                BlendMode.srcIn,
              ),
            ),
          ),
          8.horizontalSpace,
          Expanded(
            child: Text(
              text,
              style: TextStyle(
                fontFamily: AppTypography.poppinsFont,
                fontSize: 12.5.sp,
                color: const Color(0xFFB71C1C),
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLsiWaterBalanceCard() {
    final statusRaw = _lsiResult?.status?.trim().toLowerCase() ?? '';
    final statusLabel = statusRaw.isNotEmpty
        ? '${statusRaw[0].toUpperCase()}${statusRaw.substring(1)}'
        : null;
    final canRetryLsi = _isOnline &&
        !_isCalculatingLsi &&
        _hasAllRequiredLsiInputs &&
        _pendingLsiIdempotencyKey != null;

    Color statusBg = const Color(0xFFEBF1F8);
    Color statusFg = const Color(0xFF64748B);
    if (statusRaw == 'balanced') {
      statusBg = const Color(0xFFE2F6EC);
      statusFg = const Color(0xFF0F7645);
    } else if (statusRaw == 'corrosive' || statusRaw == 'scaling') {
      statusBg = const Color(0xFFFEF3C7);
      statusFg = const Color(0xFFB45309);
    }

    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(14.w),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(14.r),
        boxShadow: const [
          BoxShadow(
            color: Color(0x08102A50),
            blurRadius: 8,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'Water balance (LSI)',
                  style: TextStyle(
                    fontFamily: AppTypography.poppinsFont,
                    fontSize: 14.sp,
                    fontWeight: FontWeight.w700,
                    color: AppColors.darkNavy,
                  ),
                ),
              ),
              if (_isCalculatingLsi)
                SizedBox(
                  width: 16.w,
                  height: 16.w,
                  child: const CircularProgressIndicator(strokeWidth: 2),
                )
              else if (statusLabel != null)
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 3.h),
                  decoration: BoxDecoration(
                    color: statusBg,
                    borderRadius: BorderRadius.circular(10.r),
                  ),
                  child: Text(
                    statusLabel,
                    style: TextStyle(
                      fontFamily: AppTypography.poppinsFont,
                      fontSize: 11.5.sp,
                      fontWeight: FontWeight.w700,
                      color: statusFg,
                    ),
                  ),
                ),
            ],
          ),
          8.verticalSpace,
          if (_lsiResult != null) ...[
            Row(
              children: [
                Text(
                  'LSI: ${_lsiResult!.lsi != null ? _lsiResult!.lsi!.toStringAsFixed(2) : '—'}',
                  style: TextStyle(
                    fontFamily: AppTypography.poppinsFont,
                    fontSize: 16.sp,
                    fontWeight: FontWeight.w800,
                    color: AppColors.darkNavy,
                  ),
                ),
                if (_lsiResult!.targetPh != null) ...[
                  12.horizontalSpace,
                  Text(
                    'Target pH: ${_lsiResult!.targetPh!.toStringAsFixed(2)}',
                    style: TextStyle(
                      fontFamily: AppTypography.poppinsFont,
                      fontSize: 12.sp,
                      color: const Color(0xFF64748B),
                    ),
                  ),
                ],
              ],
            ),
            if (_lsiResult!.advice.isNotEmpty) ...[
              6.verticalSpace,
              ..._lsiResult!.advice.map(
                (line) => Padding(
                  padding: EdgeInsets.only(bottom: 2.h),
                  child: Text(
                    line,
                    style: TextStyle(
                      fontFamily: AppTypography.poppinsFont,
                      fontSize: 12.sp,
                      color: const Color(0xFF475569),
                    ),
                  ),
                ),
              ),
            ],
          ] else if (_lsiError != null) ...[
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Expanded(
                  child: Text(
                    _lsiError!,
                    style: TextStyle(
                      fontFamily: AppTypography.poppinsFont,
                      fontSize: 12.sp,
                      color: _isOnline
                          ? const Color(0xFFB71C1C)
                          : const Color(0xFF7D8A99),
                    ),
                  ),
                ),
                if (canRetryLsi) ...[
                  8.horizontalSpace,
                  TextButton(
                    onPressed: () => _maybeCalculateLsi(forceRetry: true),
                    style: TextButton.styleFrom(
                      padding: EdgeInsets.symmetric(
                        horizontal: 10.w,
                        vertical: 4.h,
                      ),
                      minimumSize: Size.zero,
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    ),
                    child: Text(
                      'Retry',
                      style: TextStyle(
                        fontFamily: AppTypography.poppinsFont,
                        fontSize: 12.sp,
                        fontWeight: FontWeight.w700,
                        color: AppColors.primaryBlue,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ] else ...[
            Builder(
              builder: (_) {
                final missing = _missingLsiInputs();
                final message = missing.isEmpty
                    ? 'Enter pH, temperature (°F), calcium hardness, total alkalinity & CYA to compute LSI.'
                    : 'Still needed for LSI: ${missing.join(', ')}';
                return Text(
                  message,
                  style: TextStyle(
                    fontFamily: AppTypography.poppinsFont,
                    fontSize: 12.sp,
                    color: const Color(0xFF7D8A99),
                  ),
                );
              },
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildTemperatureNoticeBanner() {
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
            child: Icon(
              Icons.info_outline_rounded,
              size: 15.w,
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
                  height: 1.45,
                ),
                children: const [
                  TextSpan(
                    text:
                        'Temperature and flow rate are read off the equipment and typed in. ',
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                  TextSpan(
                    text:
                        'Temperature changes the dose — a warm pool burns chlorine faster — so it is worth getting right.',
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildContinueToPhotosButton() {
    return SizedBox(
      width: double.infinity,
      height: 52.h,
      child: OutlinedButton(
        onPressed: _openPhotos,
        style: OutlinedButton.styleFrom(
          backgroundColor: AppColors.white,
          foregroundColor: AppColors.darkNavy,
          side: const BorderSide(color: Color(0xFFE2E8F0)),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(26.r),
          ),
        ),
        child: Text(
          'Continue to photos',
          style: TextStyle(
            fontFamily: AppTypography.poppinsFont,
            fontSize: 15.5.sp,
            fontWeight: FontWeight.w700,
            color: AppColors.darkNavy,
          ),
        ),
      ),
    );
  }
}

enum _ReadingStatus { low, ok, high, empty }

class _ReadingGroupSection {
  final String title;
  final List<VisitReadingModel> items;

  const _ReadingGroupSection({required this.title, required this.items});
}

class _EditReadingResult {
  final double? value;
  final bool cleared;

  const _EditReadingResult({this.value, this.cleared = false});
}

class _EditReadingBottomSheet extends StatefulWidget {
  final String title;
  final String unit;
  final String initialText;
  final String subtitle;
  final String allowedNote;
  final double? minAllowed;
  final double? maxAllowed;
  final String Function(num) formatNumber;

  const _EditReadingBottomSheet({
    required this.title,
    required this.unit,
    required this.initialText,
    required this.subtitle,
    required this.allowedNote,
    required this.minAllowed,
    required this.maxAllowed,
    required this.formatNumber,
  });

  @override
  State<_EditReadingBottomSheet> createState() =>
      _EditReadingBottomSheetState();
}

class _EditReadingBottomSheetState extends State<_EditReadingBottomSheet> {
  late final TextEditingController _controller;
  String? _inlineError;
  bool _isClosing = false;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.initialText);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  String? _validateInput(String rawText) {
    final trimmed = rawText.trim();
    if (trimmed.isEmpty) return null;
    final parsed = double.tryParse(trimmed);
    if (parsed == null || !parsed.isFinite) return 'Enter a valid number.';
    if (widget.minAllowed != null && parsed < widget.minAllowed!) {
      return 'Must be at least ${widget.formatNumber(widget.minAllowed!)}.';
    }
    if (widget.maxAllowed != null && parsed > widget.maxAllowed!) {
      return 'Must be at most ${widget.formatNumber(widget.maxAllowed!)}.';
    }
    return null;
  }

  void _handleKeyboardDone() {
    setState(() {
      _inlineError = _validateInput(_controller.text);
    });
    FocusScope.of(context).unfocus();
  }

  void _close([_EditReadingResult? result]) {
    if (_isClosing) return;
    _isClosing = true;
    FocusScope.of(context).unfocus();
    Navigator.of(context).pop(result);
  }

  void _submit() {
    final err = _validateInput(_controller.text);
    if (err != null) {
      setState(() => _inlineError = err);
      return;
    }
    final trimmed = _controller.text.trim();
    if (trimmed.isEmpty) {
      _close(const _EditReadingResult(cleared: true));
      return;
    }
    _close(_EditReadingResult(value: double.parse(trimmed)));
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        left: 20.w,
        right: 20.w,
        top: 12.h,
        bottom: MediaQuery.of(context).viewInsets.bottom +
            MediaQuery.paddingOf(context).bottom +
            16.h,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 38.w,
                height: 4.h,
                decoration: BoxDecoration(
                  color: const Color(0xFFD6DEE8),
                  borderRadius: BorderRadius.circular(2.r),
                ),
              ),
            ),
            14.verticalSpace,
            Text(
              widget.title,
              style: TextStyle(
                fontFamily: AppTypography.poppinsFont,
                fontSize: 19.sp,
                fontWeight: FontWeight.w800,
                color: AppColors.darkNavy,
              ),
            ),
            if (widget.subtitle.isNotEmpty) ...[
              4.verticalSpace,
              Text(
                widget.subtitle,
                style: TextStyle(
                  fontFamily: AppTypography.poppinsFont,
                  fontSize: 13.sp,
                  fontWeight: FontWeight.w500,
                  color: const Color(0xFF5D6B7C),
                ),
              ),
            ],
            16.verticalSpace,
            Text(
              widget.unit.isNotEmpty
                  ? "TODAY'S VALUE (${widget.unit.toUpperCase()})"
                  : "TODAY'S VALUE",
              style: TextStyle(
                fontFamily: AppTypography.poppinsFont,
                fontSize: 11.5.sp,
                fontWeight: FontWeight.w700,
                letterSpacing: 0.6,
                color: const Color(0xFF475569),
              ),
            ),
            8.verticalSpace,
            TextField(
              controller: _controller,
              autofocus: true,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
                signed: false,
              ),
              textInputAction: TextInputAction.done,
              onSubmitted: (_) => _handleKeyboardDone(),
              style: TextStyle(
                fontFamily: AppTypography.poppinsFont,
                fontSize: 16.sp,
                fontWeight: FontWeight.w600,
                color: AppColors.darkNavy,
              ),
              onChanged: (text) {
                setState(() {
                  _inlineError = _validateInput(text);
                });
              },
              decoration: InputDecoration(
                hintText: 'Enter value',
                hintStyle: TextStyle(
                  fontFamily: AppTypography.poppinsFont,
                  fontSize: 14.5.sp,
                  fontWeight: FontWeight.w400,
                  color: const Color(0xFF9AA5B5),
                ),
                filled: true,
                fillColor: const Color(0xFFF3F6FA),
                errorText: _inlineError,
                contentPadding: EdgeInsets.symmetric(
                  horizontal: 14.w,
                  vertical: 14.h,
                ),
                suffixIcon: _controller.text.isNotEmpty
                    ? IconButton(
                        onPressed: () {
                          setState(() {
                            _controller.clear();
                            _inlineError = null;
                          });
                        },
                        icon: Icon(
                          Icons.close_rounded,
                          size: 18.w,
                          color: const Color(0xFF7D8A99),
                        ),
                      )
                    : null,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12.r),
                  borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12.r),
                  borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12.r),
                  borderSide: const BorderSide(
                    color: AppColors.primaryBlue,
                    width: 1.5,
                  ),
                ),
              ),
            ),
            10.verticalSpace,
            Text(
              widget.allowedNote,
              style: TextStyle(
                fontFamily: AppTypography.poppinsFont,
                fontSize: 12.sp,
                height: 1.4,
                color: const Color(0xFF5D6B7C),
              ),
            ),
            18.verticalSpace,
            SizedBox(
              width: double.infinity,
              height: 50.h,
              child: ElevatedButton(
                onPressed: _submit,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primaryBlue,
                  foregroundColor: AppColors.white,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(25.r),
                  ),
                ),
                child: Text(
                  'Done',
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
                onPressed: () => _close(),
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
    );
  }
}
