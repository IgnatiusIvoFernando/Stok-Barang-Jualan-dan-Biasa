import 'package:flutter/material.dart';
import '../../controller/dokumen_controller.dart';
import 'dart:typed_data';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:excel/excel.dart' as xl;
import 'package:open_filex/open_filex.dart';
import 'package:file_picker/file_picker.dart';
import '../../theme/app_colors.dart';

class TabelDokumenStokPage extends StatefulWidget {
  final String bulan;
  final String bulanNama;
  final String tahun;

  const TabelDokumenStokPage({
    super.key,
    required this.bulan,
    required this.bulanNama,
    required this.tahun,
  });

  @override
  State<TabelDokumenStokPage> createState() => _TabelDokumenStokPageState();
}

class _TabelDokumenStokPageState extends State<TabelDokumenStokPage> {
  final DokumenController _dokumenController = DokumenController();
  late Future<List<Map<String, dynamic>>> _futureData;

  @override
  void initState() {
    super.initState();
    _futureData = _dokumenController.getDetailPerPeriode(
      widget.bulan,
      widget.tahun,
    );
  }

  // ================= FUNGSI PRINT / PDF =================
  Future<void> _generatePDF(List<Map<String, dynamic>> items) async {
    final pdf = pw.Document();

    pdf.addPage(
      pw.MultiPage(
        // Menggunakan Portrait karena kolom sudah dikurangi (Barang Biasa)
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(32),
        build: (pw.Context context) => [
          pw.Header(
            level: 0,
            child: pw.Text(
              "LAPORAN ARUS BARANG - ${widget.bulanNama} ${widget.tahun}",
              style: pw.TextStyle(fontSize: 18, fontWeight: pw.FontWeight.bold),
            ),
          ),
          pw.SizedBox(height: 20),
          pw.TableHelper.fromTextArray(
            headers: [
              'Tgl',
              'Nama Barang',
              'IN',
              'OUT',
              'Keterangan',
            ],
            data: items.map((item) {
              bool isMasuk = item['jenis'] == 'masuk';
              return [
                item['tanggal'].toString().substring(8, 10),
                item['nama'] ?? "-",
                // Perbaikan Logika: Jika masuk tampilkan qty, jika tidak tampilkan "-"
                isMasuk ? item['qty'].toString() : "-",
                // Perbaikan Logika: Jika keluar tampilkan qty, jika tidak tampilkan "-"
                !isMasuk ? item['qty'].toString() : "-",
                item['ket_doc'] ?? "-",
              ];
            }).toList(),
            // Pengaturan Header
            headerStyle: pw.TextStyle(
              fontWeight: pw.FontWeight.bold,
              color: PdfColors.white,
            ),
            // Mengubah warna header menjadi Biru
            headerDecoration: const pw.BoxDecoration(color: PdfColors.blue900),
            cellAlignment: pw.Alignment.centerLeft,
            cellStyle: const pw.TextStyle(fontSize: 10),
            headerHeight: 25,
          ),
        ],
      ),
    );

    await Printing.layoutPdf(
      onLayout: (PdfPageFormat format) async => pdf.save(),
      name: "Laporan_${widget.bulanNama}_${widget.tahun}",
    );
  }

