import 'package:ez_localization/ez_localization.dart';
import 'package:flutter/material.dart';
import '../../../../../util/app_typography.dart';

class MessageOfficeDisclaimer extends StatelessWidget {
  final String companyName;
  final String technicianName;
  final String? messageNote;

  const MessageOfficeDisclaimer({
    super.key,
    required this.companyName,
    required this.technicianName,
    this.messageNote,
  });

  @override
  Widget build(BuildContext context) {
    final noteText = (messageNote != null && messageNote!.isNotEmpty)
        ? messageNote!
        : context.getString(
      'technician_message_disclaimer',
      {
        'company': companyName,
        'technician': technicianName,
      },
    );

    return Text(
      noteText,
      textAlign: TextAlign.center,
      style: AppTypography.dividerText,
    );
  }
}