import 'package:dio/dio.dart';
import 'package:domus/src/core/network/dio_client.dart';
import 'package:domus/src/features/devices/data/repositories/device_repository.dart';
import 'package:domus/src/features/devices/presentation/cubit/device_cubit.dart';
import 'package:domus/src/features/home_screen/data/datasources/house_remote_datasource.dart';
import 'package:domus/src/features/home_screen/data/repositories/house_repository.dart';
import 'package:domus/src/features/home_screen/presentation/cubit/house_cubit.dart';
import 'package:domus/src/features/login_screen/bloc/login_bloc.dart';
import 'package:domus/src/features/login_screen/bloc/register_bloc.dart';
import 'package:domus/src/features/menu_page/components/bloc/create_house_cubit.dart';
import 'package:domus/src/features/menu_page/components/bloc/members_cubit.dart';
import 'package:domus/src/features/menu_page/data/datasources/members_remote_data_source.dart';
import 'package:domus/src/features/notifications/data/datasource/invitations_remote_data_source.dart';
import 'package:domus/src/features/notifications/presentation/bloc/invitation_decision_cubit.dart';
import 'package:domus/src/features/notifications/presentation/bloc/invitations_count_cubit.dart';
import 'package:domus/src/features/notifications/presentation/bloc/invitations_cubit.dart';
import 'package:domus/src/features/rooms/data/datasources/room_remote_datasource.dart';
import 'package:domus/src/features/rooms/data/presentations/bloc/room_cubit.dart';
import 'package:domus/src/features/user/data/datasources/user_remote_datasource.dart';
import 'package:domus/src/features/user/data/repositories/user_repository.dart-.dart';
import 'package:domus/src/features/user/presentation/cubit/user_cubit.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:get_it/get_it.dart';

import 'src/features/auth/data/datasources/auth_remote_datasource.dart';
import 'src/features/auth/data/repositories/auth_repository.dart';

final sl = GetIt.instance;

/// Call in main(): await initDependencies();
Future<void> initDependencies() async {
  // External
  sl.registerLazySingleton<FlutterSecureStorage>(() => const FlutterSecureStorage());

  // Network
  sl.registerLazySingleton<Dio>(() => DioClient.instance);

  // Data sources
  sl.registerLazySingleton<AuthRemoteDataSource>(() => AuthRemoteDataSource(sl<Dio>()));

  // Repositories
  sl.registerLazySingleton<AuthRepository>(() => AuthRepository(
    remote: sl<AuthRemoteDataSource>(),
    storage: sl<FlutterSecureStorage>(),
  ));

  // Bloc
  sl.registerFactory<LoginBloc>(() => LoginBloc(sl<AuthRepository>()));
  sl.registerLazySingleton<UserRemoteDataSource>(
          () => UserRemoteDataSource(sl()));

  sl.registerLazySingleton<UserRepository>(
          () => UserRepository(sl()));

  // để UserState dùng toàn app -> lazySingleton cubit
  sl.registerLazySingleton<UserCubit>(() => UserCubit(sl()));
  sl.registerFactory<RegisterBloc>(() => RegisterBloc(sl<AuthRepository>()));
  sl.registerLazySingleton<HouseRemoteDataSource>(() => HouseRemoteDataSource(sl()));
  sl.registerLazySingleton<HouseRepository>(() => HouseRepository(sl()));
  sl.registerFactory<HouseCubit>(() => HouseCubit(sl()));sl.registerLazySingleton<DeviceRepository>(() => DeviceRepository(sl<Dio>()));
  sl.registerFactory<DeviceCubit>(() => DeviceCubit(sl<DeviceRepository>()));
  // House
  sl.registerFactory(() => CreateHouseCubit(sl<HouseRepository>()));
  // Members
  sl.registerLazySingleton<MembersRemoteDataSource>(
        () => MembersRemoteDataSource(sl<Dio>()),
  );
  sl.registerFactory<MembersCubit>(
        () => MembersCubit(sl<MembersRemoteDataSource>()),
  );
  sl.registerLazySingleton<InvitationsRemoteDataSource>(
        () => InvitationsRemoteDataSource(sl<Dio>()),
  );

  sl.registerFactory<InvitationsCubit>(
        () => InvitationsCubit(sl<InvitationsRemoteDataSource>()),
  );
  sl.registerFactory<InvitationDecisionCubit>(
        () => InvitationDecisionCubit(sl<InvitationsRemoteDataSource>()),
  );
  sl.registerFactory(() => InvitationsCountCubit(sl<Dio>()));

  //Room
  sl.registerLazySingleton(() => RoomsRemoteDataSource(sl<Dio>()));
  sl.registerFactory(() => RoomsCubit(sl<RoomsRemoteDataSource>()));
  //device



}
