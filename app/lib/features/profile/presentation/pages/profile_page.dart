import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/validators.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../../../core/widgets/primary_button.dart';
import '../../../addresses/domain/entities/address.dart';
import '../../../addresses/presentation/providers/address_providers.dart';
import '../../../auth/domain/entities/profile_entity.dart';
import '../../../auth/presentation/providers/auth_providers.dart';
import '../providers/profile_providers.dart';
import '../widgets/add_address_sheet.dart';

class ProfilePage extends ConsumerStatefulWidget {
  const ProfilePage({super.key});

  @override
  ConsumerState<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends ConsumerState<ProfilePage> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  bool _initialized = false;

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  void _initFrom(Profile profile) {
    if (_initialized) return;
    _nameController.text = profile.fullName;
    _phoneController.text = profile.phone;
    _initialized = true;
  }

  Future<void> _pickAvatar(Profile profile) async {
    final XFile? file = await ImagePicker().pickImage(source: ImageSource.gallery, imageQuality: 85);
    if (file == null) return;
    await ref.read(updateProfileControllerProvider.notifier).updateAvatar(
          profile: profile,
          bytes: await file.readAsBytes(),
          fileName: file.name,
        );
  }

  Future<void> _save(Profile profile) async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final bool ok = await ref.read(updateProfileControllerProvider.notifier).updateProfile(
          profile.copyWith(fullName: _nameController.text.trim(), phone: _phoneController.text.trim()),
        );
    if (ok && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Perfil atualizado!')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final AsyncValue<Profile?> profileAsync = ref.watch(currentProfileProvider);
    final AsyncValue<List<Address>> addressesAsync = ref.watch(myAddressesProvider);
    final bool saving = ref.watch(updateProfileControllerProvider).isLoading;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Meu perfil'),
        actions: [
          IconButton(icon: const Icon(Icons.settings_outlined), onPressed: () => context.push('/configuracoes')),
        ],
      ),
      body: profileAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => const Center(child: Text('Não foi possível carregar seu perfil.')),
        data: (profile) {
          if (profile == null) return const SizedBox.shrink();
          _initFrom(profile);
          return ListView(
            padding: const EdgeInsets.all(20),
            children: [
              Center(
                child: Stack(
                  children: [
                    CircleAvatar(
                      radius: 48,
                      backgroundColor: AppColors.graphite100,
                      backgroundImage: profile.avatarUrl != null ? NetworkImage(profile.avatarUrl!) : null,
                      child: profile.avatarUrl == null
                          ? const Icon(Icons.person_rounded, size: 44, color: AppColors.graphite500)
                          : null,
                    ),
                    Positioned(
                      right: 0,
                      bottom: 0,
                      child: InkWell(
                        onTap: () => _pickAvatar(profile),
                        child: const CircleAvatar(
                          radius: 16,
                          backgroundColor: AppColors.primary,
                          child: Icon(Icons.camera_alt_rounded, color: Colors.white, size: 16),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              Form(
                key: _formKey,
                child: Column(
                  children: [
                    AppTextField(label: 'Nome completo', controller: _nameController, validator: Validators.fullName),
                    const SizedBox(height: 14),
                    AppTextField(label: 'Telefone', controller: _phoneController, validator: Validators.phone),
                    const SizedBox(height: 14),
                    AppTextField(label: 'E-mail', controller: TextEditingController(text: profile.email), enabled: false),
                    const SizedBox(height: 20),
                    PrimaryButton(label: 'Salvar alterações', loading: saving, onPressed: () => _save(profile)),
                  ],
                ),
              ),
              const SizedBox(height: 32),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Meus endereços', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800)),
                  TextButton.icon(
                    onPressed: () => showAddAddressSheet(context),
                    icon: const Icon(Icons.add_rounded),
                    label: const Text('Novo'),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              addressesAsync.when(
                loading: () => const Padding(padding: EdgeInsets.all(12), child: LinearProgressIndicator()),
                error: (e, _) => const Text('Não foi possível carregar seus endereços.'),
                data: (addresses) {
                  if (addresses.isEmpty) {
                    return const Padding(
                      padding: EdgeInsets.symmetric(vertical: 12),
                      child: Text('Você ainda não tem endereços cadastrados.', style: TextStyle(color: AppColors.graphite500)),
                    );
                  }
                  return Column(
                    children: [
                      for (final Address address in addresses)
                        Card(
                          child: ListTile(
                            leading: Icon(
                              address.isDefault ? Icons.star_rounded : Icons.location_on_outlined,
                              color: address.isDefault ? AppColors.accent : AppColors.graphite500,
                            ),
                            title: Text(address.label, style: const TextStyle(fontWeight: FontWeight.w700)),
                            subtitle: Text(address.shortAddress),
                            trailing: PopupMenuButton<String>(
                              onSelected: (value) async {
                                if (value == 'default') {
                                  await ref.read(addressRepositoryProvider).setDefault(profile.id, address.id);
                                } else if (value == 'delete') {
                                  await ref.read(addressRepositoryProvider).deleteAddress(address.id);
                                }
                                ref.invalidate(myAddressesProvider);
                              },
                              itemBuilder: (context) => [
                                if (!address.isDefault)
                                  const PopupMenuItem(value: 'default', child: Text('Tornar padrão')),
                                const PopupMenuItem(value: 'delete', child: Text('Excluir')),
                              ],
                            ),
                          ),
                        ),
                    ],
                  );
                },
              ),
            ],
          );
        },
      ),
    );
  }
}
