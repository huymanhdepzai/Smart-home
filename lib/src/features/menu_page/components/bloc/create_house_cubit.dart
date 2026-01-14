import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../home_screen/data/models/house_model.dart';
import '../../../home_screen/data/repositories/house_repository.dart';

abstract class CreateHouseState {
  const CreateHouseState();
}

class CreateHouseInitial extends CreateHouseState {
  const CreateHouseInitial();
}

class CreateHouseSubmitting extends CreateHouseState {
  const CreateHouseSubmitting();
}

class CreateHouseFailure extends CreateHouseState {
  final String message;
  const CreateHouseFailure(this.message);
}

class CreateHouseSuccess extends CreateHouseState {
  final HouseModel house;
  const CreateHouseSuccess(this.house);
}

class CreateHouseCubit extends Cubit<CreateHouseState> {
  final HouseRepository repo;

  CreateHouseCubit(this.repo) : super(const CreateHouseInitial());

  Future<void> createHouse({
    required String name,
    required String address,
    required String mapId,
  }) async {
    emit(const CreateHouseSubmitting());
    try {
      final house = await repo.createHouse(
        name: name,
        address: address,
        mapId: mapId,
      );
      emit(CreateHouseSuccess(house));
    } catch (e) {
      emit(CreateHouseFailure(e.toString()));
    }
  }
}
