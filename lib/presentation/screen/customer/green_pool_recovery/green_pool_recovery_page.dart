import 'dart:io';
import 'dart:math';
import 'package:ez_localization/ez_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get_it/get_it.dart';
import 'package:intl/intl.dart';

import '../../../../domain/model/customer_model/add_on_checkout_model.dart';
import '../../../../domain/model/customer_model/add_ons_model.dart';
import '../../../../util/app_assets.dart';
import '../../../../util/app_colors.dart';
import '../../../../util/app_typography.dart';
import '../../../service/toast.dart';
import '../../login/bloc/login_state.dart';
import 'bloc/green_pool_recovery_bloc.dart';
import 'bloc/green_pool_recovery_event.dart';
import 'bloc/green_pool_recovery_state.dart';
import 'widgets/quote_date_section.dart';
import 'widgets/quote_header_card.dart';
import 'widgets/quote_notes_section.dart';
import 'widgets/quote_notice_banner.dart';
import 'widgets/quote_photo_upload_section.dart';
import 'widgets/quote_submit_button.dart';

class GreenPoolRecoveryPage extends StatefulWidget {
  final String? addOnId;

  const GreenPoolRecoveryPage({
    super.key,
    this.addOnId,
  });

  @override
  State<GreenPoolRecoveryPage> createState() => _GreenPoolRecoveryPageState();
}

class _GreenPoolRecoveryPageState extends State<GreenPoolRecoveryPage> {
  late GreenPoolRecoveryBloc _bloc;
  final TextEditingController _notesController = TextEditingController();
  final List<File> _selectedPhotoFiles = [];
  final List<String> _uploadedStorageKeys = [];
  DateTime? _selectedDate;
  AddOnDetailData? _detailData;

  String _generateUuidV4() {
    final Random random = Random.secure();
    final List<int> values = List<int>.generate(16, (_) => random.nextInt(256));
    values[6] = (values[6] & 0x0f) | 0x40;
    values[8] = (values[8] & 0x3f) | 0x80;
    final StringBuffer buffer = StringBuffer();
    for (int i = 0; i < 16; i++) {
      if (i == 4 || i == 6 || i == 8 || i == 10) buffer.write('-');
      buffer.write(values[i].toRadixString(16).padLeft(2, '0'));
    }
    return buffer.toString();
  }

  @override
  void initState() {
    super.initState();
    _bloc = GetIt.I.get<GreenPoolRecoveryBloc>();
    _bloc.add(FetchQuotedAddOnDetailEvent(widget.addOnId ?? ''));
  }

  @override
  void dispose() {
    _notesController.dispose();
    _bloc.close();
    super.dispose();
  }

  void _selectDate(BuildContext context) async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: now.add(const Duration(days: 1)),
      firstDate: now,
      lastDate: now.add(const Duration(days: 90)),
    );
    if (picked != null) {
      setState(() {
        _selectedDate = picked;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider.value(
      value: _bloc,
      child: BlocConsumer<GreenPoolRecoveryBloc, GreenPoolRecoveryState>(
        listener: (context, state) {
          if (state is QuotedAddOnDetailLoadedState) {
            setState(() {
              _detailData = state.response.data;
            });
          } else if (state is PhotoUploadSuccessState) {
            setState(() {
              _uploadedStorageKeys.add(state.storageKey);
            });
            GetIt.I.get<ToastService>().successToast(context, context.getString('photo_uploaded_success'));
          } else if (state is QuotedAddOnOrderSuccessState) {
            final orderData = state.response.data;
            final toastMsg = orderData?.message ?? context.getString('quote_request_submitted');
            GetIt.I.get<ToastService>().successToast(context, toastMsg);
            Navigator.pop(context, true);
          } else if (state is GreenPoolRecoveryErrorState) {
            GetIt.I.get<ToastService>().errorToast(context, state.message);
          }
        },
        builder: (context, state) {
          final addOn = _detailData?.addOn;
          final photosRequired = addOn?.photosRequired ?? 2;
          final isSubmitting = state is LoadingState;
          final formattedDate = _selectedDate != null
              ? DateFormat('yyyy-MM-dd').format(_selectedDate!)
              : null;

          return Scaffold(
            backgroundColor: AppColors.dashboardBg,
            body: SafeArea(
              child: Column(
                children: [
                  Padding(
                    padding: EdgeInsets.fromLTRB(20.w, 16.h, 20.w, 0),
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        Align(
                          alignment: Alignment.centerLeft,
                          child: GestureDetector(
                            onTap: () => Navigator.pop(context),
                            child: Container(
                              width: 36.w,
                              height: 36.w,
                              decoration: const BoxDecoration(
                                color: AppColors.white,
                                shape: BoxShape.circle,
                              ),
                              padding: EdgeInsets.all(10.w),
                              child: SvgPicture.asset(AppAssets.icBack),
                            ),
                          ),
                        ),
                        Text(
                          context.getString('request_quote_title'),
                          style: AppTypography.sectionHeader)],
                    ),
                  ),
                  8.verticalSpace,
                  Expanded(
                    child: SingleChildScrollView(
                      padding: EdgeInsets.symmetric(horizontal: 20.w),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          QuoteHeaderCard(addOn: addOn),
                          16.verticalSpace,
                          QuotePhotoUploadSection(
                            photosRequired: photosRequired,
                            selectedPhotos: _selectedPhotoFiles,
                            isUploading: isSubmitting,
                            onPhotoPicked: (file) async {
                              setState(() {
                                _selectedPhotoFiles.add(file);
                              });
                              final bytes = await file.readAsBytes();
                              _bloc.add(UploadPhotoEvent(
                                bytes: bytes,
                                clientUuid: _generateUuidV4(),
                              ));
                            },
                            onRemovePhoto: (index) {
                              setState(() {
                                if (index < _selectedPhotoFiles.length) {
                                  _selectedPhotoFiles.removeAt(index);
                                }
                                if (index < _uploadedStorageKeys.length) {
                                  _uploadedStorageKeys.removeAt(index);
                                }
                              });
                            },
                          ),
                          16.verticalSpace,
                          QuoteNotesSection(controller: _notesController),
                          16.verticalSpace,
                          QuoteDateSection(
                            selectedDateStr: _selectedDate != null
                                ? DateFormat('EEE d MMM yyyy').format(_selectedDate!)
                                : null,
                            onTap: () => _selectDate(context),
                          ),
                          16.verticalSpace,
                          const QuoteNoticeBanner(),
                          16.verticalSpace,
                          QuoteSubmitButton(
                            isLoading: isSubmitting,
                            isDisabled: false,
                            onPressed: () {
                              final targetId = widget.addOnId ?? addOn?.id;
                              if (_uploadedStorageKeys.length < photosRequired) {
                                GetIt.I.get<ToastService>().errorToast(
                                  context,
                                  'Please upload at least $photosRequired required photos of your pool.',
                                );
                                return;
                              }
                              if (targetId != null && targetId.isNotEmpty) {
                                _bloc.add(SubmitQuotedAddOnRequestEvent(
                                  addOnId: targetId,
                                  photoKeys: _uploadedStorageKeys,
                                  notes: _notesController.text.trim(),
                                  preferredDate: formattedDate,
                                ));
                              } else {
                                GetIt.I.get<ToastService>().errorToast(
                                  context,
                                  'Loading service details, please try again.',
                                );
                              }
                            },
                          ),
                          8.verticalSpace,
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}