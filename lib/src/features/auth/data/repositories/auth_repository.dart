import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../../../login_screen/models/token_response.dart';
import '../datasources/auth_remote_datasource.dart';
import '../models/register_response.dart';

class AuthRepository {
  final AuthRemoteDataSource remote;
  final FlutterSecureStorage storage;

  AuthRepository({
    required this.remote,
    required this.storage,
  });

  Future<TokenResponse> login({
    required String email,
    required String password,
  }) async {
    final token = await remote.login(email: email, password: password);

    await storage.write(key: 'access_token', value: token.accessToken);
    await storage.write(key: 'token_type', value: token.tokenType);
    await storage.write(key: 'refresh_token', value: token.refreshToken);


    return token;
  }
  Future<RegisterResponse> register({
    required String email,
    required String password,
    required String fullName,
  }) {
    return remote.register(email: email, password: password, fullName: fullName);
  }

  Future<TokenResponse?> refreshToken() async {
    final refresh = await storage.read(key: 'refresh_token');
    if (refresh == null || refresh.isEmpty) return null;

    final token = await remote.refresh(refreshToken: refresh);

    await storage.write(key: 'access_token', value: token.accessToken);
    await storage.write(key: 'token_type', value: token.tokenType);
    await storage.write(key: 'refresh_token', value: token.refreshToken);

    return token;
  }
}
