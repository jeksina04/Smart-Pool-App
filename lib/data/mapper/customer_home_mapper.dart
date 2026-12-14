import '../../domain/entity/customer_home.dart';
import '../../domain/model/customer_model/customer_home_model.dart';
import '../../domain/model/dto/customer_home_dto.dart';

extension CustomerHomeDtoMapper on CustomerHomeDataDto {
  CustomerHome toDomain() {
    final firstName = customer?.firstName ?? '';
    final lastName = customer?.lastName ?? '';
    final fullName = '$firstName $lastName'.trim();

    return CustomerHome(
      customerName: fullName.isNotEmpty ? fullName : (customer?.email ?? 'Customer'),
      companyId: company?.id,
      companyName: company?.name,
      isCompanySuspended: company?.isSuspended ?? false,
      pools: pools?.whereType<PoolModel>().map((p) => CustomerPool(
        id: p.id ?? '',
        name: p.name ?? 'Pool',
        volumeGallons: (p.volumeGallons ?? 0).toDouble(),
        sanitizerType: p.sanitizerType ?? '',
      )).toList() ?? [],
      healthScore: (healthScore ?? 0).toDouble(),
      waterQualityStatus: waterQualityStatus ?? 'awaiting',
      upcomingVisit: upcomingVisit != null
          ? UpcomingVisitEntity(
        id: upcomingVisit!.id ?? '',
        scheduledDate: upcomingVisit!.scheduledDate ?? '',
        estimatedArrival: upcomingVisit!.estimatedArrival ?? '',
        serviceType: upcomingVisit!.serviceType ?? '',
        technicianName: upcomingVisit!.technicianName ?? '',
      )
          : null,
      waterTrends: waterTrends?.map(
            (key, trend) => MapEntry(
          key,
          WaterTrendEntity(
            parameterCode: key,
            label: trend.label ?? key,
            unit: trend.unit ?? '',
            latestValue: (trend.latest ?? 0).toDouble(),
            values: trend.points?.map((pt) => (pt.value ?? 0).toDouble()).toList() ?? [],
          ),
        ),
      ) ?? {},
    );
  }
}