  // ================= FUNGSI EXPORT EXCEL =================
  Future<void> _exportExcel(List<Map<String, dynamic>> items) async {
    var excel = xl.Excel.createExcel();
    String sheetName = "Laporan ${widget.bulanNama}";
    xl.Sheet sheet = excel[sheetName];
    excel.setDefaultSheet(sheetName);

    if (excel.sheets.containsKey('Sheet1')) {
      excel.delete('Sheet1');
    }

    sheet.appendRow([
      xl.TextCellValue('Tgl'),
      xl.TextCellValue('Nama Barang'),
      xl.TextCellValue('Pemasok (IN)'),
      xl.TextCellValue('Pelanggan (OUT)'),
      xl.TextCellValue('IN'),
      xl.TextCellValue('OUT'),
      xl.TextCellValue('Keterangan'),
    ]);

    for (var item in items) {
      bool isMasuk = item['jenis'] == 'masuk';
      int qtyValue = int.tryParse(item['qty'].toString()) ?? 0;

      sheet.appendRow([
        xl.TextCellValue(item['tanggal'].toString().substring(8, 10)),
        xl.TextCellValue(item['nama']?.toString() ?? "-"),
        xl.TextCellValue(isMasuk ? (item['pembeli'] ?? "-") : "-"),
        xl.TextCellValue(!isMasuk ? (item['pembeli'] ?? "-") : "-"),
        xl.IntCellValue(isMasuk ? qtyValue : 0),
        xl.IntCellValue(!isMasuk ? qtyValue : 0),
        xl.TextCellValue(item['ket_doc']?.toString() ?? "-"),
      ]);
    }

    final fileBytes = excel.save();
    if (fileBytes == null) return;

    String fileName = "Laporan_${widget.bulanNama}_${widget.tahun}.xlsx";

    // PERBAIKAN: Konversi fileBytes ke Uint8List
    String? outputFile = await FilePicker.platform.saveFile(
      dialogTitle: 'Simpan Laporan Excel ke...',
      fileName: fileName,
      type: FileType.custom,
      allowedExtensions: ['xlsx'],
      bytes: Uint8List.fromList(fileBytes),
    );

    if (outputFile != null) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text("Excel berhasil disimpan! ✨"),
            backgroundColor: AppColors.success,
            action: SnackBarAction(
              label: "BUKA",
              textColor: AppColors.white,
              onPressed: () => OpenFilex.open(outputFile),
            ),
          ),
        );
      }
      await OpenFilex.open(outputFile);
    }
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<Map<String, dynamic>>>(
      future: _futureData,
      builder: (context, snapshot) {
        final items = snapshot.data ?? [];

        return Scaffold(
          appBar: AppBar(
            title: Text('Laporan ${widget.bulanNama} ${widget.tahun}', style: TextStyle(color: AppColors.white)),
            backgroundColor: AppColors.primary,
            elevation: 0,
            iconTheme: const IconThemeData(color: AppColors.white)
          ),
          body: _buildBody(snapshot, items),
          bottomNavigationBar: items.isNotEmpty
              ? _tombolAksiBawah(items)
              : const SizedBox.shrink(),
        );
      },
    );
  }

  Widget _buildBody(
    AsyncSnapshot<List<Map<String, dynamic>>> snapshot,
    List<Map<String, dynamic>> items,
  ) {
    if (snapshot.connectionState == ConnectionState.waiting) {
      return const Center(child: CircularProgressIndicator());
    }

    if (items.isEmpty)
      return const Center(child: Text("Belum ada transaksi di periode ini"));

    int totalIn = 0;
    int totalOut = 0;
    for (var item in items) {
      int qty = int.tryParse(item['qty'].toString()) ?? 0;
      if (item['jenis'] == 'masuk') {
        totalIn += qty;
      } else {
        totalOut += qty;
      }
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          _headerBanner(),
          const SizedBox(height: 16),
          _ringkasanKartu(totalIn, totalOut),
          const SizedBox(height: 20),
          _buildTabelContent(items),
          const SizedBox(height: 100),
        ],
      ),
    );
  }

  Widget _buildTabelContent(List<Map<String, dynamic>> items) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: SizedBox(
        width: 850,
        child: Table(
          border: TableBorder.all(color: AppColors.primary, width: 1),
          columnWidths: const {
            0: FlexColumnWidth(0.8),
            1: FlexColumnWidth(2.5),
            2: FlexColumnWidth(2),
            3: FlexColumnWidth(2),
            4: FlexColumnWidth(1),
            5: FlexColumnWidth(1),
            6: FlexColumnWidth(3),
          },
          children: [
            _headerRow(),
            ...items.map((item) {
              bool isMasuk = item['jenis'] == 'masuk';
              String tgl = item['tanggal'].toString().substring(8, 10);
              return TableRow(
                children: [
                  _cell(tgl),
                  _cell(item['nama'] ?? "-", align: TextAlign.left),
                  _cell(
                    isMasuk ? (item['pembeli'] ?? "-") : "-",
                    align: TextAlign.left,
                    color: isMasuk ? AppColors.black87 : AppColors.disabled,
                  ),
                  _cell(
                    !isMasuk ? (item['pembeli'] ?? "-") : "-",
                    align: TextAlign.left,
                    color: !isMasuk ? AppColors.black87 : AppColors.disabled,
                  ),
                  _cell(
                    isMasuk ? "${item['qty']}" : "-",
                    color: AppColors.success,
                    bold: isMasuk,
                  ),
                  _cell(
                    !isMasuk ? "${item['qty']}" : "-",
                    color: AppColors.error,
                    bold: !isMasuk,
                  ),
                  _cell(item['ket_doc'] ?? "-", align: TextAlign.left),
                ],
              );
            }).toList(),
          ],
        ),
      ),
    );
  }

  Widget _headerBanner() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        gradient: const LinearGradient(
          colors: [AppColors.accent, AppColors.secondary],
        ),
      ),
      child: Column(
        children: [
          const Text(
            "LAPORAN ARUS BARANG",
            style: TextStyle(
              color: AppColors.white,
              fontSize: 12,
              letterSpacing: 1.2,
            ),
          ),
          Text(
            "${widget.bulanNama.toUpperCase()} ${widget.tahun}",
            style: const TextStyle(
              color: AppColors.white,
              fontWeight: FontWeight.bold,
              fontSize: 14,
            ),
          ),
        ],
      ),
    );
  }

  Widget _ringkasanKartu(int totalIn, int totalOut) {
    return Row(
      children: [
        _kartuTotal("TOTAL MASUK (IN)", totalIn.toString(), AppColors.success),
        const SizedBox(width: 12),
        _kartuTotal("TOTAL KELUAR (OUT)", totalOut.toString(), AppColors.error),
      ],
    );
  }

  Widget _kartuTotal(String label, String value, Color color) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          color: color.withOpacity(0.05),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: color.withOpacity(0.3)),
        ),
        child: Column(
          children: [
            Text(
              label,
              style: TextStyle(
                color: color,
                fontSize: 10,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              value,
              style: TextStyle(
                color: color,
                fontSize: 12,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }

  TableRow _headerRow() => TableRow(
    decoration: const BoxDecoration(color: AppColors.primary),
    children: [
      _cell("TGL", bold: true),
      _cell("NAMA BARANG", bold: true),
      _cell("PEMASOK (IN)", bold: true),
      _cell("PELANGGAN (OUT)", bold: true),
      _cell("IN", bold: true),
      _cell("OUT", bold: true),
      _cell("KETERANGAN", bold: true),
    ],
  );

  Widget _cell(
    String text, {
    bool bold = false,
    Color color = AppColors.black87,
    TextAlign align = TextAlign.center,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
      child: Text(
        text,
        textAlign: align,
        style: TextStyle(
          fontSize: 11,
          fontWeight: bold ? FontWeight.bold : FontWeight.normal,
          color: color,
        ),
      ),
    );
  }

  Widget _tombolAksiBawah(List<Map<String, dynamic>> items) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.white,
        border: const Border(top: BorderSide(color: Colors.black12)),
        boxShadow: [
          BoxShadow(color: AppColors.black.withOpacity(0.05), blurRadius: 10),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: _btn(
              Icons.print,
              "Print/PDF",
              AppColors.tertiary,
              () => _generatePDF(items),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: _btn(
              Icons.grid_on,
              "Export Excel",
              AppColors.success,
              () => _exportExcel(items),
            ),
          ),
        ],
      ),
    );
  }

  Widget _btn(IconData icon, String label, Color color, VoidCallback onTap) {
    return ElevatedButton.icon(
      onPressed: onTap,
      icon: Icon(icon, size: 18),
      label: Text(label, style: const TextStyle(fontWeight: FontWeight.bold)),
      style: ElevatedButton.styleFrom(
        backgroundColor: color,
        foregroundColor: AppColors.white,
        padding: const EdgeInsets.symmetric(vertical: 14),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      ),
    );
  }
}
