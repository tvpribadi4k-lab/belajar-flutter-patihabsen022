import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'in_memory_db.dart';
import '../models/user_model.dart';

class InMemoryDB {
  static List<UserModel> _users = [];
  static int _nextId = 1;

  static Future<UserModel> createUser(UserModel user) async {
    user.id = _nextId++;
    _users.add(user);
    return user;
  }

  static Future<List<UserModel>> getAllUsers() async {
    _users.sort((a, b) => (a.id ?? 0).compareTo(b.id ?? 0));
    return List.from(_users);
  }

  static Future<UserModel?> getUserById(int id) async {
    return _users.firstWhereOrNull((u) => u.id == id);
  }

  static Future<int> updateUser(UserModel user) async {
    final index = _users.indexWhere((u) => u.id == user.id);
    if (index != -1) {
      _users[index] = user;
      return 1;
    }
    return 0;
  }

  static Future<int> deleteUser(int id) async {
    final index = _users.indexWhere((u) => u.id == id);
    if (index != -1) {
      _users.removeAt(index);
      return 1;
    }
    return 0;
  }
}

class DatabaseHelper {
  // Singleton - hanya ada 1 instance DatabaseHelper di seluruh aplikasi
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;

  DatabaseHelper._init();

  // Getter database - buat database baru jika belum ada
  Future<Database> get database async {
    if (!kIsWeb) {
      if (_database != null) return _database!;
      _database = await _initDB('users.db');
      return _database!;
    }
    throw UnimplementedError('Database only used on non-web platforms');
  }

  // Inisialisasi database, tentukan path penyimpanan
  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);

    return await openDatabase(
      path,
      version: 1,
      onCreate: _createDB,
    );
  }

  // Buat tabel users saat pertama kali database dibuat
  Future<void> _createDB(Database db, int version) async {
    await db.execute('''
      CREATE TABLE users (
        id    INTEGER PRIMARY KEY AUTOINCREMENT,
        name  TEXT    NOT NULL,
        age   INTEGER NOT NULL
      )
    ''');
  }

  // ─── CREATE ────────────────────────────────────────────────────────────────
  Future<UserModel> createUser(UserModel user) async {
    if (kIsWeb) {
      return InMemoryDatabaseHelper.createUser(user);
    }
    final db = await instance.database;
    final id = await db.insert('users', user.toMap());
    return user..id = id;
  }

  // ─── READ (semua) ──────────────────────────────────────────────────────────
  Future<List<UserModel>> getAllUsers() async {
    if (kIsWeb) {
      return InMemoryDatabaseHelper.getAllUsers();
    }
    final db = await instance.database;
    final result = await db.query('users', orderBy: 'id ASC');
    return result.map((map) => UserModel.fromMap(map)).toList();
  }

  // ─── READ (satu) ───────────────────────────────────────────────────────────
  Future<UserModel?> getUserById(int id) async {
    if (kIsWeb) {
      return InMemoryDatabaseHelper.getUserById(id);
    }
    final db = await instance.database;
    final result = await db.query(
      'users',
      where: 'id = ?',
      whereArgs: [id],
    );
    if (result.isNotEmpty) return UserModel.fromMap(result.first);
    return null;
  }

  // ─── UPDATE ────────────────────────────────────────────────────────────────
  Future<int> updateUser(UserModel user) async {
    if (kIsWeb) {
      return InMemoryDatabaseHelper.updateUser(user);
    }
    final db = await instance.database;
    return await db.update(
      'users',
      user.toMap(),
      where: 'id = ?',
      whereArgs: [user.id],
    );
  }

  // ─── DELETE ────────────────────────────────────────────────────────────────
  Future<int> deleteUser(int id) async {
    if (kIsWeb) {
      return InMemoryDatabaseHelper.deleteUser(id);
    }
    final db = await instance.database;
    return await db.delete(
      'users',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // Tutup koneksi database
  Future<void> close() async {
    if (!kIsWeb) {
      final db = await instance.database;
      await db.close();
    }
  }
}

extension on List<UserModel> {
  UserModel? firstWhereOrNull(bool Function(UserModel element) test) {
    try {
      return firstWhere(test);
    } catch (e) {
      return null;
    }
  }
}
