import 'dart:async';
import 'dart:io';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_skeleton/data/api/api_caller.dart';
import 'package:flutter_skeleton/data/api/api_service.dart';
import 'package:flutter_skeleton/data/storage/storage.dart';
import 'package:flutter_skeleton/domain/interactor/technician_visit_detail_interactor.dart';
import 'package:flutter_skeleton/domain/interactor/technician_water_lsi_interactor.dart';
import 'package:flutter_skeleton/domain/model/technician_visit_detail_model.dart';
import 'package:flutter_skeleton/domain/model/technician_visit_tools_model.dart';
import 'package:flutter_skeleton/domain/repo/technician_routes_repo.dart';
import 'package:flutter_skeleton/presentation/custom/full_screen_loader.dart';
import 'package:flutter_skeleton/presentation/screen/technician/dashboard/data_source/technician_routes_data_source_impl.dart';
import 'package:flutter_skeleton/presentation/service/navigation.dart';
import 'package:flutter_skeleton/util/app_assets.dart';
import 'package:flutter_skeleton/util/app_colors.dart';
import 'package:flutter_skeleton/util/app_typography.dart';
import 'package:get_it/get_it.dart';

/// Screen: "T9 · Water readings"
/// Reads data.readings from in-memory Stop detail fetched on T6 (no GET, no PATCH).
/// Keeps typed values in memory for Complete (T19) & Dosage (T10).
/// Calls POST /api/mob/technician/tools/lsi once pH, temperature, calcium,
/// alkalinity and CYA are typed in. Hides "Get AI Recommendation" when offline.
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
  bool _isLoadingVisit = false;
  bool _isCalculatingLsi = false;
  String? _lsiError;
  String? _loadError;
  String? _lastLsiSignature;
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
    final connected = results.contains(ConnectivityResult.mobile) ||
        results.contains(ConnectivityResult.wifi) ||
        results.contains(ConnectivityResult.ethernet);
    if (mounted && _isOnline != connected) {
      setState(() {
        _isOnline = connected;
      });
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

    if (id != null && id.isNotEmpty) {
      TechnicianVisitSession? session;
      if (widget.visitData != null) {
        session = storage.saveVisitDetailSession(
          id,
          widget.visitData,
          etag: widget.etag,
        );
      } else {
        session = storage.getVisitSession(id);
      }
      _visitDetail = session?.visitDetail ?? widget.visitData;
      if (session != null) {
        _typedValues.addAll(session.readingValues);
        _lsiResult = session.lsiResult;
      }
    } else {
      _visitDetail = widget.visitData;
      for (final reading in _visitDetail?.readings ?? const <VisitReadingModel>[]) {
        final code = reading.code?.trim();
        final value = reading.value?.toDouble();
        if (code != null && code.isNotEmpty && value != null) {
          _typedValues[code] = value;
        }
      }
    }

    if (_visitDetail == null && id != null && id.isNotEmpty) {
      _loadFallbackVisitDetail();
    } else {
      _maybeCalculateLsi();
    }
  }

  TechnicianRoutesRepo _createRepo() =>
      TechnicianRoutesRepo(TechnicianRoutesDataSourceImpl());

  Future<void> _loadFallbackVisitDetail() async {
    final id = _visitId;
    if (id == null || id.isEmpty) return;

    setState(() {
      _isLoadingVisit = true;
      _loadError = null;
    });

    try {
      final res = GetIt.I.isRegistered<GetTechnicianVisitDetail>()
          ? await GetIt.I.get<GetTechnicianVisitDetail>()(id)
          : await _createRepo().getVisitDetail(id);
      if (!mounted) return;
      final session = GetIt.I.get<StorageService>().getVisitSession(id);
      setState(() {
        _visitDetail = res.data ?? session?.visitDetail;
        if (session != null) {
          _typedValues
            ..clear()
            ..addAll(session.readingValues);
        }
        _isLoadingVisit = false;
      });
      _maybeCalculateLsi();
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isLoadingVisit = false;
        _loadError =
            e is HttpException ? e.message : 'Unable to load water readings.';
      });
    }
  }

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
        (code, label) => code == 'ph' || label.startsWith('ph'),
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
            code.contains('calcium') ||
            label.contains('calcium'),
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
            code.contains('cya') ||
            label.contains('cya') ||
            label.contains('cyanuric'),
      );

  double? get _saltValue => _findReadingValue(
        (code, label) =>
            code == 'salt' || code == 'tds' || label.contains('salt'),
      );

  Future<void> _maybeCalculateLsi() async {
    final ph = _phValue;
    final temp = _temperatureFValue;
    final calcium = _calciumValue;
    final alk = _alkalinityValue;
    final cya = _cyaValue;
    final salt = _saltValue;

    if (ph == null ||
        temp == null ||
        calcium == null ||
        alk == null ||
        cya == null) {
      return;
    }

    final sig = '$ph|$temp|$calcium|$alk|$cya|${salt ?? ''}';
    if (sig == _lastLsiSignature && _lsiResult != null) return;
    _lastLsiSignature = sig;

    setState(() {
      _isCalculatingLsi = true;
      _lsiError = null;
    });

    try {
      final key = ApiService.generateUuidV4();
      final res = GetIt.I.isRegistered<CalculateWaterLsi>()
          ? await GetIt.I.get<CalculateWaterLsi>()(
              ph: ph,
              temperatureF: temp,
              calciumHardness: calcium,
              totalAlkalinity: alk,
              cya: cya,
              salt: salt,
              idempotencyKey: key,
            )
          : await _createRepo().calculateWaterLsi(
              ph: ph,
              temperatureF: temp,
              calciumHardness: calcium,
              totalAlkalinity: alk,
              cya: cya,
              salt: salt,
              idempotencyKey: key,
            );
      if (!mounted) return;
      setState(() {
        _lsiResult = res.data;
        _isCalculatingLsi = false;
        _lsiError = null;
      });
      _persistTypedValuesToSession();
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isCalculatingLsi = false;
        _lsiError = e is ApiException && e.statusCode == 422
            ? (e.message.isNotEmpty
                ? e.message
                : 'Water balance reading missing or out of range.')
            : null;
      });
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
    final oneDec = double.parse(d.toStringAsFixed(2));
    return oneDec.toString();
  }

  String _formatTargetLine(VisitReadingModel reading) {
    final unit = reading.unit?.trim() ?? '';
    final min = reading.target?.min;
    final max = reading.target?.max;
    String targetPart = '';
    if (min != null && max != null) {
      targetPart = 'target ${_formatNumber(min)}–${_formatNumber(max)}';
    } else if (min != null) {
      targetPart = 'min ${_formatNumber(min)}';
    } else if (max != null) {
      targetPart = 'max ${_formatNumber(max)}';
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
    final minAllowed = reading.allowed?.min?.toDouble();
    final maxAllowed = reading.allowed?.max?.toDouble();
    final step = (reading.step?.toDouble() ?? 0.5) > 0
        ? (reading.step?.toDouble() ?? 0.5)
        : 0.5;
    final controller = TextEditingController(
      text: current != null ? _formatNumber(current) : '',
    );

    String? inlineError;

    String? validateInput(String rawText) {
      final trimmed = rawText.trim();
      if (trimmed.isEmpty) return null;
      final parsed = double.tryParse(trimmed);
      if (parsed == null) return 'Enter a valid number.';
      if (minAllowed != null && parsed < minAllowed) {
        return 'Must be at least ${_formatNumber(minAllowed)}.';
      }
      if (maxAllowed != null && parsed > maxAllowed) {
        return 'Must be at most ${_formatNumber(maxAllowed)}.';
      }
      return null;
    }

    double clampToAllowed(double val) {
      var clamped = val;
      if (minAllowed != null && clamped < minAllowed) clamped = minAllowed;
      if (maxAllowed != null && clamped > maxAllowed) clamped = maxAllowed;
      return clamped;
    }

    final result = await showModalBottomSheet<_EditReadingResult>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20.r)),
      ),
      builder: (sheetContext) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            void stepBy(double delta) {
              final base = double.tryParse(controller.text.trim()) ??
                  reading.lastValue?.toDouble() ??
                  reading.target?.min?.toDouble() ??
                  minAllowed ??
                  0;
              final next = clampToAllowed(base + delta);
              setModalState(() {
                controller.text = _formatNumber(next);
                controller.selection = TextSelection.fromPosition(
                  TextPosition(offset: controller.text.length),
                );
                inlineError = null;
              });
            }

            return Padding(
              padding: EdgeInsets.only(
                left: 20.w,
                right: 20.w,
                top: 18.h,
                bottom: MediaQuery.of(sheetContext).viewInsets.bottom + 20.h,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    reading.label ?? code,
                    style: TextStyle(
                      fontFamily: AppTypography.poppinsFont,
                      fontSize: 17.5.sp,
                      fontWeight: FontWeight.w700,
                      color: AppColors.darkNavy,
                    ),
                  ),
                  4.verticalSpace,
                  Text(
                    _formatTargetLine(reading) +
                        (minAllowed != null && maxAllowed != null
                            ? '  (allowed ${_formatNumber(minAllowed)}–${_formatNumber(maxAllowed)})'
                            : ''),
                    style: TextStyle(
                      fontFamily: AppTypography.poppinsFont,
                      fontSize: 12.5.sp,
                      color: const Color(0xFF64748B),
                    ),
                  ),
                  if (reading.lastValue != null) ...[
                    10.verticalSpace,
                    ActionChip(
                      label: Text(
                        'Last visit: ${_formatNumber(reading.lastValue!)}',
                        style: TextStyle(
                          fontFamily: AppTypography.poppinsFont,
                          fontSize: 12.sp,
                          color: AppColors.darkNavy,
                        ),
                      ),
                      backgroundColor: const Color(0xFFF1F5F9),
                      side: BorderSide.none,
                      onPressed: () {
                        final last = clampToAllowed(reading.lastValue!.toDouble());
                        setModalState(() {
                          controller.text = _formatNumber(last);
                          inlineError = null;
                        });
                      },
                    ),
                  ],
                  14.verticalSpace,
                  Row(
                    children: [
                      _buildStepperCircleButton(
                        icon: Icons.remove_rounded,
                        onTap: () => stepBy(-step),
                      ),
                      12.horizontalSpace,
                      Expanded(
                        child: TextField(
                          controller: controller,
                          autofocus: true,
                          textAlign: TextAlign.center,
                          keyboardType: const TextInputType.numberWithOptions(
                            decimal: true,
                            signed: false,
                          ),
                          style: TextStyle(
                            fontFamily: AppTypography.poppinsFont,
                            fontSize: 20.sp,
                            fontWeight: FontWeight.w700,
                            color: AppColors.darkNavy,
                          ),
                          onChanged: (text) {
                            setModalState(() {
                              inlineError = validateInput(text);
                            });
                          },
                          decoration: InputDecoration(
                            hintText: '—',
                            suffixText: reading.unit,
                            errorText: inlineError,
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(14.r),
                            ),
                          ),
                        ),
                      ),
                      12.horizontalSpace,
                      _buildStepperCircleButton(
                        icon: Icons.add_rounded,
                        onTap: () => stepBy(step),
                      ),
                    ],
                  ),
                  18.verticalSpace,
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () => Navigator.of(sheetContext).pop(
                            const _EditReadingResult(cleared: true),
                          ),
                          style: OutlinedButton.styleFrom(
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(24.r),
                            ),
                            side: const BorderSide(color: Color(0xFFE2E8F0)),
                            padding: EdgeInsets.symmetric(vertical: 12.h),
                          ),
                          child: const Text('Clear'),
                        ),
                      ),
                      12.horizontalSpace,
                      Expanded(
                        child: ElevatedButton(
                          onPressed: () {
                            final err = validateInput(controller.text);
                            if (err != null) {
                              setModalState(() => inlineError = err);
                              return;
                            }
                            final trimmed = controller.text.trim();
                            if (trimmed.isEmpty) {
                              Navigator.of(sheetContext).pop(
                                const _EditReadingResult(cleared: true),
                              );
                              return;
                            }
                            Navigator.of(sheetContext).pop(
                              _EditReadingResult(
                                value: double.parse(trimmed),
                              ),
                            );
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.primaryBlue,
                            foregroundColor: AppColors.white,
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(24.r),
                            ),
                            padding: EdgeInsets.symmetric(vertical: 12.h),
                          ),
                          child: const Text('Save'),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            );
          },
        );
      },
    );

    controller.dispose();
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

  Widget _buildStepperCircleButton({
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20.r),
      child: Container(
        width: 40.w,
        height: 40.w,
        decoration: BoxDecoration(
          color: const Color(0xFFF7FAFC),
          shape: BoxShape.circle,
          border: Border.all(color: const Color(0xFFE2E8F0)),
        ),
        child: Icon(icon, size: 20.w, color: AppColors.darkNavy),
      ),
    );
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

  List<Map<String, dynamic>> _buildReadingsPayload() {
    return _typedValues.entries
        .map(
          (e) => <String, dynamic>{
            'parameterCode': e.key,
            'value': e.value,
          },
        )
        .toList();
  }

  void _openAiRecommendation() {
    _persistTypedValuesToSession();
    Navigator.of(context).pushNamed(
      Routes.techAiRecommendation,
      arguments: <String, dynamic>{
        'visitId': _visitId,
        'etag': widget.etag,
        'customerName': widget.customerName ?? _visitDetail?.customer?.name,
        'visitData': _visitDetail,
        'readings': _buildReadingsPayload(),
        'waterTempF': _temperatureFValue,
      },
    );
  }

  void _openPhotos() {
    _persistTypedValuesToSession();
    Navigator.of(context).pushNamed(
      Routes.techPhotosVideo,
      arguments: <String, dynamic>{
        'visitId': _visitId,
        'visitData': _visitDetail,
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final readings = _visitDetail?.readings ?? const <VisitReadingModel>[];
    final groups = _groupReadings(readings);
    final outOfRangeLabels = <String>[];
    for (final r in readings) {
      final code = r.code?.trim();
      final val = code != null ? _typedValues[code] : null;
      final status = _evaluateStatus(r, val);
      if (status == _ReadingStatus.low || status == _ReadingStatus.high) {
        outOfRangeLabels.add(r.label ?? code ?? 'Reading');
      }
    }

    return Scaffold(
      backgroundColor: const Color(0xFFF7FAFC),
      body: SafeArea(
        child: Column(
          children: [
            _buildHeaderBar(),
            Expanded(
              child: _isLoadingVisit
                  ? const FullScreenLoader()
                  : _loadError != null && _visitDetail == null
                      ? _buildErrorState()
                      : SingleChildScrollView(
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
                              if (outOfRangeLabels.isNotEmpty) ...[
                                _buildWarningBanner(outOfRangeLabels),
                                12.verticalSpace,
                              ],
                              _buildLsiWaterBalanceCard(),
                              12.verticalSpace,
                              _buildTemperatureNoticeBanner(),
                              20.verticalSpace,
                              if (_isOnline) ...[
                                _buildAiRecommendationButton(),
                                12.verticalSpace,
                              ],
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

  Widget _buildErrorState() {
    return Center(
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 24.w),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              _loadError ?? 'Unable to load water readings.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: AppTypography.poppinsFont,
                fontSize: 14.sp,
                color: const Color(0xFF64748B),
              ),
            ),
            16.verticalSpace,
            ElevatedButton(
              onPressed: _loadFallbackVisitDetail,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primaryBlue,
                foregroundColor: AppColors.white,
              ),
              child: const Text('Retry'),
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
        valueColor = const Color(0xFF7D8A99);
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
                    fontSize: 11.sp,
                    color: const Color(0xFF9AA5B5),
                    fontWeight: FontWeight.w500,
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

  Widget _buildWarningBanner(List<String> outOfRangeLabels) {
    final text = outOfRangeLabels.length == 1
        ? '${outOfRangeLabels.first} is outside target — dosage needed.'
        : '${outOfRangeLabels.take(2).join(', ')} outside target — dosage needed.';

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
            Text(
              _lsiError!,
              style: TextStyle(
                fontFamily: AppTypography.poppinsFont,
                fontSize: 12.sp,
                color: const Color(0xFFB71C1C),
              ),
            ),
          ] else ...[
            Text(
              'Enter pH, temperature (°F), calcium hardness, total alkalinity & CYA to compute LSI.',
              style: TextStyle(
                fontFamily: AppTypography.poppinsFont,
                fontSize: 12.sp,
                color: const Color(0xFF7D8A99),
              ),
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

  Widget _buildAiRecommendationButton() {
    return SizedBox(
      width: double.infinity,
      height: 52.h,
      child: ElevatedButton(
        onPressed: _openAiRecommendation,
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primaryBlue,
          foregroundColor: AppColors.white,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(26.r),
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            SvgPicture.asset(
              AppAssets.icAiRecommendation,
              width: 20.w,
              height: 20.w,
              colorFilter: const ColorFilter.mode(
                AppColors.white,
                BlendMode.srcIn,
              ),
            ),
            10.horizontalSpace,
            Text(
              'Get AI Recommendation',
              style: TextStyle(
                fontFamily: AppTypography.poppinsFont,
                fontSize: 15.5.sp,
                fontWeight: FontWeight.w700,
                color: AppColors.white,
              ),
            ),
          ],
        ),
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
