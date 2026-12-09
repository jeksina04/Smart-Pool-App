class CountriesResModel {
  final bool? success;
  final String? message;
  final CountriesData? data;

  CountriesResModel({
    this.success,
    this.message,
    this.data,
  });

  factory CountriesResModel.fromJson(dynamic json) {
    final map = _asMap(json);
    if (map == null) return CountriesResModel();
    return CountriesResModel(
      success: _parseBool(map['success']),
      message: map['message']?.toString(),
      data: map['data'] != null
          ? CountriesData.fromJson(map['data'])
          : (map.containsKey('countries')
              ? CountriesData.fromJson(map)
              : null),
    );
  }
}

class CountriesData {
  final int? total;
  final String? defaultCountry;
  final List<CountryItem> countries;

  CountriesData({
    this.total,
    this.defaultCountry,
    this.countries = const [],
  });

  factory CountriesData.fromJson(dynamic json) {
    final map = _asMap(json);
    if (map == null) return CountriesData();

    final rawCountries = map['countries'];
    final list = rawCountries is List
        ? rawCountries
            .map(CountryItem.fromJson)
            .where((c) => (c.dialCode?.trim().isNotEmpty ?? false))
            .toList()
        : const <CountryItem>[];

    final rawDefault =
        (map['defaultCountry'] ?? map['default_country'])?.toString().trim();

    return CountriesData(
      total: _parseInt(map['total']),
      defaultCountry:
          (rawDefault != null && rawDefault.isNotEmpty) ? rawDefault : null,
      countries: list,
    );
  }

  CountryItem resolveDefaultCountry() {
    if (countries.isEmpty) return CountryItem.fallbackUs();
    final targetCode = defaultCountry?.trim().toUpperCase();
    if (targetCode != null && targetCode.isNotEmpty) {
      for (final c in countries) {
        if (c.code?.trim().toUpperCase() == targetCode ||
            c.iso3?.trim().toUpperCase() == targetCode) {
          return c;
        }
      }
    }
    return countries.first;
  }
}

class CountryItem {
  final String? name;
  final String? code;
  final String? iso3;
  final String? dialCode;
  final String? flag;
  final int? minDigits;
  final int? maxDigits;
  final String? formatPlaceholder;
  final String? currency;
  final String? zipFormat;
  final String? zipRegex;
  final String? zipExample;
  final bool popular;

  const CountryItem({
    this.name,
    this.code,
    this.iso3,
    this.dialCode,
    this.flag,
    this.minDigits,
    this.maxDigits,
    this.formatPlaceholder,
    this.currency,
    this.zipFormat,
    this.zipRegex,
    this.zipExample,
    this.popular = false,
  });

  factory CountryItem.fallbackUs() {
    return const CountryItem(
      name: 'United States',
      code: 'US',
      iso3: 'USA',
      dialCode: '+1',
      flag: '🇺🇸',
      minDigits: 10,
      maxDigits: 10,
      formatPlaceholder: '(555) 000-0000',
      currency: 'USD',
      zipFormat: '##### or #####-####',
      zipRegex: r'^\d{5}(-\d{4})?$',
      zipExample: '77407',
      popular: true,
    );
  }

  factory CountryItem.fromJson(dynamic json) {
    final map = _asMap(json);
    if (map == null) return const CountryItem();

    final rawDial =
        (map['dialCode'] ?? map['dial_code'])?.toString().trim();

    return CountryItem(
      name: map['name']?.toString(),
      code: map['code']?.toString(),
      iso3: map['iso3']?.toString(),
      dialCode: (rawDial != null && rawDial.isNotEmpty)
          ? (rawDial.startsWith('+') ? rawDial : '+$rawDial')
          : null,
      flag: map['flag']?.toString(),
      minDigits: _parseInt(map['minDigits'] ?? map['min_digits']),
      maxDigits: _parseInt(map['maxDigits'] ?? map['max_digits']),
      formatPlaceholder:
          (map['formatPlaceholder'] ?? map['format_placeholder'])?.toString(),
      currency: map['currency']?.toString(),
      zipFormat: (map['zipFormat'] ?? map['zip_format'])?.toString(),
      zipRegex: (map['zipRegex'] ?? map['zip_regex'])?.toString(),
      zipExample: (map['zipExample'] ?? map['zip_example'])?.toString(),
      popular: _parseBool(map['popular']) ?? false,
    );
  }
}

Map<String, dynamic>? _asMap(dynamic val) {
  if (val is Map<String, dynamic>) return val;
  if (val is Map) return Map<String, dynamic>.from(val);
  return null;
}

int? _parseInt(dynamic val) {
  if (val is int) return val;
  if (val is num) return val.toInt();
  if (val is String) return int.tryParse(val.trim());
  return null;
}

bool? _parseBool(dynamic val) {
  if (val is bool) return val;
  if (val is num) return val != 0;
  if (val is String) {
    final s = val.trim().toLowerCase();
    if (s == 'true' || s == '1') return true;
    if (s == 'false' || s == '0') return false;
  }
  return null;
}
