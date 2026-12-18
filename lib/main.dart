import 'package:ez_localization/ez_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_skeleton/data/api/api_service.dart';
import 'package:flutter_skeleton/data/storage/storage.dart';
import 'package:flutter_skeleton/domain/interactor/app_config_interactor.dart';
import 'package:flutter_skeleton/domain/interactor/interactor.dart';
import 'package:flutter_skeleton/domain/repo/app_config_repo.dart';
import 'package:flutter_skeleton/presentation/screen/auth/login/data_source/login_data_source_impl.dart';
import 'package:flutter_skeleton/presentation/screen/auth/splash/data_source/app_config_data_source_impl.dart';
import 'package:flutter_skeleton/presentation/service/date_time.dart';
import 'package:flutter_skeleton/presentation/service/location.dart';
import 'package:flutter_skeleton/presentation/service/misc.dart';
import 'package:flutter_skeleton/presentation/service/navigation.dart';
import 'package:flutter_skeleton/presentation/service/technician_location_tracker.dart';
import 'package:flutter_skeleton/presentation/service/toast.dart';
import 'package:get_it/get_it.dart';
import 'package:hive_flutter/adapters.dart';

import 'core/di/blocs_di.dart';
import 'core/di/repositories_di.dart';
import 'core/di/use_cases_di.dart';
import 'data/storage/storage_constants.dart';
import 'domain/interactor/countries_interactor.dart';
import 'domain/interactor/legal_documents_interactor.dart';
import 'domain/interactor/location_lookup_interactor.dart';
import 'domain/interactor/login_interactor.dart';
import 'domain/interactor/logout_interactor.dart';
import 'domain/interactor/otp_interactor.dart';
import 'domain/interactor/register_interactor.dart';
import 'domain/interactor/technician_badges_interactor.dart';
import 'domain/interactor/technician_break_interactor.dart';
import 'domain/interactor/technician_clock_in_interactor.dart';
import 'domain/interactor/technician_clock_out_interactor.dart';
import 'domain/interactor/technician_current_shift_interactor.dart';
import 'domain/interactor/technician_customer_detail_interactor.dart';
import 'domain/interactor/technician_customer_visits_interactor.dart';
import 'domain/interactor/technician_visit_report_interactor.dart';
import 'domain/interactor/technician_customers_interactor.dart';
import 'domain/interactor/technician_end_of_day_interactor.dart';
import 'domain/interactor/technician_equipment_detail_interactor.dart';
import 'domain/interactor/technician_equipment_event_interactor.dart';
import 'domain/interactor/technician_help_interactor.dart';
import 'domain/interactor/technician_notifications_interactor.dart';
import 'domain/interactor/technician_notifications_read_interactor.dart';
import 'domain/interactor/technician_on_my_way_interactor.dart';
import 'domain/interactor/technician_optimize_route_interactor.dart';
import 'domain/interactor/technician_pool_equipment_interactor.dart';
import 'domain/interactor/technician_pool_health_interactor.dart';
import 'domain/interactor/technician_profile_interactor.dart';
import 'domain/interactor/technician_roles_interactor.dart';
import 'domain/interactor/technician_shopping_list_interactor.dart';
import 'domain/interactor/technician_send_location_interactor.dart';
import 'domain/interactor/technician_sync_flush_interactor.dart';
import 'domain/interactor/technician_sync_status_interactor.dart';
import 'domain/interactor/technician_today_routes_interactor.dart';
import 'domain/interactor/technician_update_route_order_interactor.dart';
import 'domain/interactor/technician_visit_brief_interactor.dart';
import 'domain/interactor/technician_visit_complete_interactor.dart';
import 'domain/interactor/technician_visit_detail_interactor.dart';
import 'domain/interactor/technician_visit_dosage_interactor.dart';
import 'domain/interactor/technician_visit_media_interactor.dart';
import 'domain/interactor/technician_visit_patch_interactor.dart';
import 'domain/interactor/technician_visit_start_interactor.dart';
import 'domain/interactor/technician_water_lsi_interactor.dart';
import 'domain/interactor/technician_work_orders_interactor.dart';
import 'domain/repo/login_repo.dart';
import 'domain/repo/otp_repo.dart';
import 'domain/repo/register_repo.dart';
import 'domain/repo/technician_routes_repo.dart';
import 'presentation/screen/auth/register/data_source/register_data_source_impl.dart';
import 'presentation/screen/auth/verify/data_source/otp_data_source_impl.dart';
import 'presentation/screen/technician/dashboard/data_source/technician_routes_data_source_impl.dart';
import 'presentation/screen/technician/today_route/services/equipment_check_sync_service.dart';
import 'presentation/screen/technician/today_route/services/visit_media_upload_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Hive.initFlutter();
  await Hive.openBox(box);

  registerDi();

  final storage = GetIt.I<StorageService>();
  // Generate/persist per-install techDeviceId on first run.
  storage.techDeviceId;
  if (storage.authToken.isNotEmpty) {
    GetIt.I<ApiService>().setAuthToken(storage.authToken);
  }
  EquipmentCheckSyncService.instance.ensureListening();
  if (storage.authToken.isNotEmpty && storage.pendingEquipmentChecks.isNotEmpty) {
    EquipmentCheckSyncService.instance.flushPendingChecks();
  }
  VisitMediaUploadService.instance.ensureListening();
  if (storage.authToken.isNotEmpty && storage.pendingVisitMedia.isNotEmpty) {
    VisitMediaUploadService.instance.flushPendingMedia();
  }

  runApp(
    ScreenUtilInit(
      designSize: const Size(360, 690),
      minTextAdapt: true,
      splitScreenMode: true,
      builder: (context, child) => EzLocalizationBuilder(
        delegate: EzLocalizationDelegate(
          supportedLocales: const [
            Locale('en'),
            Locale('ar'),
          ],
          locale: GetIt.I<StorageService>().appLocale,
        ),
        builder: (context, localizationDelegate) => MaterialApp(
          debugShowCheckedModeBanner: false,
          theme: ThemeData(
            primarySwatch: Colors.blue,
          ),
          builder: (context, widget) {
            return MediaQuery.withNoTextScaling(
              child: widget ?? const SizedBox.shrink(),
            );
          },
          supportedLocales: localizationDelegate.supportedLocales,
          locale: localizationDelegate.locale,
          localizationsDelegates: localizationDelegate.localizationDelegates,
          localeResolutionCallback:
              localizationDelegate.localeResolutionCallback,
          navigatorKey: GetIt.I<NavigationService>().navigatorKey,
          onGenerateRoute: onGenerateRoute,
          initialRoute: Routes.init,
        ),
      ),
    ),
  );
}

