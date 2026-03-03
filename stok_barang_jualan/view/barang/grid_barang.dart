import 'dart:io';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:stok_barang/controller/barang_controller.dart';
import 'package:stok_barang/models/barang.dart';
import 'package:stok_barang/view/widgets/app_drawer.dart';
import 'package:stok_barang/view/transaksi/barang_keluar.dart';
import 'package:stok_barang/view/barang/edit_barang.dart';
import 'package:stok_barang/view/transaksi/barang_tambah.dart';

import 'barang_masuk.dart';
import '../../theme/app_colors.dart';

class GridBarang extends StatefulWidget {
  const GridBarang({super.key});

  @override
  State<GridBarang> createState() => _GridBarangState();
}

class _GridBarangState extends State<GridBarang> {
  final BarangController _controller = BarangController();
  late Future<List<Barang>> _futureBarang;
  String _query = '';

  @override
  void initState() {
    super.initState();
    _loadBarang();
  }

  void _loadBarang() {
    setState(() {
      _futureBarang = _controller.getAll();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      drawer: const AppDrawer(selectedMenu: 'grid barang'),
      appBar: AppBar(
        title: const Text('Stok Barang Jualan', style: TextStyle(color: AppColors.white)),
        backgroundColor: AppColors.primary,
        elevation: 0,
        iconTheme: const IconThemeData(color: AppColors.white),
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: AppColors.secondary,
        child: const Icon(Icons.add, color: AppColors.white),
        onPressed: () async {
          final refresh = await Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const BarangMasuk()),
          );
          if (refresh == true) {
            _loadBarang();
          }
        },
      ),
      body: Stack(
        children: [
          FutureBuilder<List<Barang>>(
            future: _futureBarang,
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }

              if (snapshot.hasError) {
                return Center(child: Text('Error: ${snapshot.error}'));
              }

              final data = (snapshot.data ?? []).where((barang) {
                return barang.nama.toLowerCase().contains(_query.toLowerCase());
              }).toList();

              if (data.isEmpty) {
                return const Center(child: Text('Belum ada barang'));
              }

              return GridView.builder(
                padding: const EdgeInsets.fromLTRB(15, 80, 15, 90),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 3,
                  crossAxisSpacing: 10.0,
                  mainAxisSpacing: 20.0,
                  childAspectRatio: 0.70,
                ),
                itemCount: data.length,
                itemBuilder: (context, index) {
                  return _tampilanBarang(data[index]);
                },
              );
            },
          ),
          Positioned(top: 12, left: 15, right: 15, child: _searchBar()),
        ],
      ),
    );
  }

  Widget _searchBar() {
    return Material(
      elevation: 3,
      borderRadius: BorderRadius.circular(8),
      child: TextField(
        cursorColor: AppColors.black,
        onChanged: (value) {
          setState(() {
            _query = value;
          });
        },
        decoration: InputDecoration(
          hintText: 'Cari barang...',
          prefixIcon: const Icon(Icons.search),
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 12,
            vertical: 14,
          ),
          filled: true,
          fillColor: AppColors.white,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide: BorderSide.none,
          ),
        ),
      ),
    );
  }

  Widget _tampilanBarang(Barang barang) {
    final currencyFormatter = NumberFormat.currency(
      locale: 'id_ID',
      symbol: 'Rp ',
      decimalDigits: 0,
    );
    return GestureDetector(
      onTap: () =>
          showDialog(context: context, builder: (context) => _tujuan(barang)),
      child: Container(
        padding: const EdgeInsets.all(8.0),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: AppColors.secondary, width: 2),
          color: AppColors.white,
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            barang.fotoPath != null && File(barang.fotoPath!).existsSync()
                ? Image.file(
                    File(barang.fotoPath!),
                    height: 75,
                    fit: BoxFit.cover,
                  )
                : const Icon(Icons.image, color: AppColors.secondary, size: 70),
            const SizedBox(height: 8),
            Text(
              barang.nama,
              style: const TextStyle(fontWeight: FontWeight.bold),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 4),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  currencyFormatter.format(barang.harga),
                  style: const TextStyle(fontSize: 11),
                ),
                Text('${barang.stok}', style: const TextStyle(fontSize: 11)),
              ],
            ),

            const SizedBox(height: 6),
            Expanded(
              child: Text(
                barang.deskripsi.isEmpty ? "-" : barang.deskripsi,
                style: const TextStyle(fontSize: 10, color: AppColors.disabled),
                textAlign: TextAlign.center,
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ================= DIALOG =================
  Widget _tujuan(Barang barang) {
    return SimpleDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      backgroundColor: AppColors.blue50,
      title: Text(
        barang.nama,
        style: const TextStyle(
          fontWeight: FontWeight.bold,
          color: AppColors.accent,
        ),
      ),
      children: [
        _opsi("Kurang", Icons.remove, BarangKeluar(barang: barang)),
        _opsi("Tambah", Icons.add, TambahBarang(barang: barang)),
        _opsi("Edit", Icons.edit, EditBarang(barang: barang)),
        SimpleDialogOption(
          onPressed: () {
            Navigator.pop(context);
            showDialog(
              context: context,
              builder: (context) => _hapusBarang(barang),
            );
          },
          child: Row(
            children: const [
              Icon(Icons.delete, color: AppColors.secondary),
              SizedBox(width: 12),
              Text("Hapus Barang"),
            ],
          ),
        ),
      ],
    );
  }

  Widget _opsi(String text, IconData icon, Widget tujuan) {
    return SimpleDialogOption(
      onPressed: () {
        Navigator.pop(context);
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => tujuan),
        ).then((result) {
          if (result == true) {
            _loadBarang();
          }
        });
      },
      child: Row(
        children: [
          Icon(icon, size: 20, color: AppColors.secondary),
          const SizedBox(width: 12),
          Text(text, style: const TextStyle(fontWeight: FontWeight.w500)),
        ],
      ),
    );
  }

  Widget _hapusBarang(Barang barang) {
    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      backgroundColor: AppColors.blue50,
      title: Row(
        children: const [
          Icon(Icons.warning_amber_rounded, color: AppColors.accent, size: 28),
          SizedBox(width: 10),
          Text(
            "Hapus Barang",
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: AppColors.accent,
            ),
          ),
        ],
      ),
      content: const Text(
        "Apakah Anda yakin ingin menghapus barang ini?",
        style: TextStyle(fontSize: 14, color: AppColors.black87),
      ),
      actions: [
        OutlinedButton(
          onPressed: () => Navigator.pop(context),
          child: const Text("BATAL"),
        ),
        ElevatedButton(
          onPressed: () async {
            try {
              await _controller.delete(barang.id!);
              if (!mounted) return;
              Navigator.pop(context); // Tutup Dialog
              _loadBarang(); // Refresh Grid
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text("Barang berhasil dihapus"),
                  backgroundColor: AppColors.success,
                ),
              );
            } catch (e) {
              if (!mounted) return;
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text("Gagal menghapus barang."),
                  backgroundColor: AppColors.error,
                ),
              );
            }
          },
          style: ElevatedButton.styleFrom(backgroundColor: AppColors.accent),
          child: const Text("HAPUS"),
        ),
      ],
    );
  }
}
