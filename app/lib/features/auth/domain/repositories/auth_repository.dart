import '../../../../core/enums.dart';
import '../entities/profile_entity.dart';

abstract class AuthRepository {
  Future<void> signIn({required String email, required String password});

  Future<void> signUp({
    required String fullName,
    required String email,
    required String phone,
    required String password,
    required UserRole role,
  });

  Future<void> sendPasswordResetEmail(String email);

  Future<void> signOut();

  Future<Profile?> fetchCurrentProfile();

  Future<Profile> updateProfile(Profile profile);

  Future<String> uploadAvatar({required String profileId, required List<int> bytes, required String fileName});

  bool get isAuthenticated;
}
