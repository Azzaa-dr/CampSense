/// Modèle représentant un événement de camping CampSense.
///
/// Un événement est lié à un camping ([campsiteName]) et contient
/// les informations de participation (places disponibles, inscription).
class Evenement {
  final int? id;
  final int userId; // Créateur de l'événement
  final String nom;
  final String lieu;
  final String? campsiteName; // Camping associé (peut être saisi librement)
  final DateTime dateDebut;
  final DateTime dateFin;
  final String? description;
  final int? placesDisponibles;
  final int placesInscrites;
  final String? contact;
  final String createdAt; // ISO 8601
  final String updatedAt; // ISO 8601

  const Evenement({
    this.id,
    required this.userId,
    required this.nom,
    required this.lieu,
    this.campsiteName,
    required this.dateDebut,
    required this.dateFin,
    this.description,
    this.placesDisponibles,
    this.placesInscrites = 0,
    this.contact,
    required this.createdAt,
    required this.updatedAt,
  });

  /// Convertit l'événement en Map pour SQLite.
  Map<String, dynamic> toMap() {
    final map = <String, dynamic>{
      'user_id': userId,
      'nom': nom,
      'lieu': lieu,
      'campsite_name': campsiteName,
      'date_debut': dateDebut.toIso8601String(),
      'date_fin': dateFin.toIso8601String(),
      'description': description,
      'places_disponibles': placesDisponibles,
      'places_inscrites': placesInscrites,
      'contact': contact,
      'created_at': createdAt,
      'updated_at': updatedAt,
    };
    if (id != null) map['id'] = id;
    return map;
  }

  /// Crée un Evenement depuis une ligne SQLite.
  factory Evenement.fromMap(Map<String, dynamic> map) {
    return Evenement(
      id: map['id'] as int?,
      userId: map['user_id'] as int,
      nom: map['nom'] as String,
      lieu: map['lieu'] as String,
      campsiteName: map['campsite_name'] as String?,
      dateDebut: DateTime.parse(map['date_debut'] as String),
      dateFin: DateTime.parse(map['date_fin'] as String),
      description: map['description'] as String?,
      placesDisponibles: map['places_disponibles'] as int?,
      placesInscrites: (map['places_inscrites'] as int?) ?? 0,
      contact: map['contact'] as String?,
      createdAt: map['created_at'] as String,
      updatedAt: map['updated_at'] as String,
    );
  }

  /// Crée une copie avec les champs optionnellement remplacés.
  Evenement copyWith({
    int? id,
    int? userId,
    String? nom,
    String? lieu,
    String? campsiteName,
    DateTime? dateDebut,
    DateTime? dateFin,
    String? description,
    int? placesDisponibles,
    int? placesInscrites,
    String? contact,
    String? createdAt,
    String? updatedAt,
  }) {
    return Evenement(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      nom: nom ?? this.nom,
      lieu: lieu ?? this.lieu,
      campsiteName: campsiteName ?? this.campsiteName,
      dateDebut: dateDebut ?? this.dateDebut,
      dateFin: dateFin ?? this.dateFin,
      description: description ?? this.description,
      placesDisponibles: placesDisponibles ?? this.placesDisponibles,
      placesInscrites: placesInscrites ?? this.placesInscrites,
      contact: contact ?? this.contact,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  /// Indique si l'événement est à venir.
  bool get isUpcoming => dateDebut.isAfter(DateTime.now());

  /// Indique si l'événement est passé.
  bool get isPast => dateFin.isBefore(DateTime.now());

  /// Indique si l'événement est en cours.
  bool get isOngoing {
    final now = DateTime.now();
    return !now.isBefore(dateDebut) && !now.isAfter(dateFin);
  }

  /// Nombre de places restantes, ou null si illimité.
  int? get placesRestantes {
    if (placesDisponibles == null) return null;
    return (placesDisponibles! - placesInscrites).clamp(0, placesDisponibles!);
  }

  /// True si l'événement est complet.
  bool get isComplet {
    if (placesDisponibles == null) return false;
    return placesInscrites >= placesDisponibles!;
  }
}
