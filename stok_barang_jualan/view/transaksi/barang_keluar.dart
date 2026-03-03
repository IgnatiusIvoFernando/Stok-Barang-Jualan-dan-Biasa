import 'package:flutter/material.dart';
import 'package:stok_barang/models/barang.dart';
import '../../controller/dokumen_controller.dart';
import '../../models/dokumen_item.dart';
import '../../models/dokumen_stok.dart';
import '../../theme/app_colors.dart';

class BarangKeluar extends StatefulWidget {
  final Barang barang;

  const BarangKeluar({
    super.key,
    required this.barang,
  });

  @override
  State<BarangKeluar> createState() => _BarangKeluarState();
}

class _BarangKeluarState extends State<BarangKeluar> {
  final _radius = const BorderRadius.all(Radius.circular(8));
  final _fieldPadding =
  const EdgeInsets.symmetric(horizontal: 12, vertical: 16);
  final _qtyController = TextEditingController();
  final _pembeliController = TextEditingController();
  final _keteranganController = TextEditingController();

  Future<void> _kurangiStok() async {
    final qty = int.tryParse(_qtyController.text);
    if (qty == null || qty <= 0) return;

    if (qty > widget.barang.stok) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Stok tidak mencukupi')));
      return;
    }

    try {
      final docId = await DokumenController().insertDokumen(DokumenStok(
        jenis: JenisDokumen.keluar,
        judul: "Keluar: ${widget.barang.nama}",
        tanggal: DateTime.now(),
        pembeli: _pembeliController.text, // Mengambil data dari field Pembeli
        keterangan: _keteranganController.text,
      ));

      await DokumenController().tambahItem(DokumenItem(
        dokumenId: docId,
        barangId: widget.barang.id!,
        qty: qty,
        harga: widget.barang.harga.toInt(),
      ), JenisDokumen.keluar);

      if (!mounted) return;
      Navigator.pop(context, true);
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Gagal: $e')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery
        .of(context)
        .size
        .width;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Kurangi Barang', style: TextStyle(color: AppColors.white)),
        backgroundColor: AppColors.primary,
        elevation: 0,
        iconTheme: const IconThemeData(color: AppColors.white),
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            const SizedBox(height: 16),

            _label(widget.barang.nama),
            _label('Stok: ${widget.barang.stok}'),
            _label('Rp ${widget.barang.harga}'),

            const SizedBox(height: 16),

            _fullField(width, hint: 'Pembeli', controller: _pembeliController),
            const SizedBox(height: 16),
            _fullField(width, hint: 'Keterangan', controller: _keteranganController),

            const SizedBox(height: 16),

            Padding(
              padding: EdgeInsets.symmetric(horizontal: width * 0.06),
              child: Row(
                children: [
                  _labelInline("Kuantitas (-)"),
                  _smallField(),
                ],
              ),
            ),

            const SizedBox(height: 24),

            _submitButton(width),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  Widget _label(String text) =>
      Text(text, style: const TextStyle(fontWeight: FontWeight.bold));

  Widget _labelInline(String text) =>
      Padding(padding: const EdgeInsets.only(right: 10), child: Text(text));

  Widget _fullField(double width, {required String hint, required TextEditingController controller}) {
    return SizedBox(
      width: width * 0.9,
      child: TextFormField(
        controller: controller,
        decoration: InputDecoration(
          hintText: hint,
          contentPadding: _fieldPadding,
          enabledBorder: OutlineInputBorder(
            borderRadius: _radius,
            borderSide: const BorderSide(color: AppColors.accent),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: _radius,
            borderSide: const BorderSide(color: AppColors.accent),
          ),
        ),
      ),
    );
  }

  Widget _smallField() =>
      SizedBox(
        width: 60,
        child: TextFormField(
          controller: _qtyController,
          keyboardType: TextInputType.number,
          textAlign: TextAlign.center,
          decoration: InputDecoration(
            isDense: true,
            enabledBorder: OutlineInputBorder(
              borderRadius: _radius,
              borderSide: const BorderSide(color: AppColors.accent),
            ),
          ),
        ),
      );


  Widget _submitButton(double width) =>
      SizedBox(
        width: width * 0.6,
        height: 50,
        child: ElevatedButton(
          onPressed: _kurangiStok,
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.primary,
            foregroundColor: Colors.white,
          ),
          child: const Text(
            'Kurangi Barang',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
        ),
      );
}
