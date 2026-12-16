import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_skeleton/data/api/api_caller.dart';
import 'package:flutter_skeleton/data/api/api_service.dart';
import 'package:flutter_skeleton/data/storage/storage.dart';
import 'package:flutter_skeleton/domain/interactor/interactor.dart';
import 'package:flutter_skeleton/domain/interactor/technician_profile_interactor.dart';
import 'package:flutter_skeleton/domain/model/technician_equipment_detail_model.dart';
import 'package:flutter_skeleton/domain/model/technician_profile_model.dart';
import 'package:flutter_skeleton/domain/repo/technician_routes_repo.dart';
import 'package:flutter_skeleton/presentation/custom/full_screen_loader.dart';
import 'package:flutter_skeleton/presentation/screen/technician/dashboard/data_source/technician_routes_data_source_impl.dart';
import 'package:flutter_skeleton/presentation/service/navigation.dart';
import 'package:flutter_skeleton/util/app_colors.dart';
import 'package:flutter_skeleton/util/app_typography.dart';
import 'package:get_it/get_it.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';

import 'widgets/tech_profile_header_bar.dart';

/// Screen: "My profile" for technician
class TechnicianProfileScreen extends StatefulWidget {
  final TechnicianProfileData? profile;
  final String technicianName;
  final String roleWithId;
  final String employmentSince;
  final String rating;
  final String totalRatings;
  final String vehicleName;
  final String vehiclePlate;
  final String payType;
  final String skillsCertifications;
  final String workersCompClass;

  const TechnicianProfileScreen({
    super.key,
    this.profile,
    this.technicianName = 'Technician',
    this.roleWithId = '',
    this.employmentSince = '',
    this.rating = '—',
    this.totalRatings = '0 ratings',
    this.vehicleName = 'No vehicle assigned',
    this.vehiclePlate = 'Assigned by the office',
    this.payType = '—',
    this.skillsCertifications = '—',
    this.workersCompClass = '—',
  });

  @override
  State<TechnicianProfileScreen> createState() =>
      _TechnicianProfileScreenState();
}

class _TechnicianProfileScreenState extends State<TechnicianProfileScreen> {
  TechnicianProfileData? _profile;
  bool _isLoading = false;
  bool _isUploadingPhoto = false;
  String? _errorMessage;
  late String _technicianName;
  File? _profileImageFile;
  final ImagePicker _imagePicker = ImagePicker();
  String? _pendingAvatarClientUuid;
  String? _pendingUploadUrlIdemKey;
  String? _pendingSavePhotoIdemKey;
  String? _pendingStorageKey;
  bool _pendingPutDone = false;

  @override
  void initState() {
    super.initState();
    _profile = widget.profile ??
        (GetIt.I.isRegistered<StorageService>()
            ? GetIt.I.get<StorageService>().technicianProfile?.data
            : null);
    _technicianName = (_profile?.displayName.isNotEmpty ?? false)
        ? _profile!.displayName
        : widget.technicianName;
    _fetchProfile();
  }

  Future<void> _fetchProfile({bool showFullLoader = true}) async {
    if (_profile == null && showFullLoader) {
      setState(() {
        _isLoading = true;
        _errorMessage = null;
      });
    }
    try {
      final res = GetIt.I.isRegistered<GetTechnicianProfile>()
          ? await GetIt.I.get<GetTechnicianProfile>().invoke()
          : await TechnicianRoutesRepo(TechnicianRoutesDataSourceImpl())
              .getProfile();
      if (!mounted) return;
      if (res.data != null) {
        if (GetIt.I.isRegistered<StorageService>()) {
          GetIt.I.get<StorageService>().technicianProfile = res;
        }
        setState(() {
          _profile = res.data;
          if (res.data!.displayName.isNotEmpty) {
            _technicianName = res.data!.displayName;
          }
          _isLoading = false;
          _errorMessage = null;
        });
      } else {
        setState(() {
          _isLoading = false;
          if (_profile == null) {
            _errorMessage = res.message?.trim().isNotEmpty == true
                ? res.message!.trim()
                : 'Unable to load profile.';
          }
        });
      }
    } catch (e) {
      if (!mounted) return;
      String msg = 'Unable to load profile.';
      if (e is ApiException) {
        msg = e.message;
      } else if (e is HttpException) {
        msg = e.message;
      } else if (e is SocketException) {
        msg = 'Internet not connected';
      }
      setState(() {
        _isLoading = false;
        if (_profile == null) {
          _errorMessage = msg;
        }
      });
    }
  }

