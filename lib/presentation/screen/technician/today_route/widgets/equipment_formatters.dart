import 'package:flutter/material.dart';
import 'package:flutter_skeleton/domain/model/technician_pool_equipment_model.dart';
import 'package:intl/intl.dart';

class EquipmentConditionStyle {
  final String? label;
  final Color? bgColor;
  final Color? textColor;

  const EquipmentConditionStyle({
    this.label,
    this.bgColor,
    this.textColor,
  });
}

class EquipmentFormatters {
  EquipmentFormatters._();

  static const Map<String, String> _knownTypeLabels = {
    'chlorinator': 'Salt cell',
    'salt_cell': 'Salt cell',
    'salt cell': 'Salt cell',
    'pump': 'Pump',
    'filter': 'Filter',
    'heater': 'Heater',
    'cleaner': 'Cleaner',
    'automation': 'Automation',
  };

  static String formatTypeKey(String? rawKey, {String fallback = 'Equipment'}) {
    final normalized =
        (rawKey ?? '').trim().replaceAll('_', ' ').replaceAll('-', ' ');
    if (normalized.isEmpty) return fallback;
    return '${normalized[0].toUpperCase()}${normalized.substring(1)}';
  }

  static String resolveTypeLabel(
    String? rawType,
    List<EquipmentTypeOptionModel>? types, {
    String fallback = 'Equipment',
  }) {
    final target = (rawType ?? '').trim().toLowerCase();
    for (final opt in types ?? const <EquipmentTypeOptionModel>[]) {
      if ((opt.key ?? '').trim().toLowerCase() == target &&
          opt.label != null &&
          opt.label!.trim().isNotEmpty) {
        return opt.label!.trim();
      }
    }
    if (target.isNotEmpty && _knownTypeLabels.containsKey(target)) {
      return _knownTypeLabels[target]!;
    }
    return formatTypeKey(rawType, fallback: fallback);
  }

  static EquipmentConditionStyle resolveCondition(String? rawCondition) {
    switch ((rawCondition ?? '').trim().toLowerCase()) {
      case 'ok':
        return const EquipmentConditionStyle(
          label: 'OK',
          bgColor: Color(0xFFE2F6EC),
          textColor: Color(0xFF0F7645),
        );
      case 'watch':
        return const EquipmentConditionStyle(
          label: 'Watch',
          bgColor: Color(0xFFFEF3E2),
          textColor: Color(0xFFB57008),
        );
      case 'replace':
        return const EquipmentConditionStyle(
          label: 'Replace',
          bgColor: Color(0xFFFDECEC),
          textColor: Color(0xFFC5221F),
        );
      default:
        return const EquipmentConditionStyle();
    }
  }

  static String? extractYear(String? dateStr) {
    final trimmed = dateStr?.trim() ?? '';
    if (trimmed.isEmpty) return null;
    final parsed = DateTime.tryParse(trimmed);
    if (parsed != null) return parsed.year.toString();
    final match = RegExp(r'\b(19|20)\d{2}\b').firstMatch(trimmed);
    return match?.group(0);
  }

  static String formatFittedDate(String? dateStr) {
    final trimmed = dateStr?.trim() ?? '';
    if (trimmed.isEmpty) return '—';
    final parsed = DateTime.tryParse(trimmed);
    if (parsed != null) {
      return DateFormat('dd MMM yyyy').format(parsed.toLocal());
    }
    return trimmed;
  }

  static bool isWarrantyExpired(String? warrantyStatus) {
    return (warrantyStatus ?? '').trim().toLowerCase() == 'expired';
  }

  static String formatWarrantyUntil(
    String? expiryDate,
    String? warrantyStatus,
  ) {
    final trimmed = expiryDate?.trim() ?? '';
    final expired = isWarrantyExpired(warrantyStatus);
    if (trimmed.isNotEmpty) {
      final parsed = DateTime.tryParse(trimmed);
      final base = parsed != null
          ? 'Until ${DateFormat('MMM yyyy').format(parsed.toLocal())}'
          : trimmed;
      return expired ? '$base (Expired)' : base;
    }
    return expired ? 'Expired' : '—';
  }

  static String formatHistoryDate(String? dateStr) {
    final trimmed = dateStr?.trim() ?? '';
    if (trimmed.isEmpty) return '';
    final parsed = DateTime.tryParse(trimmed);
    if (parsed != null) {
      final local = parsed.toLocal();
      if (local.year == DateTime.now().year) {
        return DateFormat('d MMM').format(local);
      }
      return DateFormat('d MMM yyyy').format(local);
    }
    return trimmed;
  }
}
