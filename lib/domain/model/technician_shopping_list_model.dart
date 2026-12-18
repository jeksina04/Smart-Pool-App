import 'dart:convert';

class ShoppingListResModel {
  final bool? success;
  final String? message;
  final ShoppingListData? data;

  ShoppingListResModel({
    this.success,
    this.message,
    this.data,
  });

  factory ShoppingListResModel.fromJson(dynamic json) {
    final map = _asMap(json);
    if (map == null) return ShoppingListResModel();
    final rawData = map['data'];
    return ShoppingListResModel(
      success: _parseBool(map['success']),
      message: map['message']?.toString(),
      data: rawData != null
          ? ShoppingListData.fromJson(rawData)
          : (map.containsKey('items') || map.containsKey('needed')
              ? ShoppingListData.fromJson(map)
              : null),
    );
  }
}

class ShoppingListData {
  final String? stopId;
  final String? visitId;
  final List<ShoppingListItemDto> items;
  final List<ShoppingListItemDto> notes;
  final int? billedInstalledTotalInCents;

  ShoppingListData({
    this.stopId,
    this.visitId,
    this.items = const [],
    this.notes = const [],
    this.billedInstalledTotalInCents,
  });

  factory ShoppingListData.fromJson(dynamic json) {
    final map = _asMap(json);
    if (map == null) return ShoppingListData();

    if (map.containsKey('items') || map.containsKey('notes')) {
      final rawItems = map['items'];
      final rawNotes = map['notes'];
      final items = rawItems is List
          ? rawItems.map(ShoppingListItemDto.fromJson).toList()
          : const <ShoppingListItemDto>[];
      final notes = rawNotes is List
          ? rawNotes.map(ShoppingListItemDto.fromJson).toList()
          : const <ShoppingListItemDto>[];
      return ShoppingListData(
        stopId: (map['stopId'] ?? map['stop_id'])?.toString(),
        visitId: (map['visitId'] ?? map['visit_id'])?.toString(),
        items: items,
        notes: notes,
        billedInstalledTotalInCents: _parseInt(
          map['billedInstalledTotalInCents'] ??
              map['billed_installed_total_in_cents'],
        ),
      );
    }

    // Truck-wide shopping list payload: needed[] / purchased[] / loaded[] / used[]
    final combined = <ShoppingListItemDto>[];
    final seenIds = <String>{};
    for (final key in const ['needed', 'purchased', 'loaded', 'used', 'installed']) {
      final rawList = map[key];
      if (rawList is List) {
        for (final raw in rawList) {
          final dto = ShoppingListItemDto.fromJson(raw);
          final resolvedDto = (key == 'used' || key == 'installed') && !dto.installed
              ? dto.copyWith(installed: true, status: 'used')
              : dto;
          final id = resolvedDto.id?.trim() ?? '';
          if (id.isEmpty || seenIds.add(id)) {
            combined.add(resolvedDto);
          }
        }
      }
    }

    final items = <ShoppingListItemDto>[];
    final notes = <ShoppingListItemDto>[];
    for (final entry in combined) {
      if (entry.isNoteOnly) {
        notes.add(entry);
      } else {
        items.add(entry);
      }
    }

    final billedTotal = items.fold<int>(
      0,
      (sum, e) => sum + ((e.installed && e.isBilled) ? (e.resolvedAmountInCents ?? 0) : 0),
    );

    return ShoppingListData(
      stopId: (map['stopId'] ?? map['stop_id'])?.toString(),
      visitId: (map['visitId'] ?? map['visit_id'])?.toString(),
      items: items,
      notes: notes,
      billedInstalledTotalInCents: billedTotal,
    );
  }
}

class ShoppingListItemDto {
  final String? id;
  final String name;
  final String? productId;
  final int quantity;
  final int? unitPriceInCents;
  final int? amountInCents;
  final bool isBilled;
  final String status;
  final bool installed;
  final String? stopId;
  final String? visitId;
  final String? customerName;
  final String? workOrderId;
  final bool addedByOffice;
  final String? installedAt;

