import '../../domain/entity/add_on_item.dart';
import '../../domain/model/customer_model/add_ons_model.dart';

extension AddOnsDataMapper on AddOnsData {
  List<AddOnItemEntity> toDomain() {
    return addOns.map((item) => AddOnItemEntity(
      id: item.id ?? '',
      title: item.name ?? '',
      description: item.description ?? '',
      priceInCents: item.priceInCents ?? 0,
      isBuyable: item.buyable,
      requiresQuote: item.pricing == 'quote',
    )).toList();
  }
}