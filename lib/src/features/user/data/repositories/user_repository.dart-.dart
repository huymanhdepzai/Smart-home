import '../datasources/user_remote_datasource.dart';
import '../models/user_model.dart';

class UserRepository {
  final UserRemoteDataSource remote;
  UserRepository(this.remote);

  Future<UserModel> getDetail() => remote.getDetail();
  Future<void> updateDetail({
    String? phone,
    required String fullName,
    required String passwordHash,
  }) {
    return remote.updateDetail(
      phone: phone,
      fullName: fullName,
      passwordHash: passwordHash,
    );
  }

}
