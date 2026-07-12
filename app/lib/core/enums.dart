/// Enums espelhando 1:1 os `create type ... as enum` do Postgres descritos no
/// contrato de schema. Mantidos centralizados porque são compartilhados por
/// várias features (orders, quotes, chat, payments...).

enum UserRole {
  customer,
  professional,
  company,
  admin;

  static UserRole fromDb(String value) =>
      UserRole.values.firstWhere((e) => e.name == value, orElse: () => UserRole.customer);

  String get toDb => name;
}

enum UrgencyLevel {
  normal,
  today,
  now;

  static UrgencyLevel fromDb(String value) =>
      UrgencyLevel.values.firstWhere((e) => e.name == value, orElse: () => UrgencyLevel.normal);

  String get toDb => name;

  String get label => switch (this) {
        UrgencyLevel.normal => 'Normal',
        UrgencyLevel.today => 'Ainda hoje',
        UrgencyLevel.now => 'Agora / urgente',
      };

  String get description => switch (this) {
        UrgencyLevel.normal => 'Posso agendar em um dia melhor',
        UrgencyLevel.today => 'Preciso que seja resolvido hoje',
        UrgencyLevel.now => 'Emergência, preciso de atendimento imediato',
      };
}

enum OrderStatus {
  pending,
  searchingProfessional,
  quoted,
  accepted,
  inProgress,
  completed,
  cancelled,
  disputed;

  static OrderStatus fromDb(String value) => switch (value) {
        'pending' => OrderStatus.pending,
        'searching_professional' => OrderStatus.searchingProfessional,
        'quoted' => OrderStatus.quoted,
        'accepted' => OrderStatus.accepted,
        'in_progress' => OrderStatus.inProgress,
        'completed' => OrderStatus.completed,
        'cancelled' => OrderStatus.cancelled,
        'disputed' => OrderStatus.disputed,
        _ => OrderStatus.pending,
      };

  String get toDb => switch (this) {
        OrderStatus.pending => 'pending',
        OrderStatus.searchingProfessional => 'searching_professional',
        OrderStatus.quoted => 'quoted',
        OrderStatus.accepted => 'accepted',
        OrderStatus.inProgress => 'in_progress',
        OrderStatus.completed => 'completed',
        OrderStatus.cancelled => 'cancelled',
        OrderStatus.disputed => 'disputed',
      };

  String get label => switch (this) {
        OrderStatus.pending => 'Pendente',
        OrderStatus.searchingProfessional => 'Buscando profissional',
        OrderStatus.quoted => 'Orçado',
        OrderStatus.accepted => 'Aceito',
        OrderStatus.inProgress => 'Em andamento',
        OrderStatus.completed => 'Concluído',
        OrderStatus.cancelled => 'Cancelado',
        OrderStatus.disputed => 'Em disputa',
      };

  bool get isHistorical => this == OrderStatus.completed || this == OrderStatus.cancelled;
}

enum QuoteStatus {
  pending,
  accepted,
  rejected,
  expired;

  static QuoteStatus fromDb(String value) =>
      QuoteStatus.values.firstWhere((e) => e.name == value, orElse: () => QuoteStatus.pending);

  String get toDb => name;

  String get label => switch (this) {
        QuoteStatus.pending => 'Pendente',
        QuoteStatus.accepted => 'Aceito',
        QuoteStatus.rejected => 'Recusado',
        QuoteStatus.expired => 'Expirado',
      };
}

enum PaymentStatus {
  pending,
  processing,
  paid,
  failed,
  refunded;

  static PaymentStatus fromDb(String value) =>
      PaymentStatus.values.firstWhere((e) => e.name == value, orElse: () => PaymentStatus.pending);

  String get toDb => name;

  String get label => switch (this) {
        PaymentStatus.pending => 'Pendente',
        PaymentStatus.processing => 'Processando',
        PaymentStatus.paid => 'Pago',
        PaymentStatus.failed => 'Falhou',
        PaymentStatus.refunded => 'Reembolsado',
      };
}

enum PaymentMethod {
  pix,
  creditCard,
  debitCard,
  wallet;

  static PaymentMethod fromDb(String value) => switch (value) {
        'pix' => PaymentMethod.pix,
        'credit_card' => PaymentMethod.creditCard,
        'debit_card' => PaymentMethod.debitCard,
        'wallet' => PaymentMethod.wallet,
        _ => PaymentMethod.pix,
      };

  String get toDb => switch (this) {
        PaymentMethod.pix => 'pix',
        PaymentMethod.creditCard => 'credit_card',
        PaymentMethod.debitCard => 'debit_card',
        PaymentMethod.wallet => 'wallet',
      };

  String get label => switch (this) {
        PaymentMethod.pix => 'Pix',
        PaymentMethod.creditCard => 'Cartão de crédito',
        PaymentMethod.debitCard => 'Cartão de débito',
        PaymentMethod.wallet => 'Carteira ReparaJá',
      };
}

enum MediaType {
  photo,
  video;

  static MediaType fromDb(String value) =>
      MediaType.values.firstWhere((e) => e.name == value, orElse: () => MediaType.photo);

  String get toDb => name;
}

enum MessageType {
  text,
  image,
  audio,
  system;

  static MessageType fromDb(String value) =>
      MessageType.values.firstWhere((e) => e.name == value, orElse: () => MessageType.text);

  String get toDb => name;
}

enum ProviderKind {
  professional,
  company;

  static ProviderKind fromDb(String value) =>
      ProviderKind.values.firstWhere((e) => e.name == value, orElse: () => ProviderKind.professional);

  String get toDb => name;

  String get label => this == ProviderKind.professional ? 'Profissional' : 'Empresa';
}
