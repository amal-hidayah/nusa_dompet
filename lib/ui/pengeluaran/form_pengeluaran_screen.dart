import 'package:flutter/material.dart';

import '../../domain/models/pengeluaran.dart';

/// Halaman form tambah/ubah pengeluaran dengan validasi form.
class FormPengeluaranScreen extends StatefulWidget {
  final Pengeluaran? existing;

  const FormPengeluaranScreen({super.key, this.existing});

  @override
  State<FormPengeluaranScreen> createState() => _FormPengeluaranScreenState();
}

class _FormPengeluaranScreenState extends State<FormPengeluaranScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _keteranganController;
  late final TextEditingController _nominalController;
  late String _kategori;
  late String _metodeBayar;
  late DateTime _tanggal;

  bool get _isEdit => widget.existing != null;

  @override
  void initState() {
    super.initState();
    final item = widget.existing;
    _keteranganController = TextEditingController(text: item?.keterangan ?? '');
    _nominalController = TextEditingController(
        text: item == null ? '' : item.nominal.toStringAsFixed(0));
    _kategori = item?.kategori ?? Pengeluaran.daftarKategori.first;
    _metodeBayar = item?.metodeBayar ?? 'Tunai';
    _tanggal =
        item == null ? DateTime.now() : DateTime.tryParse(item.tanggal) ?? DateTime.now();
  }

  @override
  void dispose() {
    _keteranganController.dispose();
    _nominalController.dispose();
    super.dispose();
  }

  Future<void> _pilihTanggal() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _tanggal,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );
    if (picked != null) setState(() => _tanggal = picked);
  }

  void _simpan() {
    if (_formKey.currentState!.validate()) {
      final item = Pengeluaran(
        id: widget.existing?.id,
        keterangan: _keteranganController.text.trim(),
        nominal: double.parse(_nominalController.text.trim()),
        kategori: _kategori,
        tanggal: _tanggal.toIso8601String(),
        metodeBayar: _metodeBayar,
      );
      Navigator.pop(context, item);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_isEdit ? 'Ubah Pengeluaran' : 'Tambah Pengeluaran'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextFormField(
              controller: _keteranganController,
              decoration: const InputDecoration(
                labelText: 'Keterangan',
                border: OutlineInputBorder(),
              ),
              validator: (value) =>
                  value == null || value.trim().isEmpty ? 'Keterangan wajib diisi' : null,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _nominalController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Nominal (Rp)',
                border: OutlineInputBorder(),
              ),
              validator: (value) {
                final nominal = double.tryParse(value?.trim() ?? '');
                if (nominal == null || nominal <= 0) {
                  return 'Nominal harus angka lebih dari 0';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<String>(
              value: _kategori,
              decoration: const InputDecoration(
                labelText: 'Kategori',
                border: OutlineInputBorder(),
              ),
              items: Pengeluaran.daftarKategori
                  .map((k) => DropdownMenuItem(value: k, child: Text(k)))
                  .toList(),
              onChanged: (value) => setState(() => _kategori = value!),
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<String>(
              value: _metodeBayar,
              decoration: const InputDecoration(
                labelText: 'Metode Bayar',
                border: OutlineInputBorder(),
              ),
              items: ['Tunai', 'QRIS', 'E-Wallet', 'Kartu Debit']
                  .map((m) => DropdownMenuItem(value: m, child: Text(m)))
                  .toList(),
              onChanged: (value) => setState(() => _metodeBayar = value!),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: Text('Tanggal: ${_tanggal.toIso8601String().substring(0, 10)}'),
                ),
                TextButton.icon(
                  onPressed: _pilihTanggal,
                  icon: const Icon(Icons.calendar_today),
                  label: const Text('Pilih'),
                ),
              ],
            ),
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: _simpan,
              icon: const Icon(Icons.save),
              label: const Text('Simpan'),
            ),
          ],
        ),
      ),
    );
  }
}
