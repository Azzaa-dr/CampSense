import 'package:sqflite/sqflite.dart';
import '../../../core/database/module_schema.dart';
import '../../../core/utils/date_format_fr.dart';

/// Schéma SQLite pour le module Événement.
///
/// Table : `events_sorties` — un événement de camping lié à un camping.
///
/// Préfixe de table : `events_` (défini dans le contrat d'intégration).
class EvenementSchema implements ModuleSchema {
  @override
  String get moduleName => 'event';

  @override
  Future<void> onCreate(Database db) async {
    await db.execute('''
      CREATE TABLE IF NOT EXISTS events_sorties (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        user_id INTEGER NOT NULL REFERENCES users(id) ON DELETE CASCADE,
        nom TEXT NOT NULL,
        lieu TEXT NOT NULL,
        campsite_name TEXT,
        date_debut TEXT NOT NULL,
        date_fin TEXT NOT NULL,
        description TEXT,
        places_disponibles INTEGER,
        places_inscrites INTEGER NOT NULL DEFAULT 0,
        contact TEXT,
        created_at TEXT NOT NULL,
        updated_at TEXT NOT NULL
      );
    ''');

    await db.execute('''
      CREATE INDEX IF NOT EXISTS idx_events_sorties_user_id
      ON events_sorties(user_id);
    ''');

    await db.execute('''
      CREATE INDEX IF NOT EXISTS idx_events_sorties_date_debut
      ON events_sorties(date_debut);
    ''');

    await _seedDemoEvents(db);
  }

  @override
  Future<void> onUpgrade(Database db, int oldVersion, int newVersion) async {
    await onCreate(db);
  }

  /// Insère 3 événements de démonstration si la table est vide.
  Future<void> _seedDemoEvents(Database db) async {
    final count = Sqflite.firstIntValue(
      await db.rawQuery('SELECT COUNT(*) FROM events_sorties'),
    );
    if (count != null && count > 0) return;

    // Récupère l'id du premier utilisateur créé (l'utilisateur demo).
    final users = await db.query('users', columns: ['id'], limit: 1);
    if (users.isEmpty) return;
    final userId = users.first['id'] as int;

    final now = DateFormatFr.toIso(DateTime.now());

    final demos = [
      {
        'user_id': userId,
        'nom': 'Bivouac des Dunes',
        'lieu': 'Douz, Kébili',
        'campsite_name': 'Camp du Sahara',
        'date_debut': '2027-07-10T08:00:00.000',
        'date_fin': '2027-07-12T18:00:00.000',
        'description':
            'Trois jours de bivouac au cœur du désert tunisien. Nuits sous les étoiles, balade en dromadaire et cuisine bédouine au programme.',
        'places_disponibles': 20,
        'places_inscrites': 8,
        'contact': 'bivouac.dunes@campsense.tn',
        'created_at': now,
        'updated_at': now,
      },
      {
        'user_id': userId,
        'nom': 'Randonnée Ain Drahem',
        'lieu': 'Ain Drahem, Jendouba',
        'campsite_name': 'Forêt des Chênes',
        'date_debut': '2027-05-20T07:00:00.000',
        'date_fin': '2027-05-21T17:00:00.000',
        'description':
            'Randonnée de 2 jours dans la forêt de chênes-lièges d\'Ain Drahem. Niveau intermédiaire, tente individuelle requise.',
        'places_disponibles': 15,
        'places_inscrites': 15,
        'contact': 'rando.aindragem@campsense.tn',
        'created_at': now,
        'updated_at': now,
      },
      {
        'user_id': userId,
        'nom': 'Camp Côtier Bizerte',
        'lieu': 'Plage de Rafraf, Bizerte',
        'campsite_name': 'Rafraf Sauvage',
        'date_debut': '2026-08-05T09:00:00.000',
        'date_fin': '2026-08-07T14:00:00.000',
        'description':
            'Week-end camping sur la plage de Rafraf. Feux de camp, baignade et ateliers survie côtière.',
        'places_disponibles': null,
        'places_inscrites': 12,
        'contact': null,
        'created_at': now,
        'updated_at': now,
      },
    ];

    for (final event in demos) {
      await db.insert('events_sorties', event,
          conflictAlgorithm: ConflictAlgorithm.abort);
    }
  }
}
