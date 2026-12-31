import 'package:flutter_test/flutter_test.dart';
import 'package:nusa_dompet/data/services/pengeluaran_database.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });

  test('migrasi versi 1 ke 2: data lama tetap ada, metode_bayar default Tunai', () async {
    // 1. Buat database versi 1 (tanpa kolom metode_bayar).
    final db1 = await databaseFactoryFfi.openDatabase(inMemoryDatabasePath, options: OpenDatabaseOptions(
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE pengeluaran (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            keterangan TEXT NOT NULL,
            nominal REAL NOT NULL,
            kategori TEXT NOT NULL,
            tanggal TEXT NOT NULL
          )
        ''');
      },
    ));

    await db1.insert('pengeluaran', {
      'keterangan': 'Nasi padang',
      'nominal': 18000.0,
      'kategori': 'Makan',
      'tanggal': '2026-12-01',
    });

    // 2. Buka ulang dengan versi 2 -> onUpgrade menambah kolom metode_bayar.
    final db2 = await databaseFactoryFfi.openDatabase(inMemoryDatabasePath, options: OpenDatabaseOptions(
      version: 2,
      onUpgrade: (db, oldVersion, newVersion) async {
        if (oldVersion < 2) {
          await db.execute(
            "ALTER TABLE pengeluaran ADD COLUMN metode_bayar TEXT NOT NULL DEFAULT 'Tunai'",
          );
        }
      },
    ));
    PengeluaranDatabase.instance.useDatabase(db2);

    // 3. Data lama masih ada dan metode_bayar bernilai Tunai.
    final daftar = await PengeluaranDatabase.instance.ambilSemua();
    expect(daftar.length, 1);
    expect(daftar.first.keterangan, 'Nasi padang');
    expect(daftar.first.metodeBayar, 'Tunai');

    await db2.close();
    await db1.close();
  });
}
