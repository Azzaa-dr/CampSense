import '../models/evenement.dart';

/// Contrat abstrait pour les opérations CRUD sur les événements.
///
/// Pour migrer vers Firebase ou une API REST, implémenter cette interface
/// et changer l'injection de dépendances dans app.dart.
abstract class EvenementRepository {
  /// Récupère la liste des événements avec filtres optionnels.
  ///
  /// [query] filtre par nom, [userId] filtre par créateur,
  /// [upcoming] si true ne retourne que les événements à venir.
  Future<List<Evenement>> getEvenements({
    String? query,
    int? userId,
    bool? upcoming,
  });

  /// Récupère un événement par son identifiant primaire.
  Future<Evenement?> getEvenementById(int id);

  /// Crée un nouvel événement. Retourne l'événement avec son id.
  Future<Evenement> createEvenement(Evenement evenement);

  /// Met à jour un événement existant. Retourne le nombre de lignes affectées.
  Future<int> updateEvenement(Evenement evenement);

  /// Supprime un événement. Retourne le nombre de lignes affectées.
  Future<int> deleteEvenement(int id);
}
