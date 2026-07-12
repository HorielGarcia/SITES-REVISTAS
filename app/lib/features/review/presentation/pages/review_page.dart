import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/enums.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../../../core/widgets/primary_button.dart';
import '../../../../core/widgets/rating_stars.dart';
import '../../../auth/presentation/providers/auth_providers.dart';
import '../../../orders/presentation/providers/order_providers.dart';
import '../../domain/entities/review_entity.dart';
import '../providers/review_providers.dart';

class ReviewPage extends ConsumerStatefulWidget {
  const ReviewPage({super.key, required this.orderId});
  final String orderId;

  @override
  ConsumerState<ReviewPage> createState() => _ReviewPageState();
}

class _ReviewPageState extends ConsumerState<ReviewPage> {
  int _rating = 5;
  final TextEditingController _commentController = TextEditingController();

  @override
  void dispose() {
    _commentController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final AsyncValue<Review?> existingAsync = ref.watch(reviewForOrderProvider(widget.orderId));
    final orderAsync = ref.watch(orderByIdStreamProvider(widget.orderId));

    return Scaffold(
      appBar: AppBar(title: const Text('Avaliar serviço')),
      body: existingAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => const Center(child: Text('Não foi possível carregar a avaliação.')),
        data: (existing) {
          if (existing != null) {
            return _AlreadyReviewed(review: existing);
          }
          final order = orderAsync.valueOrNull;
          return Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SizedBox(height: 8),
                Text(
                  'Como foi o serviço?',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 4),
                const Text(
                  'Sua avaliação ajuda outros clientes a escolherem bons profissionais.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: AppColors.graphite500),
                ),
                const SizedBox(height: 24),
                RatingStarsInput(rating: _rating, onChanged: (v) => setState(() => _rating = v)),
                const SizedBox(height: 24),
                AppTextField(
                  label: 'Comentário (opcional)',
                  controller: _commentController,
                  maxLines: 4,
                ),
                const SizedBox(height: 24),
                PrimaryButton(
                  label: 'Enviar avaliação',
                  loading: ref.watch(createReviewControllerProvider).isLoading,
                  onPressed: order == null
                      ? null
                      : () async {
                          final confirmedOrder = order;
                          final profile = ref.read(currentProfileProvider).valueOrNull;
                          if (profile == null) return;
                          final ProviderKind kind = confirmedOrder.assignedCompanyId != null
                              ? ProviderKind.company
                              : ProviderKind.professional;
                          final bool ok = await ref.read(createReviewControllerProvider.notifier).submit(
                                orderId: widget.orderId,
                                customerId: profile.id,
                                providerKind: kind,
                                professionalId: confirmedOrder.assignedProfessionalId,
                                companyId: confirmedOrder.assignedCompanyId,
                                rating: _rating,
                                comment: _commentController.text.trim().isEmpty ? null : _commentController.text.trim(),
                              );
                          if (ok && context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text('Obrigado pela sua avaliação!')),
                            );
                            context.pop();
                          }
                        },
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _AlreadyReviewed extends StatelessWidget {
  const _AlreadyReviewed({required this.review});
  final Review review;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.check_circle_rounded, color: AppColors.success, size: 56),
            const SizedBox(height: 16),
            Text('Você já avaliou este chamado', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 12),
            RatingStars(rating: review.rating.toDouble(), size: 24),
            if (review.comment != null && review.comment!.isNotEmpty) ...[
              const SizedBox(height: 12),
              Text(review.comment!, textAlign: TextAlign.center),
            ],
          ],
        ),
      ),
    );
  }
}
