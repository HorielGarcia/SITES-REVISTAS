import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../auth/domain/entities/profile_entity.dart';
import '../../../auth/presentation/providers/auth_providers.dart';

class UpdateProfileController extends AsyncNotifier<void> {
  @override
  Future<void> build() async {}

  Future<bool> updateProfile(Profile profile) async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() => ref.read(authRepositoryProvider).updateProfile(profile));
    if (!state.hasError) {
      ref.invalidate(currentProfileProvider);
    }
    return !state.hasError;
  }

  Future<bool> updateAvatar({required Profile profile, required List<int> bytes, required String fileName}) async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() async {
      final String url = await ref
          .read(authRepositoryProvider)
          .uploadAvatar(profileId: profile.id, bytes: bytes, fileName: fileName);
      await ref.read(authRepositoryProvider).updateProfile(profile.copyWith(avatarUrl: url));
    });
    if (!state.hasError) {
      ref.invalidate(currentProfileProvider);
    }
    return !state.hasError;
  }
}

final AsyncNotifierProvider<UpdateProfileController, void> updateProfileControllerProvider =
    AsyncNotifierProvider<UpdateProfileController, void>(UpdateProfileController.new);
