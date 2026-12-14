import 'dart:async';
import 'dart:io';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_skeleton/data/api/api_caller.dart';
import 'package:flutter_skeleton/data/api/api_service.dart';
import 'package:flutter_skeleton/domain/interactor/countries_interactor.dart';
import 'package:flutter_skeleton/domain/interactor/location_lookup_interactor.dart';
import 'package:flutter_skeleton/domain/interactor/technician_customers_interactor.dart';
import 'package:flutter_skeleton/domain/model/countries_model.dart';
import 'package:flutter_skeleton/domain/model/location_lookup_model.dart';
import 'package:flutter_skeleton/domain/repo/technician_routes_repo.dart';
import 'package:flutter_skeleton/presentation/screen/technician/dashboard/data_source/technician_routes_data_source_impl.dart';
import 'package:flutter_skeleton/presentation/service/toast.dart';
import 'package:flutter_skeleton/util/app_colors.dart';
import 'package:flutter_skeleton/util/app_typography.dart';
import 'package:get_it/get_it.dart';

import 'widgets/add_customer_header_bar.dart';
import 'widgets/city_picker_bottom_sheet.dart';
import 'widgets/country_picker_bottom_sheet.dart';
import 'widgets/state_picker_bottom_sheet.dart';

/// Screen: "Add customer"
/// Allows technician to add customer details, property info, pool specs, and service contracts.
class AddCustomerScreen extends StatefulWidget {
  const AddCustomerScreen({super.key});

  @override
  State<AddCustomerScreen> createState() => _AddCustomerScreenState();
}

class _AddCustomerScreenState extends State<AddCustomerScreen> {
  final TextEditingController _fullNameController = TextEditingController();
  final TextEditingController _mobileController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _addressController = TextEditingController();
  final TextEditingController _zipController = TextEditingController();
  final TextEditingController _gateCodeController = TextEditingController();
  final TextEditingController _volumeController = TextEditingController();
  final TextEditingController _rateController = TextEditingController();

  final FocusNode _mobileFocusNode = FocusNode();
  final FocusNode _zipFocusNode = FocusNode();

  String? _selectedSanitiser;
  int _selectedFrequency = 0; // 0: Weekly, 1: Biweekly, 2: Monthly
  String? _selectedServiceDay;
  bool _inviteToApp = true;

  List<CountryItem> _countries = const [];
  CountryItem _selectedCountry = CountryItem.fallbackUs();
  bool _userSelectedCountry = false;
  String? _mobileError;

  final Map<String, List<StateItem>> _statesByCountry =
      <String, List<StateItem>>{};
  StateItem? _selectedState;
  int _statesReqSeq = 0;

  Timer? _zipDebounce;
  int _zipReqSeq = 0;
  bool _isLookingUpZip = false;
  bool _zipVerified = false;
  String? _zipError;
  String? _lastLookedUpZip;

  final Map<String, List<String>> _citiesByKey = <String, List<String>>{};
  String? _selectedCity;

  bool _isSubmitting = false;
  String? _pendingIdempotencyKey;
  String? _lastSubmitSignature;

  String get _activeCountryCode {
    final code = _selectedCountry.code?.trim().toUpperCase();
    return (code != null && code.isNotEmpty) ? code : 'US';
  }

  List<StateItem> get _activeStates =>
      _statesByCountry[_activeCountryCode] ?? const [];

  String _citiesCacheKey(String countryCode, String? stateCode) {
    final c = countryCode.trim().toUpperCase();
    final s = stateCode?.trim().toUpperCase() ?? '';
    return '$c|$s';
  }

  List<String> get _activeCities =>
      _citiesByKey[_citiesCacheKey(_activeCountryCode, _selectedState?.code)] ??
      const [];

  @override
  void initState() {
    super.initState();
    _mobileFocusNode.addListener(_onMobileFocusChanged);
    _zipFocusNode.addListener(_onZipFocusChanged);
    _fetchCountries();
    _fetchStatesForCountry(_activeCountryCode);
  }

  void _onMobileFocusChanged() {
    if (!_mobileFocusNode.hasFocus) {
      setState(() {
        _mobileError = _validateMobileError(_mobileController.text);
      });
    }
  }

  void _onZipFocusChanged() {
    if (_zipFocusNode.hasFocus) return;
    final trimmed = _zipController.text.trim();
    if (trimmed.isEmpty) {
      setState(() {
        _zipError = null;
        _zipVerified = false;
      });
      return;
    }
    if (_shouldTriggerZipLookup(trimmed)) {
      final lookupCode = _normalizeZipForLookup(trimmed);
      if (_lastLookedUpZip != lookupCode && !_isLookingUpZip) {
        _lookupZipcode(lookupCode);
      }
    } else {
      setState(() {
        _zipVerified = false;
        _zipError = _invalidZipFormatMessage();
      });
    }
  }

  Future<List<CountryItem>> _fetchCountries() async {
    try {
      final res = GetIt.I.isRegistered<GetCountries>()
          ? await GetIt.I.get<GetCountries>()()
          : await TechnicianRoutesRepo(TechnicianRoutesDataSourceImpl())
              .getCountries();
      final data = res.data;
      final list = data?.countries ?? const <CountryItem>[];
      if (!mounted) return list;
      final prevCode = _activeCountryCode;
      setState(() {
        _countries = list;
        if (!_userSelectedCountry && data != null && list.isNotEmpty) {
          _selectedCountry = data.resolveDefaultCountry();
        }
      });
      if (_activeCountryCode != prevCode) {
        _fetchStatesForCountry(_activeCountryCode);
      }
      return list;
    } catch (_) {
      return _countries;
    }
  }

  Future<List<StateItem>> _fetchStatesForCountry(String countryCode) async {
    final normalized = countryCode.trim().toUpperCase();
    final cached = _statesByCountry[normalized];
    if (cached != null && cached.isNotEmpty) {
      return cached;
    }

    final reqSeq = ++_statesReqSeq;
    try {
      final res = GetIt.I.isRegistered<GetStates>()
          ? await GetIt.I.get<GetStates>()(country: normalized)
          : await TechnicianRoutesRepo(TechnicianRoutesDataSourceImpl())
              .getStates(country: normalized);
      final list = res.data?.states ?? const <StateItem>[];
      if (!mounted) return list;
      setState(() {
        _statesByCountry[normalized] = list;
        if (_activeCountryCode == normalized && _selectedState != null) {
          _selectedState = _resolveStateItem(
            stateCode: _selectedState!.code,
            stateName: _selectedState!.name,
            countryCode: normalized,
          );
        }
      });
      if (reqSeq != _statesReqSeq) return list;
      return list;
    } catch (_) {
      return _statesByCountry[normalized] ?? const [];
    }
  }

