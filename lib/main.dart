import 'dart:io' show Platform;

import 'package:flutter/material.dart';
import 'package:sqflite/sqflite.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'ui/pengeluaran/daftar_pengeluaran_screen.dart';

void main() {
  // Di desktop (Linux/Windows/macOS) gunakan sqflite_common_ffi;
  // di perangkat mobile sqflite native tetap dipakai.
  if (Platform.isLinux || Platform.isWindows || Platform.isMacOS) {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  }
  runApp(const NusaDompetApp());
}

class NusaDompetApp extends StatelessWidget {
  const NusaDompetApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'NusaDompet',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.teal),
        useMaterial3: true,
      ),
      home: const DaftarPengeluaranScreen(),
    );
  }
}
