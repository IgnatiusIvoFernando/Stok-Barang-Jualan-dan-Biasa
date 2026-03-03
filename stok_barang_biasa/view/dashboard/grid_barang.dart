import 'dart:io';
import 'package:flutter/material.dart';
import 'package:stok_barang/controller/barang_controller.dart';
import 'package:stok_barang/models/barang.dart';
import 'package:stok_barang/view/components/app_drawer.dart';
import 'package:stok_barang/view/form/barang_keluar.dart';
import 'package:stok_barang/view/form/edit_barang.dart';
import 'package:stok_barang/view/form/barang_tambah.dart';
import 'package:stok_barang/theme/app_colors.dart';

import 'package:stok_barang/view/form/barang_masuk.dart';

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
        title: const Text('Stok Barang'),
        backgroundColor: AppColors.secondaryAccent,
        elevation: 0,
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: AppColors.warning,
        child: const Icon(Icons.add, color: AppColors.textWhite),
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
        cursorColor: AppColors.textBlack,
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
          fillColor: AppColors.textWhite,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide: BorderSide.none,
          ),
        ),
      ),
    );
  }

  Widget _tampilanBarang(Barang barang) {
    return GestureDetector(
      onTap: () =>
          showDialog(context: context, builder: (context) => _tujuan(barang)),
      child: Container(
        padding: const EdgeInsets.all(8.0),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: AppColors.warning.withOpacity(0.5),
            width: 1.5,
          ),
          color: AppColors.textWhite,
          boxShadow: [
            BoxShadow(
              color: AppColors.lightShadow,
              blurRadius: 4,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            // FOTO BARANG
            ClipRRect(
              borderRadius: BorderRadius.circular(5),
              child:
                  barang.fotoPath != null && File(barang.fotoPath!).existsSync()
                  ? Image.file(
                      File(barang.fotoPath!),
                      height: 80,
                      width: double.infinity,
                      fit: BoxFit.cover,
                    )
                  : Container(
                      height: 80,
                      color: AppColors.backgroundLight,
                      child: const Icon(
                        Icons.image,
                        color: AppColors.warning,
                        size: 50,
                      ),
                    ),
            ),
            const SizedBox(height: 8),

            Text(
              barang.nama,
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),

            const SizedBox(height: 4),

            Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              decoration: BoxDecoration(
                color: barang.stok <= 5
                    ? AppColors.errorLight
                    : AppColors.successLight,
                borderRadius: BorderRadius.circular(4),
              ),
              child: Text(
                'Stok: ${barang.stok}',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                  color: barang.stok <= 5 ? AppColors.error : AppColors.success,
                ),
              ),
            ),

            const SizedBox(height: 6),

            Expanded(
              child: Text(
                barang.deskripsi.isEmpty ? "Tanpa deskripsi" : barang.deskripsi,
                style: const TextStyle(
                  fontSize: 10,
                  color: Colors.grey,
                  fontStyle: FontStyle.italic,
                ),
                textAlign: TextAlign.center,
                maxLines: 2,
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
      backgroundColor: AppColors.backgroundLight,
      title: Text(
        barang.nama,
        style: const TextStyle(
          fontWeight: FontWeight.bold,
          color: AppColors.delete,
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
              Icon(Icons.delete, color: AppColors.warning),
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
          Icon(icon, size: 20, color: AppColors.warning),
          const SizedBox(width: 12),
          Text(text, style: const TextStyle(fontWeight: FontWeight.w500)),
        ],
      ),
    );
  }

  Widget _hapusBarang(Barang barang) {
    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      backgroundColor: AppColors.backgroundLight,
      title: Row(
        children: const [
          Icon(Icons.warning_amber_rounded, color: AppColors.delete, size: 28),
          SizedBox(width: 10),
          Text(
            "Hapus Barang",
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: AppColors.delete,
            ),
          ),
        ],
      ),
      content: const Text(
        "Apakah Anda yakin ingin menghapus barang ini?",
        style: TextStyle(fontSize: 14, color: AppColors.textBlack),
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
          style: ElevatedButton.styleFrom(backgroundColor: AppColors.delete),
          child: const Text("HAPUS"),
        ),
      ],
    );
  }
}
