import 'dart:io';
import 'package:path/path.dart' as path;
import 'package:flutter/material.dart';
import 'package:flutter_spinbox/flutter_spinbox.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';

import '../../controller/barang_controller.dart';
import '../../controller/dokumen_controller.dart';
import '../../models/barang.dart';
import '../../models/dokumen_item.dart';
import '../../models/dokumen_stok.dart';
import '../../theme/app_colors.dart'; // Import AppColors
import '../components/app_drawer.dart';

class BarangMasuk extends StatefulWidget {
  const BarangMasuk({super.key});

  @override
  State<BarangMasuk> createState() => _BarangMasukState();
}

class _BarangMasukState extends State<BarangMasuk> {
  final _formKey = GlobalKey<FormState>();

  final _namaController = TextEditingController();
  final _deskripsiController = TextEditingController();

  int _stok = 1;
  File? _foto;

  // ================= FOTO =================
  Future<void> _pilihFoto() async {
    final picker = ImagePicker();
    final picked = await picker.pickImage(source: ImageSource.gallery);
    if (picked == null) return;

    final ext = path.extension(picked.path);
    final fileName = '${DateTime.now().millisecondsSinceEpoch}$ext';
    final dir = await getApplicationDocumentsDirectory();

    final saved = await File(picked.path).copy('${dir.path}/$fileName');

    setState(() => _foto = saved);
  }

  // ================= PERBAIKAN LOGIKA SIMPAN =================
  Future<void> _simpanBarang() async {
    if (!_formKey.currentState!.validate()) return;

    final namaInput = _namaController.text.trim();

    try {
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => const Center(child: CircularProgressIndicator()),
      );

      final BarangController barangController = BarangController();
      bool isExist = await barangController.checkNamaExist(namaInput);

      if (isExist) {
        Navigator.pop(context); // Tutup loading
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Barang sudah terdaftar!'),
            backgroundColor: AppColors.error,
          ),
        );
        return;
      }

      final barangId = await barangController.insert(
        Barang(
          nama: namaInput,
          deskripsi: _deskripsiController.text.trim(),
          stok: 0,
          fotoPath: _foto?.path,
        ),
      );
      final docController = DokumenController();
      final docId = await docController.insertDokumen(
        DokumenStok(
          jenis: JenisDokumen.masuk,
          judul: "Stok Awal: $namaInput",
          tanggal: DateTime.now(),
          keterangan: "Pendaftaran barang baru",
        ),
      );

      await docController.tambahItem(
        DokumenItem(dokumenId: docId, barangId: barangId, qty: _stok),
        JenisDokumen.masuk,
      );

      if (!mounted) return;
      Navigator.pop(context);
      Navigator.pop(context, true);
    } catch (e) {
      if (mounted) Navigator.pop(context);
      debugPrint("Error Simpan: $e");
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Error: $e')));
    }
  }

  // ================= UI =================
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      drawer: const AppDrawer(selectedMenu: 'masuk'),
      appBar: AppBar(
        title: const Text('Barang Masuk'),
        backgroundColor: AppColors.secondaryAccent,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _areaUnggahFoto(),
              const SizedBox(height: 24),

              _input('Nama Barang', _namaController),
              _input(
                'Deskripsi',
                _deskripsiController,
                isMultiline: true,
                required: false,
              ),

              const SizedBox(height: 16),
              _inputStok(),
              const SizedBox(height: 32),

              _tombolSimpan(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _areaUnggahFoto() {
    return Center(
      child: GestureDetector(
        onTap: _pilihFoto,
        child: Container(
          width: 150,
          height: 150,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.warning, width: 2),
            color: Colors.grey[200],
          ),
          child: _foto == null
              ? const Icon(
                  Icons.add_a_photo_outlined,
                  size: 50,
                  color: AppColors.warning,
                )
              : ClipRRect(
                  borderRadius: BorderRadius.circular(16),
                  child: Image.file(_foto!, fit: BoxFit.cover),
                ),
        ),
      ),
    );
  }

  Widget _input(
    String label,
    TextEditingController controller, {
    TextInputType keyboard = TextInputType.text,
    bool isMultiline = false,
    bool required = true,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: const TextStyle(fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          TextFormField(
            controller: controller,
            keyboardType: keyboard,
            maxLines: isMultiline ? 3 : 1,
            validator: required
                ? (v) => v == null || v.isEmpty ? '$label wajib diisi!' : null
                : null,
            decoration: InputDecoration(
              contentPadding: const EdgeInsets.all(12),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _inputStok() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Kuantitas', style: TextStyle(fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        SizedBox(
          width: 200,
          child: SpinBox(
            min: 1,
            max: 1000000,
            value: _stok.toDouble(), // Gunakan variabel _stok
            onChanged: (v) {
              _stok = v.toInt();
            },
            decoration: InputDecoration(
              contentPadding: const EdgeInsets.symmetric(horizontal: 12),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _tombolSimpan() {
    return SizedBox(
      width: double.infinity,
      height: 50,
      child: ElevatedButton(
        onPressed: _simpanBarang,
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.warning,
          foregroundColor: AppColors.textWhite,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        ),
        child: const Text(
          'Simpan Barang',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
      ),
    );
  }
}
