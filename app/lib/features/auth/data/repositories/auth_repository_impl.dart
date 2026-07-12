import '../../../../core/enums.dart';
import '../../domain/entities/profile_entity.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/auth_remote_datasource.dart';
import '../dtos/profile_dto.dart';

class AuthRepositoryImpl implements AuthRepository {
  AuthRepositoryImpl(this._dataSource);

  final AuthRemoteDataSource _dataSource;

  @override
  bool get isAuthenticated => _dataSource.isAuthenticated;

  @override
  Future<void> signIn({required String email, required String password}) {
    return _dataSource.signIn(email: email, password: password);
  }

  @override
  Future<void> signUp({
    required String fullName,
    required String email,
    required String phone,
    required String password,
    required UserRole role,
  }) {
    return _dataSource.signUp(
      fullName: fullName,
      email: email,
      phone: phone,
      password: password,
      role: role,
    );
  }

  @override
  Future<void> sendPasswordResetEmail(String email) {
    return _dataSource.sendPasswordResetEmail(email);
  }

  @override
  Future<void> signOut() {
    return _dataSource.signOut();
  }

  @override
  Future<Profile?> fetchCurrentProfile() async {
    final ProfileDto? dto = await _dataSource.fetchCurrentProfile();
    return dto?.toEntity();
  }

  @override
  Future<Profile> updateProfile(Profile profile) async {
    final ProfileDto dto = ProfileDto(
      id: profile.id,
      fullName: profile.fullName,
      email: profile.email,
      phone: profile.phone,
      role: profile.role.toDb,
      avatarUrl: profile.avatarUrl,
      isActive: profile.isActive,
    );
    final ProfileDto updated = await _dataSource.updateProfile(dto);
    return updated.toEntity();
  }

  @override
  Future<String> uploadAvatar({required String profileId, required List<int> bytes, required String fileName}) {
    return _dataSource.uploadAvatar(profileId: profileId, bytes: bytes, fileName: fileName);
  }
}
