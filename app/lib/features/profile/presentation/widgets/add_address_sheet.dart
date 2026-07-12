import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/utils/validators.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../../../core/widgets/primary_button.dart';
import '../../../addresses/presentation/providers/address_providers.dart';
import '../../../auth/presentation/providers/auth_providers.dart';

Future<void> showAddAddressSheet(BuildContext context) {
  return showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (context) => const _AddAddressSheet(),
  );
}

class _AddAddressSheet extends ConsumerStatefulWidget {
  const _AddAddressSheet();

  @override
  ConsumerState<_AddAddressSheet> createState() => _AddAddressSheetState();
}

class _AddAddressSheetState extends ConsumerState<_AddAddressSheet> {
  final _formKey = GlobalKey<FormState>();
  final _label = TextEditingController();
  final _street = TextEditingController();
  final _number = TextEditingController();
  final _complement = TextEditingController();
  final _neighborhood = TextEditingController();
  final _city = TextEditingController();
  final _state = TextEditingController();
  final _zip = TextEditingController();
  bool _saving = false;

  @override
  void dispose() {
    for (final c in [_label, _street, _number, _complement, _neighborhood, _city, _state, _zip]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _save() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final profile = ref.read(currentProfileProvider).valueOrNull;
    if (profile == null) return;
    setState(() => _saving = true);
    try {
      await ref.read(addressRepositoryProvider).createAddress(
            profileId: profile.id,
            label: _label.text.trim(),
            street: _street.text.trim(),
            number: _number.text.trim(),
            complement: _complement.text.trim().isEmpty ? null : _complement.text.trim(),
            neighborhood: _neighborhood.text.trim(),
            city: _city.text.trim(),
            state: _state.text.trim(),
            zipCode: _zip.text.replaceAll(RegExp(r'[^0-9]'), ''),
          );
      ref.invalidate(myAddressesProvider);
      if (mounted) Navigator.of(context).pop();
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        left: 20,
        right: 20,
        top: 8,
        bottom: MediaQuery.of(context).viewInsets.bottom + 20,
      ),
      child: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('Novo endereço', style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800)),
            const SizedBox(height: 16),
            AppTextField(label: 'Apelido (ex: Casa, Trabalho)', controller: _label, validator: Validators.required),
            const SizedBox(height: 12),
            AppTextField(label: 'Rua', controller: _street, validator: Validators.required),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(child: AppTextField(label: 'Número', controller: _number, validator: Validators.required)),
                const SizedBox(width: 12),
                Expanded(child: AppTextField(label: 'Complemento', controller: _complement)),
              ],
            ),
            const SizedBox(height: 12),
            AppTextField(label: 'Bairro', controller: _neighborhood, validator: Validators.required),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(child: AppTextField(label: 'Cidade', controller: _city, validator: Validators.required)),
                const SizedBox(width: 12),
                SizedBox(width: 90, child: AppTextField(label: 'UF', controller: _state, validator: Validators.required)),
              ],
            ),
            const SizedBox(height: 12),
            AppTextField(
              label: 'CEP',
              controller: _zip,
              keyboardType: TextInputType.number,
              validator: Validators.zipCode,
            ),
            const SizedBox(height: 20),
            PrimaryButton(label: 'Salvar endereço', loading: _saving, onPressed: _save),
          ],
        ),
      ),
    );
  }
}
