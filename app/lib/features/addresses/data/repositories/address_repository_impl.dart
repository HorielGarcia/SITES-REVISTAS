import '../../domain/entities/address.dart';
import '../../domain/repositories/address_repository.dart';
import '../datasources/address_remote_datasource.dart';
import '../dtos/address_dto.dart';

class AddressRepositoryImpl implements AddressRepository {
  AddressRepositoryImpl(this._dataSource);

  final AddressRemoteDataSource _dataSource;

  @override
  Future<List<Address>> fetchAddresses(String profileId) async {
    final addresses = await _dataSource.fetchAddresses(profileId);
    return addresses.map((a) => a.toEntity()).toList();
  }

  @override
  Future<Address> createAddress({
    required String profileId,
    required String label,
    required String street,
    required String number,
    String? complement,
    required String neighborhood,
    required String city,
    required String state,
    required String zipCode,
    double? latitude,
    double? longitude,
    bool isDefault = false,
  }) async {
    final AddressDto dto = AddressDto(
      id: '',
      profileId: profileId,
      label: label,
      street: street,
      number: number,
      complement: complement,
      neighborhood: neighborhood,
      city: city,
      state: state,
      zipCode: zipCode,
      latitude: latitude,
      longitude: longitude,
      isDefault: isDefault,
    );
    final created = await _dataSource.createAddress(dto);
    return created.toEntity();
  }

  @override
  Future<void> deleteAddress(String id) {
    return _dataSource.deleteAddress(id);
  }

  @override
  Future<void> setDefault(String profileId, String addressId) {
    return _dataSource.setDefault(profileId, addressId);
  }
}
