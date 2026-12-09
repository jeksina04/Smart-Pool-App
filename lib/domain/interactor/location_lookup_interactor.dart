import '../model/location_lookup_model.dart';
import '../repo/technician_routes_repo.dart';

class LookupZipcode {
  final TechnicianRoutesRepo _repo;

  LookupZipcode(this._repo);

  Future<ZipcodeLookupResModel> call(String code) {
    return _repo.lookupZipcode(code);
  }
}

class GetStates {
  final TechnicianRoutesRepo _repo;

  GetStates(this._repo);

  Future<StatesResModel> call({required String country}) {
    return _repo.getStates(country: country);
  }
}

class GetCities {
  final TechnicianRoutesRepo _repo;

  GetCities(this._repo);

  Future<CitiesResModel> call({
    required String country,
    String? state,
    String? query,
    int limit = 20,
  }) {
    return _repo.getCities(
      country: country,
      state: state,
      query: query,
      limit: limit,
    );
  }
}
