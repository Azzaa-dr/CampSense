import '../evenement_strings.dart';

/// Validateurs purs pour le module Événement.
///
/// Toutes les fonctions retournent [String?] : null si valide, sinon un message
/// d'erreur français.
class EvenementValidators {
  EvenementValidators._();

  /// Valide le nom d'un événement (requis, max 100 caractères).
  static String? nom(String? value) {
    if (value == null || value.trim().isEmpty) {
      return EvenementStrings.errorRequired;
    }
    if (value.trim().length > 100) return EvenementStrings.errorNomTooLong;
    return null;
  }

  /// Valide le lieu (requis, max 100 caractères).
  static String? lieu(String? value) {
    if (value == null || value.trim().isEmpty) {
      return EvenementStrings.errorRequired;
    }
    if (value.trim().length > 100) return EvenementStrings.errorLieuTooLong;
    return null;
  }

  /// Valide le nombre de places (optionnel, entier positif si fourni).
  static String? places(String? value) {
    if (value == null || value.trim().isEmpty) return null; // Illimité
    final v = int.tryParse(value.trim());
    if (v == null || v <= 0) return EvenementStrings.errorPlacesInvalid;
    return null;
  }

  /// Valide que la date de fin est postérieure à la date de début.
  static String? dateFin(DateTime? debut, DateTime? fin) {
    if (debut == null || fin == null) return null;
    if (fin.isBefore(debut) || fin.isAtSameMomentAs(debut)) {
      return EvenementStrings.errorDateFinBeforeDebut;
    }
    return null;
  }
}
