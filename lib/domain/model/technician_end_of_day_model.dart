class TechnicianEndOfDayResModel {
  bool? success;
  TechnicianEndOfDayData? data;
  String? message;
  String? error;

  TechnicianEndOfDayResModel({
    this.success,
    this.data,
    this.message,
    this.error,
  });

  TechnicianEndOfDayResModel.fromJson(Map<String, dynamic> json) {
    success = _toBool(json['success']);
    data = json['data'] is Map<String, dynamic>
        ? TechnicianEndOfDayData.fromJson(json['data'] as Map<String, dynamic>)
        : null;
    message = json['message']?.toString();
    error = json['error']?.toString();
  }

  static bool? _toBool(dynamic v) {
    if (v is bool) return v;
    if (v is String) {
      if (v.toLowerCase() == 'true') return true;
      if (v.toLowerCase() == 'false') return false;
    }
    return null;
  }

  static int? _toInt(dynamic v) {
    if (v is int) return v;
    if (v is num) return v.toInt();
    if (v is String) return int.tryParse(v);
    return null;
  }

  static num? _toNum(dynamic v) {
    if (v is num) return v;
    if (v is String) return num.tryParse(v);
    return null;
  }
}

class TechnicianEndOfDayData {
  String? date;
  int? stopsCompleted;
  int? stopsTotal;
  num? paidMinutes;
  num? onSiteMinutes;
  num? miles;
  List<EndOfDayFlaggedItemModel>? flaggedForOffice;
  List<EndOfDayUsedItemModel>? itemsUsedToday;
  List<EndOfDayCustomerItemsModel>? itemsUsedByCustomer;
  EndOfDayInvoicesRaisedModel? invoicesRaised;
  int? serverSeesPending;
  bool? isOnShift;

  TechnicianEndOfDayData({
    this.date,
    this.stopsCompleted,
    this.stopsTotal,
    this.paidMinutes,
    this.onSiteMinutes,
    this.miles,
    this.flaggedForOffice,
    this.itemsUsedToday,
    this.itemsUsedByCustomer,
    this.invoicesRaised,
    this.serverSeesPending,
    this.isOnShift,
  });

  TechnicianEndOfDayData.fromJson(Map<String, dynamic> json) {
    date = json['date']?.toString();
    stopsCompleted = TechnicianEndOfDayResModel._toInt(
      json['stopsCompleted'] ?? json['stops_completed'],
    );
    stopsTotal = TechnicianEndOfDayResModel._toInt(
      json['stopsTotal'] ?? json['stops_total'],
    );
    paidMinutes = TechnicianEndOfDayResModel._toNum(
      json['paidMinutes'] ?? json['paid_minutes'],
    );
    onSiteMinutes = TechnicianEndOfDayResModel._toNum(
      json['onSiteMinutes'] ?? json['on_site_minutes'],
    );
    miles = TechnicianEndOfDayResModel._toNum(json['miles']);

    final rawFlagged = json['flaggedForOffice'] ?? json['flagged_for_office'];
    if (rawFlagged is List) {
      flaggedForOffice = rawFlagged
          .whereType<Map<String, dynamic>>()
          .map(EndOfDayFlaggedItemModel.fromJson)
          .toList();
    } else {
      flaggedForOffice = [];
    }

    final rawItemsToday = json['itemsUsedToday'] ?? json['items_used_today'];
    if (rawItemsToday is List) {
      itemsUsedToday = rawItemsToday
          .whereType<Map<String, dynamic>>()
          .map(EndOfDayUsedItemModel.fromJson)
          .toList();
    } else {
      itemsUsedToday = [];
    }

    final rawByCustomer =
        json['itemsUsedByCustomer'] ?? json['items_used_by_customer'];
    if (rawByCustomer is List) {
      itemsUsedByCustomer = rawByCustomer
          .whereType<Map<String, dynamic>>()
          .map(EndOfDayCustomerItemsModel.fromJson)
          .toList();
    } else {
      itemsUsedByCustomer = [];
    }

    final rawInvoices = json['invoicesRaised'] ?? json['invoices_raised'];
    invoicesRaised = rawInvoices is Map<String, dynamic>
        ? EndOfDayInvoicesRaisedModel.fromJson(rawInvoices)
        : null;

    serverSeesPending = TechnicianEndOfDayResModel._toInt(
      json['serverSeesPending'] ?? json['server_sees_pending'],
    );
    isOnShift = TechnicianEndOfDayResModel._toBool(
      json['isOnShift'] ?? json['is_on_shift'],
    );
  }
}

class EndOfDayFlaggedItemModel {
  String? customerName;
  String? address;
  String? flaggedAt;
  String? text;
  String? photoUrl;

  EndOfDayFlaggedItemModel({
    this.customerName,
    this.address,
    this.flaggedAt,
    this.text,
    this.photoUrl,
  });

  EndOfDayFlaggedItemModel.fromJson(Map<String, dynamic> json) {
    customerName = (json['customerName'] ??
            json['customer_name'] ??
            json['customer'])
        ?.toString();
    address = json['address']?.toString();
    flaggedAt = (json['flaggedAt'] ??
            json['flagged_at'] ??
            json['at'] ??
            json['createdAt'])
        ?.toString();
    text = (json['text'] ??
            json['note'] ??
            json['description'] ??
            json['issue'] ??
            json['title'])
        ?.toString();
    photoUrl = (json['photoUrl'] ?? json['photo_url'] ?? json['imageUrl'])
        ?.toString();
  }
}

class EndOfDayUsedItemModel {
  String? name;
  num? quantity;

  EndOfDayUsedItemModel({this.name, this.quantity});

  EndOfDayUsedItemModel.fromJson(Map<String, dynamic> json) {
    name = json['name']?.toString();
    quantity = TechnicianEndOfDayResModel._toNum(
      json['quantity'] ?? json['qty'],
    );
  }
}

class EndOfDayCustomerItemsModel {
  String? visitId;
  String? customerName;
  List<EndOfDayUsedItemModel>? items;

  EndOfDayCustomerItemsModel({
    this.visitId,
    this.customerName,
    this.items,
  });

  EndOfDayCustomerItemsModel.fromJson(Map<String, dynamic> json) {
    visitId = (json['visitId'] ?? json['visit_id'])?.toString();
    customerName = (json['customerName'] ??
            json['customer_name'] ??
            json['customer'])
        ?.toString();
    if (json['items'] is List) {
      items = (json['items'] as List)
          .whereType<Map<String, dynamic>>()
          .map(EndOfDayUsedItemModel.fromJson)
          .toList();
    } else {
      items = [];
    }
  }
}

class EndOfDayInvoicesRaisedModel {
  int? drafts;

  EndOfDayInvoicesRaisedModel({this.drafts});

  EndOfDayInvoicesRaisedModel.fromJson(Map<String, dynamic> json) {
    drafts = TechnicianEndOfDayResModel._toInt(json['drafts']);
  }
}
