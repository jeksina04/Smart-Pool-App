import '../model/countries_model.dart';
import '../repo/technician_routes_repo.dart';

class GetCountries {
  final TechnicianRoutesRepo _repo;

  GetCountries(this._repo);

  Future<CountriesResModel> call() {
    return _repo.getCountries();
  }
}
