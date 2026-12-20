import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class DatabaseHelper {
  DatabaseHelper._();

  static final DatabaseHelper instance = DatabaseHelper._();

  static Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;

    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    final databasesPath = await getDatabasesPath();
    final pathDatabase = join(databasesPath, 'endroits_favoris.db');

    return await openDatabase(
      pathDatabase,
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE endroits (
            id TEXT PRIMARY KEY,
            nom TEXT NOT NULL,
            image TEXT NOT NULL,
            latitude REAL,
            longitude REAL,
            adresse TEXT
          )
        ''');
      },
    );
  }

  // Ajouter un endroit
  Future<int> insererEndroit(Map<String, dynamic> endroit) async {
    final db = await database;

    return await db.insert(
      'endroits',
      endroit,
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  // Récupérer tous les endroits
  Future<List<Map<String, dynamic>>> recupererEndroits() async {
    final db = await database;

    return await db.query('endroits', orderBy: 'rowid DESC');
  }

  // Modifier un endroit existant
  Future<int> modifierEndroit(Map<String, dynamic> endroit) async {
    final db = await database;

    return await db.update(
      'endroits',
      endroit,
      where: 'id = ?',
      whereArgs: [endroit['id']],
    );
  }

  // Supprimer un endroit
  Future<int> supprimerEndroit(String id) async {
    final db = await database;

    return await db.delete('endroits', where: 'id = ?', whereArgs: [id]);
  }
}
