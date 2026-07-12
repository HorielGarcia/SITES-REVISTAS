import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';

import '../../../../core/enums.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/category_icons.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../../../core/widgets/empty_state.dart';
import '../../../../core/widgets/error_view.dart';
import '../../../../core/widgets/primary_button.dart';
import '../../../addresses/domain/entities/address.dart';
import '../../../addresses/presentation/providers/address_providers.dart';
import '../../../categories/domain/entities/category.dart';
import '../../../categories/presentation/providers/category_providers.dart';
import '../providers/abrir_chamado_providers.dart';

const List<String> _stepTitles = ['Categoria', 'Descrição', 'Endereço', 'Agendamento', 'Confirmar'];

class AbrirChamadoPage extends ConsumerWidget {
  const AbrirChamadoPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AbrirChamadoState wizard = ref.watch(abrirChamadoControllerProvider);
    final AbrirChamadoController controller = ref.read(abrirChamadoControllerProvider.notifier);

    if (wizard.createdOrder != null) {
      return _SuccessStep(orderId: wizard.createdOrder!.id, onDone: () {
        controller.reset();
        context.go('/chamados');
      });
    }

    return Scaffold(
      appBar: AppBar(
        title: Text('Abrir chamado · ${_stepTitles[wizard.step]}'),
        leading: IconButton(
          icon: const Icon(Icons.close_rounded),
          onPressed: () {
            controller.reset();
            context.pop();
          },
        ),
      ),
      body: Column(
        children: [
          _StepProgress(step: wizard.step, total: _stepTitles.length),
          Expanded(
            child: switch (wizard.step) {
              0 => const _CategoryStep(),
              1 => const _DescriptionStep(),
              2 => const _AddressStep(),
              3 => const _ScheduleStep(),
              _ => const _ConfirmStep(),
            },
          ),
        ],
      ),
    );
  }
}

class _StepProgress extends StatelessWidget {
  const _StepProgress({required this.step, required this.total});
  final int step;
  final int total;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
      child: Row(
        children: List.generate(total, (i) {
          return Expanded(
            child: Container(
              margin: EdgeInsets.only(right: i == total - 1 ? 0 : 4),
              height: 5,
              decoration: BoxDecoration(
                color: i <= step ? AppColors.primary : AppColors.graphite100,
                borderRadius: BorderRadius.circular(4),
              ),
            ),
          );
        }),
      ),
    );
  }
}

class _WizardFooter extends StatelessWidget {
  const _WizardFooter({
    required this.onNext,
    this.nextLabel = 'Continuar',
    this.onBack,
    this.loading = false,
  });

  final VoidCallback? onNext;
  final VoidCallback? onBack;
  final String nextLabel;
  final bool loading;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
      child: Row(
        children: [
          if (onBack != null) ...[
            Expanded(child: PrimaryButton(label: 'Voltar', outlined: true, onPressed: onBack)),
            const SizedBox(width: 12),
          ],
          Expanded(
            flex: 2,
            child: PrimaryButton(label: nextLabel, loading: loading, onPressed: onNext),
          ),
        ],
      ),
    );
  }
}

class _CategoryStep extends ConsumerWidget {
  const _CategoryStep();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AsyncValue<List<Category>> categoriesAsync = ref.watch(categoriesProvider);
    final AbrirChamadoState wizard = ref.watch(abrirChamadoControllerProvider);
    final AbrirChamadoController controller = ref.read(abrirChamadoControllerProvider.notifier);

    return Column(
      children: [
        Expanded(
          child: categoriesAsync.when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (e, _) => ErrorView(onRetry: () => ref.invalidate(categoriesProvider)),
            data: (categories) {
              if (categories.isEmpty) {
                return const EmptyState(title: 'Nenhuma categoria disponível');
              }
              return GridView.builder(
                padding: const EdgeInsets.all(16),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 3,
                  mainAxisSpacing: 12,
                  crossAxisSpacing: 12,
                  childAspectRatio: 0.95,
                ),
                itemCount: categories.length,
                itemBuilder: (context, index) {
                  final Category category = categories[index];
                  final bool selected = wizard.category?.id == category.id;
                  return InkWell(
                    borderRadius: BorderRadius.circular(18),
                    onTap: () => controller.setCategory(category),
                    child: Container(
                      decoration: BoxDecoration(
                        color: selected
                            ? Theme.of(context).colorScheme.primary.withValues(alpha: 0.12)
                            : Theme.of(context).cardTheme.color,
                        border: Border.all(
                          color: selected ? Theme.of(context).colorScheme.primary : AppColors.graphite100,
                          width: selected ? 2 : 1,
                        ),
                        borderRadius: BorderRadius.circular(18),
                      ),
                      padding: const EdgeInsets.all(10),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(categoryIcon(category.slug), size: 28, color: Theme.of(context).colorScheme.primary),
                          const SizedBox(height: 8),
                          Text(
                            category.name,
                            textAlign: TextAlign.center,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              );
            },
          ),
        ),
        _WizardFooter(onNext: wizard.canGoToDescriptionStep ? controller.nextStep : null),
      ],
    );
  }
}

class _DescriptionStep extends ConsumerStatefulWidget {
  const _DescriptionStep();

