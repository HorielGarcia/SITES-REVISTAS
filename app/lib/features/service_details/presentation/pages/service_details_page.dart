import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/enums.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/error_view.dart';
import '../../../../core/widgets/primary_button.dart';
import '../../../../core/widgets/rating_stars.dart';
import '../../../auth/presentation/providers/auth_providers.dart';
import '../../../favorites/domain/entities/favorite_entity.dart';
import '../../../favorites/presentation/providers/favorite_providers.dart';
import '../../domain/entities/professional.dart';
import '../providers/professional_providers.dart';

class ServiceDetailsPage extends ConsumerWidget {
  const ServiceDetailsPage({super.key, required this.professionalId});

  final String professionalId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AsyncValue<Professional?> professionalAsync = ref.watch(professionalByIdProvider(professionalId));

    return Scaffold(
      appBar: AppBar(title: const Text('Perfil do profissional')),
      body: professionalAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => ErrorView(onRetry: () => ref.invalidate(professionalByIdProvider(professionalId))),
        data: (professional) {
          if (professional == null) {
            return const Center(child: Text('Profissional não encontrado.'));
          }
          return _ProfessionalBody(professional: professional);
        },
      ),
    );
  }
}

Favorite? _findFavorite(List<Favorite>? favorites, String professionalId) {
  if (favorites == null) return null;
  for (final Favorite f in favorites) {
    if (f.professionalId == professionalId) return f;
  }
  return null;
}

class _ProfessionalBody extends ConsumerWidget {
  const _ProfessionalBody({required this.professional});
  final Professional professional;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AsyncValue<List<Favorite>> favoritesAsync = ref.watch(myFavoritesProvider);
    // `final` para que o tipo seja promovido corretamente dentro do closure
    // do botão de favoritar mais abaixo.
    final Favorite? existingFavorite = _findFavorite(favoritesAsync.valueOrNull, professional.profileId);

    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Center(
          child: Column(
            children: [
              CircleAvatar(
                radius: 44,
                backgroundColor: AppColors.graphite100,
                backgroundImage: professional.avatarUrl != null ? NetworkImage(professional.avatarUrl!) : null,
                child: professional.avatarUrl == null
                    ? const Icon(Icons.person_rounded, size: 40, color: AppColors.graphite500)
                    : null,
              ),
              const SizedBox(height: 12),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(professional.fullName, style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800)),
                  if (professional.verified) ...[
                    const SizedBox(width: 6),
                    const Icon(Icons.verified_rounded, color: AppColors.info, size: 20),
                  ],
                ],
              ),
              const SizedBox(height: 6),
              RatingStars(rating: professional.averageRating, size: 18),
              const SizedBox(height: 2),
              Text('${professional.totalReviews} avaliações · ${professional.totalServices} serviços concluídos',
                  style: const TextStyle(color: AppColors.graphite500, fontSize: 12.5)),
            ],
          ),
        ),
        const SizedBox(height: 24),
        if (professional.bio != null && professional.bio!.isNotEmpty) ...[
          Text('Sobre', style: Theme.of(context).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w800)),
          const SizedBox(height: 6),
          Text(professional.bio!),
          const SizedBox(height: 24),
        ],
        Row(
          children: [
            Expanded(
              child: PrimaryButton(
                label: 'Abrir chamado',
                icon: Icons.build_outlined,
                onPressed: () => context.push('/abrir-chamado'),
              ),
            ),
            const SizedBox(width: 12),
            OutlinedButton(
              onPressed: () async {
                final profile = ref.read(currentProfileProvider).valueOrNull;
                if (profile == null) return;
                if (existingFavorite != null) {
                  await ref.read(removeFavoriteControllerProvider.notifier).remove(existingFavorite.id);
                } else {
                  await ref.read(favoriteRepositoryProvider).addFavorite(
                        customerId: profile.id,
                        providerKind: ProviderKind.professional,
                        professionalId: professional.profileId,
                      );
                  ref.invalidate(myFavoritesProvider);
                }
              },
              child: Icon(
                existingFavorite != null ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                color: AppColors.primary,
              ),
            ),
          ],
        ),
      ],
    );
  }
}
