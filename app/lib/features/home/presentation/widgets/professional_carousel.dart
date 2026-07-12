import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/empty_state.dart';
import '../../../../core/widgets/error_view.dart';
import '../../../../core/widgets/rating_stars.dart';
import '../../../../core/widgets/section_header.dart';
import '../../../../core/widgets/shimmer_box.dart';
import '../../../service_details/domain/entities/professional.dart';

/// Carrossel reutilizado por "Profissionais próximos" e "Mais bem avaliados"
/// — ambos consultam `professionals` ordenado por `average_rating desc`
/// porque ainda não há geolocalização real (ver comentário no datasource).
class ProfessionalCarousel extends ConsumerWidget {
  const ProfessionalCarousel({
    super.key,
    required this.title,
    required this.provider,
  });

  final String title;
  final FutureProvider<List<Professional>> provider;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AsyncValue<List<Professional>> professionalsAsync = ref.watch(provider);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionHeader(title: title),
        const SizedBox(height: 8),
        professionalsAsync.when(
          loading: () => SizedBox(
            height: 168,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: 4,
              separatorBuilder: (_, __) => const SizedBox(width: 12),
              itemBuilder: (_, __) => const SizedBox(width: 140, child: ListTileSkeleton()),
            ),
          ),
          error: (e, _) => SizedBox(height: 80, child: ErrorView(onRetry: () => ref.invalidate(provider))),
          data: (professionals) {
            if (professionals.isEmpty) {
              return const EmptyState(
                title: 'Nenhum profissional cadastrado ainda',
                icon: Icons.groups_outlined,
              );
            }
            return SizedBox(
              height: 172,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: professionals.length,
                separatorBuilder: (_, __) => const SizedBox(width: 12),
                itemBuilder: (context, index) {
                  final Professional professional = professionals[index];
                  return SizedBox(
                    width: 140,
                    child: Card(
                      child: InkWell(
                        onTap: () => context.push('/servicos/${professional.profileId}'),
                        child: Padding(
                          padding: const EdgeInsets.all(12),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              CircleAvatar(
                                radius: 24,
                                backgroundColor: AppColors.graphite100,
                                backgroundImage: professional.avatarUrl != null ? NetworkImage(professional.avatarUrl!) : null,
                                child: professional.avatarUrl == null
                                    ? const Icon(Icons.person_rounded, color: AppColors.graphite500)
                                    : null,
                              ),
                              const SizedBox(height: 8),
                              Text(
                                professional.fullName,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
                              ),
                              const SizedBox(height: 4),
                              RatingStars(rating: professional.averageRating, size: 13),
                              if (professional.verified) ...[
                                const SizedBox(height: 4),
                                const Icon(Icons.verified_rounded, color: AppColors.info, size: 15),
                              ],
                            ],
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
            );
          },
        ),
      ],
    );
  }
}