  @override
  ConsumerState<_DescriptionStep> createState() => _DescriptionStepState();
}

class _DescriptionStepState extends ConsumerState<_DescriptionStep> {
  final ImagePicker _picker = ImagePicker();
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: ref.read(abrirChamadoControllerProvider).description);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _pickPhoto() async {
    final XFile? file = await _picker.pickImage(source: ImageSource.gallery, imageQuality: 80);
    if (file != null) {
      ref.read(abrirChamadoControllerProvider.notifier).addMedia(PickedMedia(file: file, mediaType: MediaType.photo));
    }
  }

  Future<void> _pickVideo() async {
    final XFile? file = await _picker.pickVideo(source: ImageSource.gallery, maxDuration: const Duration(seconds: 60));
    if (file != null) {
      ref.read(abrirChamadoControllerProvider.notifier).addMedia(PickedMedia(file: file, mediaType: MediaType.video));
    }
  }

  @override
  Widget build(BuildContext context) {
    final AbrirChamadoState wizard = ref.watch(abrirChamadoControllerProvider);
    final AbrirChamadoController controller = ref.read(abrirChamadoControllerProvider.notifier);

    return Column(
      children: [
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('O que está acontecendo?', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800)),
                const SizedBox(height: 6),
                const Text('Descreva o problema com detalhes para o profissional entender o serviço.',
                    style: TextStyle(color: AppColors.graphite500)),
                const SizedBox(height: 16),
                AppTextField(
                  label: 'Descrição do problema',
                  controller: _controller,
                  maxLines: 5,
                  onChanged: controller.setDescription,
                ),
                const SizedBox(height: 24),
                Text('Fotos e vídeos (opcional)', style: Theme.of(context).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w800)),
                const SizedBox(height: 4),
                const Text('Ajuda o profissional a entender melhor o serviço antes de chegar.',
                    style: TextStyle(color: AppColors.graphite500, fontSize: 12.5)),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: _pickPhoto,
                        icon: const Icon(Icons.add_a_photo_outlined),
                        label: const Text('Foto'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: _pickVideo,
                        icon: const Icon(Icons.videocam_outlined),
                        label: const Text('Vídeo'),
                      ),
                    ),
                  ],
                ),
                if (wizard.media.isNotEmpty) ...[
                  const SizedBox(height: 16),
                  Wrap(
                    spacing: 10,
                    runSpacing: 10,
                    children: [
                      for (int i = 0; i < wizard.media.length; i++)
                        _MediaThumb(media: wizard.media[i], onRemove: () => controller.removeMediaAt(i)),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ),
        _WizardFooter(
          onBack: controller.previousStep,
          onNext: wizard.canGoToAddressStep ? controller.nextStep : null,
        ),
      ],
    );
  }
}

class _MediaThumb extends StatelessWidget {
  const _MediaThumb({required this.media, required this.onRemove});
  final PickedMedia media;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Container(
          width: 76,
          height: 76,
          decoration: BoxDecoration(
            color: AppColors.graphite100,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(
            media.mediaType == MediaType.video ? Icons.videocam_rounded : Icons.image_rounded,
            color: AppColors.graphite500,
          ),
        ),
        Positioned(
          top: -6,
          right: -6,
          child: IconButton(
            icon: const Icon(Icons.cancel_rounded, color: AppColors.danger, size: 20),
            onPressed: onRemove,
          ),
        ),
      ],
    );
  }
}

class _AddressStep extends ConsumerStatefulWidget {
  const _AddressStep();

  @override
  ConsumerState<_AddressStep> createState() => _AddressStepState();
}

class _AddressStepState extends ConsumerState<_AddressStep> {
  final _labelController = TextEditingController();
  final _streetController = TextEditingController();
  final _numberController = TextEditingController();
  final _complementController = TextEditingController();
  final _neighborhoodController = TextEditingController();
  final _cityController = TextEditingController();
  final _stateController = TextEditingController();
  final _zipController = TextEditingController();

