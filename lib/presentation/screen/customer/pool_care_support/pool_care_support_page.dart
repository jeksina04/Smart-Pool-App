import 'dart:io';
import 'package:ez_localization/ez_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get_it/get_it.dart';
import 'package:image_picker/image_picker.dart';

import '../../../../domain/interactor/interactor.dart';
import '../../../../domain/model/customer_model/support_chat_model.dart';
import '../../../../util/app_assets.dart';
import '../../../../util/app_colors.dart';
import '../../../../util/app_typography.dart';
import '../../login/bloc/login_state.dart';
import 'bloc/support_chat_bloc.dart';
import 'bloc/support_chat_event.dart';
import 'bloc/support_chat_state.dart';
import 'widgets/chat_bubble.dart';
import 'widgets/chat_input_field.dart';
import 'widgets/support_profile_section.dart';

class PoolCareSupportPage extends StatefulWidget {
  final VoidCallback onBack;

  const PoolCareSupportPage({super.key, required this.onBack});

  @override
  State<PoolCareSupportPage> createState() => _PoolCareSupportPageState();
}

class _PoolCareSupportPageState extends State<PoolCareSupportPage> {
  late SupportChatBloc _bloc;
  final ScrollController _scrollController = ScrollController();
  final TextEditingController _textController = TextEditingController();
  File? _selectedImage;

  @override
  void initState() {
    super.initState();
    _bloc = GetIt.I.get<SupportChatBloc>()
      ..add(FetchSupportMessagesEvent());
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _textController.dispose();
    _bloc.close();
    super.dispose();
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final source = await showModalBottomSheet<ImageSource>(
      context: context,
      backgroundColor: AppColors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20.r)),
      ),
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: EdgeInsets.symmetric(vertical: 12.h),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                contentPadding: EdgeInsets.symmetric(
                  horizontal: 16.w,
                  vertical: 4.h,
                ),
                leading: SvgPicture.asset(
                  AppAssets.icCamera,
                  width: 28.w,
                  height: 32.h,
                ),
                title: Text(
                  context.getString('take_photo'),
                  style: AppTypography.sectionHeader,
                ),
                onTap: () => Navigator.pop(
                  ctx,
                  ImageSource.camera,
                ),
              ),
              const Divider(
                height: 1,
                color: AppColors.dividerColor,
              ),
              ListTile(
                contentPadding: EdgeInsets.symmetric(
                  horizontal: 16.w,
                  vertical: 4.h,
                ),
                leading: SvgPicture.asset(
                  AppAssets.icPhotos,
                  width: 28.w,
                  height: 32.h,
                ),
                title: Text(
                  context.getString('choose_from_gallery'),
                  style: AppTypography.sectionHeader,
                ),
                onTap: () => Navigator.pop(
                  ctx,
                  ImageSource.gallery,
                ),
              ),
            ],
          ),
        ),
      ),
    );

    if (source == null) return;
    final picked = await picker.pickImage(source: source, imageQuality: 85);
    if (picked != null) {
      setState(() {
        _selectedImage = File(picked.path);
      });
    }
  }

  void _sendMessage() {
    final text = _textController.text.trim();
    if (text.isEmpty && _selectedImage == null) return;

    _bloc.add(SendSupportMessageEvent(
      body: text.isNotEmpty ? text : 'Photo attachment',
      imageFile: _selectedImage,
    ));

    _textController.clear();
    setState(() {
      _selectedImage = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider.value(
      value: _bloc,
      child: Scaffold(
        backgroundColor: AppColors.white,
        body: SafeArea(
          child: BlocConsumer<SupportChatBloc, SupportChatState>(
            listener: (context, state) {
              if (state is SupportChatLoadedState) {
                _scrollToBottom();
              } else if (state is SupportChatErrorState) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(state.message),
                    backgroundColor: AppColors.notificationRed,
                  ),
                );
              }
            },
            builder: (context, state) {
              List<SupportMessageItemModel> messages = [];
              String? status;
              bool isSending = false;

              if (state is SupportChatLoadedState) {
                messages = state.messages;
                status = state.status;
                isSending = state.isSending;
              }

              return Column(
                children: [
                  // Branding & Top Navigation Bar
                  Padding(
                    padding: EdgeInsets.fromLTRB(20.w, 16.h, 20.w, 0),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            Image.asset(AppAssets.spLogoOnboarding, width: 26.w),
                            8.horizontalSpace,
                            Image.asset(
                              AppAssets.woodmarkOnboarding,
                              width: 90.w,
                              fit: BoxFit.contain,
                            ),
                          ],
                        ),
                        GestureDetector(
                          onTap: widget.onBack,
                          child: CircleAvatar(
                            radius: 18,
                            backgroundColor: AppColors.primaryBlue,
                            child: SvgPicture.asset(
                              AppAssets.icNavProfile,
                              height: 18.w,
                              width: 18.w,
                              colorFilter: const ColorFilter.mode(
                                AppColors.white,
                                BlendMode.srcIn,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  8.verticalSpace,

                  Expanded(
                    child: state is LoadingState
                        ? const Center(
                      child: CircularProgressIndicator(color: AppColors.primaryBlue),
                    )
                        : ListView(
                      controller: _scrollController,
                      padding: EdgeInsets.symmetric(horizontal: 20.w),
                      children: [
                        SupportProfileSection(status: status),
                        16.verticalSpace,
                        ...messages.map((item) {
                          return Padding(
                            padding: EdgeInsets.only(bottom: 12.h),
                            child: ChatBubble(
                              message: item.body ?? '',
                              isUser: item.isHomeowner,
                              time: item.sentAt,
                              isAutomated: item.isAutomated,
                              attachmentUrl: item.attachmentUrl,
                            ),
                          );
                        }),
                        if (isSending) ...[
                          Padding(
                            padding: EdgeInsets.only(bottom: 12.h),
                            child: const Align(
                              alignment: Alignment.centerRight,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),

                  // Image attachment preview if picked
                  if (_selectedImage != null) ...[
                    Container(
                      padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 8.h),
                      alignment: Alignment.centerLeft,
                      child: Stack(
                        children: [
                          ClipRRect(
                            borderRadius: BorderRadius.circular(12.r),
                            child: Image.file(_selectedImage!, width: 70.w, height: 70.w, fit: BoxFit.cover),
                          ),
                          Positioned(
                            top: 2,
                            right: 2,
                            child: GestureDetector(
                              onTap: () => setState(() => _selectedImage = null),
                              child: CircleAvatar(
                                radius: 10,
                                backgroundColor: AppColors.darkNavy,
                                child: SvgPicture.asset(
                                  AppAssets.icClose,
                                  width: 10.w,
                                  colorFilter: const ColorFilter.mode(AppColors.white, BlendMode.srcIn),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],

                  // Input Bar
                  ChatInputField(
                    controller: _textController,
                    onSendTap: _sendMessage,
                    onPhotoTap: _pickImage,
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}
