import 'package:flutter_test/flutter_test.dart';
import 'package:nusa_dompet/data/services/pengeluaran_database.dart';
import 'package:nusa_dompet/domain/models/pengeluaran.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });

  setUp(() async {
    final db = await PengeluaranDatabase.instance.openInMemory();
    PengeluaranDatabase.instance.useDatabase(db);
  });

  test('tambah dan ambilSemua mengembalikan data yang disimpan', () async {
    final id = await PengeluaranDatabase.instance.tambah(
      Pengeluaran(
        keterangan: 'Makan siang kampus',
        nominal: 15000,
        kategori: 'Makan',
        tanggal: '2026-12-28',
      ),
    );
    expect(id, greaterThan(0));

    final daftar = await PengeluaranDatabase.instance.ambilSemua();
    expect(daftar.length, 1);
    expect(daftar.first.keterangan, 'Makan siang kampus');
    expect(daftar.first.nominal, 15000);
    expect(daftar.first.kategori, 'Makan');
    expect(daftar.first.metodeBayar, 'Tunai');
  });

  test('ubah mengubah data sesuai id', () async {
    final id = await PengeluaranDatabase.instance.tambah(
      Pengeluaran(
        keterangan: 'Naik ojek',
        nominal: 8000,
        kategori: 'Transport',
        tanggal: '2026-12-28',
      ),
    );
    final daftar = await PengeluaranDatabase.instance.ambilSemua();
    final updated = daftar.first.copyWith(
      keterangan: 'Naik ojek online',
      nominal: 10000,
    );
    final rows = await PengeluaranDatabase.instance.ubah(updated);
    expect(rows, 1);

    final hasil = await PengeluaranDatabase.instance.ambilSemua();
    expect(hasil.first.keterangan, 'Naik ojek online');
    expect(hasil.first.nominal, 10000);
  });

  test('hapus menghilangkan data sesuai id', () async {
    final id = await PengeluaranDatabase.instance.tambah(
      Pengeluaran(
        keterangan: 'Beli alat tulis',
        nominal: 12000,
        kategori: 'Kuliah',
        tanggal: '2026-12-28',
      ),
    );
    await PengeluaranDatabase.instance.hapus(id);
    final daftar = await PengeluaranDatabase.instance.ambilSemua();
    expect(daftar.isEmpty, isTrue);
  });

  test('filter kategori dan orderBy tanggal DESC', () async {
    await PengeluaranDatabase.instance.tambah(Pengeluaran(
      keterangan: 'Roti',
      nominal: 5000,
      kategori: 'Makan',
      tanggal: '2026-12-27',
    ));
    await PengeluaranDatabase.instance.tambah(Pengeluaran(
      keterangan: 'Bensin',
      nominal: 20000,
      kategori: 'Transport',
      tanggal: '2026-12-28',
    ));

    final makan = await PengeluaranDatabase.instance.ambilSemua(kategori: 'Makan');
    expect(makan.length, 1);
    expect(makan.first.kategori, 'Makan');

    final semua = await PengeluaranDatabase.instance.ambilSemua();
    expect(semua.length, 2);
    // orderBy tanggal DESC: pengeluaran terbaru harus di atas.
    expect(semua.first.keterangan, 'Bensin');
  });
}
