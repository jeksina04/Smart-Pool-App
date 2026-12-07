import 'app_config_interactor.dart';
import 'login_interactor.dart';
import 'logout_interactor.dart';
import 'otp_interactor.dart';
import 'register_interactor.dart';
import 'technician_badges_interactor.dart';
import 'technician_break_interactor.dart';
import 'technician_clock_in_interactor.dart';
import 'technician_clock_out_interactor.dart';
import 'technician_current_shift_interactor.dart';
import 'technician_end_of_day_interactor.dart';
import 'technician_equipment_detail_interactor.dart';
import 'technician_notifications_interactor.dart';
import 'technician_notifications_read_interactor.dart';
import 'technician_on_my_way_interactor.dart';
import 'technician_optimize_route_interactor.dart';
import 'technician_pool_equipment_interactor.dart';
import 'technician_pool_health_interactor.dart';
import 'technician_profile_interactor.dart';
import 'technician_send_location_interactor.dart';
import 'technician_sync_flush_interactor.dart';
import 'technician_today_routes_interactor.dart';
import 'technician_update_route_order_interactor.dart';
import 'technician_visit_brief_interactor.dart';
import 'technician_visit_detail_interactor.dart';
import 'technician_visit_start_interactor.dart';
import 'technician_work_orders_interactor.dart';

class Interactor {
  final Login login;
  final Logout logout;
  final SendOtp sendOtp;
  final VerifyOtp verifyOtp;
  final RegisterUser register;
  final ResetPassword resetPassword;
  final GetAppConfig getAppConfig;
  final GetTechnicianTodayRoutes getTechnicianTodayRoutes;
  final GetTechnicianBadges getTechnicianBadges;
  final GetTechnicianProfile getTechnicianProfile;
  final GetTechnicianNotifications getTechnicianNotifications;
  final MarkAllTechnicianNotificationsRead markAllTechnicianNotificationsRead;
  final GetTechnicianWorkOrders getTechnicianWorkOrders;
  final GetTechnicianCurrentShift getTechnicianCurrentShift;
  final OptimizeTechnicianRoute optimizeTechnicianRoute;
  final UpdateTechnicianRouteOrder updateTechnicianRouteOrder;
  final ClockInTechnicianShift clockInTechnicianShift;
  final SendTechnicianLocation sendTechnicianLocation;
  final TechnicianShiftBreak technicianShiftBreak;
  final GetTechnicianEndOfDay getTechnicianEndOfDay;
  final ClockOutTechnicianShift clockOutTechnicianShift;
  final FlushTechnicianSyncQueue flushTechnicianSyncQueue;
  final GetTechnicianVisitDetail getTechnicianVisitDetail;
  final SendTechnicianOnMyWay sendTechnicianOnMyWay;
  final GetTechnicianPoolEquipment getTechnicianPoolEquipment;
  final GetTechnicianEquipmentDetail getTechnicianEquipmentDetail;
  final GetTechnicianPoolHealth getTechnicianPoolHealth;
  final GetTechnicianVisitBrief getTechnicianVisitBrief;
  final StartTechnicianVisit startTechnicianVisit;

  Interactor(
    this.login, {
    required this.logout,
    required this.sendOtp,
    required this.verifyOtp,
    required this.register,
    required this.resetPassword,
    required this.getAppConfig,
    required this.getTechnicianTodayRoutes,
    required this.getTechnicianBadges,
    required this.getTechnicianProfile,
    required this.getTechnicianNotifications,
    required this.markAllTechnicianNotificationsRead,
    required this.getTechnicianWorkOrders,
    required this.getTechnicianCurrentShift,
    required this.optimizeTechnicianRoute,
    required this.updateTechnicianRouteOrder,
    required this.clockInTechnicianShift,
    required this.sendTechnicianLocation,
    required this.technicianShiftBreak,
    required this.getTechnicianEndOfDay,
    required this.clockOutTechnicianShift,
    required this.flushTechnicianSyncQueue,
    required this.getTechnicianVisitDetail,
    required this.sendTechnicianOnMyWay,
    required this.getTechnicianPoolEquipment,
    required this.getTechnicianEquipmentDetail,
    required this.getTechnicianPoolHealth,
    required this.getTechnicianVisitBrief,
    required this.startTechnicianVisit,
  });
}

