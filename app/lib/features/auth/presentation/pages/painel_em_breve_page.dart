import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/enums.dart';
import '../../../../core/theme/app_colors.dart';
import '../../domain/entities/profile_entity.dart';
import '../providers/auth_providers.dart';

/// Única tela "placeholder" consciente do app: profissionais, empresas e
/// administradores já podem criar conta e logar, mas o painel deles é uma
/// fase futura. O fluxo de cliente (customer) é 100% real e não passa por
/// esta tela.
class PainelEmBrevePage extends ConsumerWidget {
  const PainelEmBrevePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final Profile? profile = ref.watch(currentProfileProvider).valueOrNull;
    final String roleLabel = switch (profile?.role) {
      UserRole.professional => 'Profissional',
      UserRole.company => 'Empresa',
      UserRole.admin => 'Administrador',
      _ => 'Parceiro',
    };

    return Scaffold(
      appBar: AppBar(
        title: const Text('ReparaJá'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout_rounded),
            tooltip: 'Sair',
            onPressed: () => ref.read(authControllerProvider.notifier).signOut(),
          ),
        ],
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.construction_rounded, color: AppColors.primary, size: 72),
              const SizedBox(height: 20),
              Text(
                'Painel de $roleLabel em breve',
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w800),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 12),
              Text(
                'Olá, ${profile?.fullName ?? ''}! Sua conta de $roleLabel já foi criada. '
                'Estamos construindo a área dedicada para você gerenciar chamados, '
                'orçamentos e agenda — em breve ela chega por aqui.',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: AppColors.graphite500),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