  const ShoppingListItemDto({
    this.id,
    this.name = '',
    this.productId,
    this.quantity = 1,
    this.unitPriceInCents,
    this.amountInCents,
    this.isBilled = false,
    this.status = 'needed',
    this.installed = false,
    this.stopId,
    this.visitId,
    this.customerName,
    this.workOrderId,
    this.addedByOffice = false,
    this.installedAt,
  });

  factory ShoppingListItemDto.fromJson(dynamic json) {
    final map = _asMap(json);
    if (map == null) return const ShoppingListItemDto();

    final rawStatus = map['status']?.toString().trim();
    final isInstalled = (_parseBool(map['installed']) ?? false) ||
        (rawStatus?.toLowerCase() == 'used');

    return ShoppingListItemDto(
      id: map['id']?.toString(),
      name: (map['name'] ?? '').toString().trim(),
      productId: (map['productId'] ?? map['product_id'])?.toString(),
      quantity: _parseInt(map['quantity']) ?? 1,
      unitPriceInCents:
          _parseInt(map['unitPriceInCents'] ?? map['unit_price_in_cents']),
      amountInCents:
          _parseInt(map['amountInCents'] ?? map['amount_in_cents']),
      isBilled: _parseBool(map['isBilled'] ?? map['is_billed']) ?? false,
      status: (rawStatus != null && rawStatus.isNotEmpty) ? rawStatus : 'needed',
      installed: isInstalled,
      stopId: (map['stopId'] ?? map['stop_id'])?.toString(),
      visitId: (map['visitId'] ?? map['visit_id'])?.toString(),
      customerName: (map['customerName'] ?? map['customer_name'])?.toString(),
      workOrderId: (map['workOrderId'] ?? map['work_order_id'])?.toString(),
      addedByOffice:
          _parseBool(map['addedByOffice'] ?? map['added_by_office']) ?? false,
      installedAt: (map['installedAt'] ?? map['installed_at'])?.toString(),
    );
  }

  ShoppingListItemDto copyWith({
    String? id,
    String? name,
    String? productId,
    int? quantity,
    int? unitPriceInCents,
    int? amountInCents,
    bool? isBilled,
    String? status,
    bool? installed,
    String? stopId,
    String? visitId,
    String? customerName,
    String? workOrderId,
    bool? addedByOffice,
    String? installedAt,
  }) {
    return ShoppingListItemDto(
      id: id ?? this.id,
      name: name ?? this.name,
      productId: productId ?? this.productId,
      quantity: quantity ?? this.quantity,
      unitPriceInCents: unitPriceInCents ?? this.unitPriceInCents,
      amountInCents: amountInCents ?? this.amountInCents,
      isBilled: isBilled ?? this.isBilled,
      status: status ?? this.status,
      installed: installed ?? this.installed,
      stopId: stopId ?? this.stopId,
      visitId: visitId ?? this.visitId,
      customerName: customerName ?? this.customerName,
      workOrderId: workOrderId ?? this.workOrderId,
      addedByOffice: addedByOffice ?? this.addedByOffice,
      installedAt: installedAt ?? this.installedAt,
    );
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      if (id != null) 'id': id,
      'name': name,
      if (productId != null) 'productId': productId,
      'quantity': quantity,
      if (unitPriceInCents != null) 'unitPriceInCents': unitPriceInCents,
      if (amountInCents != null) 'amountInCents': amountInCents,
      'isBilled': isBilled,
      'status': status,
      'installed': installed,
      if (stopId != null) 'stopId': stopId,
      if (visitId != null) 'visitId': visitId,
      if (customerName != null) 'customerName': customerName,
      if (workOrderId != null) 'workOrderId': workOrderId,
      'addedByOffice': addedByOffice,
      if (installedAt != null) 'installedAt': installedAt,
    };
  }

  bool get isNoteOnly =>
      !isBilled &&
      (productId == null || productId!.trim().isEmpty) &&
      amountInCents == null &&
      unitPriceInCents == null;

  String get displayTitle {
    if (quantity > 1 && !name.endsWith('×$quantity')) {
      return '$name ×$quantity';
    }
    return name;
  }

  int? get resolvedAmountInCents {
    if (amountInCents != null) return amountInCents;
    if (unitPriceInCents != null) return unitPriceInCents! * quantity;
    return null;
  }

  String get formattedAmount {
    final cents = resolvedAmountInCents;
    if (cents == null) return '';
    return formatCentsAsDollars(cents);
  }

  String get statusLabel {
    if (installed) {
      return isBilled ? 'Installed — billed' : 'Installed — not billed';
    }
    return 'Not yet installed';
  }
}

