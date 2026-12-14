import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:http/http.dart' as http;
import 'package:get_it/get_it.dart';

import '../../../../../data/api/api_constants.dart';
import '../../../../../data/storage/storage.dart';
import '../../../../../util/app_colors.dart';
import '../../../../../util/app_typography.dart';

class TechnicianProfileHeaderCard extends StatelessWidget {
  final String name;
  final String role;
  final String experience;
  final String? avatarUrl;
  final String? initials;

  const TechnicianProfileHeaderCard({
    super.key,
    required this.name,
    required this.role,
    required this.experience,
    this.avatarUrl,
    this.initials,
  });

  String _getInitials(String fullName) {
    if (initials != null && initials!.isNotEmpty) {
      return initials!;
    }

    if (fullName.trim().isEmpty) return 'T';

    final parts = fullName.trim().split(RegExp(r'\s+'));

    if (parts.length >= 2) {
      return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    }

    return parts[0][0].toUpperCase();
  }

  String _getFullAvatarUrl(String? url) {
    if (url == null || url.isEmpty) return '';

    if (url.startsWith('http://') ||
        url.startsWith('https://')) {
      return url;
    }

    return '$baseUrl${url.startsWith('/') ? '' : '/'}$url';
  }

  @override
  Widget build(BuildContext context) {
    final token = GetIt.I.get<StorageService>().authToken;
    final fullAvatarUrl = _getFullAvatarUrl(avatarUrl);

    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(16.r),
        boxShadow: const [
          BoxShadow(
            color: AppColors.cardShadow,
            blurRadius: 8,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          /// Initials Avatar Circle
          Container(
            width: 88.w,
            height: 88.w,
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  AppColors.chlorineChartColor,
                  AppColors.infoBannerText
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              shape: BoxShape.circle,
            ),
            alignment: Alignment.center,
            child: fullAvatarUrl.isNotEmpty
                ? ClipOval(
              child: Image.network(
                fullAvatarUrl,
                width: 88.w,
                height: 88.w,
                fit: BoxFit.cover,
                headers: token.isNotEmpty
                    ? {'Authorization': 'Bearer $token',}
                    : null,
                errorBuilder: (
                    context,
                    error,
                    stackTrace,
                    ) {debugPrint('Technician avatar error: $error',);
                  return _buildInitials();
                },
              ),
            )
                : _buildInitials(),
          ),

          8.verticalSpace,

          /// Technician Name
          Text(
            name,
            style: AppTypography.technicianName,
          ),

          /// Role & Experience Lines
          if (role.isNotEmpty) ...[
            4.verticalSpace,
            Text(
              role,
              textAlign: TextAlign.center,
              style: AppTypography.infoLabel,
            ),
          ],

          if (experience.isNotEmpty) ...[
            2.verticalSpace,
            Text(
              experience,
              textAlign: TextAlign.center,
              style: AppTypography.infoLabel,
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildInitials() {
    return Center(
      child: Text(
        _getInitials(name),
        style: AppTypography.technicianInitials,
      ),
    );
  }
}