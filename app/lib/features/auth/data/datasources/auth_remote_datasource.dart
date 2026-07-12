import 'dart:typed_data';

import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:uuid/uuid.dart';

import '../../../../core/enums.dart';
import '../dtos/profile_dto.dart';

const Uuid _uuid = Uuid();

class AuthException implements Exception {
  AuthException(this.message);
  final String message;

  @override
  String toString() => message;
}

class AuthRemoteDataSource {
  AuthRemoteDataSource(this._client);

  final SupabaseClient _client;

  bool get isAuthenticated => _client.auth.currentSession != null;

  Future<void> signIn({required String email, required String password}) async {
    try {
      await _client.auth.signInWithPassword(email: email, password: password);
    } on AuthApiException catch (e) {
      throw AuthException(_translateAuthError(e.message));
    }
  }

  Future<void> signUp({
    required String fullName,
    required String email,
    required String phone,
    required String password,
    required UserRole role,
  }) async {
    AuthResponse response;
    try {
      response = await _client.auth.signUp(email: email, password: password);
    } on AuthApiException catch (e) {
      throw AuthException(_translateAuthError(e.message));
    }

    final User? user = response.user;
    if (user == null) {
      throw AuthException('Não foi possível criar a conta. Tente novamente.');
    }

    // Garante uma sessão ativa para que as políticas de RLS (auth.uid())
    // permitam a inserção do próprio perfil logo em seguida.
    if (response.session == null) {
      try {
        await _client.auth.signInWithPassword(email: email, password: password);
      } on AuthApiException {
        // Projeto pode exigir confirmação de e-mail; o perfil ainda assim
        // é criado abaixo usando o `user.id` retornado pelo signUp.
      }
    }

    await _client.from('profiles').insert({
      'id': user.id,
      'full_name': fullName,
      'email': email,
      'phone': phone,
      'role': role.toDb,
    });

    switch (role) {
      case UserRole.customer:
        await _client.from('customers').insert({'profile_id': user.id});
        break;
      case UserRole.professional:
        await _client.from('professionals').insert({'profile_id': user.id});
        break;
      case UserRole.company:
        await _client.from('companies').insert({'profile_id': user.id});
        break;
      case UserRole.admin:
        break;
    }
  }

  Future<void> sendPasswordResetEmail(String email) async {
    try {
      await _client.auth.resetPasswordForEmail(email);
    } on AuthApiException catch (e) {
      throw AuthException(_translateAuthError(e.message));
    }
  }

  Future<void> signOut() async {
    await _client.auth.signOut();
  }

  Future<ProfileDto?> fetchCurrentProfile() async {
    final User? user = _client.auth.currentUser;
    if (user == null) return null;
    final Map<String, dynamic>? row =
        await _client.from('profiles').select().eq('id', user.id).maybeSingle();
    if (row == null) return null;
    return ProfileDto.fromJson(row);
  }

  Future<ProfileDto> updateProfile(ProfileDto dto) async {
    final Map<String, dynamic> row = await _client
        .from('profiles')
        .update(dto.toJson()..remove('id'))
        .eq('id', dto.id)
        .select()
        .single();
    return ProfileDto.fromJson(row);
  }

  Future<String> uploadAvatar({required String profileId, required List<int> bytes, required String fileName}) async {
    final String extension = fileName.contains('.') ? fileName.split('.').last : 'jpg';
    final String path = '$profileId/${_uuid.v4()}.$extension';
    await _client.storage.from('avatars').uploadBinary(
          path,
          Uint8List.fromList(bytes),
          fileOptions: const FileOptions(contentType: 'image/jpeg', upsert: true),
        );
    return _client.storage.from('avatars').getPublicUrl(path);
  }

  String _translateAuthError(String message) {
    final String lower = message.toLowerCase();
    if (lower.contains('invalid login credentials')) {
      return 'E-mail ou senha incorretos.';
    }
    if (lower.contains('already registered') || lower.contains('already exists')) {
      return 'Já existe uma conta com este e-mail.';
    }
    if (lower.contains('email not confirmed')) {
      return 'Confirme seu e-mail antes de entrar.';
    }
    return 'Não foi possível concluir a operação. Tente novamente.';
  }
}
