import 'package:bloc/bloc.dart';
import 'package:dio/dio.dart';

class InvitationsCountState {
  final bool loading;
  final int count;
  final String? error;

  const InvitationsCountState({
    required this.loading,
    required this.count,
    this.error,
  });

  factory InvitationsCountState.initial() =>
      const InvitationsCountState(loading: false, count: 0);

  InvitationsCountState copyWith({
    bool? loading,
    int? count,
    String? error,
  }) {
    return InvitationsCountState(
      loading: loading ?? this.loading,
      count: count ?? this.count,
      error: error,
    );
  }
}

class InvitationsCountCubit extends Cubit<InvitationsCountState> {
  final Dio dio;

  InvitationsCountCubit(this.dio) : super(InvitationsCountState.initial());

  Future<void> fetchCount({String? houseId}) async {
    try {
      emit(state.copyWith(loading: true, error: null));

      final res = await dio.get(
        '/members/invitations/count',
        // Nếu BE có nhận houseId thì mở dòng dưới:
        // queryParameters: houseId == null ? null : {'houseId': houseId},
      );

      final data = res.data;
      final int count = (data is Map && data['count'] != null)
          ? (data['count'] as num).toInt()
          : 0;

      emit(state.copyWith(loading: false, count: count));
    } catch (e) {
      emit(state.copyWith(
        loading: false,
        error: e.toString(),
      ));
    }
  }

  void reset() => emit(InvitationsCountState.initial());
}