  Future<void> _navigateToEditProfile() async {
    final result = await Navigator.of(context).pushNamed(
      Routes.technicianEditProfile,
      arguments: {
        'name': _technicianName,
        'mobile': _profile?.contact?.phone ?? '',
        'email': _profile?.contact?.email ?? '',
      },
    );

    if (result is String && result.isNotEmpty && mounted) {
      setState(() {
        if (GetIt.I.isRegistered<StorageService>()) {
          _profile =
              GetIt.I.get<StorageService>().technicianProfile?.data ?? _profile;
        }
        _technicianName = result;
      });
    }
  }

  String _getInitials(String name) {
    final explicit = _profile?.initials?.trim() ?? '';
    if (explicit.isNotEmpty) return explicit;
    final derived = TechnicianProfileData.initialsFromName(name);
    return derived.isNotEmpty ? derived : 'T';
  }

  String _formattedMemberSince() {
    final raw = _profile?.memberSince?.trim();
    if (raw != null && raw.isNotEmpty) {
      try {
        final parsed = DateTime.parse(raw).toLocal();
        return 'since ${DateFormat('MMM yyyy').format(parsed)}';
      } catch (_) {}
    }
    return widget.employmentSince;
  }

  String _formattedHeaderSubtitle() {
    final p = _profile;
    if (p == null) {
      return [widget.roleWithId, widget.employmentSince]
          .where((s) => s.trim().isNotEmpty)
          .join(' · ');
    }
    final since = _formattedMemberSince();
    final badgeText = p.formattedBadgeId;
    final parts = <String>[
      if (p.role?.label?.trim().isNotEmpty ?? false) p.role!.label!.trim(),
      if (badgeText != null) badgeText,
      if (p.companyName?.trim().isNotEmpty ?? false) p.companyName!.trim(),
      if (since.trim().isNotEmpty) since.trim(),
    ];
    return parts.join(' · ');
  }

  String _formatSkills() {
    final skills = _profile?.employment?.skills ?? const [];
    if (_profile == null) return widget.skillsCertifications;
    if (skills.isEmpty) return 'None listed';
    return skills.map((raw) {
      final words = raw
          .replaceAll('_', ' ')
          .trim()
          .split(RegExp(r'\s+'))
          .where((w) => w.isNotEmpty)
          .toList();
      if (words.isEmpty) return raw;
      final joined = words.join(' ');
      return joined[0].toUpperCase() + joined.substring(1);
    }).join(' · ');
  }

