import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/formula.dart';
import 'formula_data.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;

  DatabaseHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('study_formula.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);
    return await openDatabase(path, version: 1, onCreate: _createDB);
  }

  Future _createDB(Database db, int version) async {
    await db.execute('''
      CREATE TABLE subjects (
        id INTEGER PRIMARY KEY,
        name TEXT NOT NULL
      )
    ''');
    await db.execute('''
      CREATE TABLE topics (
        id INTEGER PRIMARY KEY,
        subject_id INTEGER NOT NULL,
        name TEXT NOT NULL,
        grade INTEGER DEFAULT 0,
        FOREIGN KEY (subject_id) REFERENCES subjects(id)
      )
    ''');
    await db.execute('''
      CREATE TABLE formulas (
        id INTEGER PRIMARY KEY,
        topic_id INTEGER NOT NULL,
        title TEXT NOT NULL,
        formula TEXT NOT NULL,
        description TEXT,
        example TEXT,
        variables TEXT,
        grade INTEGER DEFAULT 0,
        FOREIGN KEY (topic_id) REFERENCES topics(id)
      )
    ''');
    await _seedData(db);
  }

  Future _seedData(Database db) async {
    for (final s in kSubjects) {
      await db.insert('subjects', {'id': s.id, 'name': s.name});
    }
    for (final t in kTopics) {
      await db.insert('topics', t.toMap());
    }
    for (final f in kFormulas) {
      await db.insert('formulas', f.toMap());
    }
  }

  Future<List<Subject>> getAllSubjects() async {
    final db = await database;
    final result = await db.query('subjects');
    return result.map((r) {
      final s = kSubjects.firstWhere(
        (s) => s.id == r['id'],
        orElse: () => Subject.fromMap(r),
      );
      return s;
    }).toList();
  }

  Future<List<Topic>> getTopicsBySubject(int subjectId) async {
    final db = await database;
    final result = await db.query(
      'topics',
      where: 'subject_id = ?',
      whereArgs: [subjectId],
    );
    return result.map((r) => Topic.fromMap(r)).toList();
  }

  Future<List<Formula>> getFormulasByTopic(int topicId) async {
    final db = await database;
    final result = await db.rawQuery('''
      SELECT f.*, t.name as topic_name, s.name as subject_name
      FROM formulas f
      JOIN topics t ON f.topic_id = t.id
      JOIN subjects s ON t.subject_id = s.id
      WHERE f.topic_id = ?
    ''', [topicId]);
    return result.map((r) => Formula.fromMap(r)).toList();
  }

  Future<List<Formula>> getFormulasByGrade(int grade) async {
    final db = await database;
    final result = await db.rawQuery('''
      SELECT f.*, t.name as topic_name, s.name as subject_name
      FROM formulas f
      JOIN topics t ON f.topic_id = t.id
      JOIN subjects s ON t.subject_id = s.id
      WHERE f.grade = ?
      ORDER BY s.name, t.name
    ''', [grade]);
    return result.map((r) => Formula.fromMap(r)).toList();
  }

  Future<List<Formula>> searchFormulas(String query) async {
    final db = await database;
    final result = await db.rawQuery('''
      SELECT f.*, t.name as topic_name, s.name as subject_name
      FROM formulas f
      JOIN topics t ON f.topic_id = t.id
      JOIN subjects s ON t.subject_id = s.id
      WHERE f.title LIKE ? OR f.description LIKE ? OR f.formula LIKE ?
      ORDER BY f.title
    ''', ['%$query%', '%$query%', '%$query%']);
    return result.map((r) => Formula.fromMap(r)).toList();
  }

  Future<List<Formula>> getFormulasByIds(List<int> ids) async {
    if (ids.isEmpty) return [];
    final db = await database;
    final placeholders = ids.map((_) => '?').join(',');
    final result = await db.rawQuery('''
      SELECT f.*, t.name as topic_name, s.name as subject_name
      FROM formulas f
      JOIN topics t ON f.topic_id = t.id
      JOIN subjects s ON t.subject_id = s.id
      WHERE f.id IN ($placeholders)
    ''', ids);
    return result.map((r) => Formula.fromMap(r)).toList();
  }

  Future<List<Formula>> getAllFormulas() async {
    final db = await database;
    final result = await db.rawQuery('''
      SELECT f.*, t.name as topic_name, s.name as subject_name
      FROM formulas f
      JOIN topics t ON f.topic_id = t.id
      JOIN subjects s ON t.subject_id = s.id
      ORDER BY s.name, t.name, f.title
    ''');
    return result.map((r) => Formula.fromMap(r)).toList();
  }
}
