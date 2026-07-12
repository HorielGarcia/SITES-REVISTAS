import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';

import '../../../../core/enums.dart';
import '../../../addresses/domain/entities/address.dart';
import '../../../addresses/presentation/providers/address_providers.dart';
import '../../../auth/presentation/providers/auth_providers.dart';
import '../../../categories/domain/entities/category.dart';
import '../../domain/entities/order_entity.dart';
import '../../domain/repositories/order_repository.dart';
import 'order_providers.dart';

class PickedMedia {
  const PickedMedia({required this.file, required this.mediaType});
  final XFile file;
  final MediaType mediaType;
}

class NewAddressForm {
  const NewAddressForm({
    this.label = '',
    this.street = '',
    this.number = '',
    this.complement = '',
    this.neighborhood = '',
    this.city = '',
    this.state = '',
    this.zipCode = '',
    this.latitude,
    this.longitude,
  });

  final String label;
  final String street;
  final String number;
  final String complement;
  final String neighborhood;
  final String city;
  final String state;
  final String zipCode;
  final double? latitude;
  final double? longitude;

  bool get isValid =>
      label.trim().isNotEmpty &&
      street.trim().isNotEmpty &&
      number.trim().isNotEmpty &&
      neighborhood.trim().isNotEmpty &&
      city.trim().isNotEmpty &&
      state.trim().isNotEmpty &&
      zipCode.trim().length == 8;

  NewAddressForm copyWith({
    String? label,
    String? street,
    String? number,
    String? complement,
    String? neighborhood,
    String? city,
    String? state,
    String? zipCode,
    double? latitude,
    double? longitude,
  }) {
    return NewAddressForm(
      label: label ?? this.label,
      street: street ?? this.street,
      number: number ?? this.number,
      complement: complement ?? this.complement,
      neighborhood: neighborhood ?? this.neighborhood,
      city: city ?? this.city,
      state: state ?? this.state,
      zipCode: zipCode ?? this.zipCode,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
    );
  }
}

class AbrirChamadoState {
  const AbrirChamadoState({
    this.step = 0,
    this.category,
    this.description = '',
    this.media = const [],
    this.selectedAddress,
    this.useNewAddress = false,
    this.newAddress = const NewAddressForm(),
    this.scheduledAt,
    this.urgency = UrgencyLevel.normal,
    this.submitting = false,
    this.error,
    this.createdOrder,
  });

  final int step;
  final Category? category;
  final String description;
  final List<PickedMedia> media;
  final Address? selectedAddress;
  final bool useNewAddress;
  final NewAddressForm newAddress;
  final DateTime? scheduledAt;
  final UrgencyLevel urgency;
  final bool submitting;
  final String? error;
  final Order? createdOrder;

  bool get canGoToDescriptionStep => category != null;

  bool get canGoToAddressStep => description.trim().length >= 10;

  bool get canGoToScheduleStep => useNewAddress ? newAddress.isValid : selectedAddress != null;

  bool get canSubmit => canGoToDescriptionStep && canGoToAddressStep && canGoToScheduleStep;

  AbrirChamadoState copyWith({
    int? step,
    Category? category,
    String? description,
    List<PickedMedia>? media,
    Address? selectedAddress,
    bool? useNewAddress,
    NewAddressForm? newAddress,
    DateTime? scheduledAt,
    bool clearScheduledAt = false,
    UrgencyLevel? urgency,
    bool? submitting,
    String? error,
    bool clearError = false,
    Order? createdOrder,
  }) {
    return AbrirChamadoState(
      step: step ?? this.step,
      category: category ?? this.category,
      description: description ?? this.description,
      media: media ?? this.media,
      selectedAddress: selectedAddress ?? this.selectedAddress,
      useNewAddress: useNewAddress ?? this.useNewAddress,
      newAddress: newAddress ?? this.newAddress,
      scheduledAt: clearScheduledAt ? null : (scheduledAt ?? this.scheduledAt),
      urgency: urgency ?? this.urgency,
      submitting: submitting ?? this.submitting,
      error: clearError ? null : (error ?? this.error),
      createdOrder: createdOrder ?? this.createdOrder,
    );
  }
}

