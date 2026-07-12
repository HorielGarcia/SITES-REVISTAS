import '../entities/professional.dart';

abstract class ProfessionalRepository {
  /// Sem geolocalização real ainda: usa `average_rating desc` como proxy de
  /// "próximos" (ver comentário na implementação).
  Future<List<Professional>> fetchTopRated({int limit = 10});

  Future<List<Professional>> fetchByCategory(String categoryId, {int limit = 20});

  Future<List<Professional>> search(String query);

  Future<Professional?> fetchById(String profileId);
}
