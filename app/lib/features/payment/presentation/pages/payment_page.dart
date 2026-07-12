import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/enums.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/error_view.dart';
import '../../../../core/widgets/primary_button.dart';
import '../../../orders/presentation/providers/order_providers.dart';
import '../../../quotes/domain/entities/quote_entity.dart';
import '../../../quotes/presentation/providers/quote_providers.dart';
import '../../domain/repositories/payment_repository.dart';
import '../providers/payment_providers.dart';

class PaymentPage extends ConsumerStatefulWidget {
  const PaymentPage({super.key, required this.orderId});
  final String orderId;

  @override
  ConsumerState<PaymentPage> createState() => _PaymentPageState();
}

class _PaymentPageState extends ConsumerState<PaymentPage> {
  PaymentMethod _method = PaymentMethod.pix;

  @override
  Widget build(BuildContext context) {
    final AsyncValue<List<Quote>> quotesAsync = ref.watch(quotesForOrderProvider(widget.orderId));

    return Scaffold(
      appBar: AppBar(title: const Text('Pagamento')),
      body: quotesAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => ErrorView(onRetry: () => ref.invalidate(quotesForOrderProvider(widget.orderId))),
        data: (quotes) {
          final Quote? accepted = quotes.where((q) => q.status == QuoteStatus.accepted).cast<Quote?>().firstOrNull;
          if (accepted == null) {
            return const Center(
              child: Padding(
                padding: EdgeInsets.all(24),
                child: Text('Nenhum orçamento aceito para este chamado ainda.', textAlign: TextAlign.center),
              ),
            );
          }
          return _PaymentBody(
            orderId: widget.orderId,
            quote: accepted,
            method: _method,
            onMethodChanged: (m) => setState(() => _method = m),
          );
        },
      ),
    );
  }
}

extension _FirstOrNull<T> on Iterable<T> {
  T? get firstOrNull => isEmpty ? null : first;
}

class _PaymentBody extends ConsumerWidget {
  const _PaymentBody({
    required this.orderId,
    required this.quote,
    required this.method,
    required this.onMethodChanged,
  });

  final String orderId;
  final Quote quote;
  final PaymentMethod method;
  final ValueChanged<PaymentMethod> onMethodChanged;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bool loading = ref.watch(initiatePaymentControllerProvider).isLoading;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                const Text('Valor a pagar', style: TextStyle(color: AppColors.graphite500, fontWeight: FontWeight.w700)),
                const SizedBox(height: 6),
                Text(
                  Formatters.currency(quote.price),
                  style: const TextStyle(fontSize: 32, fontWeight: FontWeight.w800, color: AppColors.primary),
                ),
                const SizedBox(height: 4),
                Text('Orçamento de ${quote.providerName ?? 'prestador'}', style: const TextStyle(color: AppColors.graphite500)),
              ],
            ),
          ),
        ),
        const SizedBox(height: 20),
        Text('Forma de pagamento', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800)),
        const SizedBox(height: 8),
        for (final PaymentMethod m in PaymentMethod.values)
          RadioListTile<PaymentMethod>(
            contentPadding: EdgeInsets.zero,
            value: m,
            groupValue: method,
            title: Text(m.label),
            onChanged: (v) => onMethodChanged(v ?? PaymentMethod.pix),
          ),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: AppColors.accent.withValues(alpha: 0.14),
            borderRadius: BorderRadius.circular(12),
          ),
          child: const Row(
            children: [
              Icon(Icons.info_outline_rounded, color: AppColors.warning),
              SizedBox(width: 10),
              Expanded(
                child: Text(
                  'A cobrança dentro do app ainda não está disponível. Por enquanto, combine a forma de pagamento diretamente com o prestador.',
                  style: TextStyle(fontSize: 12.5),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        PrimaryButton(
          label: 'Pagar ${Formatters.currency(quote.price)}',
          loading: loading,
          onPressed: () async {
            await ref.read(initiatePaymentControllerProvider.notifier).pay(
                  orderId: orderId,
                  quoteId: quote.id,
                  amount: quote.price,
                  method: method,
                );
            final Object? error = ref.read(initiatePaymentControllerProvider).error;
            if (context.mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text(error is PaymentNotAvailableException ? error.toString() : 'Pagamento indisponível no momento.')),
              );
            }
          },
        ),
      ],
    );
  }
}
