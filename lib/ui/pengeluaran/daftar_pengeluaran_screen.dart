import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../domain/models/pengeluaran.dart';
import 'form_pengeluaran_screen.dart';
import 'pengeluaran_view_model.dart';

/// Halaman daftar pengeluaran: total, filter kategori, hapus via Dismissible.
class DaftarPengeluaranScreen extends StatefulWidget {
  const DaftarPengeluaranScreen({super.key});

  @override
  State<DaftarPengeluaranScreen> createState() => _DaftarPengeluaranScreenState();
}

class _DaftarPengeluaranScreenState extends State<DaftarPengeluaranScreen> {
  final _viewModel = PengeluaranViewModel();
  String? _filterKategori;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _muatData();
  }

  Future<void> _muatData() async {
    await _viewModel.muat(kategori: _filterKategori);
    if (mounted) setState(() => _loading = false);
  }

  String _formatRupiah(double value) {
    return 'Rp ${NumberFormat('#,###').format(value)}';
  }

  Future<void> _bukaForm({Pengeluaran? item}) async {
    final hasil = await Navigator.push<Pengeluaran>(
      context,
      MaterialPageRoute(builder: (_) => FormPengeluaranScreen(existing: item)),
    );
    if (hasil != null) {
      await _viewModel.simpan(hasil);
    }
    _filterKategori = null;
    _muatData();
  }

  @override
  Widget build(BuildContext context) {
    final formatter = DateFormat('dd MMM yyyy');
    return Scaffold(
      appBar: AppBar(
        title: const Text('NusaDompet'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                // Kartu total pengeluaran
                Card(
                  margin: const EdgeInsets.fromLTRB(12, 12, 12, 4),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('Total Pengeluaran',
                            style: TextStyle(fontSize: 16)),
                        Text(
                          _formatRupiah(_viewModel.total),
                          style: const TextStyle(
                              fontSize: 20, fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                  ),
                ),
                // Filter kategori dengan ChoiceChip
                SizedBox(
                  height: 52,
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    children: [
                      for (final kategori in Pengeluaran.daftarKategori)
                        Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: ChoiceChip(
                            label: Text(kategori),
                            selected: _filterKategori == kategori,
                            onSelected: (selected) {
                              setState(() {
                                _filterKategori = selected ? kategori : null;
                                _loading = true;
                              });
                              _muatData();
                            },
                          ),
                        ),
                    ],
                  ),
                ),
                // Daftar pengeluaran
                Expanded(
                  child: _viewModel.daftar.isEmpty
                      ? const Center(child: Text('Belum ada pengeluaran'))
                      : ListView.builder(
                          itemCount: _viewModel.daftar.length,
                          itemBuilder: (context, index) {
                            final item = _viewModel.daftar[index];
                            final tanggal = DateTime.tryParse(item.tanggal) ??
                                DateTime.now();
                            return Dismissible(
                              key: ValueKey(item.id),
                              direction: DismissDirection.endToStart,
                              background: Container(
                                color: Colors.red,
                                alignment: Alignment.centerRight,
                                padding: const EdgeInsets.only(right: 20),
                                child: const Icon(Icons.delete,
                                    color: Colors.white),
                              ),
                              confirmDismiss: (_) async {
                                return await showDialog<bool>(
                                  context: context,
                                  builder: (ctx) => AlertDialog(
                                    title: const Text('Hapus pengeluaran?'),
                                    content: Text(item.keterangan),
                                    actions: [
                                      TextButton(
                                        onPressed: () => Navigator.pop(ctx, false),
                                        child: const Text('Batal'),
                                      ),
                                      TextButton(
                                        onPressed: () => Navigator.pop(ctx, true),
                                        child: const Text('Hapus'),
                                      ),
                                    ],
                                  ),
                                );
                              },
                              onDismissed: (_) async {
                                await _viewModel.hapus(item.id!);
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                      content: Text('Pengeluaran dihapus')),
                                );
                                _muatData();
                              },
                              child: ListTile(
                                leading: CircleAvatar(
                                  child: Text(item.kategori[0]),
                                ),
                                title: Text(item.keterangan),
                                subtitle: Text(
                                    '${item.kategori} • ${formatter.format(tanggal)} • ${item.metodeBayar}'),
                                trailing: Text(
                                  _formatRupiah(item.nominal),
                                  style: const TextStyle(
                                      fontWeight: FontWeight.bold),
                                ),
                                onTap: () => _bukaForm(item: item),
                              ),
                            );
                          },
                        ),
                ),
              ],
            ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _bukaForm,
        icon: const Icon(Icons.add),
        label: const Text('Tambah'),
      ),
    );
  }
}
