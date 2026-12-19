/// Chaînes de caractères spécifiques au module Événement.
///
/// Tous les libellés français sont centralisés ici.
class EvenementStrings {
  EvenementStrings._();

  // =========================================================================
  // ÉCRAN LISTE
  // =========================================================================
  static const String moduleLabel = 'Sorties';
  static const String homeTitle = 'Événements';
  static const String searchHint = 'Nom, lieu ou camping…';
  static const String filterAll = 'Tous';
  static const String filterUpcoming = 'À venir';
  static const String filterMine = 'Mes sorties';
  static const String emptyState = 'Aucun événement trouvé';
  static const String errorLoad = 'Impossible de charger les événements.';
  static const String buttonCreate = '+ Nouvel événement';

  // =========================================================================
  // ÉCRAN DÉTAIL
  // =========================================================================
  static const String detailSectionInfo = 'Informations';
  static const String detailSectionParticipation = 'Participation';
  static const String labelLieu = 'Lieu';
  static const String labelCamping = 'Camping';
  static const String labelDate = 'Date';
  static const String labelDescription = 'Description';
  static const String labelContact = 'Contact';
  static const String labelPlaces = 'Places';
  static const String labelInscrits = 'Inscrits';
  static const String eventNotFound = 'Événement introuvable';

  static String placesLabel(int? disponibles, int inscrits) {
    if (disponibles == null) return '$inscrits inscrit(s) · Illimité';
    return '$inscrits / $disponibles';
  }

  static String statut(bool upcoming, bool ongoing, bool past) {
    if (ongoing) return 'En cours';
    if (upcoming) return 'À venir';
    return 'Passé';
  }

  static String dureeLabel(DateTime debut, DateTime fin) {
    final diff = fin.difference(debut);
    final jours = diff.inDays;
    if (jours == 0) return 'Journée';
    if (jours == 1) return '1 nuit';
    return '$jours nuits';
  }

  // =========================================================================
  // FORMULAIRE
  // =========================================================================
  static const String formTitleCreate = 'Créer un événement';
  static const String formTitleEdit = 'Modifier l\'événement';

  static const String formNomLabel = 'Nom de l\'événement';
  static const String formNomHint = 'Ex. Bivouac des dunes';
  static const String formLieuLabel = 'Lieu';
  static const String formLieuHint = 'Ex. Douz, Kébili';
  static const String formCampingLabel = 'Camping associé';
  static const String formCampingHint = 'Ex. Camp du Sahara';
  static const String formDateDebutLabel = 'Date de début';
  static const String formDateFinLabel = 'Date de fin';
  static const String formDescriptionLabel = 'Description';
  static const String formDescriptionHint = 'Décrivez l\'événement…';
  static const String formPlacesLabel = 'Places disponibles';
  static const String formPlacesHint = 'Laisser vide = illimité';
  static const String formContactLabel = 'Contact';
  static const String formContactHint = 'Email ou téléphone';

  static const String formPublishButton = 'Publier l\'événement';
  static const String formSaveButton = 'Enregistrer';
  static const String formCancelCreateButton = 'Annuler la création';
  static const String formCancelEditButton = 'Abandonner les modifications';
  static const String formCancelConfirmMessage =
      'Les modifications non enregistrées seront perdues.';

  // =========================================================================
  // VALIDATION
  // =========================================================================
  static const String errorRequired = 'Ce champ est obligatoire';
  static const String errorNomTooLong =
      'Le nom doit contenir au plus 100 caractères.';
  static const String errorLieuTooLong =
      'Le lieu doit contenir au plus 100 caractères.';
  static const String errorDateInvalid = 'Date invalide.';
  static const String errorDateFinBeforeDebut =
      'La date de fin doit être après la date de début.';
  static const String errorPlacesInvalid =
      'Veuillez saisir un nombre entier positif.';
  static const String errorUserNotLoggedIn = 'Utilisateur non connecté.';
  static const String errorNotOwner =
      'Vous n\'êtes pas l\'organisateur de cet événement.';

  // =========================================================================
  // SNACKBARS
  // =========================================================================
  static const String snackbarCreated = 'Événement publié';
  static const String snackbarUpdated = 'Événement enregistré';
  static const String snackbarDeleted = 'Événement supprimé';

  // =========================================================================
  // DIALOGUE DE SUPPRESSION
  // =========================================================================
  static const String deleteConfirmTitle = 'Supprimer cet événement ?';
  static String deleteConfirmMessage(String nom) =>
      '« $nom » sera supprimé définitivement.';
  static const String deleteConfirmButton = 'Supprimer';

  // =========================================================================
  // BADGES / CHIPS
  // =========================================================================
  static const String badgeComplet = 'COMPLET';
  static const String badgeIllimite = 'ILLIMITÉ';
  static const String badgeUpcoming = 'À VENIR';
  static const String badgeOngoing = 'EN COURS';
  static const String badgePast = 'PASSÉ';
}