class ShoppingListItemActionResModel {
  final bool? success;
  final String? message;
  final ShoppingListItemDto? item;

  ShoppingListItemActionResModel({
    this.success,
    this.message,
    this.item,
  });

  factory ShoppingListItemActionResModel.fromJson(dynamic json) {
    final map = _asMap(json);
    if (map == null) return ShoppingListItemActionResModel();

    final rawData = _asMap(map['data']) ?? map;
    final rawItem = rawData['item'];

    return ShoppingListItemActionResModel(
      success: _parseBool(map['success']),
      message: map['message']?.toString(),
      item: rawItem != null
          ? ShoppingListItemDto.fromJson(rawItem)
          : (rawData.containsKey('id') && rawData.containsKey('name')
              ? ShoppingListItemDto.fromJson(rawData)
              : null),
    );
  }
}

class CatalogItemsResModel {
  final bool? success;
  final String? message;
  final CatalogItemsData? data;

  CatalogItemsResModel({
    this.success,
    this.message,
    this.data,
  });

  factory CatalogItemsResModel.fromJson(dynamic json) {
    final map = _asMap(json);
    if (map == null) return CatalogItemsResModel();
    final rawData = map['data'];
    return CatalogItemsResModel(
      success: _parseBool(map['success']),
      message: map['message']?.toString(),
      data: rawData != null
          ? CatalogItemsData.fromJson(rawData)
          : (map.containsKey('items') ? CatalogItemsData.fromJson(map) : null),
    );
  }
}

class CatalogItemsData {
  final List<CatalogItemDto> items;
  final String? note;

  CatalogItemsData({
    this.items = const [],
    this.note,
  });

  factory CatalogItemsData.fromJson(dynamic json) {
    final map = _asMap(json);
    if (map == null) return CatalogItemsData();
    final rawItems = map['items'];
    final list = rawItems is List
        ? rawItems.map(CatalogItemDto.fromJson).toList()
        : const <CatalogItemDto>[];
    final rawNote = map['note']?.toString().trim();
    return CatalogItemsData(
      items: list,
      note: (rawNote != null && rawNote.isNotEmpty) ? rawNote : null,
    );
  }
}

class CatalogItemDto {
  final String? id;
  final String name;
  final String? unit;
  final int? priceInCents;

  const CatalogItemDto({
    this.id,
    this.name = '',
    this.unit,
    this.priceInCents,
  });

  factory CatalogItemDto.fromJson(dynamic json) {
    final map = _asMap(json);
    if (map == null) return const CatalogItemDto();
    return CatalogItemDto(
      id: map['id']?.toString(),
      name: (map['name'] ?? '').toString().trim(),
      unit: map['unit']?.toString(),
      priceInCents: _parseInt(map['priceInCents'] ?? map['price_in_cents']),
    );
  }

  String get formattedPrice {
    if (priceInCents == null) return '\$0.00';
    return formatCentsAsDollars(priceInCents!);
  }
}

String formatCentsAsDollars(int cents) {
  return '\$${(cents / 100).toStringAsFixed(2)}';
}

Map<String, dynamic>? _asMap(dynamic val) {
  if (val is Map<String, dynamic>) return val;
  if (val is Map) return Map<String, dynamic>.from(val);
  if (val is String && val.trim().isNotEmpty) {
    try {
      final decoded = jsonDecode(val);
      if (decoded is Map<String, dynamic>) return decoded;
      if (decoded is Map) return Map<String, dynamic>.from(decoded);
    } catch (_) {}
  }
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
