import 'package:ez_localization/ez_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get_it/get_it.dart';

import '../../../../domain/interactor/interactor.dart';
import '../../../../domain/model/customer_model/customer_notification_model.dart';
import '../../../../util/app_assets.dart';
import '../../../../util/app_colors.dart';
import '../../../../util/app_typography.dart';
import '../../../service/navigation.dart';
import '../../login/bloc/login_state.dart';
import './widgets/unread_banner.dart';
import 'bloc/notification_bloc.dart';
import 'bloc/notification_event.dart';
import 'bloc/notification_state.dart';
import 'widgets/notification_section.dart';
import 'package:flutter_svg/svg.dart';

class NotificationsPage extends StatefulWidget {
  final VoidCallback? onBack;
  final VoidCallback? onSupportTap;

  const NotificationsPage({
    super.key,
    this.onBack,
    this.onSupportTap
  });

  @override
  State<NotificationsPage> createState() => _NotificationsPageState();
}

class _NotificationsPageState extends State<NotificationsPage> {
  late NotificationBloc _notificationBloc;

  @override
  void initState() {
    super.initState();
    _notificationBloc = GetIt.I.get<NotificationBloc>()
      ..add(const FetchNotificationsEvent(limit: 50));
  }

  @override
  void dispose() {
    _notificationBloc.close();
    super.dispose();
  }

