# NusaDompet 📱💰

Aplikasi pencatat pengeluaran harian mahasiswa (offline) dengan database **SQLite (`sqflite`)** — Tugas Sesi 12: Database SQLite.

## Fitur
- Tambah / ubah / hapus pengeluaran (hapus dengan geser `Dismissible` + konfirmasi)
- Total pengeluaran otomatis
- Filter kategori (`ChoiceChip`): Makan, Transport, Kuliah, Lainnya
- Daftar terurut terbaru di atas (`orderBy: tanggal DESC`)
- Form dengan validasi (`GlobalKey<FormState>`), nominal harus angka > 0, kategori `DropdownButtonFormField`
- **Migrasi database v1 → v2**: kolom `metode_bayar` ditambah via `ALTER TABLE` di `onUpgrade` (default `'Tunai'`)

## Struktur Proyek
```
lib/
├── main.dart
├── domain/models/pengeluaran.dart
├── data/services/pengeluaran_database.dart
└── ui/pengeluaran/
    ├── pengeluaran_view_model.dart
    ├── daftar_pengeluaran_screen.dart
    └── form_pengeluaran_screen.dart
test/
├── pengeluaran_database_test.dart   (4 test CRUD)
└── migrasi_test.dart                (1 test migrasi v1→v2)
```

## Screenshot

### Daftar Pengeluaran (kosong — awal)
![Daftar kosong](screenshot/daftar_kosong.png)

### Form Tambah Pengeluaran
![Form tambah](screenshot/form_tambah.png)

### Daftar Pengeluaran (dengan data)
![Daftar pengeluaran](screenshot/daftar_pengeluaran.png)

### Filter Kategori (ChoiceChip)
![Filter kategori](screenshot/filter_kategori.png)

### Daftar Setelah Aplikasi Ditutup Lalu Dibuka Lagi (data tetap ada — SQLite persisten)
![Setelah reopen](screenshot/daftar_setelah_reopen.png)

### Hasil `flutter test` (5 test: 4 CRUD + 1 migrasi)
![Flutter test](screenshot/hasil_flutter_test.png)

## Menjalankan
```bash
flutter pub get
flutter run          # emulator / HP
flutter test         # menjalankan 5 test dengan sqflite_common_ffi
```

> Catatan: di desktop, `main.dart` otomatis memakai `sqflite_common_ffi`; di Android/iOS memakai sqflite native.
