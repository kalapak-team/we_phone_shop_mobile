import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:get_it/get_it.dart';

import '../network/api_client.dart';
import '../network/network_info.dart';
import '../../shared/local/secure_storage_service.dart';
import '../../shared/local/hive_service.dart';

// Auth
import '../../features/auth/data/datasources/auth_remote_datasource.dart';
import '../../features/auth/data/datasources/auth_local_datasource.dart';
import '../../features/auth/data/repositories/auth_repository_impl.dart';
import '../../features/auth/domain/repositories/auth_repository.dart';
import '../../features/auth/domain/usecases/login_usecase.dart';
import '../../features/auth/domain/usecases/register_usecase.dart';
import '../../features/auth/domain/usecases/logout_usecase.dart';
import '../../features/auth/domain/usecases/get_current_user_usecase.dart';
import '../../features/auth/domain/usecases/verify_otp_usecase.dart';
import '../../features/auth/domain/usecases/forgot_password_usecase.dart';
import '../../features/auth/presentation/bloc/auth_bloc.dart';

// Home
import '../../features/home/presentation/bloc/home_bloc.dart';

// Cart
import '../../features/cart/presentation/bloc/cart_bloc.dart';

// Checkout
import '../../features/checkout/data/datasources/checkout_remote_datasource.dart';
import '../../features/checkout/presentation/bloc/checkout_bloc.dart';

// Wishlist
import '../../features/wishlist/presentation/bloc/wishlist_bloc.dart';

// Profile
import '../../features/profile/presentation/bloc/profile_bloc.dart';

// Admin
import '../../features/admin/data/admin_service.dart';

final sl = GetIt.instance;

Future<void> initDependencies() async {
  // Core
  sl.registerLazySingleton<FlutterSecureStorage>(
    () => const FlutterSecureStorage(),
  );
  sl.registerLazySingleton<Connectivity>(() => Connectivity());
  sl.registerLazySingleton<NetworkInfo>(
    () => NetworkInfoImpl(connectivity: sl()),
  );
  sl.registerLazySingleton<SecureStorageService>(
    () => SecureStorageService(storage: sl()),
  );
  sl.registerLazySingleton<ApiClient>(() => ApiClient(secureStorage: sl()));
  sl.registerLazySingleton<HiveService>(() => HiveService());

  // Auth
  sl.registerLazySingleton<AuthRemoteDataSource>(
    () => AuthRemoteDataSourceImpl(apiClient: sl()),
  );
  sl.registerLazySingleton<AuthLocalDataSource>(
    () => AuthLocalDataSourceImpl(secureStorage: sl()),
  );
  sl.registerLazySingleton<AuthRepository>(
    () => AuthRepositoryImpl(
      remoteDataSource: sl(),
      localDataSource: sl(),
      networkInfo: sl(),
    ),
  );
  sl.registerLazySingleton(() => LoginUseCase(sl()));
  sl.registerLazySingleton(() => RegisterUseCase(sl()));
  sl.registerLazySingleton(() => LogoutUseCase(sl()));
  sl.registerLazySingleton(() => GetCurrentUserUseCase(sl()));
  sl.registerLazySingleton(() => VerifyOtpUseCase(sl()));
  sl.registerLazySingleton(() => ForgotPasswordUseCase(sl()));
  sl.registerFactory(
    () => AuthBloc(
      loginUseCase: sl(),
      registerUseCase: sl(),
      logoutUseCase: sl(),
      getCurrentUserUseCase: sl(),
      verifyOtpUseCase: sl(),
      forgotPasswordUseCase: sl(),
      authRepository: sl(),
    ),
  );

  // Home
  sl.registerFactory(() => HomeBloc(apiClient: sl()));

  // Cart
  sl.registerFactory(() => CartBloc());

  // Checkout
  sl.registerLazySingleton<CheckoutRemoteDataSource>(
    () => CheckoutRemoteDataSource(apiClient: sl()),
  );
  sl.registerFactory(() => CheckoutBloc(dataSource: sl()));

  // Wishlist
  sl.registerFactory(() => WishlistBloc());

  // Profile
  sl.registerFactory(() => ProfileBloc());

  // Admin
  sl.registerLazySingleton(() => AdminService(sl<ApiClient>()));
}
