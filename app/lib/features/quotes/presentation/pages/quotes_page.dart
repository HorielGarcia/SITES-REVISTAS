import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/empty_state.dart';
import '../../../../core/widgets/error_view.dart';
import '../../../../core/widgets/primary_button.dart';
import '../../../../core/widgets/shimmer_box.dart';
import '../../../auth/presentation/providers/auth_providers.dart';
import '../../../orders/presentation/providers/order_providers.dart';
import '../../domain/entities/quote_entity.dart';
import '../providers/quote_providers.dart';

class QuotesPage extends ConsumerWidget {
  const QuotesPage({super.key, required this.orderId});

  final String orderId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AsyncValue<List<Quote>> quotesAsync = ref.watch(quotesForOrderProvider(orderId));

    return Scaffold(
      appBar: AppBar(title: const Text('Orçamentos recebidos')),
      body: quotesAsync.when(
        loading: () => ListView.separated(
          padding: const EdgeInsets.all(16),
          itemCount: 4,
          separatorBuilder: (_, __) => const SizedBox(height: 12),
          itemBuilder: (_, __) => const ListTileSkeleton(),
        ),
        error: (e, _) => ErrorView(onRetry: () => ref.invalidate(quotesForOrderProvider(orderId))),
        data: (quotes) {
          if (quotes.isEmpty) {
            return const EmptyState(
              title: 'Nenhum orçamento ainda',
              message: 'Assim que um profissional enviar um orçamento, ele aparece aqui.',
              icon: Icons.request_quote_outlined,
            );
          }
          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: quotes.length,
            separatorBuilder: (_, __) => const SizedBox(height: 12),
            itemBuilder: (context, index) => _QuoteCard(orderId: orderId, quote: quotes[index]),
          );
        },
      ),
    );
  }
}

class _QuoteCard extends ConsumerWidget {
  const _QuoteCard({required this.orderId, required this.quote});
  final String orderId;
  final Quote quote;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bool accepted = quote.status.name == 'accepted';
    final bool rejected = quote.status.name == 'rejected';
    final bool loading = ref.watch(acceptQuoteControllerProvider).isLoading;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  radius: 22,
                  backgroundColor: AppColors.graphite100,
                  backgroundImage: quote.providerAvatarUrl != null ? NetworkImage(quote.providerAvatarUrl!) : null,
                  child: quote.providerAvatarUrl == null
                      ? Icon(quote.providerKind.label == 'Empresa' ? Icons.apartment_rounded : Icons.person_rounded,
                          color: AppColors.graphite500)
                      : null,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(quote.providerName ?? 'Prestador', style: const TextStyle(fontWeight: FontWeight.w800)),
                      Text(quote.providerKind.label, style: const TextStyle(color: AppColors.graphite500, fontSize: 12)),
                    ],
                  ),
                ),
                Text(
                  Formatters.currency(quote.price),
                  style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16, color: AppColors.primary),
                ),
              ],
            ),
            if (quote.message != null && quote.message!.isNotEmpty) ...[
              const SizedBox(height: 12),
              Text(quote.message!),
            ],
            if (quote.estimatedDurationMinutes != null) ...[
              const SizedBox(height: 8),
              Row(
                children: [
                  const Icon(Icons.timer_outlined, size: 16, color: AppColors.graphite500),
                  const SizedBox(width: 4),
                  Text('~${quote.estimatedDurationMinutes} min', style: const TextStyle(color: AppColors.graphite500, fontSize: 12)),
                ],
              ),
            ],
            const SizedBox(height: 14),
            if (accepted)
              Container(
                padding: const EdgeInsets.symmetric(vertical: 8),
                alignment: Alignment.center,
                decoration: BoxDecoration(color: AppColors.success.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(12)),
                child: const Text('Orçamento aceito', style: TextStyle(color: AppColors.success, fontWeight: FontWeight.w700)),
              )
            else if (rejected)
              const Text('Recusado', style: TextStyle(color: AppColors.graphite500))
            else
              PrimaryButton(
                label: 'Aceitar orçamento',
                loading: loading,
                onPressed: () async {
                  final profile = ref.read(currentProfileProvider).valueOrNull;
                  if (profile == null) return;
                  final bool ok = await ref.read(acceptQuoteControllerProvider.notifier).accept(
                        orderId: orderId,
                        customerId: profile.id,
                        quote: quote,
                      );
                  if (ok) {
                    ref.invalidate(orderByIdStreamProvider(orderId));
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Orçamento aceito! Um chat foi liberado com o prestador.')),
                      );
                    }
                  }
                },
              ),
          ],
        ),
      ),
    );
  }
}
