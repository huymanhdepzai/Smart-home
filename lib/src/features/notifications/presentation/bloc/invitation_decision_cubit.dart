import 'package:flutter_bloc/flutter_bloc.dart';

import '../../data/datasource/invitations_remote_data_source.dart';

abstract class InvitationDecisionState {}

class InvitationDecisionIdle extends InvitationDecisionState {}

class InvitationDecisionLoading extends InvitationDecisionState {}

class InvitationDecisionSuccess extends InvitationDecisionState {
  final String message;
  InvitationDecisionSuccess(this.message);
}

class InvitationDecisionFailure extends InvitationDecisionState {
  final String message;
  InvitationDecisionFailure(this.message);
}

class InvitationDecisionCubit extends Cubit<InvitationDecisionState> {
  final InvitationsRemoteDataSource remote;
  InvitationDecisionCubit(this.remote) : super(InvitationDecisionIdle());

  Future<void> accept(String memberId) async {
    try {
      emit(InvitationDecisionLoading());
      final msg = await remote.acceptInvitation(memberId);
      emit(InvitationDecisionSuccess(msg));
    } catch (e) {
      emit(InvitationDecisionFailure(e.toString()));
    }
  }

  Future<void> reject(String memberId) async {
    try {
      emit(InvitationDecisionLoading());
      final msg = await remote.rejectInvitation(memberId);
      emit(InvitationDecisionSuccess(msg));
    } catch (e) {
      emit(InvitationDecisionFailure(e.toString()));
    }
  }
}
