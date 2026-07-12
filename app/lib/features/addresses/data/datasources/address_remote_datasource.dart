import 'package:supabase_flutter/supabase_flutter.dart';

import '../dtos/address_dto.dart';

class AddressRemoteDataSource {
  AddressRemoteDataSource(this._client);

  final SupabaseClient _client;

  Future<List<AddressDto>> fetchAddresses(String profileId) async {
    final List<Map<String, dynamic>> rows = await _client
        .from('addresses')
        .select()
        .eq('profile_id', profileId)
        .order('is_default', ascending: false)
        .order('created_at', ascending: false);
    return rows.map(AddressDto.fromJson).toList();
  }

  Future<AddressDto> createAddress(AddressDto dto) async {
    final Map<String, dynamic> row =
        await _client.from('addresses').insert(dto.toInsertJson()).select().single();
    return AddressDto.fromJson(row);
  }

  Future<void> deleteAddress(String id) async {
    await _client.from('addresses').delete().eq('id', id);
  }

  Future<void> setDefault(String profileId, String addressId) async {
    await _client.from('addresses').update({'is_default': false}).eq('profile_id', profileId);
    await _client.from('addresses').update({'is_default': true}).eq('id', addressId);
    await _client.from('customers').update({'default_address_id': addressId}).eq('profile_id', profileId);
  }
}
