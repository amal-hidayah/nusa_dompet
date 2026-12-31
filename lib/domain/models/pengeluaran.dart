import 'package:flutter/material.dart';

/// Model data pengeluaran harian.
@immutable
class Pengeluaran {
  final int? id;
  final String keterangan;
  final double nominal;
  final String kategori;
  final String tanggal;
  final String metodeBayar;

  static const List<String> daftarKategori = [
    'Makan',
    'Transport',
    'Kuliah',
    'Lainnya',
  ];

  const Pengeluaran({
    this.id,
    required this.keterangan,
    required this.nominal,
    required this.kategori,
    required this.tanggal,
    this.metodeBayar = 'Tunai',
  });

  /// Konversi objek ke Map untuk disimpan ke database.
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'keterangan': keterangan,
      'nominal': nominal,
      'kategori': kategori,
      'tanggal': tanggal,
      'metode_bayar': metodeBayar,
    };
  }

  /// Konversi baris database menjadi objek Pengeluaran.
  factory Pengeluaran.fromMap(Map<String, dynamic> map) {
    return Pengeluaran(
      id: map['id'] as int?,
      keterangan: map['keterangan'] as String,
      nominal: (map['nominal'] as num).toDouble(),
      kategori: map['kategori'] as String,
      tanggal: map['tanggal'] as String,
      metodeBayar: (map['metode_bayar'] as String?) ?? 'Tunai',
    );
  }

  Pengeluaran copyWith({
    int? id,
    String? keterangan,
    double? nominal,
    String? kategori,
    String? tanggal,
    String? metodeBayar,
  }) {
    return Pengeluaran(
      id: id ?? this.id,
      keterangan: keterangan ?? this.keterangan,
      nominal: nominal ?? this.nominal,
      kategori: kategori ?? this.kategori,
      tanggal: tanggal ?? this.tanggal,
      metodeBayar: metodeBayar ?? this.metodeBayar,
    );
  }
}
