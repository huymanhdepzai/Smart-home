import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

import '../../auth/data/models/register_response.dart';
import '../../auth/data/repositories/auth_repository.dart';



part 'register_bloc.freezed.dart';

@freezed
class RegisterEvent with _$RegisterEvent {
  const factory RegisterEvent.submitted({
    required String email,
    required String password,
    required String fullName,
  }) = _Submitted;
}

@freezed
class RegisterState with _$RegisterState {
  const factory RegisterState.initial() = _Initial;
  const factory RegisterState.loading() = _Loading;
  const factory RegisterState.success(RegisterResponse res) = _Success;
  const factory RegisterState.failure(String message) = _Failure;
}

class RegisterBloc extends Bloc<RegisterEvent, RegisterState> {
  final AuthRepository repo;

  RegisterBloc(this.repo) : super(const RegisterState.initial()) {
    on<_Submitted>((event, emit) async {
      emit(const RegisterState.loading());
      try {
        final res = await repo.register(
          email: event.email,
          password: event.password,
          fullName: event.fullName,
        );
        emit(RegisterState.success(res));
      } catch (e) {
        emit(RegisterState.failure(e.toString()));
      }
    });
  }
}
