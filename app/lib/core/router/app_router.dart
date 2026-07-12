import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/auth/domain/entities/profile_entity.dart';
import '../../features/auth/presentation/pages/cadastro_page.dart';
import '../../features/auth/presentation/pages/esqueci_senha_page.dart';
import '../../features/auth/presentation/pages/login_page.dart';
import '../../features/auth/presentation/pages/painel_em_breve_page.dart';
import '../../features/auth/presentation/pages/splash_page.dart';
import '../../features/auth/presentation/providers/auth_providers.dart';
import '../../features/categories/presentation/pages/categories_page.dart';
import '../../features/chat/presentation/pages/chat_page.dart';
import '../../features/favorites/presentation/pages/favorites_page.dart';
import '../../features/home/presentation/pages/home_page.dart';
import '../../features/notifications/presentation/pages/notifications_page.dart';
import '../../features/orders/presentation/pages/abrir_chamado_page.dart';
import '../../features/orders/presentation/pages/historico_page.dart';
import '../../features/orders/presentation/pages/meus_chamados_page.dart';
import '../../features/orders/presentation/pages/order_detail_page.dart';
import '../../features/payment/presentation/pages/payment_page.dart';
import '../../features/profile/presentation/pages/profile_page.dart';
import '../../features/review/presentation/pages/review_page.dart';
import '../../features/quotes/presentation/pages/quotes_page.dart';
import '../../features/search/presentation/pages/search_page.dart';
import '../../features/service_details/presentation/pages/service_details_page.dart';
import '../../features/settings/presentation/pages/settings_page.dart';
import '../enums.dart';
import '../widgets/app_shell.dart';

const List<String> _publicRoutes = ['/login', '/cadastro', '/esqueci-senha'];

/// Ponte entre o estado assíncrono do Riverpod (`currentProfileProvider`) e o
/// `refreshListenable` do go_router, que espera um `Listenable` do Flutter.
class _GoRouterRefreshNotifier extends ChangeNotifier {
  _GoRouterRefreshNotifier(Ref ref) {
    ref.listen<AsyncValue<Profile?>>(currentProfileProvider, (previous, next) {
      notifyListeners();
    });
  }
}

final Provider<GoRouter> appRouterProvider = Provider<GoRouter>((ref) {
  final _GoRouterRefreshNotifier refreshNotifier = _GoRouterRefreshNotifier(ref);
  ref.onDispose(refreshNotifier.dispose);

  return GoRouter(
    initialLocation: '/splash',
    refreshListenable: refreshNotifier,
    redirect: (context, state) {
      final AsyncValue<Profile?> profileAsync = ref.read(currentProfileProvider);
      final String location = state.matchedLocation;

      if (profileAsync.isLoading) {
        return location == '/splash' ? null : '/splash';
      }

      final Profile? profile = profileAsync.valueOrNull;
      final bool authenticated = profile != null && !profileAsync.hasError;

      if (!authenticated) {
        return _publicRoutes.contains(location) ? null : '/login';
      }

      if (profile.role != UserRole.customer) {
        return location == '/painel-em-breve' ? null : '/painel-em-breve';
      }

      final bool onAuthOnlyRoute = location == '/splash' || _publicRoutes.contains(location) || location == '/painel-em-breve';
      return onAuthOnlyRoute ? '/home' : null;
    },
    routes: [
      GoRoute(path: '/splash', builder: (context, state) => const SplashPage()),
      GoRoute(path: '/login', builder: (context, state) => const LoginPage()),
      GoRoute(path: '/cadastro', builder: (context, state) => const CadastroPage()),
      GoRoute(path: '/esqueci-senha', builder: (context, state) => const EsqueciSenhaPage()),
      GoRoute(path: '/painel-em-breve', builder: (context, state) => const PainelEmBrevePage()),
      GoRoute(path: '/categorias', builder: (context, state) => const CategoriesPage()),
      GoRoute(
        path: '/busca',
        builder: (context, state) => SearchPage(initialCategoryId: state.uri.queryParameters['categoria']),
      ),
      GoRoute(
        path: '/servicos/:id',
        builder: (context, state) => ServiceDetailsPage(professionalId: state.pathParameters['id']!),
      ),
      GoRoute(path: '/abrir-chamado', builder: (context, state) => const AbrirChamadoPage()),
      GoRoute(path: '/historico', builder: (context, state) => const HistoricoPage()),
      GoRoute(path: '/notificacoes', builder: (context, state) => const NotificationsPage()),
      GoRoute(path: '/configuracoes', builder: (context, state) => const SettingsPage()),
      GoRoute(
        path: '/chamados/:id',
        builder: (context, state) => OrderDetailPage(orderId: state.pathParameters['id']!),
        routes: [
          GoRoute(
            path: 'orcamentos',
            builder: (context, state) => QuotesPage(orderId: state.pathParameters['id']!),
          ),
          GoRoute(
            path: 'chat',
            builder: (context, state) => ChatPage(orderId: state.pathParameters['id']!),
          ),
          GoRoute(
            path: 'pagamento',
            builder: (context, state) => PaymentPage(orderId: state.pathParameters['id']!),
          ),
          GoRoute(
            path: 'avaliar',
            builder: (context, state) => ReviewPage(orderId: state.pathParameters['id']!),
          ),
        ],
      ),
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) => AppShell(navigationShell: navigationShell),
        branches: [
          StatefulShellBranch(routes: [GoRoute(path: '/home', builder: (context, state) => const HomePage())]),
          StatefulShellBranch(routes: [GoRoute(path: '/chamados', builder: (context, state) => const MeusChamadosPage())]),
          StatefulShellBranch(routes: [GoRoute(path: '/favoritos', builder: (context, state) => const FavoritesPage())]),
          StatefulShellBranch(routes: [GoRoute(path: '/perfil', builder: (context, state) => const ProfilePage())]),
        ],
      ),
    ],
  );
});