  StateItem? _resolveStateItem({
    String? stateCode,
    String? stateName,
    required String countryCode,
  }) {
    final states =
        _statesByCountry[countryCode.trim().toUpperCase()] ?? const [];
    final codeTarget = stateCode?.trim().toUpperCase();
    final nameTarget = stateName?.trim().toLowerCase();

    for (final s in states) {
      if (codeTarget != null &&
          codeTarget.isNotEmpty &&
          s.code?.trim().toUpperCase() == codeTarget) {
        return s;
      }
      if (nameTarget != null &&
          nameTarget.isNotEmpty &&
          s.name?.trim().toLowerCase() == nameTarget) {
        return s;
      }
    }

    if ((stateCode?.trim().isNotEmpty ?? false) ||
        (stateName?.trim().isNotEmpty ?? false)) {
      return StateItem(
        code: stateCode?.trim(),
        name: (stateName?.trim().isNotEmpty ?? false)
            ? stateName!.trim()
            : stateCode?.trim(),
        countryCode: countryCode,
      );
    }
    return null;
  }

  bool _shouldTriggerZipLookup(String trimmed) {
    if (trimmed.isEmpty) return false;
    final country = _activeCountryCode;
    final rawRegex = _selectedCountry.zipRegex?.trim();
    if (rawRegex != null && rawRegex.isNotEmpty) {
      try {
        if (RegExp(rawRegex).hasMatch(trimmed)) return true;
      } catch (_) {}
    }
    if (country == 'US') {
      return RegExp(r'^\d{5}(-\d{4})?$').hasMatch(trimmed);
    }
    return trimmed.length >= 4;
  }

  String _normalizeZipForLookup(String trimmed) {
    if (_activeCountryCode == 'US') {
      final m = RegExp(r'^(\d{5})').firstMatch(trimmed);
      if (m != null) return m.group(1)!;
    }
    return trimmed;
  }

  String _invalidZipFormatMessage() {
    final example = _selectedCountry.zipExample?.trim();
    if (example != null && example.isNotEmpty) {
      return 'Enter a valid ZIP code (e.g. $example)';
    }
    return 'Enter a valid ZIP code';
  }

  void _onZipChanged(String value) {
    _zipDebounce?.cancel();
    final trimmed = value.trim();

    setState(() {
      _zipVerified = false;
      _zipError = null;
      if (trimmed.isEmpty) {
        _lastLookedUpZip = null;
        _isLookingUpZip = false;
      }
    });

    if (trimmed.isEmpty || !_shouldTriggerZipLookup(trimmed)) return;

    final lookupCode = _normalizeZipForLookup(trimmed);
    if (lookupCode == _lastLookedUpZip) return;

    _zipDebounce = Timer(const Duration(milliseconds: 250), () {
      if (!mounted) return;
      _lookupZipcode(lookupCode);
    });
  }

  Future<void> _lookupZipcode(String code) async {
    final reqSeq = ++_zipReqSeq;
    setState(() {
      _isLookingUpZip = true;
      _zipError = null;
      _zipVerified = false;
    });

    try {
      final res = GetIt.I.isRegistered<LookupZipcode>()
          ? await GetIt.I.get<LookupZipcode>()(code)
          : await TechnicianRoutesRepo(TechnicianRoutesDataSourceImpl())
              .lookupZipcode(code);
      if (!mounted || reqSeq != _zipReqSeq) return;

      final data = res.data;
      if (res.success == false || data == null || data.isValid == false) {
        final msg = (res.message?.trim().isNotEmpty ?? false)
            ? res.message!.trim()
            : 'Invalid ZIP code';
        setState(() {
          _isLookingUpZip = false;
          _zipVerified = false;
          _lastLookedUpZip = null;
          _zipError = msg;
        });
        return;
      }

      final zipCountry = (data.countryCode?.trim().isNotEmpty ?? false)
          ? data.countryCode!.trim().toUpperCase()
          : _activeCountryCode;
      if (!(_statesByCountry[zipCountry]?.isNotEmpty ?? false)) {
        _fetchStatesForCountry(zipCountry);
      }

      final cityName = data.city?.trim() ?? '';
      final resolvedState = _resolveStateItem(
        stateCode: data.stateCode,
        stateName: data.stateName,
        countryCode: zipCountry,
      );

      setState(() {
        _isLookingUpZip = false;
        _zipVerified = true;
        _zipError = null;
        _lastLookedUpZip = code;
        if (cityName.isNotEmpty) {
          _selectedCity = cityName;
        }
        if (resolvedState != null) {
          _selectedState = resolvedState;
        }
      });
      if (resolvedState?.code?.trim().isNotEmpty ?? false) {
        _fetchCities(
          countryCode: zipCountry,
          stateCode: resolvedState!.code,
        );
      }
    } catch (e) {
      if (!mounted || reqSeq != _zipReqSeq) return;
      var msg = 'Invalid ZIP code';
      if (e is ApiException) {
        if (e.statusCode == 422 || e.code == 'INVALID_ZIPCODE') {
          msg = (e.message.trim().isNotEmpty &&
                  e.message != 'Something went wrong')
              ? e.message.trim()
              : 'Invalid ZIP code';
        } else if (e.message.trim().isNotEmpty &&
            e.message != 'Something went wrong') {
          msg = e.message.trim();
        }
      } else if (e is SocketException) {
        msg = 'Internet not connected';
      }
      setState(() {
        _isLookingUpZip = false;
        _zipVerified = false;
        _lastLookedUpZip = null;
        _zipError = msg;
      });
    }
  }

  Future<List<String>> _fetchCities({
    required String countryCode,
    String? stateCode,
    String? query,
    bool rethrowOnError = false,
  }) async {
    final normalizedCountry = countryCode.trim().toUpperCase();
    final trimmedState = stateCode?.trim().toUpperCase();
    final trimmedQuery = query?.trim();
    final isBaseQuery = trimmedQuery == null || trimmedQuery.isEmpty;
    final cacheKey = _citiesCacheKey(normalizedCountry, trimmedState);

    if (isBaseQuery) {
      final cached = _citiesByKey[cacheKey];
      if (cached != null && cached.isNotEmpty) {
        return cached;
      }
    }

    try {
      final res = GetIt.I.isRegistered<GetCities>()
          ? await GetIt.I.get<GetCities>()(
              country: normalizedCountry,
              state: (trimmedState != null && trimmedState.isNotEmpty)
                  ? trimmedState
                  : null,
              query: isBaseQuery ? null : trimmedQuery,
              limit: 20,
            )
          : await TechnicianRoutesRepo(TechnicianRoutesDataSourceImpl())
              .getCities(
              country: normalizedCountry,
              state: (trimmedState != null && trimmedState.isNotEmpty)
                  ? trimmedState
                  : null,
              query: isBaseQuery ? null : trimmedQuery,
              limit: 20,
            );
      final cities = res.data?.cities ?? const <String>[];
      if (!mounted) return cities;
      if (isBaseQuery && cities.isNotEmpty) {
        setState(() {
          _citiesByKey[cacheKey] = cities;
        });
      }
      return cities;
    } catch (_) {
      if (rethrowOnError) rethrow;
      return isBaseQuery ? (_citiesByKey[cacheKey] ?? const []) : const [];
    }
  }