  void _showPhotoSourceBottomSheet() {
    if (_isUploadingPhoto) return;
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        return Container(
          decoration: BoxDecoration(
            color: AppColors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(24.r)),
          ),
          padding: EdgeInsets.fromLTRB(
            20.w,
            16.h,
            20.w,
            24.h + MediaQuery.paddingOf(ctx).bottom,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 40.w,
                height: 4.h,
                decoration: BoxDecoration(
                  color: const Color(0xFFE2E8F0),
                  borderRadius: BorderRadius.circular(2.r),
                ),
              ),
              18.verticalSpace,
              Text(
                'Change Profile Photo',
                style: TextStyle(
                  fontFamily: AppTypography.poppinsFont,
                  fontSize: 16.sp,
                  fontWeight: FontWeight.w700,
                  color: AppColors.darkNavy,
                ),
              ),
              20.verticalSpace,
              ListTile(
                leading: Container(
                  width: 44.w,
                  height: 44.w,
                  decoration: BoxDecoration(
                    color: const Color(0xFFE9F1FE),
                    borderRadius: BorderRadius.circular(12.r),
                  ),
                  child: Icon(
                    Icons.camera_alt_outlined,
                    color: AppColors.primaryBlue,
                    size: 22.w,
                  ),
                ),
                title: Text(
                  'Camera',
                  style: TextStyle(
                    fontFamily: AppTypography.poppinsFont,
                    fontSize: 15.sp,
                    fontWeight: FontWeight.w600,
                    color: AppColors.darkNavy,
                  ),
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14.r),
                ),
                onTap: () {
                  Navigator.pop(ctx);
                  _pickPhoto(ImageSource.camera);
                },
              ),
              8.verticalSpace,
              ListTile(
                leading: Container(
                  width: 44.w,
                  height: 44.w,
                  decoration: BoxDecoration(
                    color: const Color(0xFFE9F1FE),
                    borderRadius: BorderRadius.circular(12.r),
                  ),
                  child: Icon(
                    Icons.photo_library_outlined,
                    color: AppColors.primaryBlue,
                    size: 22.w,
                  ),
                ),
                title: Text(
                  'Gallery',
                  style: TextStyle(
                    fontFamily: AppTypography.poppinsFont,
                    fontSize: 15.sp,
                    fontWeight: FontWeight.w600,
                    color: AppColors.darkNavy,
                  ),
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14.r),
                ),
                onTap: () {
                  Navigator.pop(ctx);
                  _pickPhoto(ImageSource.gallery);
                },
              ),
            ],
          ),
        );
      },
    );
  }

  String _inferMimeType(String path) {
    final lower = path.trim().toLowerCase();
    if (lower.endsWith('.png')) return 'image/png';
    if (lower.endsWith('.webp')) return 'image/webp';
    if (lower.endsWith('.heic')) return 'image/heic';
    return 'image/jpeg';
  }

  Future<TechnicianUploadUrlResModel> _callGetUploadUrl({
    required String mimeType,
    required String clientUuid,
    required String idempotencyKey,
  }) {
    if (GetIt.I.isRegistered<Interactor>()) {
      return GetIt.I.get<Interactor>().getTechnicianUploadUrl(
            purpose: 'avatar',
            mimeType: mimeType,
            clientUuid: clientUuid,
            idempotencyKey: idempotencyKey,
          );
    }
    return TechnicianRoutesRepo(TechnicianRoutesDataSourceImpl())
        .getTechnicianUploadUrl(
      purpose: 'avatar',
      mimeType: mimeType,
      clientUuid: clientUuid,
      idempotencyKey: idempotencyKey,
    );
  }

  Future<void> _callUploadSignedBytes({
    required String uploadUrl,
    required List<int> bytes,
    required Map<String, String> headers,
  }) {
    if (GetIt.I.isRegistered<Interactor>()) {
      return GetIt.I.get<Interactor>().uploadFileToSignedUrl(
            uploadUrl: uploadUrl,
            bytes: bytes,
            headers: headers,
          );
    }
    return TechnicianRoutesRepo(TechnicianRoutesDataSourceImpl())
        .uploadFileToSignedUrl(
      uploadUrl: uploadUrl,
      bytes: bytes,
      headers: headers,
    );
  }

  Future<TechnicianProfilePhotoResModel> _callSaveProfilePhoto({
    required String storageKey,
    required String idempotencyKey,
  }) {
    if (GetIt.I.isRegistered<SaveTechnicianProfilePhoto>()) {
      return GetIt.I.get<SaveTechnicianProfilePhoto>()(
        storageKey: storageKey,
        idempotencyKey: idempotencyKey,
      );
    }
    return TechnicianRoutesRepo(TechnicianRoutesDataSourceImpl())
        .saveProfilePhoto(
      storageKey: storageKey,
      idempotencyKey: idempotencyKey,
    );
  }

  Future<void> _pickPhoto(ImageSource source) async {
    try {
      final XFile? photo = await _imagePicker.pickImage(
        source: source,
        imageQuality: 85,
        maxWidth: 1080,
        maxHeight: 1080,
      );

      if (photo == null || !mounted) return;
      setState(() {
        _profileImageFile = File(photo.path);
        _pendingAvatarClientUuid = ApiService.generateUuidV4();
        _pendingUploadUrlIdemKey = ApiService.generateUuidV4();
        _pendingSavePhotoIdemKey = ApiService.generateUuidV4();
        _pendingStorageKey = null;
        _pendingPutDone = false;
      });
      await _uploadSelectedProfilePhoto();
    } catch (e) {
      debugPrint('Error picking photo: $e');
    }
  }

  Future<void> _uploadSelectedProfilePhoto() async {
    final file = _profileImageFile;
    if (file == null || _isUploadingPhoto) return;

    setState(() => _isUploadingPhoto = true);

    try {
      final bytes = await file.readAsBytes();
      final mimeType = _inferMimeType(file.path);

      String storageKey = _pendingStorageKey ?? '';
      if (storageKey.isEmpty || !_pendingPutDone) {
        _pendingAvatarClientUuid ??= ApiService.generateUuidV4();
        _pendingUploadUrlIdemKey ??= ApiService.generateUuidV4();

        // Step 1: POST /api/mob/technician/uploads (purpose: avatar)
        final uploadRes = await _callGetUploadUrl(
          mimeType: mimeType,
          clientUuid: _pendingAvatarClientUuid!,
          idempotencyKey: _pendingUploadUrlIdemKey!,
        );
        final uploadData = uploadRes.data;
        final uploadUrl = uploadData?.uploadUrl?.trim() ?? '';
        storageKey = uploadData?.storageKey?.trim() ?? '';
        final maxBytes = uploadData?.maxBytes;
        if (uploadUrl.isEmpty || storageKey.isEmpty) {
          throw const ApiException('Unable to prepare photo upload.');
        }
        if (maxBytes != null && bytes.length > maxBytes) {
          throw const ApiException('Photo exceeds maximum allowed size.');
        }
        _pendingStorageKey = storageKey;

        // Step 2: PUT bytes to signed uploadUrl (no Authorization header)
        final headers = Map<String, String>.from(uploadData?.headers ?? {});
        headers.putIfAbsent('Content-Type', () => mimeType);
        await _callUploadSignedBytes(
          uploadUrl: uploadUrl,
          bytes: bytes,
          headers: headers,
        );
        _pendingPutDone = true;
      }

      // Step 3: POST /api/mob/technician/profile/photo
      _pendingSavePhotoIdemKey ??= ApiService.generateUuidV4();
      final saveRes = await _callSaveProfilePhoto(
        storageKey: storageKey,
        idempotencyKey: _pendingSavePhotoIdemKey!,
      );
      if (!mounted) return;

      final savedAvatarUrl = saveRes.avatarUrl?.trim();
      if (savedAvatarUrl != null && savedAvatarUrl.isNotEmpty) {
        PaintingBinding.instance.imageCache.clear();
        PaintingBinding.instance.imageCache.clearLiveImages();
      }
      setState(() {
        if (savedAvatarUrl != null && savedAvatarUrl.isNotEmpty) {
          _profile = (_profile ?? TechnicianProfileData())
              .copyWith(avatarUrl: savedAvatarUrl);
        }
        _pendingAvatarClientUuid = null;
        _pendingUploadUrlIdemKey = null;
        _pendingSavePhotoIdemKey = null;
        _pendingStorageKey = null;
        _pendingPutDone = false;
        _isUploadingPhoto = false;
      });

      if (savedAvatarUrl != null &&
          savedAvatarUrl.isNotEmpty &&
          GetIt.I.isRegistered<StorageService>()) {
        GetIt.I.get<StorageService>().updateSavedAvatarUrl(savedAvatarUrl);
      }

      _fetchProfile(showFullLoader: false);

      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(
            behavior: SnackBarBehavior.floating,
            backgroundColor: Color(0xFF1E2837),
            content: Text('Profile photo updated.'),
            duration: Duration(seconds: 2),
          ),
        );
    } catch (e, st) {
      debugPrint('Profile photo upload failed: $e\n$st');
      if (!mounted) return;
      // Keep _pending* keys so retry resumes cleanly without duplicates.
      setState(() => _isUploadingPhoto = false);
      String msg = 'Could not update profile photo.';
      if (e is ApiException) {
        msg = e.message;
      } else if (e is HttpException) {
        msg = e.message;
      } else if (e is SocketException) {
        msg = 'Internet not connected';
      }
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            behavior: SnackBarBehavior.floating,
            backgroundColor: const Color(0xFFC5221F),
            content: Text(msg),
            action: SnackBarAction(
              label: 'Retry',
              textColor: AppColors.white,
              onPressed: _uploadSelectedProfilePhoto,
            ),
            duration: const Duration(seconds: 4),
          ),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7FAFC),
      body: SafeArea(
        child: Column(
          children: [
            /// Header bar with back button, centered title, and edit button
            TechProfileHeaderBar(
              title: 'My profile',
              onBack: () => Navigator.of(context).maybePop(),
              onEdit: _navigateToEditProfile,
            ),

            /// Body content
            Expanded(
              child: (_isLoading && _profile == null)
                  ? const FullScreenLoader()
                  : (_profile == null && _errorMessage != null)
                      ? _buildErrorState(_errorMessage!)
                      : RefreshIndicator(
                          onRefresh: () =>
                              _fetchProfile(showFullLoader: false),
                          child: SingleChildScrollView(
                            physics: const AlwaysScrollableScrollPhysics(
                              parent: BouncingScrollPhysics(),
                            ),
                            padding: EdgeInsets.symmetric(
                              horizontal: 20.w,
                              vertical: 8.h,
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                /// 1. Top Avatar & Details Card
                                _buildTopProfileCard(),
                                24.verticalSpace,

                                /// 2. "How customers rate you" Section
                                _buildSectionTitle('How customers rate you'),
                                12.verticalSpace,
                                _buildRatingsCard(),
                                12.verticalSpace,

                                /// Customer review cards
                                _buildCustomerReviewsCard(),
                                24.verticalSpace,

                                /// 3. "My vehicle" Section
                                _buildSectionTitle('My vehicle'),
                                12.verticalSpace,
                                _buildVehicleCard(),
                                24.verticalSpace,

                                /// 4. "Employment" Section
                                _buildSectionTitle('Employment'),
                                12.verticalSpace,
                                _buildEmploymentCard(),
                                12.verticalSpace,

                                /// Bottom info note
                                _buildEmploymentInfoBanner(),
                                24.verticalSpace,
                              ],
                            ),
                          ),
                        ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildErrorState(String message) {
    return Center(
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 24.w),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              message,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: AppTypography.poppinsFont,
                fontSize: 14.sp,
                color: const Color(0xFF64748B),
              ),
            ),
            16.verticalSpace,
            ElevatedButton(
              onPressed: () => _fetchProfile(showFullLoader: true),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primaryBlue,
                foregroundColor: AppColors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(24.r),
                ),
              ),
              child: const Text('Retry'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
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

  Widget _buildInitialsText() {
    return Text(
      _getInitials(_technicianName),
      style: TextStyle(
        fontFamily: AppTypography.poppinsFont,
        fontSize: 26.sp,
        fontWeight: FontWeight.w700,
        color: AppColors.white,
      ),
    );
  }

  Widget _buildProfileAvatarContent() {
    if (_profileImageFile != null) {
      return Image.file(
        _profileImageFile!,
        width: 76.w,
        height: 76.w,
        fit: BoxFit.cover,
      );
    }
    final avatarUrl = _profile?.resolvedAvatarUrl;
    if (avatarUrl != null && avatarUrl.isNotEmpty) {
      String token = '';
      if (GetIt.I.isRegistered<StorageService>()) {
        token = GetIt.I.get<StorageService>().authToken;
      }
      return Stack(
        fit: StackFit.expand,
        children: [
          Center(child: _buildInitialsText()),
          Image.network(
            avatarUrl,
            width: 76.w,
            height: 76.w,
            fit: BoxFit.cover,
            headers:
                token.isNotEmpty ? {'Authorization': 'Bearer $token'} : null,
            errorBuilder: (_, __, ___) => const SizedBox.shrink(),
          ),
        ],
      );
    }
    return _buildInitialsText();
  }

  /// 1. Top Avatar, Name, ID & Change photo button
  Widget _buildTopProfileCard() {
    final subtitle = _formattedHeaderSubtitle();
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 24.h),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(20.r),
        boxShadow: const [
          BoxShadow(
            color: Color(0x08102A50),
            blurRadius: 10,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          /// Avatar Circle
          GestureDetector(
            onTap: _isUploadingPhoto ? null : _showPhotoSourceBottomSheet,
            child: Container(
              width: 76.w,
              height: 76.w,
              decoration: const BoxDecoration(
                color: AppColors.primaryBlue,
                shape: BoxShape.circle,
              ),
              clipBehavior: Clip.antiAlias,
              alignment: Alignment.center,
              child: Stack(
                fit: StackFit.expand,
                alignment: Alignment.center,
                children: [
                  Center(child: _buildProfileAvatarContent()),
                  if (_isUploadingPhoto)
                    Container(
                      color: Colors.black.withValues(alpha: 0.35),
                      child: Center(
                        child: SizedBox(
                          width: 24.w,
                          height: 24.w,
                          child: const CircularProgressIndicator(
                            strokeWidth: 2.5,
                            color: AppColors.white,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
          14.verticalSpace,

          /// Name
          Text(
            _technicianName,
            style: TextStyle(
              fontFamily: AppTypography.poppinsFont,
              fontSize: 20.sp,
              fontWeight: FontWeight.w800,
              color: AppColors.darkNavy,
            ),
          ),
          if (subtitle.isNotEmpty) ...[
            4.verticalSpace,

            /// Role & Since Info
            Text(
              subtitle,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: AppTypography.poppinsFont,
                fontSize: 12.sp,
                fontWeight: FontWeight.w400,
                color: AppColors.textGrey,
              ),
            ),
          ],
          16.verticalSpace,

          /// Change photo pill button
          Container(
            decoration: BoxDecoration(
              color: AppColors.white,
              borderRadius: BorderRadius.circular(20.r),
              border: Border.all(color: const Color(0xFFE5E9F0)),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x06102A50),
                  blurRadius: 6,
                  offset: Offset(0, 2),
                ),
              ],
            ),
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: _isUploadingPhoto ? null : _showPhotoSourceBottomSheet,
                borderRadius: BorderRadius.circular(20.r),
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (_isUploadingPhoto)
                        SizedBox(
                          width: 15.w,
                          height: 15.w,
                          child: const CircularProgressIndicator(
                            strokeWidth: 2,
                            color: AppColors.darkNavy,
                          ),
                        )
                      else
                        Icon(
                          Icons.camera_alt_outlined,
                          size: 16.w,
                          color: AppColors.darkNavy,
                        ),
                      8.horizontalSpace,
                      Text(
                        _isUploadingPhoto ? 'Uploading...' : 'Change photo',
                        style: TextStyle(
                          fontFamily: AppTypography.poppinsFont,
                          fontSize: 13.sp,
                          fontWeight: FontWeight.w700,
                          color: AppColors.darkNavy,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// 2. Ratings Score Card
  Widget _buildRatingsCard() {
    final avgRating = _profile?.rating?.average;
    final ratingCount =
        _profile?.rating?.count ?? _profile?.reviews.length ?? 0;
    final ratingText =
        avgRating != null ? avgRating.toStringAsFixed(1) : widget.rating;
    final countText = avgRating != null || _profile != null
        ? (ratingCount == 1 ? '1 rating' : '$ratingCount ratings')
        : widget.totalRatings;
    final filledStars = avgRating != null ? avgRating.round().clamp(0, 5) : 0;

    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(18.w),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(20.r),
        boxShadow: const [
          BoxShadow(
            color: Color(0x08102A50),
            blurRadius: 10,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (avgRating != null)
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Text(
                  ratingText,
                  style: TextStyle(
                    fontFamily: AppTypography.poppinsFont,
                    fontSize: 28.sp,
                    fontWeight: FontWeight.w800,
                    color: AppColors.darkNavy,
                  ),
                ),
                10.horizontalSpace,
                Row(
                  children: List.generate(
                    5,
                    (index) => Padding(
                      padding: EdgeInsets.only(right: 3.w),
                      child: Icon(
                        index < filledStars
                            ? Icons.star_rounded
                            : Icons.star_border_rounded,
                        size: 18.w,
                        color: index < filledStars
                            ? const Color(0xFFE59819)
                            : const Color(0xFFCBD5E1),
                      ),
                    ),
                  ),
                ),
                const Spacer(),
                Text(
                  countText,
                  style: TextStyle(
                    fontFamily: AppTypography.poppinsFont,
                    fontSize: 12.sp,
                    fontWeight: FontWeight.w400,
                    color: AppColors.textGrey,
                  ),
                ),
              ],
            )
          else
            Text(
              'No ratings yet',
              style: TextStyle(
                fontFamily: AppTypography.poppinsFont,
                fontSize: 15.sp,
                fontWeight: FontWeight.w700,
                color: AppColors.darkNavy,
              ),
            ),
          12.verticalSpace,
          RichText(
            text: TextSpan(
              style: TextStyle(
                fontFamily: AppTypography.poppinsFont,
                fontSize: 12.sp,
                color: AppColors.textGrey,
                height: 1.4,
              ),
              children: const [
                TextSpan(
                  text:
                      'Your average across the last 90 days. The office sees this beside route difficulty and on-time rate ',
                ),
                TextSpan(
                  text: '— never on its own.',
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    color: AppColors.darkNavy,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// Reviews card container with divider
  Widget _buildCustomerReviewsCard() {
    final reviews = _profile?.reviews ?? const [];
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(20.r),
        boxShadow: const [
          BoxShadow(
            color: Color(0x08102A50),
            blurRadius: 10,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: reviews.isEmpty
          ? Padding(
              padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
              child: Text(
                'No customer reviews yet.',
                style: TextStyle(
                  fontFamily: AppTypography.poppinsFont,
                  fontSize: 13.sp,
                  fontWeight: FontWeight.w400,
                  color: AppColors.textGrey,
                ),
              ),
            )
          : Column(
              children: [
                for (int i = 0; i < reviews.length; i++) ...[
                  _buildReviewRow(
                    quote: '“${reviews[i].quote}”',
                    authorDate: [
                      if (reviews[i].author?.trim().isNotEmpty ?? false)
                        reviews[i].author!.trim(),
                      if (reviews[i].date?.trim().isNotEmpty ?? false)
                        reviews[i].date!.trim(),
                    ].join(' · '),
                  ),
                  if (i < reviews.length - 1)
                    const Divider(
                      height: 1,
                      thickness: 1,
                      color: Color(0xFFF0F3F6),
                    ),
                ],
              ],
            ),
    );
  }

  Widget _buildReviewRow({
    required String quote,
    required String authorDate,
  }) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 14.h),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          /// Star in soft blue container
          Container(
            width: 38.w,
            height: 38.w,
            decoration: BoxDecoration(
              color: const Color(0xFFE9F1FE),
              borderRadius: BorderRadius.circular(12.r),
            ),
            child: Icon(
              Icons.star_outline_rounded,
              size: 20.w,
              color: AppColors.primaryBlue,
            ),
          ),
          14.horizontalSpace,

          /// Quote & Author
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  quote,
                  style: TextStyle(
                    fontFamily: AppTypography.poppinsFont,
                    fontSize: 13.sp,
                    fontWeight: FontWeight.w700,
                    color: AppColors.darkNavy,
                  ),
                ),
                if (authorDate.trim().isNotEmpty) ...[
                  3.verticalSpace,
                  Text(
                    authorDate,
                    style: TextStyle(
                      fontFamily: AppTypography.poppinsFont,
                      fontSize: 11.sp,
                      fontWeight: FontWeight.w400,
                      color: AppColors.textGrey,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// 3. Vehicle Card
  Widget _buildVehicleCard() {
    final v = _profile?.vehicle;
    final title = (v?.displayTitle.isNotEmpty ?? false)
        ? v!.displayTitle
        : widget.vehicleName;
    final subtitle = v != null ? v.displaySubtitle : widget.vehiclePlate;

    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(18.w),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(20.r),
        boxShadow: const [
          BoxShadow(
            color: Color(0x08102A50),
            blurRadius: 10,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              /// Vehicle icon container
              Container(
                width: 38.w,
                height: 38.w,
                decoration: BoxDecoration(
                  color: const Color(0xFFE9F1FE),
                  borderRadius: BorderRadius.circular(12.r),
                ),
                child: Icon(
                  Icons.alt_route_rounded,
                  size: 20.w,
                  color: AppColors.primaryBlue,
                ),
              ),
              14.horizontalSpace,

              /// Vehicle title & plate
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: TextStyle(
                        fontFamily: AppTypography.poppinsFont,
                        fontSize: 14.sp,
                        fontWeight: FontWeight.w700,
                        color: AppColors.darkNavy,
                      ),
                    ),
                    3.verticalSpace,
                    Text(
                      subtitle,
                      style: TextStyle(
                        fontFamily: AppTypography.poppinsFont,
                        fontSize: 11.sp,
                        fontWeight: FontWeight.w400,
                        color: AppColors.textGrey,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          12.verticalSpace,
          Text(
            'Customers are told which vehicle to expect. If you are in a different van today, tell dispatch — they change it here, not you.',
            style: TextStyle(
              fontFamily: AppTypography.poppinsFont,
              fontSize: 12.sp,
              fontWeight: FontWeight.w400,
              color: AppColors.textGrey,
              height: 1.35,
            ),
          ),
        ],
      ),
    );
  }

  /// 4. Employment Card
  Widget _buildEmploymentCard() {
    final emp = _profile?.employment;
    final payType = (emp?.payType?.trim().isNotEmpty ?? false)
        ? emp!.payType!.trim()
        : widget.payType;
    final workersComp = (emp?.workersCompClass?.trim().isNotEmpty ?? false)
        ? emp!.workersCompClass!.trim()
        : widget.workersCompClass;

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(20.r),
        boxShadow: const [
          BoxShadow(
            color: Color(0x08102A50),
            blurRadius: 10,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          _buildEmploymentRow(
            label: 'Pay type',
            value: payType,
          ),
          const Divider(
            height: 1,
            thickness: 1,
            color: Color(0xFFF0F3F6),
          ),
          _buildEmploymentRow(
            label: 'Skills & certifications',
            value: _formatSkills(),
          ),
          const Divider(
            height: 1,
            thickness: 1,
            color: Color(0xFFF0F3F6),
          ),
          _buildEmploymentRow(
            label: "Workers' comp class",
            value: workersComp,
          ),
        ],
      ),
    );
  }

  Widget _buildEmploymentRow({required String label, required String value}) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(
            flex: 5,
            child: Text(
              label,
              style: TextStyle(
                fontFamily: AppTypography.poppinsFont,
                fontSize: 14.sp,
                fontWeight: FontWeight.w700,
                color: AppColors.darkNavy,
              ),
            ),
          ),
          12.horizontalSpace,
          Expanded(
            flex: 5,
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: TextStyle(
                fontFamily: AppTypography.poppinsFont,
                fontSize: 13.sp,
                fontWeight: FontWeight.w500,
                color: AppColors.textGrey,
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// 5. Employment Information banner
  Widget _buildEmploymentInfoBanner() {
    final noteText = (_profile?.employment?.note?.trim().isNotEmpty ?? false)
        ? _profile!.employment!.note!.trim()
        : 'Employment details are maintained by the office and are read-only here. Ask the office to change anything on this list.';

    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 12.h),
      decoration: BoxDecoration(
        color: const Color(0xFFEFF4FE),
        borderRadius: BorderRadius.circular(12.r),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: EdgeInsets.only(top: 2.h),
            child: Icon(
              Icons.lock_outline_rounded,
              size: 14.w,
              color: AppColors.primaryBlue,
            ),
          ),
          8.horizontalSpace,
          Expanded(
            child: Text(
              noteText,
              style: TextStyle(
                fontFamily: AppTypography.poppinsFont,
                fontSize: 12.sp,
                fontWeight: FontWeight.w600,
                color: AppColors.primaryBlue,
                height: 1.35,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
