import 'package:flutter/foundation.dart';
import '../../../core/utils/date_format_fr.dart';
import '../data/evenement_repository.dart';
import '../evenement_strings.dart';
import '../models/evenement.dart';

/// Provider du module Événement.
///
/// Gère la liste des événements, les filtres (recherche, upcoming, mes sorties)
/// et les opérations CRUD. Toute la persistance passe par [EvenementRepository].
class EvenementProvider extends ChangeNotifier {
  final EvenementRepository _repository;

  int? _lastUserId;
  List<Evenement> _evenements = [];
  bool _isLoading = false;
  String? _errorMessage;
  String _searchQuery = '';
  bool _upcomingOnly = false;
  bool _mineOnly = false;

  EvenementProvider(this._repository);

  List<Evenement> get evenements => List.unmodifiable(_evenements);
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  String get searchQuery => _searchQuery;
  bool get upcomingOnly => _upcomingOnly;
  bool get mineOnly => _mineOnly;

  /// Charge les événements selon les filtres actifs.
  Future<void> loadEvenements({required int? currentUserId}) async {
    _lastUserId = currentUserId;
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final userId = _mineOnly ? currentUserId : null;
      _evenements = await _repository.getEvenements(
        query: _searchQuery.trim().isEmpty ? null : _searchQuery.trim(),
        userId: userId,
        upcoming: _upcomingOnly ? true : null,
      );
    } catch (e) {
      _errorMessage = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Met à jour la recherche et recharge.
  Future<void> setSearchQuery(String query) async {
    if (_searchQuery == query) return;
    _searchQuery = query;
    await loadEvenements(currentUserId: _lastUserId);
  }

  /// Active/désactive le filtre "À venir" et recharge.
  Future<void> setUpcomingOnly(bool value) async {
    if (_upcomingOnly == value) return;
    _upcomingOnly = value;
    await loadEvenements(currentUserId: _lastUserId);
  }

  /// Active/désactive le filtre "Mes sorties" et recharge.
  Future<void> setMineOnly(bool value) async {
    if (_mineOnly == value) return;
    _mineOnly = value;
    await loadEvenements(currentUserId: _lastUserId);
  }

  /// Récupère un événement par son identifiant (détail complet).
  Future<Evenement?> getEvenement(int id) async {
    return await _repository.getEvenementById(id);
  }

  /// Crée un nouvel événement.
  ///
  /// Retourne null avec [errorMessage] si l'utilisateur n'est pas connecté.
  Future<Evenement?> createEvenement({
    required int? currentUserId,
    required String nom,
    required String lieu,
    String? campsiteName,
    required DateTime dateDebut,
    required DateTime dateFin,
    String? description,
    int? placesDisponibles,
    String? contact,
  }) async {
    if (currentUserId == null) {
      _errorMessage = EvenementStrings.errorUserNotLoggedIn;
      notifyListeners();
      return null;
    }

    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final now = DateFormatFr.toIso(DateTime.now());
      final evenement = Evenement(
        userId: currentUserId,
        nom: nom.trim(),
        lieu: lieu.trim(),
        campsiteName: campsiteName?.trim().isEmpty ?? true
            ? null
            : campsiteName!.trim(),
        dateDebut: dateDebut,
        dateFin: dateFin,
        description: description?.trim().isEmpty ?? true
            ? null
            : description!.trim(),
        placesDisponibles: placesDisponibles,
        placesInscrites: 0,
        contact: contact?.trim().isEmpty ?? true ? null : contact!.trim(),
        createdAt: now,
        updatedAt: now,
      );
      final created = await _repository.createEvenement(evenement);
      await loadEvenements(currentUserId: currentUserId);
      return created;
    } catch (e) {
      _errorMessage = e.toString();
      return null;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Met à jour un événement existant.
  ///
  /// Retourne false si l'utilisateur n'est pas le créateur de l'événement.
  Future<bool> updateEvenement({
    required int? currentUserId,
    required Evenement evenement,
  }) async {
    if (evenement.id == null) {
      _errorMessage = EvenementStrings.eventNotFound;
      return false;
    }

    final existing = await _repository.getEvenementById(evenement.id!);
    if (existing == null) {
      _errorMessage = EvenementStrings.eventNotFound;
      return false;
    }

    if (currentUserId == null || existing.userId != currentUserId) {
      _errorMessage = EvenementStrings.errorNotOwner;
      return false;
    }

    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final now = DateFormatFr.toIso(DateTime.now());
      final updated = evenement.copyWith(updatedAt: now);
      await _repository.updateEvenement(updated);
      await loadEvenements(currentUserId: currentUserId);
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Supprime un événement.
  ///
  /// Retourne false si l'utilisateur n'est pas le créateur.
  Future<bool> deleteEvenement({
    required int? currentUserId,
    required int evenementId,
  }) async {
    final existing = await _repository.getEvenementById(evenementId);
    if (existing == null) {
      _errorMessage = EvenementStrings.eventNotFound;
      return false;
    }

    if (currentUserId == null || existing.userId != currentUserId) {
      _errorMessage = EvenementStrings.errorNotOwner;
      return false;
    }

    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await _repository.deleteEvenement(evenementId);
      await loadEvenements(currentUserId: currentUserId);
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
