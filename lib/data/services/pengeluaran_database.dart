import 'package:path/path.dart';
import 'package:flutter/foundation.dart' show visibleForTesting;
import 'package:sqflite/sqflite.dart';

import '../../domain/models/pengeluaran.dart';

/// Kelas akses database SQLite untuk pengeluaran.
class PengeluaranDatabase {
  static final PengeluaranDatabase instance = PengeluaranDatabase._internal();

  PengeluaranDatabase._internal();

  factory PengeluaranDatabase() => instance;

  static Database? _database;

  Future<Database> get database async {
    _database ??= await _openDatabase();
    return _database!;
  }

  /// Membuka database dengan migrasi versi 1 -> 2.
  Future<Database> _openDatabase() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, 'nusa_dompet.db');

    return openDatabase(
      path,
      version: 2,
      onCreate: _onCreate,
      onUpgrade: _onUpgrade,
    );
  }

  /// Membuat tabel pengeluaran (versi 1).
  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE pengeluaran (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        keterangan TEXT NOT NULL,
        nominal REAL NOT NULL,
        kategori TEXT NOT NULL,
        tanggal TEXT NOT NULL,
        metode_bayar TEXT NOT NULL DEFAULT 'Tunai'
      )
    ''');
  }

  /// Migrasi versi 1 ke 2: tambah kolom metode_bayar.
  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 2) {
      await db.execute(
        "ALTER TABLE pengeluaran ADD COLUMN metode_bayar TEXT NOT NULL DEFAULT 'Tunai'",
      );
    }
  }

  /// Menambah pengeluaran baru, mengembalikan id baris baru.
  Future<int> tambah(Pengeluaran item) async {
    final db = await database;
    return db.insert('pengeluaran', item.toMap());
  }

  /// Mengambil semua pengeluaran, terbaru di atas.
  Future<List<Pengeluaran>> ambilSemua({String? kategori}) async {
    final db = await database;
    final result = await db.query(
      'pengeluaran',
      where: kategori != null ? 'kategori = ?' : null,
      whereArgs: kategori != null ? [kategori] : null,
      orderBy: 'tanggal DESC',
    );
    return result.map((row) => Pengeluaran.fromMap(row)).toList();
  }

  /// Mengubah data pengeluaran berdasarkan id.
  Future<int> ubah(Pengeluaran item) async {
    final db = await database;
    return db.update(
      'pengeluaran',
      item.toMap(),
      where: 'id = ?',
      whereArgs: [item.id],
    );
  }

  /// Menghapus pengeluaran berdasarkan id.
  Future<int> hapus(int id) async {
    final db = await database;
    return db.delete(
      'pengeluaran',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  /// Helper untuk pengujian: memakai database khusus (mis. in-memory ffi).
  @visibleForTesting
  void useDatabase(Database db) {
    _database = db;
  }

  /// Helper untuk pengujian: membuat database in-memory versi 2.
  @visibleForTesting
  Future<Database> openInMemory() {
    return openDatabase(
      inMemoryDatabasePath,
      version: 2,
      singleInstance: false,
      onCreate: _onCreate,
      onUpgrade: _onUpgrade,
    );
  }
}
