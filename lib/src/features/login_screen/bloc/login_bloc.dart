import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

import '../../auth/data/repositories/auth_repository.dart';
import '../models/token_response.dart';

part 'login_bloc.freezed.dart';

@freezed
class LoginEvent with _$LoginEvent {
  const factory LoginEvent.submitted({
    required String email,
    required String password,
  }) = _Submitted;
}

@freezed
class LoginState with _$LoginState {
  const factory LoginState.initial() = _Initial;
  const factory LoginState.loading() = _Loading;
  const factory LoginState.success(TokenResponse token) = _Success;
  const factory LoginState.failure(String message) = _Failure;
}

class LoginBloc extends Bloc<LoginEvent, LoginState> {
  final AuthRepository repo;

  LoginBloc(this.repo) : super(const LoginState.initial()) {
    on<_Submitted>(_onSubmitted);
  }

  Future<void> _onSubmitted(_Submitted e, Emitter<LoginState> emit) async {
    if (e.email.trim().isEmpty || e.password.isEmpty) {
      emit(const LoginState.failure('Vui lòng nhập email và mật khẩu'));
      return;
    }

    emit(const LoginState.loading());
    try {
      final token = await repo.login(email: e.email.trim(), password: e.password);
      emit(LoginState.success(token));
    } catch (err) {
      // Có thể map DioException chi tiết hơn nếu bạn muốn
      emit(LoginState.failure('$err'));
    }
  }
}
