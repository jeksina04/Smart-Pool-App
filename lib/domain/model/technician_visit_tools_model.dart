class TechnicianWaterLsiResModel {
  bool? success;
  TechnicianWaterLsiData? data;

  TechnicianWaterLsiResModel({this.success, this.data});

  TechnicianWaterLsiResModel.fromJson(dynamic json) {
    if (json is! Map) return;
    success = json['success'] is bool ? json['success'] as bool : null;
    final rawData = json['data'];
    if (rawData is Map) {
      data = TechnicianWaterLsiData.fromJson(
        Map<String, dynamic>.from(rawData),
      );
    } else if (json.containsKey('lsi') || json.containsKey('status')) {
      data = TechnicianWaterLsiData.fromJson(Map<String, dynamic>.from(json));
    }
  }
}

class TechnicianWaterLsiData {
  double? lsi;
  String? status;
  double? targetPh;
  num? carbonateAlkalinity;
  num? tdsUsed;
  List<String> advice = const [];

  TechnicianWaterLsiData({
    this.lsi,
    this.status,
    this.targetPh,
    this.carbonateAlkalinity,
    this.tdsUsed,
    this.advice = const [],
  });

  TechnicianWaterLsiData.fromJson(Map<String, dynamic> json) {
    lsi = _parseDouble(json['lsi']);
    status = json['status']?.toString();
    targetPh = _parseDouble(json['targetPh'] ?? json['target_ph']);
    carbonateAlkalinity = _parseNum(
      json['carbonateAlkalinity'] ?? json['carbonate_alkalinity'],
    );
    tdsUsed = _parseNum(json['tdsUsed'] ?? json['tds_used']);
    final rawAdvice = json['advice'];
    if (rawAdvice is List) {
      advice = rawAdvice
          .map((e) => e?.toString().trim() ?? '')
          .where((e) => e.isNotEmpty)
          .toList();
    } else {
      advice = const [];
    }
  }
}

class TechnicianDosageResModel {
  bool? success;
  TechnicianDosageData? data;

  TechnicianDosageResModel({this.success, this.data});

  TechnicianDosageResModel.fromJson(dynamic json) {
    if (json is! Map) return;
    success = json['success'] is bool ? json['success'] as bool : null;
    final rawData = json['data'];
    if (rawData is Map) {
      data = TechnicianDosageData.fromJson(Map<String, dynamic>.from(rawData));
    } else if (json.containsKey('recommendations') ||
        json.containsKey('advisory')) {
      data = TechnicianDosageData.fromJson(Map<String, dynamic>.from(json));
    }
  }
}

class TechnicianDosageData {
  String? source;
  String? rulesVersion;
  num? volumeGallons;
  List<TechnicianDosageRecommendation> recommendations = const [];
  String? message;
  String? advisory;

  TechnicianDosageData({
    this.source,
    this.rulesVersion,
    this.volumeGallons,
    this.recommendations = const [],
    this.message,
    this.advisory,
  });

  TechnicianDosageData.fromJson(Map<String, dynamic> json) {
    source = json['source']?.toString();
    rulesVersion = (json['rulesVersion'] ?? json['rules_version'])?.toString();
    volumeGallons = _parseNum(json['volumeGallons'] ?? json['volume_gallons']);
    message = json['message']?.toString();
    advisory = json['advisory']?.toString();
    final rawList = json['recommendations'];
    if (rawList is List) {
      recommendations = rawList
          .whereType<Map>()
          .map(
            (e) => TechnicianDosageRecommendation.fromJson(
              Map<String, dynamic>.from(e),
            ),
          )
          .toList();
    } else {
      recommendations = const [];
    }
  }
}

class TechnicianDosageRecommendation {
  String? parameterCode;
  String? chemicalName;
  num? dose;
  String? unit;
  num? reading;
  num? target;
  String? explanation;
  String? instructions;
  String? warning;

  TechnicianDosageRecommendation({
    this.parameterCode,
    this.chemicalName,
    this.dose,
    this.unit,
    this.reading,
    this.target,
    this.explanation,
    this.instructions,
    this.warning,
  });

  TechnicianDosageRecommendation.fromJson(Map<String, dynamic> json) {
    parameterCode =
        (json['parameterCode'] ?? json['parameter_code'])?.toString();
    chemicalName = (json['chemicalName'] ?? json['chemical_name'])?.toString();
    dose = _parseNum(json['dose']);
    unit = json['unit']?.toString();
    reading = _parseNum(json['reading']);
    target = _parseNum(json['target']);
    explanation = json['explanation']?.toString();
    instructions = json['instructions']?.toString();
    warning = json['warning']?.toString();
  }
}

num? _parseNum(dynamic val) {
  if (val is num) return val;
  if (val is String) return num.tryParse(val.trim());
  return null;
}

double? _parseDouble(dynamic val) {
  if (val is double) return val;
  if (val is int) return val.toDouble();
  if (val is String) return double.tryParse(val.trim());
  return null;
}