void registerDi() {
  final getIt = GetIt.instance;

  //services
  getIt.registerLazySingleton<NavigationService>(() => NavigationService());
  getIt.registerLazySingleton<StorageService>(() => StorageService());
  getIt.registerLazySingleton<ToastService>(() => ToastService());
  getIt.registerLazySingleton<ApiService>(() => ApiService());
  getIt.registerLazySingleton<DateTimeService>(() => DateTimeService());
  getIt.registerLazySingleton<LocationService>(() => LocationService());
  getIt.registerLazySingleton<TechnicianLocationTracker>(
      () => TechnicianLocationTracker());
  getIt.registerLazySingleton<MiscService>(() => MiscService());

  getIt.registerRepositories();
  getIt.registerUseCases();
  getIt.registerBlocs();

  //interactors
  final loginRepo = LoginRepo(LoginDataSourceImpl());
  final login = Login(loginRepo);
  final logout = Logout(loginRepo);
  final otpRepo = OtpRepo(OtpDataSourceImpl());
  final sendOtp = SendOtp(otpRepo);
  final verifyOtp = VerifyOtp(otpRepo);
  final registerUser = RegisterUser(RegisterRepo(RegisterDataSourceImpl()));
  final resetPassword = ResetPassword(otpRepo);
  final appConfig = GetAppConfig(AppConfigRepo(AppConfigDataSourceImpl()));
  final technicianRoutesRepo = TechnicianRoutesRepo(TechnicianRoutesDataSourceImpl());
  final technicianTodayRoutes = GetTechnicianTodayRoutes(technicianRoutesRepo);
  final technicianBadges = GetTechnicianBadges(technicianRoutesRepo);
  final getTechnicianProfile = GetTechnicianProfile(technicianRoutesRepo);
  final patchTechnicianProfile = PatchTechnicianProfile(technicianRoutesRepo);
  final saveTechnicianProfilePhoto =
      SaveTechnicianProfilePhoto(technicianRoutesRepo);
  final getTechnicianRoles = GetTechnicianRoles(technicianRoutesRepo);
  final getTechnicianShoppingList =
      GetTechnicianShoppingList(technicianRoutesRepo);
  final updateShoppingListItemStatus =
      UpdateShoppingListItemStatus(technicianRoutesRepo);
  final searchCatalogItems = SearchCatalogItems(technicianRoutesRepo);
  final addShoppingListItem = AddShoppingListItem(technicianRoutesRepo);
  final getTechnicianNotifications =
      GetTechnicianNotifications(technicianRoutesRepo);
  final markAllTechnicianNotificationsRead =
      MarkAllTechnicianNotificationsRead(technicianRoutesRepo);
  final getTechnicianWorkOrders =
      GetTechnicianWorkOrders(technicianRoutesRepo);
  final createTechnicianWorkOrder =
      CreateTechnicianWorkOrder(technicianRoutesRepo);
  final getTechnicianWorkOrderDetail =
      GetTechnicianWorkOrderDetail(technicianRoutesRepo);
  final addTechnicianWorkOrderPhoto =
      AddTechnicianWorkOrderPhoto(technicianRoutesRepo);
  final toggleTechnicianWorkOrderChecklist =
      ToggleTechnicianWorkOrderChecklist(technicianRoutesRepo);
  final completeTechnicianWorkOrder =
      CompleteTechnicianWorkOrder(technicianRoutesRepo);
  final getTechnicianCustomers =
      GetTechnicianCustomers(technicianRoutesRepo);
  final createTechnicianCustomer =
      CreateTechnicianCustomer(technicianRoutesRepo);
  final getTechnicianCustomerDetail =
      GetTechnicianCustomerDetail(technicianRoutesRepo);
  final getTechnicianCustomerVisits =
      GetTechnicianCustomerVisits(technicianRoutesRepo);
  final getTechnicianVisitReport =
      GetTechnicianVisitReport(technicianRoutesRepo);
  final getCountries = GetCountries(technicianRoutesRepo);
  final lookupZipcode = LookupZipcode(technicianRoutesRepo);
  final getStates = GetStates(technicianRoutesRepo);
  final getCities = GetCities(technicianRoutesRepo);
  final technicianCurrentShift = GetTechnicianCurrentShift(technicianRoutesRepo);
  final optimizeTechnicianRoute = OptimizeTechnicianRoute(technicianRoutesRepo);
  final updateTechnicianRouteOrder = UpdateTechnicianRouteOrder(technicianRoutesRepo);
  final clockInTechnicianShift = ClockInTechnicianShift(technicianRoutesRepo);
  final sendTechnicianLocation = SendTechnicianLocation(technicianRoutesRepo);
  final technicianShiftBreak = TechnicianShiftBreak(technicianRoutesRepo);
  final getTechnicianEndOfDay = GetTechnicianEndOfDay(technicianRoutesRepo);
  final clockOutTechnicianShift = ClockOutTechnicianShift(technicianRoutesRepo);
  final flushTechnicianSyncQueue = FlushTechnicianSyncQueue(technicianRoutesRepo);
  final getTechnicianSyncStatus = GetTechnicianSyncStatus(technicianRoutesRepo);
  final getTechnicianDevices = GetTechnicianDevices(technicianRoutesRepo);
  final registerTechnicianDevice = RegisterTechnicianDevice(technicianRoutesRepo);
  final getTechnicianVisitDetail = GetTechnicianVisitDetail(technicianRoutesRepo);
  final sendTechnicianOnMyWay = SendTechnicianOnMyWay(technicianRoutesRepo);
  final getTechnicianPoolEquipment = GetTechnicianPoolEquipment(technicianRoutesRepo);
  final addTechnicianPoolEquipment = AddTechnicianPoolEquipment(technicianRoutesRepo);
  final getTechnicianEquipmentDetail =
      GetTechnicianEquipmentDetail(technicianRoutesRepo);
  final getTechnicianUploadUrl = GetTechnicianUploadUrl(technicianRoutesRepo);
  final uploadFileToSignedUrl = UploadFileToSignedUrl(technicianRoutesRepo);
  final logTechnicianEquipmentEvent =
      LogTechnicianEquipmentEvent(technicianRoutesRepo);
  final getTechnicianPoolHealth = GetTechnicianPoolHealth(technicianRoutesRepo);
  final getTechnicianVisitBrief = GetTechnicianVisitBrief(technicianRoutesRepo);
  final startTechnicianVisit = StartTechnicianVisit(technicianRoutesRepo);
  final patchTechnicianVisit = PatchTechnicianVisit(technicianRoutesRepo);
  final calculateWaterLsi = CalculateWaterLsi(technicianRoutesRepo);
  final getTechnicianDosageRecommendation =
      GetTechnicianDosageRecommendation(technicianRoutesRepo);
  final getTechnicianVisitMedia = GetTechnicianVisitMedia(technicianRoutesRepo);
  final getTechnicianMediaUploadUrl =
      GetTechnicianMediaUploadUrl(technicianRoutesRepo);
  final uploadMediaBytesToSignedUrl =
      UploadMediaBytesToSignedUrl(technicianRoutesRepo);
  final confirmTechnicianVisitMedia =
      ConfirmTechnicianVisitMedia(technicianRoutesRepo);
  final initiateTechnicianMultipartMediaUpload =
      InitiateTechnicianMultipartMediaUpload(technicianRoutesRepo);
  final getTechnicianMultipartPartUrl =
      GetTechnicianMultipartPartUrl(technicianRoutesRepo);
  final completeMultipartMediaUpload =
      CompleteTechnicianMultipartMediaUpload(technicianRoutesRepo);
  final abortTechnicianMultipartMediaUpload =
      AbortTechnicianMultipartMediaUpload(technicianRoutesRepo);
  final completeTechnicianVisit =
      CompleteTechnicianVisit(technicianRoutesRepo);
  final emailTechnicianVisitReport =
      EmailTechnicianVisitReport(technicianRoutesRepo);
  final getTechnicianHelp = GetTechnicianHelp(technicianRoutesRepo);
  final reportTechnicianProblem =
      ReportTechnicianProblem(technicianRoutesRepo);
  final getLegalDocuments = GetLegalDocuments(technicianRoutesRepo);
  final getLegalDocumentDetail = GetLegalDocumentDetail(technicianRoutesRepo);

  getIt.registerSingleton<Login>(login);
  getIt.registerSingleton<Logout>(logout);
  getIt.registerSingleton<SendOtp>(sendOtp);
  getIt.registerSingleton<VerifyOtp>(verifyOtp);
  getIt.registerSingleton<RegisterUser>(registerUser);
  getIt.registerSingleton<ResetPassword>(resetPassword);
  getIt.registerSingleton<GetAppConfig>(appConfig);
  getIt.registerSingleton<GetTechnicianTodayRoutes>(technicianTodayRoutes);
  getIt.registerSingleton<GetTechnicianBadges>(technicianBadges);
  getIt.registerSingleton<GetTechnicianProfile>(getTechnicianProfile);
  getIt.registerSingleton<PatchTechnicianProfile>(patchTechnicianProfile);
  getIt.registerSingleton<SaveTechnicianProfilePhoto>(
      saveTechnicianProfilePhoto);
  getIt.registerSingleton<GetTechnicianRoles>(getTechnicianRoles);
  getIt.registerSingleton<GetTechnicianShoppingList>(getTechnicianShoppingList);
  getIt.registerSingleton<UpdateShoppingListItemStatus>(
      updateShoppingListItemStatus);
  getIt.registerSingleton<SearchCatalogItems>(searchCatalogItems);
  getIt.registerSingleton<AddShoppingListItem>(addShoppingListItem);
  getIt.registerSingleton<GetTechnicianNotifications>(getTechnicianNotifications);
  getIt.registerSingleton<MarkAllTechnicianNotificationsRead>(
      markAllTechnicianNotificationsRead);
  getIt.registerSingleton<GetTechnicianWorkOrders>(getTechnicianWorkOrders);
  getIt.registerSingleton<CreateTechnicianWorkOrder>(createTechnicianWorkOrder);
  getIt.registerSingleton<GetTechnicianWorkOrderDetail>(
      getTechnicianWorkOrderDetail);
  getIt.registerSingleton<AddTechnicianWorkOrderPhoto>(
      addTechnicianWorkOrderPhoto);
  getIt.registerSingleton<ToggleTechnicianWorkOrderChecklist>(
      toggleTechnicianWorkOrderChecklist);
  getIt.registerSingleton<CompleteTechnicianWorkOrder>(
      completeTechnicianWorkOrder);
  getIt.registerSingleton<GetTechnicianCustomers>(getTechnicianCustomers);
  getIt.registerSingleton<CreateTechnicianCustomer>(createTechnicianCustomer);
  getIt.registerSingleton<GetTechnicianCustomerDetail>(
      getTechnicianCustomerDetail);
  getIt.registerSingleton<GetTechnicianCustomerVisits>(
      getTechnicianCustomerVisits);
  getIt.registerSingleton<GetTechnicianVisitReport>(
      getTechnicianVisitReport);
  getIt.registerSingleton<GetCountries>(getCountries);
  getIt.registerSingleton<LookupZipcode>(lookupZipcode);
  getIt.registerSingleton<GetStates>(getStates);
  getIt.registerSingleton<GetCities>(getCities);
  getIt.registerSingleton<GetTechnicianCurrentShift>(technicianCurrentShift);
  getIt.registerSingleton<OptimizeTechnicianRoute>(optimizeTechnicianRoute);
  getIt.registerSingleton<UpdateTechnicianRouteOrder>(updateTechnicianRouteOrder);
  getIt.registerSingleton<ClockInTechnicianShift>(clockInTechnicianShift);
  getIt.registerSingleton<SendTechnicianLocation>(sendTechnicianLocation);
  getIt.registerSingleton<TechnicianShiftBreak>(technicianShiftBreak);
  getIt.registerSingleton<GetTechnicianEndOfDay>(getTechnicianEndOfDay);
  getIt.registerSingleton<ClockOutTechnicianShift>(clockOutTechnicianShift);
  getIt.registerSingleton<FlushTechnicianSyncQueue>(flushTechnicianSyncQueue);
  getIt.registerSingleton<GetTechnicianSyncStatus>(getTechnicianSyncStatus);
  getIt.registerSingleton<GetTechnicianDevices>(getTechnicianDevices);
  getIt.registerSingleton<RegisterTechnicianDevice>(registerTechnicianDevice);
  getIt.registerSingleton<GetTechnicianVisitDetail>(getTechnicianVisitDetail);
  getIt.registerSingleton<SendTechnicianOnMyWay>(sendTechnicianOnMyWay);
  getIt.registerSingleton<GetTechnicianPoolEquipment>(getTechnicianPoolEquipment);
  getIt.registerSingleton<AddTechnicianPoolEquipment>(addTechnicianPoolEquipment);
  getIt.registerSingleton<GetTechnicianEquipmentDetail>(
      getTechnicianEquipmentDetail);
  getIt.registerSingleton<GetTechnicianUploadUrl>(getTechnicianUploadUrl);
  getIt.registerSingleton<UploadFileToSignedUrl>(uploadFileToSignedUrl);
  getIt.registerSingleton<LogTechnicianEquipmentEvent>(
      logTechnicianEquipmentEvent);
  getIt.registerSingleton<GetTechnicianPoolHealth>(getTechnicianPoolHealth);
  getIt.registerSingleton<GetTechnicianVisitBrief>(getTechnicianVisitBrief);
  getIt.registerSingleton<StartTechnicianVisit>(startTechnicianVisit);
  getIt.registerSingleton<PatchTechnicianVisit>(patchTechnicianVisit);
  getIt.registerSingleton<CalculateWaterLsi>(calculateWaterLsi);
  getIt.registerSingleton<GetTechnicianDosageRecommendation>(
      getTechnicianDosageRecommendation);
  getIt.registerSingleton<GetTechnicianVisitMedia>(getTechnicianVisitMedia);
  getIt.registerSingleton<GetTechnicianMediaUploadUrl>(
      getTechnicianMediaUploadUrl);
  getIt.registerSingleton<UploadMediaBytesToSignedUrl>(
      uploadMediaBytesToSignedUrl);
  getIt.registerSingleton<ConfirmTechnicianVisitMedia>(
      confirmTechnicianVisitMedia);
  getIt.registerSingleton<InitiateTechnicianMultipartMediaUpload>(
      initiateTechnicianMultipartMediaUpload);
  getIt.registerSingleton<GetTechnicianMultipartPartUrl>(
      getTechnicianMultipartPartUrl);
  getIt.registerSingleton<CompleteTechnicianMultipartMediaUpload>(
      completeMultipartMediaUpload);
  getIt.registerSingleton<AbortTechnicianMultipartMediaUpload>(
      abortTechnicianMultipartMediaUpload);
  getIt.registerSingleton<CompleteTechnicianVisit>(completeTechnicianVisit);
  getIt.registerSingleton<EmailTechnicianVisitReport>(emailTechnicianVisitReport);
  getIt.registerSingleton<GetTechnicianHelp>(getTechnicianHelp);
  getIt.registerSingleton<ReportTechnicianProblem>(reportTechnicianProblem);
  getIt.registerSingleton<GetLegalDocuments>(getLegalDocuments);
  getIt.registerSingleton<GetLegalDocumentDetail>(getLegalDocumentDetail);

  getIt.registerLazySingleton<Interactor>(() => Interactor(
        login,
        logout: logout,
        sendOtp: sendOtp,
        verifyOtp: verifyOtp,
        register: registerUser,
        resetPassword: resetPassword,
        getAppConfig: appConfig,
        getCountries: getCountries,
        lookupZipcode: lookupZipcode,
        getStates: getStates,
        getCities: getCities,
        getTechnicianTodayRoutes: technicianTodayRoutes,
        getTechnicianBadges: technicianBadges,
        getTechnicianProfile: getTechnicianProfile,
        patchTechnicianProfile: patchTechnicianProfile,
        saveTechnicianProfilePhoto: saveTechnicianProfilePhoto,
        getTechnicianRoles: getTechnicianRoles,
        getTechnicianShoppingList: getTechnicianShoppingList,
        updateShoppingListItemStatus: updateShoppingListItemStatus,
        searchCatalogItems: searchCatalogItems,
        addShoppingListItem: addShoppingListItem,
        getTechnicianNotifications: getTechnicianNotifications,
        markAllTechnicianNotificationsRead: markAllTechnicianNotificationsRead,
        getTechnicianWorkOrders: getTechnicianWorkOrders,
        createTechnicianWorkOrder: createTechnicianWorkOrder,
        getTechnicianWorkOrderDetail: getTechnicianWorkOrderDetail,
        addTechnicianWorkOrderPhoto: addTechnicianWorkOrderPhoto,
        toggleTechnicianWorkOrderChecklist: toggleTechnicianWorkOrderChecklist,
        completeTechnicianWorkOrder: completeTechnicianWorkOrder,
        getTechnicianCustomers: getTechnicianCustomers,
        createTechnicianCustomer: createTechnicianCustomer,
        getTechnicianCustomerDetail: getTechnicianCustomerDetail,
        getTechnicianCustomerVisits: getTechnicianCustomerVisits,
        getTechnicianVisitReport: getTechnicianVisitReport,
        getTechnicianCurrentShift: technicianCurrentShift,
        optimizeTechnicianRoute: optimizeTechnicianRoute,
        updateTechnicianRouteOrder: updateTechnicianRouteOrder,
        clockInTechnicianShift: clockInTechnicianShift,
        sendTechnicianLocation: sendTechnicianLocation,
        technicianShiftBreak: technicianShiftBreak,
        getTechnicianEndOfDay: getTechnicianEndOfDay,
        clockOutTechnicianShift: clockOutTechnicianShift,
        flushTechnicianSyncQueue: flushTechnicianSyncQueue,
        getTechnicianSyncStatus: getTechnicianSyncStatus,
        getTechnicianDevices: getTechnicianDevices,
        registerTechnicianDevice: registerTechnicianDevice,
        getTechnicianVisitDetail: getTechnicianVisitDetail,
        patchTechnicianVisit: patchTechnicianVisit,
        calculateWaterLsi: calculateWaterLsi,
        getTechnicianDosageRecommendation: getTechnicianDosageRecommendation,
        sendTechnicianOnMyWay: sendTechnicianOnMyWay,
        getTechnicianPoolEquipment: getTechnicianPoolEquipment,
        addTechnicianPoolEquipment: addTechnicianPoolEquipment,
        getTechnicianEquipmentDetail: getTechnicianEquipmentDetail,
        getTechnicianUploadUrl: getTechnicianUploadUrl,
        uploadFileToSignedUrl: uploadFileToSignedUrl,
        logTechnicianEquipmentEvent: logTechnicianEquipmentEvent,
        getTechnicianPoolHealth: getTechnicianPoolHealth,
        getTechnicianVisitBrief: getTechnicianVisitBrief,
        startTechnicianVisit: startTechnicianVisit,
        getTechnicianVisitMedia: getTechnicianVisitMedia,
        getTechnicianMediaUploadUrl: getTechnicianMediaUploadUrl,
        uploadMediaBytesToSignedUrl: uploadMediaBytesToSignedUrl,
        confirmTechnicianVisitMedia: confirmTechnicianVisitMedia,
        initiateTechnicianMultipartMediaUpload:
            initiateTechnicianMultipartMediaUpload,
        getTechnicianMultipartPartUrl: getTechnicianMultipartPartUrl,
        completeMultipartMediaUpload: completeMultipartMediaUpload,
        abortTechnicianMultipartMediaUpload:
            abortTechnicianMultipartMediaUpload,
        completeTechnicianVisit: completeTechnicianVisit,
        emailTechnicianVisitReport: emailTechnicianVisitReport,
        getTechnicianHelp: getTechnicianHelp,
        reportTechnicianProblem: reportTechnicianProblem,
        getLegalDocuments: getLegalDocuments,
        getLegalDocumentDetail: getLegalDocumentDetail,
      ));
}

