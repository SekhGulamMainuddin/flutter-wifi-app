import 'package:get_it/get_it.dart';
import '../../data/datasource/platform_bridge.dart';
import '../../data/datasource/platform_bridge_impl.dart';
import '../../domain/repository/device_repository.dart';
import '../../data/repository/device_repository_impl.dart';
import '../../presentation/cubit/device_cubit.dart';

final getIt = GetIt.instance;

void setupInjection() {
  // Data sources
  getIt.registerLazySingleton<PlatformBridge>(() => PlatformBridgeImpl());

  // Repositories
  getIt.registerLazySingleton<DeviceRepository>(
    () => DeviceRepositoryImpl(getIt<PlatformBridge>()),
  );

  // Cubit
  getIt.registerFactory(() => DeviceCubit(getIt<DeviceRepository>()));
}