  void _syncForm() {
    ref.read(abrirChamadoControllerProvider.notifier).updateNewAddress(NewAddressForm(
          label: _labelController.text,
          street: _streetController.text,
          number: _numberController.text,
          complement: _complementController.text,
          neighborhood: _neighborhoodController.text,
          city: _cityController.text,
          state: _stateController.text,
          zipCode: _zipController.text.replaceAll(RegExp(r'[^0-9]'), ''),
        ));
  }

  @override
  void dispose() {
    _labelController.dispose();
    _streetController.dispose();
    _numberController.dispose();
    _complementController.dispose();
    _neighborhoodController.dispose();
    _cityController.dispose();
    _stateController.dispose();
    _zipController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final AsyncValue<List<Address>> addressesAsync = ref.watch(myAddressesProvider);
    final AbrirChamadoState wizard = ref.watch(abrirChamadoControllerProvider);
    final AbrirChamadoController controller = ref.read(abrirChamadoControllerProvider.notifier);

    return Column(
      children: [
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Onde é o serviço?', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800)),
                const SizedBox(height: 12),
                addressesAsync.when(
                  loading: () => const Padding(
                    padding: EdgeInsets.symmetric(vertical: 12),
                    child: LinearProgressIndicator(),
                  ),
                  error: (e, _) => const Text('Não foi possível carregar seus endereços.'),
                  data: (addresses) {
                    if (addresses.isEmpty) return const SizedBox.shrink();
                    return Column(
                      children: [
                        for (final Address address in addresses)
                          RadioListTile<String>(
                            contentPadding: EdgeInsets.zero,
                            value: address.id,
                            groupValue: wizard.useNewAddress ? null : wizard.selectedAddress?.id,
                            title: Text(address.label, style: const TextStyle(fontWeight: FontWeight.w700)),
                            subtitle: Text(address.shortAddress),
                            onChanged: (_) => controller.selectAddress(address),
                          ),
                      ],
                    );
                  },
                ),
                CheckboxListTile(
                  contentPadding: EdgeInsets.zero,
                  value: wizard.useNewAddress,
                  title: const Text('Cadastrar novo endereço', style: TextStyle(fontWeight: FontWeight.w700)),
                  onChanged: (v) => controller.toggleNewAddress(v ?? false),
                ),
                if (wizard.useNewAddress) ...[
                  const SizedBox(height: 8),
                  AppTextField(label: 'Apelido (ex: Casa, Trabalho)', controller: _labelController, onChanged: (_) => _syncForm()),
                  const SizedBox(height: 12),
                  AppTextField(label: 'Rua', controller: _streetController, onChanged: (_) => _syncForm()),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(child: AppTextField(label: 'Número', controller: _numberController, onChanged: (_) => _syncForm())),
                      const SizedBox(width: 12),
                      Expanded(child: AppTextField(label: 'Complemento', controller: _complementController, onChanged: (_) => _syncForm())),
                    ],
                  ),
                  const SizedBox(height: 12),
                  AppTextField(label: 'Bairro', controller: _neighborhoodController, onChanged: (_) => _syncForm()),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(child: AppTextField(label: 'Cidade', controller: _cityController, onChanged: (_) => _syncForm())),
                      const SizedBox(width: 12),
                      SizedBox(width: 90, child: AppTextField(label: 'UF', controller: _stateController, onChanged: (_) => _syncForm())),
                    ],
                  ),
                  const SizedBox(height: 12),
                  AppTextField(
                    label: 'CEP',
                    controller: _zipController,
                    keyboardType: TextInputType.number,
                    onChanged: (_) => _syncForm(),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    // A localização precisa (lat/lng) fica opcional aqui:
                    // um seletor de mapa real (Google Maps/Places) entraria
                    // nesta etapa em uma fase futura.
                    'Neste momento não usamos um seletor de mapa — a localização exata é opcional e pode ser refinada depois.',
                    style: TextStyle(color: AppColors.graphite500, fontSize: 12),
                  ),
                ],
              ],
            ),
          ),
        ),
        _WizardFooter(
          onBack: controller.previousStep,
          onNext: wizard.canGoToScheduleStep ? controller.nextStep : null,
        ),
      ],
    );
  }
}

class _ScheduleStep extends ConsumerWidget {
  const _ScheduleStep();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AbrirChamadoState wizard = ref.watch(abrirChamadoControllerProvider);
    final AbrirChamadoController controller = ref.read(abrirChamadoControllerProvider.notifier);

