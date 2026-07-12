import '../entities/address.dart';

abstract class AddressRepository {
  Future<List<Address>> fetchAddresses(String profileId);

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
  });

  Future<void> deleteAddress(String id);

  Future<void> setDefault(String profileId, String addressId);
}
