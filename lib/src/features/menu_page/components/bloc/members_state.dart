part of 'members_cubit.dart';

@freezed
class MembersState with _$MembersState {
  const factory MembersState.initial() = _Initial;

  const factory MembersState.loading([List<MemberModel>? cached]) = _Loading;

  const factory MembersState.loaded(List<MemberModel> members) = _Loaded;

  const factory MembersState.failure(String message, [List<MemberModel>? cached]) =
  _Failure;
}