  Future<void> _openCityPicker() async {
    FocusManager.instance.primaryFocus?.unfocus();
    final countryCode = _activeCountryCode;
    final stateCode = _selectedState?.code;
    final picked = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => CityPickerBottomSheet(
        initialCities: _activeCities,
        selectedCity: _selectedCity,
        onLoadCities: ({String? query}) => _fetchCities(
          countryCode: countryCode,
          stateCode: stateCode,
          query: query,
          rethrowOnError: true,
        ),
      ),
    );
    if (picked == null || !mounted) return;
    setState(() {
      _selectedCity = picked;
    });
  }

  Future<void> _openStatePicker() async {
    FocusManager.instance.primaryFocus?.unfocus();
    final countryCode = _activeCountryCode;
    final prevStateCode = _selectedState?.code?.trim().toUpperCase();
    final picked = await showModalBottomSheet<StateItem>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => StatePickerBottomSheet(
        initialStates: _activeStates,
        selectedState: _selectedState,
        onLoadStates: () => _fetchStatesForCountry(countryCode),
      ),
    );
    if (picked == null || !mounted) return;
    final newStateCode = picked.code?.trim().toUpperCase();
    setState(() {
      _selectedState = picked;
      if (newStateCode != prevStateCode) {
        _selectedCity = null;
      }
    });
    _fetchCities(
      countryCode: countryCode,
      stateCode: picked.code,
    );
  }

  String? _validateMobileError(String raw) {
    final trimmed = raw.trim();
    if (trimmed.isEmpty) return null;
    final digits = raw.replaceAll(RegExp(r'\D'), '');
    final min = _selectedCountry.minDigits;
    final max = _selectedCountry.maxDigits;
    final countryName = (_selectedCountry.name?.trim().isNotEmpty ?? false)
        ? _selectedCountry.name!.trim()
        : (_selectedCountry.code ?? 'selected country');

    if ((min != null && digits.length < min) ||
        (max != null && digits.length > max)) {
      if (min != null && max != null) {
        return min == max
            ? 'Enter $min digits for $countryName'
            : 'Enter $min–$max digits for $countryName';
      }
      if (min != null) return 'Enter at least $min digits for $countryName';
      return 'Enter at most $max digits for $countryName';
    }
    return null;
  }

  void _trimMobileToCountryMaxDigits() {
    final max = _selectedCountry.maxDigits;
    if (max == null || max <= 0) return;
    final current = _mobileController.text;
    final digitsOnly = current.replaceAll(RegExp(r'\D'), '');
    if (digitsOnly.length <= max) return;

    final buffer = StringBuffer();
    var keptDigits = 0;
    for (final rune in current.runes) {
      final ch = String.fromCharCode(rune);
      if (ch.codeUnitAt(0) >= 48 && ch.codeUnitAt(0) <= 57) {
        if (keptDigits >= max) continue;
        keptDigits++;
      }
      buffer.write(ch);
    }
    final updated = buffer.toString().trimRight();
    _mobileController.value = TextEditingValue(
      text: updated,
      selection: TextSelection.collapsed(offset: updated.length),
    );
  }

  Future<void> _openCountryPicker() async {
    FocusManager.instance.primaryFocus?.unfocus();
    final picked = await showModalBottomSheet<CountryItem>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => CountryPickerBottomSheet(
        initialCountries: _countries,
        selectedCountry: _selectedCountry,
        onLoadCountries: _fetchCountries,
      ),
    );
    if (picked == null || !mounted) return;
    final prevCountry = _activeCountryCode;
    setState(() {
      _userSelectedCountry = true;
      _selectedCountry = picked;
      _trimMobileToCountryMaxDigits();
      if (_mobileError != null || _mobileController.text.trim().isNotEmpty) {
        _mobileError = _validateMobileError(_mobileController.text);
      }
      if (_activeCountryCode != prevCountry) {
        _selectedState = null;
        _selectedCity = null;
        _zipVerified = false;
        _zipError = null;
        _lastLookedUpZip = null;
      }
    });
    if (_activeCountryCode != prevCountry) {
      _fetchStatesForCountry(_activeCountryCode);
    }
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

  String _extractSubmitError(Object error, {required String fallback}) {
    if (error is ApiException) {
      if (error.statusCode == 403 ||
          error.code?.trim().toUpperCase() == 'FORBIDDEN') {
        return (error.message.trim().isNotEmpty &&
                error.message != 'Something went wrong')
            ? error.message.trim()
            : 'Only lead technicians or office staff can add customers.';
      }
      if (error.message.trim().isNotEmpty &&
          error.message != 'Something went wrong') {
        return error.message.trim();
      }
    }
    if (error is HttpException && error.message.trim().isNotEmpty) {
      return error.message.trim();
    }
    if (error is SocketException) return 'Internet not connected';
    return fallback;
  }

  String _buildE164Phone(String raw, CountryItem country) {
    final trimmed = raw.trim();
    final digits = trimmed.replaceAll(RegExp(r'\D'), '');
    if (digits.isEmpty) return '';
    if (trimmed.startsWith('+')) return '+$digits';

    final dialDigits = (country.dialCode ?? '+1').replaceAll(RegExp(r'\D'), '');
    if (dialDigits.isNotEmpty &&
        country.maxDigits != null &&
        digits.length == dialDigits.length + country.maxDigits! &&
        digits.startsWith(dialDigits)) {
      return '+$digits';
    }
    return '+$dialDigits$digits';
  }

  String _mapSanitizerType(String label) {
    switch (label.trim().toLowerCase()) {
      case 'saltwater':
      case 'salt':
        return 'salt';
      default:
        return label.trim().toLowerCase();
    }
  }

  String get _frequencyValue {
    const values = ['weekly', 'biweekly', 'monthly'];
    return (_selectedFrequency >= 0 && _selectedFrequency < values.length)
        ? values[_selectedFrequency]
        : 'weekly';
  }

  Future<void> _onAddCustomerPressed() async {
    if (_isSubmitting) return;
    FocusScope.of(context).unfocus();

    final fullName = _fullNameController.text.trim();
    if (fullName.isEmpty) {
      _showToast('Please enter the customer full name.', isError: true);
      return;
    }
    final nameParts = fullName
        .split(RegExp(r'\s+'))
        .where((p) => p.isNotEmpty)
        .toList();
    final firstName = nameParts.first;
    final lastName =
        nameParts.length > 1 ? nameParts.sublist(1).join(' ') : '';

    final rawMobile = _mobileController.text.trim();
    if (rawMobile.isEmpty) {
      setState(() => _mobileError = 'Please enter a mobile number.');
      _mobileFocusNode.requestFocus();
      _showToast('Please enter a mobile number.', isError: true);
      return;
    }
    final mobileErr = _validateMobileError(_mobileController.text);
    if (mobileErr != null) {
      setState(() => _mobileError = mobileErr);
      _mobileFocusNode.requestFocus();
      _showToast(mobileErr, isError: true);
      return;
    }
    final phoneE164 = _buildE164Phone(_mobileController.text, _selectedCountry);

    final email = _emailController.text.trim();
    if (email.isEmpty ||
        !RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(email)) {
      _showToast('Please enter a valid email address.', isError: true);
      return;
    }

    final addressLine1 = _addressController.text.trim();
    if (addressLine1.isEmpty) {
      _showToast('Please enter the street address.', isError: true);
      return;
    }

    final zipText = _zipController.text.trim();
    if (zipText.isEmpty) {
      setState(() => _zipError = 'Please enter a ZIP code.');
      _zipFocusNode.requestFocus();
      _showToast('Please enter a ZIP code.', isError: true);
      return;
    }
    if (_zipError != null || !_shouldTriggerZipLookup(zipText)) {
      final zipMsg = _zipError ?? _invalidZipFormatMessage();
      setState(() => _zipError = zipMsg);
      _zipFocusNode.requestFocus();
      _showToast(zipMsg, isError: true);
      return;
    }

    final stateCode = (_selectedState?.code?.trim().isNotEmpty ?? false)
        ? _selectedState!.code!.trim().toUpperCase()
        : (_selectedState?.name?.trim() ?? '');
    if (stateCode.isEmpty) {
      _showToast('Please select a state.', isError: true);
      return;
    }

    final city = _selectedCity?.trim() ?? '';
    if (city.isEmpty) {
      _showToast('Please select a city.', isError: true);
      return;
    }

    final volumeRaw =
        _volumeController.text.trim().replaceAll(RegExp(r'[,\s]'), '');
    final volumeGallons = int.tryParse(volumeRaw);
    if (volumeGallons == null || volumeGallons <= 0) {
      _showToast('Please enter a valid pool volume in gallons.', isError: true);
      return;
    }

    final selectedSanitiser = _selectedSanitiser?.trim() ?? '';
    if (selectedSanitiser.isEmpty) {
      _showToast('Please select a sanitiser.', isError: true);
      return;
    }
    final sanitizerType = _mapSanitizerType(selectedSanitiser);

    final selectedDay = _selectedServiceDay?.trim() ?? '';
    if (selectedDay.isEmpty) {
      _showToast('Please select a service day.', isError: true);
      return;
    }
    final serviceDay = selectedDay.toLowerCase();

    final rateRaw =
        _rateController.text.trim().replaceAll(RegExp(r'[\$,\s]'), '');
    final rateDollars = double.tryParse(rateRaw);
    if (rateRaw.isEmpty ||
        rateDollars == null ||
        !rateDollars.isFinite ||
        rateDollars < 0) {
      _showToast('Please enter a valid service rate.', isError: true);
      return;
    }
    final rateInCents = (rateDollars * 100).round();

    final gateCode = _gateCodeController.text.trim();
    final frequency = _frequencyValue;

    final body = <String, dynamic>{
      'firstName': firstName,
      'lastName': lastName,
      'phone': phoneE164,
      'email': email,
      'addressLine1': addressLine1,
      'city': city,
      'state': stateCode,
      'zip': zipText,
      if (gateCode.isNotEmpty) 'gateCode': gateCode,
      'volumeGallons': volumeGallons,
      'sanitizerType': sanitizerType,
      'frequency': frequency,
      'serviceDay': serviceDay,
      'rateInCents': rateInCents,
      'inviteToApp': _inviteToApp,
    };

    final signature =
        '$firstName|$lastName|$phoneE164|$email|$addressLine1|$city|$stateCode|$zipText|$gateCode|$volumeGallons|$sanitizerType|$frequency|$serviceDay|$rateInCents|$_inviteToApp';
    if (_lastSubmitSignature != signature || _pendingIdempotencyKey == null) {
      _lastSubmitSignature = signature;
      _pendingIdempotencyKey = ApiService.generateUuidV4();
    }
    final keyUuid = _pendingIdempotencyKey!;

    setState(() {
      _isSubmitting = true;
      _mobileError = null;
      _zipError = null;
    });

    try {
      final res = GetIt.I.isRegistered<CreateTechnicianCustomer>()
          ? await GetIt.I.get<CreateTechnicianCustomer>()(
              body: body,
              idempotencyKey: keyUuid,
            )
          : await TechnicianRoutesRepo(TechnicianRoutesDataSourceImpl())
              .createCustomer(
              body: body,
              idempotencyKey: keyUuid,
            );

      if (!mounted) return;

      if (res.success == false || res.data == null) {
        final msg = (res.message?.trim().isNotEmpty ?? false)
            ? res.message!.trim()
            : 'Unable to add customer.';
        setState(() => _isSubmitting = false);
        _showToast(msg, isError: true);
        return;
      }

      _pendingIdempotencyKey = null;
      _lastSubmitSignature = null;
      setState(() => _isSubmitting = false);

      final baseMessage = (res.data?.message?.trim().isNotEmpty ?? false)
          ? res.data!.message!.trim()
          : ((res.message?.trim().isNotEmpty ?? false)
              ? res.message!.trim()
              : 'Customer added. The office confirms the price and schedule before the first visit.');
      final hasInvitation = res.data?.invitation != null;
      final successMessage = (hasInvitation &&
              !baseMessage.toLowerCase().contains('invit'))
          ? '$baseMessage App invitation sent.'
          : baseMessage;
      _showToast(successMessage, isError: false);
      Navigator.of(context).pop(res.data);
    } on ApiException catch (e) {
      if (!mounted) return;
      final msg = _extractSubmitError(
        e,
        fallback: 'Unable to add customer.',
      );
      final rawField = e.details?['field']?.toString().trim().toLowerCase() ?? '';
      setState(() {
        _isSubmitting = false;
        if (rawField == 'phone' || rawField == 'mobile') {
          _mobileError = msg;
        } else if (rawField == 'zip' || rawField == 'zipcode') {
          _zipError = msg;
        }
      });
      _showToast(msg, isError: true);
    } catch (e) {
      if (!mounted) return;
      setState(() => _isSubmitting = false);
      _showToast(
        _extractSubmitError(e, fallback: 'Unable to add customer.'),
        isError: true,
      );
    }
  }

  @override
  void dispose() {
    _zipDebounce?.cancel();
    _fullNameController.dispose();
    _mobileFocusNode.removeListener(_onMobileFocusChanged);
    _mobileFocusNode.dispose();
    _mobileController.dispose();
    _emailController.dispose();
    _addressController.dispose();
    _zipFocusNode.removeListener(_onZipFocusChanged);
    _zipFocusNode.dispose();
    _zipController.dispose();
    _gateCodeController.dispose();
    _volumeController.dispose();
    _rateController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7FAFC),
      body: SafeArea(
        child: Column(
          children: [
            // Top Header Bar with back button & title
            AddCustomerHeaderBar(
              onBack: () => Navigator.of(context).maybePop(),
            ),

            // Scrollable Form Body
            Expanded(
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 8.h),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Subtitle explanation text
                    Text(
                      'Creating a customer also creates their property, their pool and a service contract with NSP Pool & Spa Services.',
                      style: TextStyle(
                        fontFamily: AppTypography.poppinsFont,
                        fontSize: 12.5.sp,
                        fontWeight: FontWeight.w400,
                        color: AppColors.textGrey,
                        height: 1.45,
                      ),
                    ),
                    20.verticalSpace,

                    // ── 1. CUSTOMER SECTION ─────────────────────────────
                    _buildSectionHeader('Customer'),
                    12.verticalSpace,

                    _buildFieldLabel('Full name'),
                    6.verticalSpace,
                    _buildPillTextField(
                      controller: _fullNameController,
                      hintText: 'e.g. Alicia Keys',
                      prefixIcon: Icons.person_outline_rounded,
                    ),
                    14.verticalSpace,

                    _buildMobileSection(),
                    14.verticalSpace,

                    _buildFieldLabel('Email'),
                    6.verticalSpace,
                    _buildPillTextField(
                      controller: _emailController,
                      hintText: 'name@example.com',
                      prefixIcon: Icons.email_outlined,
                      keyboardType: TextInputType.emailAddress,
                    ),
                    24.verticalSpace,

                    // ── 2. PROPERTY SECTION ─────────────────────────────
                    _buildSectionHeader('Property'),
                    12.verticalSpace,

                    _buildFieldLabel('Address'),
                    6.verticalSpace,
                    _buildPillTextField(
                      controller: _addressController,
                      hintText: 'Street address',
                      prefixIcon: Icons.location_on_outlined,
                    ),
                    14.verticalSpace,

                    _buildPropertyLocationFields(),
                    14.verticalSpace,

                    _buildFieldLabel('Gate code (optional)'),
                    6.verticalSpace,
                    _buildPillTextField(
                      controller: _gateCodeController,
                      hintText: 'e.g. #1324',
                      prefixIcon: Icons.lock_outline_rounded,
                    ),
                    24.verticalSpace,

                    // ── 3. POOL SECTION ─────────────────────────────────
                    _buildSectionHeader('Pool'),
                    12.verticalSpace,

                    Row(
                      children: [
                        // Volume Field
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _buildFieldLabel('Volume'),
                              6.verticalSpace,
                              Container(
                                height: 50.h,
                                padding: EdgeInsets.symmetric(horizontal: 16.w),
                                decoration: BoxDecoration(
                                  color: AppColors.white,
                                  borderRadius: BorderRadius.circular(25.r),
                                  boxShadow: const [
                                    BoxShadow(
                                      color: Color(0x06102A50),
                                      blurRadius: 8,
                                      offset: Offset(0, 2),
                                    ),
                                  ],
                                ),
                                child: Row(
                                  children: [
                                      Expanded(
                                        child: TextField(
                                          controller: _volumeController,
                                          keyboardType: TextInputType.number,
                                          style: TextStyle(
                                            fontFamily: AppTypography.poppinsFont,
                                            fontSize: 14.sp,
                                            fontWeight: FontWeight.w600,
                                            color: AppColors.darkNavy,
                                          ),
                                          decoration: InputDecoration(
                                            hintText: 'e.g. 10,000',
                                            hintStyle: TextStyle(
                                              fontFamily:
                                                  AppTypography.poppinsFont,
                                              fontSize: 14.sp,
                                              fontWeight: FontWeight.w400,
                                              color: const Color(0xFF8A99AD),
                                            ),
                                            border: InputBorder.none,
                                            contentPadding: EdgeInsets.zero,
                                            isDense: true,
                                          ),
                                        ),
                                      ),
                                      Text(
                                        'gal',
                                        style: TextStyle(
                                          fontFamily: AppTypography.poppinsFont,
                                          fontSize: 13.sp,
                                          fontWeight: FontWeight.w600,
                                          color: AppColors.textGrey,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                          14.horizontalSpace,

                          // Sanitiser Field
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                _buildFieldLabel('Sanitiser'),
                                6.verticalSpace,
                                InkWell(
                                  onTap: _showSanitiserPicker,
                                  borderRadius: BorderRadius.circular(25.r),
                                  child: Container(
                                    height: 50.h,
                                    padding: EdgeInsets.symmetric(horizontal: 16.w),
                                    decoration: BoxDecoration(
                                      color: AppColors.white,
                                      borderRadius: BorderRadius.circular(25.r),
                                      boxShadow: const [
                                        BoxShadow(
                                          color: Color(0x06102A50),
                                          blurRadius: 8,
                                          offset: Offset(0, 2),
                                        ),
                                      ],
                                    ),
                                    child: Row(
                                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                      children: [
                                        Expanded(
                                          child: Text(
                                            _selectedSanitiser ?? 'Select sanitiser',
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: TextStyle(
                                              fontFamily: AppTypography.poppinsFont,
                                              fontSize: 14.sp,
                                              fontWeight: _selectedSanitiser != null
                                                  ? FontWeight.w600
                                                  : FontWeight.w400,
                                              color: _selectedSanitiser != null
                                                  ? AppColors.darkNavy
                                                  : const Color(0xFF8A99AD),
                                            ),
                                          ),
                                        ),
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
                          ),
                        ],
                      ),
                      24.verticalSpace,

                      // ── 4. SERVICE SECTION ──────────────────────────────
                      _buildSectionHeader('Service'),
                      12.verticalSpace,

                      _buildFieldLabel('Frequency'),
                      8.verticalSpace,

                      // Frequency Segmented Control: Weekly | Biweekly | Monthly
                      Container(
                        width: double.infinity,
                        height: 48.h,
                        padding: EdgeInsets.all(4.w),
                        decoration: BoxDecoration(
                          color: AppColors.white,
                          borderRadius: BorderRadius.circular(24.r),
                          boxShadow: const [
                            BoxShadow(
                              color: Color(0x06102A50),
                              blurRadius: 8,
                              offset: Offset(0, 2),
                            ),
                          ],
                        ),
                        child: Row(
                          children: [
                            _buildFrequencyButton('Weekly', 0),
                            _buildFrequencyButton('Biweekly', 1),
                            _buildFrequencyButton('Monthly', 2),
                          ],
                        ),
                      ),
                      8.verticalSpace,

                      // Helper note
                      Text(
                        'Winter customers often move to biweekly — the frequency can be changed later without ending the contract.',
                        style: TextStyle(
                          fontFamily: AppTypography.poppinsFont,
                          fontSize: 11.5.sp,
                          fontWeight: FontWeight.w400,
                          color: AppColors.textGrey,
                          height: 1.4,
                        ),
                      ),
                      16.verticalSpace,

                      Row(
                        children: [
                          // Service Day Selector
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                _buildFieldLabel('Service day'),
                                6.verticalSpace,
                                InkWell(
                                  onTap: _showServiceDayPicker,
                                  borderRadius: BorderRadius.circular(25.r),
                                  child: Container(
                                    height: 50.h,
                                    padding: EdgeInsets.symmetric(horizontal: 16.w),
                                    decoration: BoxDecoration(
                                      color: AppColors.white,
                                      borderRadius: BorderRadius.circular(25.r),
                                      boxShadow: const [
                                        BoxShadow(
                                          color: Color(0x06102A50),
                                          blurRadius: 8,
                                          offset: Offset(0, 2),
                                        ),
                                      ],
                                    ),
                                    child: Row(
                                      children: [
                                        Icon(
                                          Icons.calendar_today_outlined,
                                          size: 18.w,
                                          color: const Color(0xFF7A8A9E),
                                        ),
                                        10.horizontalSpace,
                                        Expanded(
                                          child: Text(
                                            _selectedServiceDay ?? 'Select day',
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: TextStyle(
                                              fontFamily: AppTypography.poppinsFont,
                                              fontSize: 14.sp,
                                              fontWeight: _selectedServiceDay != null
                                                  ? FontWeight.w600
                                                  : FontWeight.w400,
                                              color: _selectedServiceDay != null
                                                  ? AppColors.darkNavy
                                                  : const Color(0xFF8A99AD),
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          14.horizontalSpace,

                          // Rate Field
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                _buildFieldLabel('Rate'),
                                6.verticalSpace,
                                Container(
                                  height: 50.h,
                                  padding: EdgeInsets.symmetric(horizontal: 16.w),
                                  decoration: BoxDecoration(
                                    color: AppColors.white,
                                    borderRadius: BorderRadius.circular(25.r),
                                    boxShadow: const [
                                      BoxShadow(
                                        color: Color(0x06102A50),
                                        blurRadius: 8,
                                        offset: Offset(0, 2),
                                      ),
                                    ],
                                  ),
                                  child: Row(
                                    children: [
                                      Icon(
                                        Icons.credit_card_outlined,
                                        size: 18.w,
                                        color: const Color(0xFF7A8A9E),
                                      ),
                                      10.horizontalSpace,
                                      Expanded(
                                        child: TextField(
                                          controller: _rateController,
                                          keyboardType: const TextInputType.numberWithOptions(decimal: true),
                                          style: TextStyle(
                                            fontFamily: AppTypography.poppinsFont,
                                            fontSize: 14.sp,
                                            fontWeight: FontWeight.w600,
                                            color: AppColors.darkNavy,
                                          ),
                                          decoration: InputDecoration(
                                            hintText: 'e.g. 85.00',
                                            hintStyle: TextStyle(
                                              fontFamily:
                                                  AppTypography.poppinsFont,
                                              fontSize: 14.sp,
                                              fontWeight: FontWeight.w400,
                                              color: const Color(0xFF8A99AD),
                                            ),
                                            border: InputBorder.none,
                                            contentPadding: EdgeInsets.zero,
                                            isDense: true,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    20.verticalSpace,

                    // ── 5. INVITE THEM TO THE APP CARD ──────────────────
                    Container(
                      width: double.infinity,
                      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 14.h),
                      decoration: BoxDecoration(
                        color: AppColors.white,
                        borderRadius: BorderRadius.circular(20.r),
                        boxShadow: const [
                          BoxShadow(
                            color: Color(0x06102A50),
                            blurRadius: 8,
                            offset: Offset(0, 2),
                          ),
                        ],
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Invite them to the app',
                                  style: TextStyle(
                                    fontFamily: AppTypography.poppinsFont,
                                    fontSize: 14.sp,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.darkNavy,
                                  ),
                                ),
                                4.verticalSpace,
                                Text(
                                  'Texts a link they can claim at the door — the best moment you will get',
                                  style: TextStyle(
                                    fontFamily: AppTypography.poppinsFont,
                                    fontSize: 11.5.sp,
                                    color: AppColors.textGrey,
                                    height: 1.35,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          12.horizontalSpace,
                          CupertinoSwitch(
                            value: _inviteToApp,
                            activeColor: AppColors.primaryBlue,
                            onChanged: (val) {
                              setState(() => _inviteToApp = val);
                            },
                          ),
                        ],
                      ),
                    ),
                    24.verticalSpace,

                    // ── 6. PRIMARY "ADD CUSTOMER" BUTTON ────────────────
                    SizedBox(
                      width: double.infinity,
                      height: 52.h,
                      child: ElevatedButton(
                        onPressed: _isSubmitting ? null : _onAddCustomerPressed,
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
                        child: _isSubmitting
                            ? SizedBox(
                                width: 22.w,
                                height: 22.w,
                                child: const CircularProgressIndicator(
                                  strokeWidth: 2.4,
                                  valueColor: AlwaysStoppedAnimation<Color>(
                                    AppColors.white,
                                  ),
                                ),
                              )
                            : Text(
                                'Add customer',
                                style: TextStyle(
                                  fontFamily: AppTypography.poppinsFont,
                                  fontSize: 16.sp,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.white,
                                ),
                              ),
                      ),
                    ),
                    20.verticalSpace,
                  ],
                ),
              ),
            ),
          ],
        ),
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

  Widget _buildFieldLabel(String label) {
    return Text(
      label,
      style: TextStyle(
        fontFamily: AppTypography.poppinsFont,
        fontSize: 13.sp,
        fontWeight: FontWeight.w600,
        color: AppColors.darkNavy,
      ),
    );
  }

  Widget _buildPillTextField({
    required TextEditingController controller,
    required String hintText,
    required IconData prefixIcon,
    TextInputType keyboardType = TextInputType.text,
  }) {
    return Container(
      height: 50.h,
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(25.r),
        boxShadow: const [
          BoxShadow(
            color: Color(0x06102A50),
            blurRadius: 8,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: TextField(
        controller: controller,
        keyboardType: keyboardType,
        style: TextStyle(
          fontFamily: AppTypography.poppinsFont,
          fontSize: 14.sp,
          fontWeight: FontWeight.w500,
          color: AppColors.darkNavy,
        ),
        decoration: InputDecoration(
          hintText: hintText,
          hintStyle: TextStyle(
            fontFamily: AppTypography.poppinsFont,
            fontSize: 14.sp,
            color: const Color(0xFF8A99AD),
          ),
          prefixIcon: Padding(
            padding: EdgeInsets.only(left: 14.w, right: 10.w),
            child: Icon(
              prefixIcon,
              size: 20.w,
              color: const Color(0xFF7A8A9E),
            ),
          ),
          prefixIconConstraints: BoxConstraints(minWidth: 44.w),
          border: InputBorder.none,
          contentPadding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 14.h),
        ),
      ),
    );
  }

  Widget _buildFrequencyButton(String title, int index) {
    final isSelected = _selectedFrequency == index;
    return Expanded(
      child: InkWell(
        onTap: () {
          setState(() => _selectedFrequency = index);
        },
        borderRadius: BorderRadius.circular(20.r),
        child: Container(
          decoration: BoxDecoration(
            color: isSelected ? AppColors.primaryBlue : Colors.transparent,
            borderRadius: BorderRadius.circular(20.r),
          ),
          alignment: Alignment.center,
          child: Text(
            title,
            style: TextStyle(
              fontFamily: AppTypography.poppinsFont,
              fontSize: 13.5.sp,
              fontWeight: isSelected ? FontWeight.w700 : FontWeight.w600,
              color: isSelected ? AppColors.white : AppColors.darkNavy,
            ),
          ),
        ),
      ),
    );
  }

  void _showSanitiserPicker() {
    _showOptionPickerSheet(
      title: 'Select Sanitiser',
      options: const ['Chlorine', 'Saltwater', 'Mineral', 'Bromine', 'Ozone'],
      selectedValue: _selectedSanitiser,
      onSelected: (opt) => setState(() => _selectedSanitiser = opt),
    );
  }

  void _showServiceDayPicker() {
    _showOptionPickerSheet(
      title: 'Select Service Day',
      options: const [
        'Monday',
        'Tuesday',
        'Wednesday',
        'Thursday',
        'Friday',
        'Saturday',
      ],
      selectedValue: _selectedServiceDay,
      onSelected: (day) => setState(() => _selectedServiceDay = day),
    );
  }

  void _showOptionPickerSheet({
    required String title,
    required List<String> options,
    required String? selectedValue,
    required ValueChanged<String> onSelected,
  }) {
    FocusManager.instance.primaryFocus?.unfocus();
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20.r)),
      ),
      backgroundColor: AppColors.white,
      builder: (sheetContext) {
        return SafeArea(
          child: ConstrainedBox(
            constraints: BoxConstraints(maxHeight: 0.72.sh),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Padding(
                  padding: EdgeInsets.symmetric(vertical: 14.h),
                  child: Text(
                    title,
                    style: TextStyle(
                      fontFamily: AppTypography.poppinsFont,
                      fontSize: 16.sp,
                      fontWeight: FontWeight.w700,
                      color: AppColors.darkNavy,
                    ),
                  ),
                ),
                const Divider(height: 1, thickness: 1, color: Color(0xFFEFF2F6)),
                Flexible(
                  child: SingleChildScrollView(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: options.map((opt) {
                        final isSelected = opt == selectedValue;
                        return ListTile(
                          title: Text(
                            opt,
                            style: TextStyle(
                              fontFamily: AppTypography.poppinsFont,
                              fontSize: 14.sp,
                              fontWeight: isSelected
                                  ? FontWeight.w700
                                  : FontWeight.w500,
                              color: isSelected
                                  ? AppColors.primaryBlue
                                  : AppColors.darkNavy,
                            ),
                          ),
                          trailing: isSelected
                              ? const Icon(
                                  Icons.check_rounded,
                                  color: AppColors.primaryBlue,
                                )
                              : null,
                          onTap: () {
                            onSelected(opt);
                            Navigator.of(sheetContext).pop();
                          },
                        );
                      }).toList(),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildMobileSection() {
    final flag = (_selectedCountry.flag?.trim().isNotEmpty ?? false)
        ? _selectedCountry.flag!.trim()
        : '🌐';
    final dialCode = (_selectedCountry.dialCode?.trim().isNotEmpty ?? false)
        ? _selectedCountry.dialCode!.trim()
        : '+1';
    final placeholder =
        (_selectedCountry.formatPlaceholder?.trim().isNotEmpty ?? false)
            ? _selectedCountry.formatPlaceholder!.trim()
            : '(555) 000-0000';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildFieldLabel('Mobile'),
        6.verticalSpace,
        Container(
          height: 50.h,
          decoration: BoxDecoration(
            color: AppColors.white,
            borderRadius: BorderRadius.circular(25.r),
            border: _mobileError != null
                ? Border.all(color: const Color(0xFFDC2626), width: 1.2)
                : null,
            boxShadow: const [
              BoxShadow(
                color: Color(0x06102A50),
                blurRadius: 8,
                offset: Offset(0, 2),
              ),
            ],
          ),
          child: Row(
            children: [
              InkWell(
                onTap: _openCountryPicker,
                borderRadius:
                    BorderRadius.horizontal(left: Radius.circular(25.r)),
                child: Padding(
                  padding: EdgeInsets.only(left: 14.w, right: 8.w),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        flag,
                        style: TextStyle(fontSize: 18.sp),
                      ),
                      6.horizontalSpace,
                      Text(
                        dialCode,
                        style: TextStyle(
                          fontFamily: AppTypography.poppinsFont,
                          fontSize: 14.sp,
                          fontWeight: FontWeight.w600,
                          color: AppColors.darkNavy,
                        ),
                      ),
                      2.horizontalSpace,
                      Icon(
                        Icons.keyboard_arrow_down_rounded,
                        size: 18.w,
                        color: const Color(0xFF7A8A9E),
                      ),
                    ],
                  ),
                ),
              ),
              Container(
                width: 1,
                height: 22.h,
                color: const Color(0xFFE5ECF4),
              ),
              Expanded(
                child: TextField(
                  controller: _mobileController,
                  focusNode: _mobileFocusNode,
                  keyboardType: TextInputType.phone,
                  inputFormatters: [
                    _PhoneDigitsLimitFormatter(
                      maxDigits: _selectedCountry.maxDigits,
                    ),
                  ],
                  onChanged: (value) {
                    if (_mobileError != null) {
                      setState(() {
                        _mobileError = _validateMobileError(value);
                      });
                    }
                  },
                  style: TextStyle(
                    fontFamily: AppTypography.poppinsFont,
                    fontSize: 14.sp,
                    fontWeight: FontWeight.w500,
                    color: AppColors.darkNavy,
                  ),
                  decoration: InputDecoration(
                    hintText: placeholder,
                    hintStyle: TextStyle(
                      fontFamily: AppTypography.poppinsFont,
                      fontSize: 14.sp,
                      color: const Color(0xFF8A99AD),
                    ),
                    border: InputBorder.none,
                    contentPadding:
                        EdgeInsets.symmetric(horizontal: 12.w, vertical: 14.h),
                  ),
                ),
              ),
            ],
          ),
        ),
        if (_mobileError != null)
          Padding(
            padding: EdgeInsets.only(top: 6.h, left: 12.w),
            child: Text(
              _mobileError!,
              style: TextStyle(
                fontFamily: AppTypography.poppinsFont,
                fontSize: 11.5.sp,
                fontWeight: FontWeight.w500,
                color: const Color(0xFFDC2626),
              ),
            ),
          ),
      ],
    );
  }

  String _formatSelectedStateLabel(StateItem state) {
    final name = state.name?.trim() ?? '';
    final code = state.code?.trim() ?? '';
    if (name.isNotEmpty &&
        code.isNotEmpty &&
        name.toUpperCase() != code.toUpperCase()) {
      return '$name ($code)';
    }
    return name.isNotEmpty ? name : code;
  }

  Widget _buildPropertyLocationFields() {
    final zipPlaceholder =
        (_selectedCountry.zipExample?.trim().isNotEmpty ?? false)
            ? _selectedCountry.zipExample!.trim()
            : '78704';
    final stateLabel =
        _selectedState != null ? _formatSelectedStateLabel(_selectedState!) : '';
    final cityLabel = _selectedCity?.trim() ?? '';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ZIP Field
            Expanded(
              flex: 4,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildFieldLabel('ZIP'),
                  6.verticalSpace,
                  Container(
                    height: 50.h,
                    decoration: BoxDecoration(
                      color: AppColors.white,
                      borderRadius: BorderRadius.circular(25.r),
                      border: _zipError != null
                          ? Border.all(
                              color: const Color(0xFFDC2626),
                              width: 1.2,
                            )
                          : null,
                      boxShadow: const [
                        BoxShadow(
                          color: Color(0x06102A50),
                          blurRadius: 8,
                          offset: Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: _zipController,
                            focusNode: _zipFocusNode,
                            keyboardType: TextInputType.number,
                            inputFormatters: [
                              FilteringTextInputFormatter.digitsOnly,
                            ],
                            onChanged: _onZipChanged,
                            style: TextStyle(
                              fontFamily: AppTypography.poppinsFont,
                              fontSize: 14.sp,
                              fontWeight: FontWeight.w500,
                              color: AppColors.darkNavy,
                            ),
                            decoration: InputDecoration(
                              hintText: zipPlaceholder,
                              hintStyle: TextStyle(
                                fontFamily: AppTypography.poppinsFont,
                                fontSize: 14.sp,
                                color: const Color(0xFF8A99AD),
                              ),
                              prefixIcon: Padding(
                                padding:
                                    EdgeInsets.only(left: 10.w, right: 4.w),
                                child: Icon(
                                  Icons.markunread_mailbox_outlined,
                                  size: 18.w,
                                  color: const Color(0xFF7A8A9E),
                                ),
                              ),
                              prefixIconConstraints:
                                  BoxConstraints(minWidth: 30.w),
                              border: InputBorder.none,
                              contentPadding:
                                  EdgeInsets.symmetric(vertical: 14.h),
                            ),
                          ),
                        ),
                        if (_isLookingUpZip)
                          Padding(
                            padding: EdgeInsets.only(right: 12.w),
                            child: SizedBox(
                              width: 15.w,
                              height: 15.w,
                              child: const CircularProgressIndicator(
                                strokeWidth: 2,
                              ),
                            ),
                          )
                        else if (_zipVerified && _zipError == null)
                          Padding(
                            padding: EdgeInsets.only(right: 12.w),
                            child: Icon(
                              Icons.check_circle_rounded,
                              size: 18.w,
                              color: const Color(0xFF16A34A),
                            ),
                          )
                        else if (_zipError != null)
                          Padding(
                            padding: EdgeInsets.only(right: 12.w),
                            child: Icon(
                              Icons.error_outline_rounded,
                              size: 18.w,
                              color: const Color(0xFFDC2626),
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            14.horizontalSpace,

            // State Picker Field
            Expanded(
              flex: 5,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildFieldLabel('State'),
                  6.verticalSpace,
                  InkWell(
                    onTap: _openStatePicker,
                    borderRadius: BorderRadius.circular(25.r),
                    child: Container(
                      height: 50.h,
                      padding: EdgeInsets.symmetric(horizontal: 14.w),
                      decoration: BoxDecoration(
                        color: AppColors.white,
                        borderRadius: BorderRadius.circular(25.r),
                        boxShadow: const [
                          BoxShadow(
                            color: Color(0x06102A50),
                            blurRadius: 8,
                            offset: Offset(0, 2),
                          ),
                        ],
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              stateLabel.isNotEmpty
                                  ? stateLabel
                                  : 'Select state',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontFamily: AppTypography.poppinsFont,
                                fontSize: 14.sp,
                                fontWeight: stateLabel.isNotEmpty
                                    ? FontWeight.w600
                                    : FontWeight.w400,
                                color: stateLabel.isNotEmpty
                                    ? AppColors.darkNavy
                                    : const Color(0xFF8A99AD),
                              ),
                            ),
                          ),
                          4.horizontalSpace,
                          Icon(
                            Icons.keyboard_arrow_down_rounded,
                            size: 20.w,
                            color: const Color(0xFF9AA5B5),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        if (_zipError != null)
          Padding(
            padding: EdgeInsets.only(top: 6.h, left: 12.w),
            child: Text(
              _zipError!,
              style: TextStyle(
                fontFamily: AppTypography.poppinsFont,
                fontSize: 11.5.sp,
                fontWeight: FontWeight.w500,
                color: const Color(0xFFDC2626),
              ),
            ),
          ),
        14.verticalSpace,

        // City Dropdown Field
        _buildFieldLabel('City'),
        6.verticalSpace,
        InkWell(
          onTap: _openCityPicker,
          borderRadius: BorderRadius.circular(25.r),
          child: Container(
            height: 50.h,
            padding: EdgeInsets.symmetric(horizontal: 14.w),
            decoration: BoxDecoration(
              color: AppColors.white,
              borderRadius: BorderRadius.circular(25.r),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x06102A50),
                  blurRadius: 8,
                  offset: Offset(0, 2),
                ),
              ],
            ),
            child: Row(
              children: [
                Icon(
                  Icons.location_city_outlined,
                  size: 20.w,
                  color: const Color(0xFF7A8A9E),
                ),
                10.horizontalSpace,
                Expanded(
                  child: Text(
                    cityLabel.isNotEmpty ? cityLabel : 'Select city',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontFamily: AppTypography.poppinsFont,
                      fontSize: 14.sp,
                      fontWeight:
                          cityLabel.isNotEmpty ? FontWeight.w600 : FontWeight.w400,
                      color: cityLabel.isNotEmpty
                          ? AppColors.darkNavy
                          : const Color(0xFF8A99AD),
                    ),
                  ),
                ),
                4.horizontalSpace,
                Icon(
                  Icons.keyboard_arrow_down_rounded,
                  size: 20.w,
                  color: const Color(0xFF9AA5B5),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _PhoneDigitsLimitFormatter extends TextInputFormatter {
  final int? maxDigits;

  const _PhoneDigitsLimitFormatter({this.maxDigits});

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final sanitized = newValue.text.replaceAll(RegExp(r'[^0-9()\-\s]'), '');
    final limit = maxDigits;
    if (limit == null || limit <= 0) {
      if (sanitized == newValue.text) return newValue;
      final clampedOffset =
          newValue.selection.baseOffset.clamp(0, sanitized.length);
      return TextEditingValue(
        text: sanitized,
        selection: TextSelection.collapsed(offset: clampedOffset),
      );
    }

    final buffer = StringBuffer();
    var digitCount = 0;
    for (var i = 0; i < sanitized.length; i++) {
      final code = sanitized.codeUnitAt(i);
      final isDigit = code >= 48 && code <= 57;
      if (isDigit) {
        if (digitCount >= limit) continue;
        digitCount++;
      }
      buffer.writeCharCode(code);
    }
    final result = buffer.toString();
    final baseOffset =
        result == sanitized ? newValue.selection.baseOffset : result.length;
    return TextEditingValue(
      text: result,
      selection: TextSelection.collapsed(
        offset: baseOffset.clamp(0, result.length),
      ),
    );
  }
}
