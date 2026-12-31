import '../../data/services/pengeluaran_database.dart';
import '../../domain/models/pengeluaran.dart';

/// ViewModel: menghubungkan UI dengan database.
class PengeluaranViewModel {
  final _db = PengeluaranDatabase();

  List<Pengeluaran> _daftar = [];
  double _total = 0;

  List<Pengeluaran> get daftar => _daftar;
  double get total => _total;

  Future<void> muat({String? kategori}) async {
    _daftar = await _db.ambilSemua(kategori: kategori);
    _total = _daftar.fold(0.0, (sum, item) => sum + item.nominal);
  }

  Future<void> simpan(Pengeluaran item) async {
    if (item.id == null) {
      await _db.tambah(item);
    } else {
      await _db.ubah(item);
    }
    await muat(kategori: item.kategori);
    await muat();
  }

  Future<void> hapus(int id) async {
    await _db.hapus(id);
    await muat();
  }
}
