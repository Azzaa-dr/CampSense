import 'package:sqflite/sqflite.dart';
import '../../../core/database/app_database.dart';
import '../models/evenement.dart';
import 'evenement_repository.dart';

/// Implémentation SQLite de [EvenementRepository].
class SqliteEvenementRepository implements EvenementRepository {
  final AppDatabase _dbManager;

  SqliteEvenementRepository([AppDatabase? dbManager])
      : _dbManager = dbManager ?? AppDatabase.instance;

  Future<Database> get _db async => await _dbManager.database;

  static const String _table = 'events_sorties';

  @override
  Future<List<Evenement>> getEvenements({
    String? query,
    int? userId,
    bool? upcoming,
  }) async {
    final db = await _db;
    final whereClauses = <String>[];
    final whereArgs = <dynamic>[];

    if (query != null && query.trim().isNotEmpty) {
      whereClauses.add('(nom LIKE ? OR lieu LIKE ? OR campsite_name LIKE ?)');
      final q = '%${query.trim()}%';
      whereArgs.addAll([q, q, q]);
    }

    if (userId != null) {
      whereClauses.add('user_id = ?');
      whereArgs.add(userId);
    }

    if (upcoming == true) {
      whereClauses.add("julianday(date_debut) > julianday('now')");
    }

    final results = await db.query(
      _table,
      where: whereClauses.isNotEmpty ? whereClauses.join(' AND ') : null,
      whereArgs: whereArgs.isNotEmpty ? whereArgs : null,
      orderBy: 'date_debut ASC',
    );

    return results.map((m) => Evenement.fromMap(m)).toList();
  }

  @override
  Future<Evenement?> getEvenementById(int id) async {
    final db = await _db;
    final results = await db.query(
      _table,
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );
    if (results.isEmpty) return null;
    return Evenement.fromMap(results.first);
  }

  @override
  Future<Evenement> createEvenement(Evenement evenement) async {
    final db = await _db;
    final id = await db.insert(
      _table,
      evenement.toMap(),
      conflictAlgorithm: ConflictAlgorithm.abort,
    );
    return evenement.copyWith(id: id);
  }

  @override
  Future<int> updateEvenement(Evenement evenement) async {
    if (evenement.id == null) {
      throw ArgumentError('Impossible de mettre à jour un événement sans id.');
    }
    final db = await _db;
    return await db.update(
      _table,
      evenement.toMap(),
      where: 'id = ?',
      whereArgs: [evenement.id],
    );
  }

  @override
  Future<int> deleteEvenement(int id) async {
    final db = await _db;
    return await db.delete(_table, where: 'id = ?', whereArgs: [id]);
  }
}
