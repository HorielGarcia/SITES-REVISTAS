import 'package:equatable/equatable.dart';

class Address extends Equatable {
  const Address({
    required this.id,
    required this.profileId,
    required this.label,
    required this.street,
    required this.number,
    this.complement,
    required this.neighborhood,
    required this.city,
    required this.state,
    required this.zipCode,
    this.latitude,
    this.longitude,
    this.isDefault = false,
    this.createdAt,
  });

  final String id;
  final String profileId;
  final String label;
  final String street;
  final String number;
  final String? complement;
  final String neighborhood;
  final String city;
  final String state;
  final String zipCode;
  final double? latitude;
  final double? longitude;
  final bool isDefault;
  final DateTime? createdAt;

  String get shortAddress => '$street, $number - $neighborhood, $city/$state';

  @override
  List<Object?> get props => [id, profileId, label, street, number, complement, neighborhood, city, state, zipCode, latitude, longitude, isDefault];
}