    return Column(
      children: [
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Qual a urgência?', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800)),
                const SizedBox(height: 12),
                for (final UrgencyLevel level in UrgencyLevel.values)
                  RadioListTile<UrgencyLevel>(
                    contentPadding: EdgeInsets.zero,
                    value: level,
                    groupValue: wizard.urgency,
                    title: Text(level.label, style: const TextStyle(fontWeight: FontWeight.w700)),
                    subtitle: Text(level.description),
                    onChanged: (v) => controller.setUrgency(v ?? UrgencyLevel.normal),
                  ),
                const SizedBox(height: 20),
                Text('Melhor data (opcional)', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800)),
                const SizedBox(height: 8),
                OutlinedButton.icon(
                  icon: const Icon(Icons.calendar_today_outlined),
                  label: Text(wizard.scheduledAt == null ? 'Escolher data' : Formatters.dateTime(wizard.scheduledAt)),
                  onPressed: () async {
                    final DateTime? date = await showDatePicker(
                      context: context,
                      firstDate: DateTime.now(),
                      lastDate: DateTime.now().add(const Duration(days: 60)),
                      initialDate: DateTime.now(),
                    );
                    if (date == null) return;
                    if (!context.mounted) return;
                    final TimeOfDay? time = await showTimePicker(context: context, initialTime: TimeOfDay.now());
                    final DateTime combined = DateTime(date.year, date.month, date.day, time?.hour ?? 9, time?.minute ?? 0);
                    controller.setScheduledAt(combined);
                  },
                ),
                if (wizard.scheduledAt != null)
                  TextButton(onPressed: () => controller.setScheduledAt(null), child: const Text('Remover data')),
              ],
            ),
          ),
        ),
        _WizardFooter(onBack: controller.previousStep, onNext: controller.nextStep),
      ],
    );
  }
}

class _ConfirmStep extends ConsumerWidget {
  const _ConfirmStep();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AbrirChamadoState wizard = ref.watch(abrirChamadoControllerProvider);
    final AbrirChamadoController controller = ref.read(abrirChamadoControllerProvider.notifier);

    final String addressLine = wizard.useNewAddress
        ? '${wizard.newAddress.street}, ${wizard.newAddress.number} - ${wizard.newAddress.neighborhood}, ${wizard.newAddress.city}/${wizard.newAddress.state}'
        : (wizard.selectedAddress?.shortAddress ?? '—');

    return Column(
      children: [
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Revise seu chamado', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800)),
                const SizedBox(height: 16),
                _SummaryTile(icon: Icons.category_outlined, title: 'Categoria', value: wizard.category?.name ?? '—'),
                _SummaryTile(icon: Icons.description_outlined, title: 'Descrição', value: wizard.description),
                _SummaryTile(
                  icon: Icons.perm_media_outlined,
                  title: 'Mídias anexadas',
                  value: '${wizard.media.length} arquivo(s)',
                ),
                _SummaryTile(icon: Icons.location_on_outlined, title: 'Endereço', value: addressLine),
                _SummaryTile(icon: Icons.priority_high_rounded, title: 'Urgência', value: wizard.urgency.label),
                _SummaryTile(
                  icon: Icons.event_outlined,
                  title: 'Data preferida',
                  value: wizard.scheduledAt == null ? 'A combinar' : Formatters.dateTime(wizard.scheduledAt),
                ),
                if (wizard.error != null) ...[
                  const SizedBox(height: 12),
                  Text(wizard.error!, style: const TextStyle(color: AppColors.danger)),
                ],
              ],
            ),
          ),
        ),
        _WizardFooter(
          onBack: controller.previousStep,
          nextLabel: 'Confirmar chamado',
          loading: wizard.submitting,
          onNext: () => controller.submit(),
        ),
      ],
    );
  }
}

class _SummaryTile extends StatelessWidget {
  const _SummaryTile({required this.icon, required this.title, required this.value});
  final IconData icon;
  final String title;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: AppColors.primary, size: 20),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 12, color: AppColors.graphite500)),
                Text(value.isEmpty ? '—' : value),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SuccessStep extends StatelessWidget {
  const _SuccessStep({required this.orderId, required this.onDone});
  final String orderId;
  final VoidCallback onDone;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.check_circle_rounded, color: AppColors.success, size: 72),
              const SizedBox(height: 20),
              Text('Chamado aberto!', style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w800)),
              const SizedBox(height: 8),
              const Text(
                'Já estamos buscando profissionais disponíveis para o seu serviço. '
                'Você vai receber orçamentos por aqui.',
                textAlign: TextAlign.center,
                style: TextStyle(color: AppColors.graphite500),
              ),
              const SizedBox(height: 24),
              PrimaryButton(label: 'Ver meus chamados', onPressed: onDone),
            ],
          ),
        ),
      ),
    );
  }
}