  Future<void>? _handleTargetNavigation(NotificationTargetModel? target) {
    if (target == null || target.screen == null) return null;

    switch (target.screen) {
      case 'CA7':
        Navigator.pushNamed(context, Routes.poolHealth);
        break;

      case 'CA13':
        Navigator.pushNamed(context, Routes.visitDetail, arguments: {'id': target.id});
        break;

      case 'CA12':
        Navigator.pushNamed(context, Routes.history, arguments: {'id': target.id});
        break;

      case 'CA38':
        Navigator.pushNamed(
          context,
          Routes.approveQuote,
          arguments: {
            'id': target.id,
            'tabIndex': 0,
          },
        );
        break;

      case 'CA18':
        break;

      case 'CA35':
        Navigator.pushNamed(context, Routes.servicePaused);
        break;

      case 'CA6':
        Navigator.pushNamed(context, Routes.dashboard);
        break;

      case 'CA30':
        Navigator.pushNamed(context, Routes.scheduledVisits);
        break;

      case 'CA16':
        Navigator.pushNamedAndRemoveUntil(
          context,
          Routes.dashboard,
              (route) => false,
          arguments: {
            'index': 3,
            'showSupport': true,
          },
        );
        break;

      case 'CA26':
        break;

      default:
        Navigator.pushNamed(context, Routes.dashboard);
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider.value(
      value: _notificationBloc,
      child: Scaffold(
        backgroundColor: AppColors.dashboardBg,
        body: SafeArea(
          child: BlocBuilder<NotificationBloc, NotificationState>(
            builder: (context, state) {
              if (state is NotificationLoadingState) {
                return const Center(child: CircularProgressIndicator());
              }

              List<NotificationItemModel> items = [];
              int unreadCount = 0;

              if (state is NotificationLoadedState) {
                items = state.response.data?.items ?? [];
                unreadCount = state.response.data?.unreadCount ?? 0;
              }

              return Column(
                children: [
                  Padding(
                    padding: EdgeInsets.fromLTRB(20.w, 16.h, 20.w, 0),
                    child: SizedBox(
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          Align(
                            alignment: Alignment.centerLeft,
                            child: GestureDetector(
                              onTap: widget.onBack ?? () => Navigator.pop(context),
                              child: Container(
                                width: 36.w,
                                height: 36.w,
                                padding: EdgeInsets.all(10.w),
                                decoration: const BoxDecoration(
                                  color: AppColors.white,
                                  shape: BoxShape.circle,
                                ),
                                child: SvgPicture.asset(AppAssets.icBack),
                              ),
                            ),
                          ),
                          Text(
                            context.getString('notifications_title'),
                            style: AppTypography.sectionHeader,
                          ),
                          Align(
                            alignment: Alignment.centerRight,
                            child: GestureDetector(
                              onTap: () {
                                _notificationBloc.add(const MarkAllReadEvent());
                              },
                              child: Text(
                                context.getString('mark_all'),
                                style: AppTypography.sectionHeader.copyWith(
                                  color: AppColors.primaryBlue,
                                  fontSize: 14.sp,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  8.verticalSpace,
                  Expanded(
                    child: SingleChildScrollView(
                      padding: EdgeInsets.symmetric(horizontal: 20.w),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          10.verticalSpace,
                          if (unreadCount > 0) ...[
                            UnreadBanner(count: unreadCount),
                            16.verticalSpace,
                          ],
                          Builder(
                            builder: (context) {
                              final groupedItems = _groupNotificationsByDate(items);
                              final sections = groupedItems.entries.toList();

                              return ListView.builder(
                                shrinkWrap: true,
                                physics: const NeverScrollableScrollPhysics(),
                                itemCount: sections.length,
                                itemBuilder: (context, index) {
                                  final section = sections[index];
                                  final sectionTitle = section.key;
                                  final sectionItems = section.value;

                                  return Padding(
                                    padding: EdgeInsets.only(bottom: 16.h),
                                    child: NotificationSection(
                                      title: sectionTitle,
                                      items: sectionItems.map((item) => {
                                        'id': item.id ?? '',
                                        'title': item.title ?? '',
                                        'subtitle': item.body ?? '',
                                        'isRead': item.read ?? false,
                                        'type': item.type ?? '',
                                        'time': _formatTime(item.createdAt),
                                      }).toList(),
                                      /*onItemTap: (data) {
                                        final clickedItem = sectionItems.firstWhere(
                                              (element) => element.id == data['id'],
                                        );
                                        _handleTargetNavigation(clickedItem.target);
                                      },*/
                                      onItemTap: (data) {
                                        final clickedItem = sectionItems.firstWhere(
                                              (element) => element.id == data['id'],
                                        );
                                        if (clickedItem.id != null && clickedItem.id!.isNotEmpty) {
                                          _notificationBloc.add(
                                            MarkSingleNotificationReadEvent(
                                              notificationId: clickedItem.id!,
                                            ),
                                          );
                                        }
                                        _handleTargetNavigation(clickedItem.target);
                                      },
                                      onAccept: (invitationId) {
                                        _notificationBloc.add(AcceptInvitationEvent(invitationId: invitationId));
                                      },
                                      onDecline: (invitationId) {
                                        _notificationBloc.add(DeclineInvitationEvent(invitationId: invitationId));
                                      },
                                    ),
                                  );
                                },
                              );
                            },
                          ),
                          8.verticalSpace,
                        ],
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  Map<String, List<NotificationItemModel>> _groupNotificationsByDate(List<NotificationItemModel> items) {
    final Map<String, List<NotificationItemModel>> grouped = {};
    final now = DateTime.now();

    for (var item in items) {
      String dateKey = 'TODAY';
      if (item.createdAt != null) {
        try {
          final date = DateTime.parse(item.createdAt!);
          final difference = now.difference(date).inDays;

          if (difference == 0 && date.day == now.day) {
            dateKey = 'TODAY';
          } else if (difference == 1 || (difference == 0 && date.day != now.day)) {
            dateKey = 'YESTERDAY';
          } else {
            dateKey = '${date.month}/${date.day}/${date.year}';
          }
        } catch (_) {
          dateKey = 'TODAY';
        }
      }
      grouped.putIfAbsent(dateKey, () => []).add(item);
    }
    return grouped;
  }

  String _formatTime(String? createdAt) {
    if (createdAt == null) return '';
    try {
      final date = DateTime.parse(createdAt);
      final now = DateTime.now();
      final diff = now.difference(date);

      if (diff.inMinutes < 60) {
        return '${diff.inMinutes}m';
      } else if (diff.inHours < 24) {
        return '${diff.inHours}h';
      } else {
        return '${date.hour}:${date.minute.toString().padLeft(2, '0')}';
      }
    } catch (_) {
      return '';
    }
  }
}