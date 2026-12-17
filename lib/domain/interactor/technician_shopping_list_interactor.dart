import '../model/technician_shopping_list_model.dart';
import '../repo/technician_routes_repo.dart';

class GetTechnicianShoppingList {
  final TechnicianRoutesRepo _repo;

  GetTechnicianShoppingList(this._repo);

  Future<ShoppingListResModel> call({String? stopId}) {
    return _repo.getShoppingList(stopId: stopId);
  }
}

class UpdateShoppingListItemStatus {
  final TechnicianRoutesRepo _repo;

  UpdateShoppingListItemStatus(this._repo);

  Future<ShoppingListItemActionResModel> call({
    required String itemId,
    required String status,
    String? idempotencyKey,
  }) {
    return _repo.updateShoppingListItemStatus(
      itemId: itemId,
      status: status,
      idempotencyKey: idempotencyKey,
    );
  }
}

class SearchCatalogItems {
  final TechnicianRoutesRepo _repo;

  SearchCatalogItems(this._repo);

  Future<CatalogItemsResModel> call({String? search}) {
    return _repo.searchCatalogItems(search: search);
  }
}

class AddShoppingListItem {
  final TechnicianRoutesRepo _repo;

  AddShoppingListItem(this._repo);

  Future<ShoppingListItemActionResModel> call({
    required String name,
    String? productId,
    required int quantity,
    required bool isBilled,
    String? stopId,
    String? idempotencyKey,
  }) {
    return _repo.addShoppingListItem(
      name: name,
      productId: productId,
      quantity: quantity,
      isBilled: isBilled,
      stopId: stopId,
      idempotencyKey: idempotencyKey,
    );
  }
}