class AbrirChamadoController extends Notifier<AbrirChamadoState> {
  @override
  AbrirChamadoState build() => const AbrirChamadoState();

  void reset() => state = const AbrirChamadoState();

  void setCategory(Category category) => state = state.copyWith(category: category, clearError: true);

  void setDescription(String value) => state = state.copyWith(description: value, clearError: true);

  void addMedia(PickedMedia media) {
    state = state.copyWith(media: [...state.media, media]);
  }

  void removeMediaAt(int index) {
    final List<PickedMedia> updated = [...state.media]..removeAt(index);
    state = state.copyWith(media: updated);
  }

  void selectAddress(Address address) {
    state = state.copyWith(selectedAddress: address, useNewAddress: false, clearError: true);
  }

  void toggleNewAddress(bool value) {
    state = state.copyWith(useNewAddress: value, clearError: true);
  }

  void updateNewAddress(NewAddressForm form) {
    state = state.copyWith(newAddress: form, clearError: true);
  }

  void setUrgency(UrgencyLevel urgency) => state = state.copyWith(urgency: urgency);

  void setScheduledAt(DateTime? value) {
    if (value == null) {
      state = state.copyWith(clearScheduledAt: true);
    } else {
      state = state.copyWith(scheduledAt: value);
    }
  }

  void goToStep(int step) => state = state.copyWith(step: step);

  void nextStep() => state = state.copyWith(step: state.step + 1);

  void previousStep() {
    if (state.step > 0) state = state.copyWith(step: state.step - 1);
  }

  Future<bool> submit() async {
    if (!state.canSubmit) {
      state = state.copyWith(error: 'Preencha todas as etapas antes de confirmar.');
      return false;
    }
    state = state.copyWith(submitting: true, clearError: true);
    try {
      final profile = await ref.read(currentProfileProvider.future);
      if (profile == null) throw Exception('Usuário não autenticado.');

      String addressId;
      if (state.useNewAddress) {
        final Address created = await ref.read(addressRepositoryProvider).createAddress(
              profileId: profile.id,
              label: state.newAddress.label,
              street: state.newAddress.street,
              number: state.newAddress.number,
              complement: state.newAddress.complement.isEmpty ? null : state.newAddress.complement,
              neighborhood: state.newAddress.neighborhood,
              city: state.newAddress.city,
              state: state.newAddress.state,
              zipCode: state.newAddress.zipCode,
              latitude: state.newAddress.latitude,
              longitude: state.newAddress.longitude,
            );
        addressId = created.id;
        ref.invalidate(myAddressesProvider);
      } else {
        addressId = state.selectedAddress!.id;
      }

      final OrderRepository repository = ref.read(orderRepositoryProvider);
      final Order created = await repository.createOrder(
        customerId: profile.id,
        categoryId: state.category!.id,
        addressId: addressId,
        description: state.description.trim(),
        urgency: state.urgency,
        scheduledAt: state.scheduledAt,
      );

      if (state.media.isNotEmpty) {
        final List<NewOrderMedia> media = [];
        for (final PickedMedia picked in state.media) {
          media.add(NewOrderMedia(
            bytes: await picked.file.readAsBytes(),
            fileName: picked.file.name,
            mediaType: picked.mediaType,
          ));
        }
        await repository.uploadServiceMedia(orderId: created.id, media: media);
      }

      state = state.copyWith(submitting: false, createdOrder: created);
      return true;
    } catch (error) {
      state = state.copyWith(submitting: false, error: 'Não foi possível abrir o chamado. Tente novamente.');
      return false;
    }
  }
}

final NotifierProvider<AbrirChamadoController, AbrirChamadoState> abrirChamadoControllerProvider =
    NotifierProvider<AbrirChamadoController, AbrirChamadoState>(AbrirChamadoController.new);
