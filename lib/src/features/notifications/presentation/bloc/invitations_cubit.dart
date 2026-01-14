import 'package:flutter_bloc/flutter_bloc.dart';
import '../../data/datasource/invitations_remote_data_source.dart';
import '../../data/models/invitation_model.dart';

abstract class InvitationsState {}

class InvitationsInitial extends InvitationsState {}

class InvitationsLoading extends InvitationsState {}

class InvitationsLoaded extends InvitationsState {
  final List<InvitationModel> items;
  InvitationsLoaded(this.items);
}

class InvitationsFailure extends InvitationsState {
  final String message;
  InvitationsFailure(this.message);
}

class InvitationsCubit extends Cubit<InvitationsState> {
  final InvitationsRemoteDataSource remote;

  InvitationsCubit(this.remote) : super(InvitationsInitial());

  Future<void> fetch() async {
    try {
      emit(InvitationsLoading());
      final items = await remote.fetchInvitations();
      emit(InvitationsLoaded(items));
    } catch (e) {
      emit(InvitationsFailure(e.toString()));
    }
  }
}
