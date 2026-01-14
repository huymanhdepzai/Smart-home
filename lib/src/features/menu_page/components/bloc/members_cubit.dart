import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

import '../../data/datasources/members_remote_data_source.dart';
import '../../data/models/member_model.dart';


part 'members_cubit.freezed.dart';
part 'members_state.dart';

class MembersCubit extends Cubit<MembersState> {
  final MembersRemoteDataSource remote;
  MembersCubit(this.remote) : super(const MembersState.initial());

  Future<void> fetch(String houseId) async {
    final cached = state.maybeWhen(
      loaded: (m) => m,
      loading: (c) => c,
      failure: (_, c) => c,
      orElse: () => null,
    );

    emit(MembersState.loading(cached));

    try {
      final members = await remote.getMembers(houseId);
      emit(MembersState.loaded(members));
    } catch (e) {
      emit(MembersState.failure(e.toString(), cached));
    }
  }
}
// members_cubit.dart (chỉ thêm hàm)
extension MembersActions on MembersCubit {
  Future<String?> updateRole({
    required String memberId,
    required String houseId,
    required String role, // 'ADMIN'
  }) async {
    try {
      await remote.updateRole(memberId: memberId, houseId: houseId, role: role);
      await fetch(houseId);
      return null;
    } catch (e) {
      return e.toString();
    }
  }

  Future<String?> deleteMember({
    required String memberId,
    required String houseId,
  }) async {
    try {
      await remote.deleteMember(memberId: memberId);
      await fetch(houseId);
      return null;
    } catch (e) {
      return e.toString();
    }
  }

  Future<String?> leaveHouse({required String houseId}) async {
    try {
      await remote.leaveHouse(houseId: houseId);
      return null;
    } catch (e) {
      return e.toString();
    }
  }

  Future<String?> invite({
    required String houseId,
    required String email,
    required String role, // 'ADMIN' | 'MEMBER'
  }) async {
    try {
      await remote.invite(houseId: houseId, email: email, role: role);
      await fetch(houseId);
      return null;
    } catch (e) {
      return e.toString();
    }
  }
}

