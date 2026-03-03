import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../../controller/barang_controller.dart';
import '../../models/barang.dart';
import '../../theme/app_colors.dart';

class EditBarang extends StatefulWidget {
  final Barang barang;

  const EditBarang({super.key, required this.barang});

  @override
  State<EditBarang> createState() => _EditBarangState();
}

class _EditBarangState extends State<EditBarang> {
  final _formKey = GlobalKey<FormState>();
  final BarangController _controller = BarangController();

  late TextEditingController _namaController;
  late TextEditingController _hargaController;
  late TextEditingController _deskripsiController;

  File? _fotoBaru;

  @override
  void initState() {
    super.initState();
    _namaController = TextEditingController(text: widget.barang.nama);
    _hargaController = TextEditingController(
      text: widget.barang.harga.toInt().toString(),
    );
    _deskripsiController = TextEditingController(text: widget.barang.deskripsi);
  }

  @override
  void dispose() {
    _namaController.dispose();
    _hargaController.dispose();
    _deskripsiController.dispose();
    super.dispose();
  }

  Future<void> _pilihFoto() async {
    final picker = ImagePicker();
    final picked = await picker.pickImage(source: ImageSource.gallery);
    if (picked == null) return;
    setState(() => _fotoBaru = File(picked.path));
  }

  // ================= FUNGSI SIMPAN =================
  Future<void> _updateBarang() async {
    if (!_formKey.currentState!.validate()) return;

    try {
      final dataUpdate = Barang(
        id: widget.barang.id,
        nama: _namaController.text.trim(),
        harga: double.parse(_hargaController.text),
        stok: widget.barang.stok, // Stok dikunci agar riwayat aman
        deskripsi: _deskripsiController.text.trim(),
        fotoPath: _fotoBaru?.path ?? widget.barang.fotoPath,
      );

      await _controller.update(dataUpdate);

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Perubahan berhasil disimpan!')),
      );

      Navigator.pop(context, true);
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Gagal simpan: $e'),
          backgroundColor: AppColors.error,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Edit Detail Barang', style: TextStyle(color: AppColors.white)),
        backgroundColor: AppColors.primary,
        elevation: 0,
        iconTheme: const IconThemeData(color: AppColors.white),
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
                'Harga (Rp)',
                _hargaController,
                keyboard: TextInputType.number,
              ),
              _input(
                'Deskripsi',
                _deskripsiController,
                isMultiline: true,
                required: false,
              ),

              const SizedBox(height: 16),
              _labelKuantitas(), // Info stok lama
              const SizedBox(height: 32),

              _tombolSimpan(),
            ],
          ),
        ),
      ),
    );
  }

  // ================= KOMPONEN UI =================

  Widget _areaUnggahFoto() {
    return Center(
      child: GestureDetector(
        onTap: _pilihFoto,
        child: Container(
          width: 150,
          height: 150,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.secondary, width: 2),
            color: AppColors.greyBackground,
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: _fotoBaru != null
                ? Image.file(_fotoBaru!, fit: BoxFit.cover)
                : (widget.barang.fotoPath != null &&
                          File(widget.barang.fotoPath!).existsSync()
                      ? Image.file(
                          File(widget.barang.fotoPath!),
                          fit: BoxFit.cover,
                        )
                      : const Icon(
                          Icons.add_a_photo,
                          size: 50,
                          color: AppColors.secondary,
                        )),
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
    bool required = true, // Tambahkan parameter ini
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

  Widget _labelKuantitas() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.blue50,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          const Text('Stok:', style: TextStyle(fontWeight: FontWeight.w500)),
          Text(
            '${widget.barang.stok}',
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 18,
              color: AppColors.accent,
            ),
          ),
        ],
      ),
    );
  }

  Widget _tombolSimpan() {
    return SizedBox(
      width: double.infinity,
      height: 50,
      child: ElevatedButton(
        onPressed: _updateBarang,
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.secondary,
          foregroundColor: AppColors.white,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        ),
        child: const Text(
          'Simpan Perubahan',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
      ),
    );
  }
}
