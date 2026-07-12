# ReparaJá — App Flutter

Marketplace de reparos residenciais (tipo iFood, mas para eletricista, encanador,
pintor, pedreiro e outros profissionais de manutenção). Este pacote contém o
app cliente (Android/iOS/Web) construído em Flutter + Riverpod + go_router,
consumindo um backend Supabase.

## Escopo desta fase

Esta primeira versão implementa o fluxo completo do **cliente** (customer) e a
autenticação (cliente, profissional e empresa se cadastram, mas os painéis de
profissional/empresa/admin ainda não existem — ver `PainelEmBrevePage`).

IA (classificação automática de fotos) e pagamento (Stripe) estão **preparados
na camada de domínio/repositório mas não integrados** — os campos `ai_*` dos
pedidos ficam nulos e a tela de pagamento deixa explícito que a cobrança real
chega em uma fase futura.

## Requisitos

- Flutter (stable mais recente, >= 3.24)
- Um projeto Supabase com as migrations em `../supabase/migrations` aplicadas
  (tabelas, enums, RLS e os buckets `avatars`, `service-media`, `documents`)

## Configuração

Nenhuma chave do Supabase fica hardcoded no código. Elas são injetadas em tempo
de build via `--dart-define` e lidas em `lib/core/config/env.dart`.

```bash
flutter pub get

flutter run \
  --dart-define=SUPABASE_URL=https://SEU-PROJETO.supabase.co \
  --dart-define=SUPABASE_ANON_KEY=SUA_CHAVE_ANON
```

Para rodar na web:

```bash
flutter run -d chrome \
  --dart-define=SUPABASE_URL=https://SEU-PROJETO.supabase.co \
  --dart-define=SUPABASE_ANON_KEY=SUA_CHAVE_ANON
```

Para builds de release, use `flutter build apk|ios|web` com os mesmos
`--dart-define`. Uma alternativa é criar um arquivo `.env` local carregado por
um script de CI e passado como `--dart-define-from-file=env.json`.

Se as variáveis não forem passadas, o app sobe em modo de erro visível na
`SplashPage` (não tenta silenciosamente falar com um Supabase inexistente).

## Arquitetura

- **Feature-first + Clean Architecture**: cada pasta em `lib/features/<nome>`
  tem `domain/` (entities puras, contratos de repositório, casos de uso),
  `data/` (DTOs com `fromJson`/`toJson`, datasources que falam com o Supabase,
  implementações de repositório) e `presentation/` (providers Riverpod,
  páginas, widgets).
- **Estado**: `flutter_riverpod` com `Provider`, `FutureProvider`,
  `StreamProvider` e `NotifierProvider` (sem geração de código).
- **Roteamento**: `go_router` com `redirect` baseado no estado de autenticação
  do Supabase (`lib/core/router/app_router.dart`).
- **Tema**: Material 3, paleta própria em `lib/core/theme/app_colors.dart`
  (laranja/âmbar como cor de marca + grafite), com suporte a tema claro/escuro
  persistido via `shared_preferences`.

## Estrutura

```
lib/
  core/            # config, tema, router, widgets e providers compartilhados
  features/
    auth/          # splash, login, cadastro, esqueci senha, painel "em breve"
    home/          # saudação, busca, categorias, emergenciais, destaques, banners
    categories/    # grid completo de categorias
    search/        # busca de categorias/profissionais
    service_details/
    orders/        # abrir chamado (wizard), meus chamados, histórico
    addresses/     # endereços do cliente
    quotes/        # orçamentos recebidos por chamado
    chat/          # chat realtime por chamado
    payment/       # tela preparada, sem gateway real ainda
    review/        # avaliação pós-conclusão
    profile/       # editar perfil + endereços
    settings/      # tema, logout
    notifications/
    favorites/
```

## O que NÃO está implementado nesta fase (de propósito)

- Painéis de Profissional / Empresa / Administrador.
- Matching por geolocalização real (usa `average_rating desc` como proxy,
  comentado no código).
- Seletor de mapa para lat/lng do endereço (campos de texto + lat/lng opcionais).
- Classificação por IA das fotos do chamado (`ai_*` sempre nulo).
- Cobrança real via Stripe/PIX (`PaymentPage` deixa isso explícito ao usuário).
- Push notifications (a lista de notificações é alimentada só via Realtime/poll
  da tabela `notifications`).
