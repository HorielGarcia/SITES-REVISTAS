import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/category_icons.dart';
import '../../../../core/widgets/empty_state.dart';
import '../../../../core/widgets/error_view.dart';
import '../../../../core/widgets/rating_stars.dart';
import '../../../../core/widgets/shimmer_box.dart';
import '../../../categories/domain/entities/category.dart';
import '../../../categories/presentation/providers/category_providers.dart';
import '../../../service_details/domain/entities/professional.dart';
import '../../../service_details/presentation/providers/professional_providers.dart';
import '../providers/search_providers.dart';

class SearchPage extends ConsumerStatefulWidget {
  const SearchPage({super.key, this.initialCategoryId});

  final String? initialCategoryId;

  @override
  ConsumerState<SearchPage> createState() => _SearchPageState();
}

class _SearchPageState extends ConsumerState<SearchPage> {
  final TextEditingController _controller = TextEditingController();
  Timer? _debounce;

  @override
  void dispose() {
    _controller.dispose();
    _debounce?.cancel();
    super.dispose();
  }

  void _onChanged(String value) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 350), () {
      ref.read(searchQueryProvider.notifier).state = value;
    });
  }

  @override
  Widget build(BuildContext context) {
    final String query = ref.watch(searchQueryProvider);

    return Scaffold(
      appBar: AppBar(
        title: TextField(
          controller: _controller,
          autofocus: widget.initialCategoryId == null,
          onChanged: _onChanged,
          decoration: const InputDecoration(
            hintText: 'Buscar categoria ou profissional...',
            border: InputBorder.none,
          ),
        ),
      ),
      body: widget.initialCategoryId != null && query.isEmpty
          ? _CategoryResults(categoryId: widget.initialCategoryId!)
          : _QueryResults(query: query),
    );
  }
}

class _QueryResults extends ConsumerWidget {
  const _QueryResults({required this.query});
  final String query;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (query.trim().isEmpty) {
      return const EmptyState(
        title: 'Busque por um serviço',
        message: 'Digite o nome de uma categoria ou de um profissional.',
        icon: Icons.search_rounded,
      );
    }

    final AsyncValue<List<Category>> categoriesAsync = ref.watch(categoriesProvider);
    final AsyncValue<List<Professional>> professionalsAsync = ref.watch(searchProfessionalsProvider(query));

    final List<Category> matchingCategories = (categoriesAsync.valueOrNull ?? const [])
        .where((c) => c.name.toLowerCase().contains(query.toLowerCase()))
        .toList();

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        if (matchingCategories.isNotEmpty) ...[
          const Text('Categorias', style: TextStyle(fontWeight: FontWeight.w800)),
          const SizedBox(height: 8),
          for (final Category category in matchingCategories)
            Card(
              child: ListTile(
                leading: Icon(categoryIcon(category.slug), color: AppColors.primary),
                title: Text(category.name),
                onTap: () => context.push('/busca?categoria=${category.id}'),
              ),
            ),
          const SizedBox(height: 16),
        ],
        const Text('Profissionais', style: TextStyle(fontWeight: FontWeight.w800)),
        const SizedBox(height: 8),
        professionalsAsync.when(
          loading: () => Column(children: List.generate(3, (_) => const ListTileSkeleton())),
          error: (e, _) => ErrorView(onRetry: () => ref.invalidate(searchProfessionalsProvider(query))),
          data: (professionals) {
            if (professionals.isEmpty && matchingCategories.isEmpty) {
              return const EmptyState(title: 'Nada encontrado', message: 'Tente buscar por outro termo.');
            }
            if (professionals.isEmpty) return const SizedBox.shrink();
            return Column(
              children: [for (final Professional p in professionals) _ProfessionalTile(professional: p)],
            );
          },
        ),
      ],
    );
  }
}

class _CategoryResults extends ConsumerWidget {
  const _CategoryResults({required this.categoryId});
  final String categoryId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AsyncValue<Category?> categoryAsync = ref.watch(categoryByIdProvider(categoryId));
    final AsyncValue<List<Professional>> professionalsAsync = ref.watch(professionalsByCategoryProvider(categoryId));

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        categoryAsync.when(
          loading: () => const SizedBox.shrink(),
          error: (e, _) => const SizedBox.shrink(),
          data: (category) => category == null
              ? const SizedBox.shrink()
              : Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Text('Profissionais de ${category.name}',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800)),
                ),
        ),
        professionalsAsync.when(
          loading: () => Column(children: List.generate(4, (_) => const ListTileSkeleton())),
          error: (e, _) => ErrorView(onRetry: () => ref.invalidate(professionalsByCategoryProvider(categoryId))),
          data: (professionals) {
            if (professionals.isEmpty) {
              return const EmptyState(
                title: 'Nenhum profissional encontrado',
                message: 'Ainda não temos profissionais dessa categoria na sua região.',
                icon: Icons.person_search_outlined,
              );
            }
            return Column(
              children: [for (final Professional p in professionals) _ProfessionalTile(professional: p)],
            );
          },
        ),
      ],
    );
  }
}

class _ProfessionalTile extends StatelessWidget {
  const _ProfessionalTile({required this.professional});
  final Professional professional;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        onTap: () => context.push('/servicos/${professional.profileId}'),
        leading: CircleAvatar(
          backgroundColor: AppColors.graphite100,
          backgroundImage: professional.avatarUrl != null ? NetworkImage(professional.avatarUrl!) : null,
          child: professional.avatarUrl == null ? const Icon(Icons.person_rounded, color: AppColors.graphite500) : null,
        ),
        title: Text(professional.fullName, style: const TextStyle(fontWeight: FontWeight.w700)),
        subtitle: RatingStars(rating: professional.averageRating, size: 13),
        trailing: professional.verified ? const Icon(Icons.verified_rounded, color: AppColors.info, size: 18) : null,
      ),
    );
  }
}
