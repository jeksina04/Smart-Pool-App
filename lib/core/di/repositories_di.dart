import 'package:flutter_skeleton/data/data_source/remote/customer_data_source.dart';
import 'package:flutter_skeleton/data/data_source/remote/customer_data_source_impl.dart';
import 'package:flutter_skeleton/data/repository_impl/customer_repository_impl.dart';
import 'package:flutter_skeleton/domain/repo/customer_repo/customer_repo.dart';
import 'package:flutter_skeleton/domain/repo/login_repo.dart';
import 'package:flutter_skeleton/domain/repo/otp_repo.dart';
import 'package:flutter_skeleton/domain/repo/register_repo.dart';
import 'package:flutter_skeleton/presentation/screen/login/data_source/login_data_source_impl.dart';
import 'package:flutter_skeleton/presentation/screen/verify/data_source/otp_data_source_impl.dart';
import 'package:flutter_skeleton/presentation/screen/register/data_source/register_data_source_impl.dart';
import 'package:get_it/get_it.dart';

extension RepositoriesDi on GetIt {
  void registerRepositories() {
    // Data Sources
    registerLazySingleton<CustomerDataSource>(() => CustomerDataSourceImpl());

    // Repositories
    registerLazySingleton<CustomerRepo>(
          () => CustomerRepositoryImpl(get<CustomerDataSource>()),
    );
    registerLazySingleton<LoginRepo>(() => LoginRepo(LoginDataSourceImpl()));
    registerLazySingleton<OtpRepo>(() => OtpRepo(OtpDataSourceImpl()));
    registerLazySingleton<RegisterRepo>(() => RegisterRepo(RegisterDataSourceImpl()));
  }
}