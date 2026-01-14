import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

import '../../data/models/house_model.dart';
import '../../data/repositories/house_repository.dart';

part 'house_cubit.freezed.dart';

@freezed
class HouseState with _$HouseState {
  const factory HouseState.initial() = _Initial;
  const factory HouseState.loading() = _Loading;
  const factory HouseState.loaded(List<HouseModel> houses) = _Loaded;
  const factory HouseState.failure(String message) = _Failure;
}

class HouseCubit extends Cubit<HouseState> {
  final HouseRepository repo;
  HouseCubit(this.repo) : super(const HouseState.initial());

  Future<void> fetch() async {
    emit(const HouseState.loading());
    try {
      final houses = await repo.getHouses();
      emit(HouseState.loaded(houses));
    } catch (e) {
      emit(HouseState.failure(e.toString()));
    }
  }
}
