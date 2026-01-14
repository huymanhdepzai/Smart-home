import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

import '../../../home_screen/data/models/house_model.dart';
import '../../data/models/user_model.dart';
import '../../data/repositories/user_repository.dart-.dart';
import 'dart:convert';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

part 'user_cubit.freezed.dart';

@freezed
class UserState with _$UserState {
  const factory UserState.initial() = _Initial;
  const factory UserState.loading({UserModel? cached}) = _Loading;
  const factory UserState.loaded(UserModel user) = _Loaded;
  const factory UserState.failure(String message, {UserModel? cached}) = _Failure;
}

class UserCubit extends Cubit<UserState> {
  final UserRepository repo;

  UserCubit(this.repo) : super(const UserState.initial());


  static const _kSelectedHouse = 'selected_house';
  final _storage = const FlutterSecureStorage();
  String? houseIdFromUserState(UserState state) {
    return state.maybeWhen(
      loaded: (u) => u.selectedHouse?.id,
      loading: (cached) => cached?.selectedHouse?.id,
      failure: (_, cached) => cached?.selectedHouse?.id,
      orElse: () => null,
    );
  }

  void reset() {
    emit(const UserState.initial());
  }

  Future<HouseModel?> _readSelectedHouse() async {
    final raw = await _storage.read(key: _kSelectedHouse);
    if (raw == null || raw.isEmpty) return null;
    return HouseModel.fromJson(jsonDecode(raw) as Map<String, dynamic>);
  }

  Future<void> _saveSelectedHouse(HouseModel house) async {
    await _storage.write(key: _kSelectedHouse, value: jsonEncode(house.toJson()));
  }

  Future<void> _clearSavedSelectedHouse() async {
    await _storage.delete(key: _kSelectedHouse);
  }

  Future<void> loadMe() async {
    final cached = state.maybeWhen(
      loaded: (u) => u,
      loading: (c) => c,
      failure: (_, cached) => cached,
      orElse: () => null,
    );

    emit(UserState.loading(cached: cached));
    try {
      final savedHouse = await _readSelectedHouse();
      final validSaved = savedHouse != null && savedHouse.id.trim().isNotEmpty;
      if (!validSaved) await _clearSavedSelectedHouse();

      final user = await repo.getDetail();
      final merged = user.copyWith(
        selectedHouse: cached?.selectedHouse ?? (validSaved ? savedHouse : null),
      );
      emit(UserState.loaded(merged));

    } catch (e) {
      emit(UserState.failure('Load user failed: $e', cached: cached));
    }
  }
  Future<void> updateMe({
    required String fullName,
    String? phone,
  }) async {
    final current = state.maybeWhen(
      loaded: (u) => u,
      loading: (c) => c,
      failure: (_, cached) => cached,
      orElse: () => null,
    );

    final passwordHash = current?.passwordHash ?? '';

    await repo.updateDetail(
      phone: phone,
      fullName: fullName,
      passwordHash: passwordHash,
    );

    await loadMe();
  }

  void setSelectedHouse(HouseModel house) {
    _saveSelectedHouse(house);
    state.when(
      initial: () {
      },
      loading: (cached) {
        if (cached == null) return;
        emit(UserState.loading(cached: cached.copyWith(selectedHouse: house)));
      },
      loaded: (u) {
        emit(UserState.loaded(u.copyWith(selectedHouse: house)));
      },
      failure: (message, cached) {
        if (cached == null) return;
        emit(UserState.failure(message, cached: cached.copyWith(selectedHouse: house)));
      },
    );
  }
  void clearSelectedHouse() {
    _clearSavedSelectedHouse();
    state.when(
      initial: () {},
      loading: (cached) {
        if (cached == null) return;
        emit(UserState.loading(cached: cached.copyWith(selectedHouse: null)));
      },
      loaded: (u) => emit(UserState.loaded(u.copyWith(selectedHouse: null))),
      failure: (msg, cached) {
        if (cached == null) return;
        emit(UserState.failure(msg, cached: cached.copyWith(selectedHouse: null)));
      },
    );
  }



}
