class ZipcodeLookupResModel {
  final bool? success;
  final String? message;
  final ZipcodeLookupData? data;

  ZipcodeLookupResModel({
    this.success,
    this.message,
    this.data,
  });

  factory ZipcodeLookupResModel.fromJson(dynamic json) {
    final map = _asMap(json);
    if (map == null) return ZipcodeLookupResModel();
    return ZipcodeLookupResModel(
      success: _parseBool(map['success']),
      message: map['message']?.toString(),
      data: map['data'] != null
          ? ZipcodeLookupData.fromJson(map['data'])
          : (map.containsKey('zipcode')
              ? ZipcodeLookupData.fromJson(map)
              : null),
    );
  }
}

class ZipcodeLookupData {
  final String? zipcode;
  final String? city;
  final String? stateCode;
  final String? stateName;
  final String? countryCode;
  final String? countryName;
  final String? timezone;
  final String? flag;
  final bool? isValid;

  ZipcodeLookupData({
    this.zipcode,
    this.city,
    this.stateCode,
    this.stateName,
    this.countryCode,
    this.countryName,
    this.timezone,
    this.flag,
    this.isValid,
  });

  factory ZipcodeLookupData.fromJson(dynamic json) {
    final map = _asMap(json);
    if (map == null) return ZipcodeLookupData();
    return ZipcodeLookupData(
      zipcode: map['zipcode']?.toString(),
      city: map['city']?.toString(),
      stateCode: (map['stateCode'] ?? map['state_code'])?.toString(),
      stateName: (map['stateName'] ?? map['state_name'])?.toString(),
      countryCode: (map['countryCode'] ?? map['country_code'])?.toString(),
      countryName: (map['countryName'] ?? map['country_name'])?.toString(),
      timezone: map['timezone']?.toString(),
      flag: map['flag']?.toString(),
      isValid: _parseBool(map['isValid'] ?? map['is_valid']),
    );
  }
}

class StatesResModel {
  final bool? success;
  final String? message;
  final StatesData? data;

  StatesResModel({
    this.success,
    this.message,
    this.data,
  });

  factory StatesResModel.fromJson(dynamic json) {
    final map = _asMap(json);
    if (map == null) return StatesResModel();
    return StatesResModel(
      success: _parseBool(map['success']),
      message: map['message']?.toString(),
      data: map['data'] != null
          ? StatesData.fromJson(map['data'])
          : (map.containsKey('states') ? StatesData.fromJson(map) : null),
    );
  }
}

class StatesData {
  final LookupCountryRef? country;
  final int? total;
  final List<StateItem> states;

  StatesData({
    this.country,
    this.total,
    this.states = const [],
  });

  factory StatesData.fromJson(dynamic json) {
    final map = _asMap(json);
    if (map == null) return StatesData();
    final rawStates = map['states'];
    final list = rawStates is List
        ? rawStates
            .map(StateItem.fromJson)
            .where((s) =>
                (s.name?.trim().isNotEmpty ?? false) ||
                (s.code?.trim().isNotEmpty ?? false))
            .toList()
        : const <StateItem>[];

    return StatesData(
      country: map['country'] != null
          ? LookupCountryRef.fromJson(map['country'])
          : null,
      total: _parseInt(map['total']),
      states: list,
    );
  }
}

class StateItem {
  final String? code;
  final String? name;
  final String? countryCode;

  const StateItem({
    this.code,
    this.name,
    this.countryCode,
  });

  factory StateItem.fromJson(dynamic json) {
    final map = _asMap(json);
    if (map == null) return const StateItem();
    return StateItem(
      code: map['code']?.toString(),
      name: map['name']?.toString(),
      countryCode: (map['countryCode'] ?? map['country_code'])?.toString(),
    );
  }
}

class CitiesResModel {
  final bool? success;
  final String? message;
  final CitiesData? data;

  CitiesResModel({
    this.success,
    this.message,
    this.data,
  });

  factory CitiesResModel.fromJson(dynamic json) {
    final map = _asMap(json);
    if (map == null) return CitiesResModel();
    return CitiesResModel(
      success: _parseBool(map['success']),
      message: map['message']?.toString(),
      data: map['data'] != null
          ? CitiesData.fromJson(map['data'])
          : (map.containsKey('cities') ? CitiesData.fromJson(map) : null),
    );
  }
}

class CitiesData {
  final LookupCountryRef? country;
  final LookupStateRef? state;
  final String? query;
  final int? total;
  final List<String> cities;

  CitiesData({
    this.country,
    this.state,
    this.query,
    this.total,
    this.cities = const [],
  });

  factory CitiesData.fromJson(dynamic json) {
    final map = _asMap(json);
    if (map == null) return CitiesData();

    final rawCities = map['cities'];
    final cities = <String>[];
    if (rawCities is List) {
      for (final item in rawCities) {
        if (item is Map) {
          final name = (item['name'] ?? item['city'] ?? '')?.toString().trim();
          if (name != null && name.isNotEmpty) cities.add(name);
        } else {
          final val = item?.toString().trim() ?? '';
          if (val.isNotEmpty) cities.add(val);
        }
      }
    }

    return CitiesData(
      country: map['country'] != null
          ? LookupCountryRef.fromJson(map['country'])
          : null,
      state:
          map['state'] != null ? LookupStateRef.fromJson(map['state']) : null,
      query: map['query']?.toString(),
      total: _parseInt(map['total']),
      cities: cities,
    );
  }
}

class LookupCountryRef {
  final String? code;
  final String? name;
  final String? flag;

  const LookupCountryRef({
    this.code,
    this.name,
    this.flag,
  });

  factory LookupCountryRef.fromJson(dynamic json) {
    final map = _asMap(json);
    if (map == null) return const LookupCountryRef();
    return LookupCountryRef(
      code: map['code']?.toString(),
      name: map['name']?.toString(),
      flag: map['flag']?.toString(),
    );
  }
}

class LookupStateRef {
  final String? code;
  final String? name;

  const LookupStateRef({
    this.code,
    this.name,
  });

  factory LookupStateRef.fromJson(dynamic json) {
    final map = _asMap(json);
    if (map == null) return const LookupStateRef();
    return LookupStateRef(
      code: map['code']?.toString(),
      name: map['name']?.toString(),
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
