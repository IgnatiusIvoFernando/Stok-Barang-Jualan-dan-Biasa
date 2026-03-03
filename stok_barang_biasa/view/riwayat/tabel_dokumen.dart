import 'dart:io';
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

  Future<void> _generatePDF(List<Map<String, dynamic>> items) async {
    final pdf = pw.Document();
    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(32),
        build: (pw.Context context) => [
          pw.Header(
            level: 0,
            child: pw.Text(
              "LAPORAN ARUS BARANG - ${widget.bulanNama} ${widget.tahun}",
            ),
          ),
          pw.SizedBox(height: 20),
          pw.TableHelper.fromTextArray(
            headers: ['Tgl', 'Nama Barang', 'IN', 'OUT', 'Keterangan'],
            data: items.map((item) {
              bool isMasuk = item['jenis'] == 'masuk';
              return [
                item['tanggal'].toString().substring(8, 10),
                item['nama'] ?? "-",
                isMasuk ? item['qty'].toString() : "-",
                !isMasuk ? item['qty'].toString() : "-",
                item['ket_doc'] ?? "-",
              ];
            }).toList(),
            headerDecoration: const pw.BoxDecoration(color: PdfColors.orange),
            headerStyle: pw.TextStyle(
              color: PdfColors.white,
              fontWeight: pw.FontWeight.bold,
            ),
          ),
        ],
      ),
    );
    await Printing.layoutPdf(onLayout: (format) async => pdf.save());
  }

  Future<void> _exportExcel(List<Map<String, dynamic>> items) async {
    var excel = xl.Excel.createExcel();
    String sheetName = "Laporan ${widget.bulanNama}";
    xl.Sheet sheet = excel[sheetName];
    excel.setDefaultSheet(sheetName);

    sheet.appendRow([
      xl.TextCellValue('Tgl'),
      xl.TextCellValue('Nama Barang'),
      xl.TextCellValue('IN'),
      xl.TextCellValue('OUT'),
      xl.TextCellValue('Keterangan'),
    ]);

    for (var item in items) {
      bool isMasuk = item['jenis'] == 'masuk';
      int qty = int.tryParse(item['qty'].toString()) ?? 0;
      sheet.appendRow([
        xl.TextCellValue(item['tanggal'].toString().substring(8, 10)),
        xl.TextCellValue(item['nama']?.toString() ?? "-"),
        xl.TextCellValue(isMasuk ? qty.toString() : "-"),
        xl.TextCellValue(!isMasuk ? qty.toString() : "-"),
        xl.TextCellValue(item['ket_doc']?.toString() ?? "-"),
      ]);
    }

    final fileBytes = excel.save();
    if (fileBytes == null) return;
    String? outputFile = await FilePicker.platform.saveFile(
      fileName: "Laporan_${widget.bulanNama}_${widget.tahun}.xlsx",
      type: FileType.custom,
      allowedExtensions: ['xlsx'],
      bytes: Uint8List.fromList(fileBytes),
    );

    if (outputFile != null) OpenFilex.open(outputFile);
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<Map<String, dynamic>>>(
      future: _futureData,
      builder: (context, snapshot) {
        final items = snapshot.data ?? [];
        return Scaffold(
          appBar: AppBar(
            title: Text('Laporan ${widget.bulanNama} ${widget.tahun}'),
            backgroundColor: AppColors.secondaryAccent,
          ),
          body: _buildBody(snapshot, items),
          bottomNavigationBar: items.isNotEmpty
              ? _tombolAksiBawah(items)
              : null,
        );
      },
    );
  }

  Widget _buildBody(
    AsyncSnapshot<List<Map<String, dynamic>>> snapshot,
    List<Map<String, dynamic>> items,
  ) {
    if (snapshot.connectionState == ConnectionState.waiting)
      return const Center(child: CircularProgressIndicator());
    if (items.isEmpty) return const Center(child: Text("Belum ada transaksi"));

    int totalIn = 0;
    int totalOut = 0;
    for (var item in items) {
      int qty = int.tryParse(item['qty'].toString()) ?? 0;
      item['jenis'] == 'masuk' ? totalIn += qty : totalOut += qty;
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
        width: 600, // Lebar dikurangi karena kolom lebih sedikit
        child: Table(
          border: TableBorder.all(
            color: AppColors.secondaryAccent.withOpacity(0.5),
          ),
          columnWidths: const {
            0: FlexColumnWidth(0.8),
            1: FlexColumnWidth(3),
            2: FlexColumnWidth(1),
            3: FlexColumnWidth(1),
            4: FlexColumnWidth(3),
          },
          children: [
            _headerRow(),
            ...items.map((item) {
              bool isMasuk = item['jenis'] == 'masuk';
              return TableRow(
                children: [
                  _cell(item['tanggal'].toString().substring(8, 10)),
                  _cell(item['nama'] ?? "-", align: TextAlign.left),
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

  TableRow _headerRow() => TableRow(
    decoration: const BoxDecoration(color: AppColors.secondaryAccent),
    children: [
      _cell("TGL", bold: true, color: Colors.white),
      _cell("NAMA BARANG", bold: true, color: Colors.white),
      _cell("IN", bold: true, color: Colors.white),
      _cell("OUT", bold: true, color: Colors.white),
      _cell("KETERANGAN", bold: true, color: Colors.white),
    ],
  );

  // ... (Widget _headerBanner, _ringkasanKartu, _cell, _btn, _tombolAksiBawah tetap sama seperti sebelumnya)

  Widget _headerBanner() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        gradient: LinearGradient(colors: [AppColors.delete, AppColors.warning]),
      ),
      child: Column(
        children: [
          const Text(
            "LAPORAN ARUS BARANG",
            style: TextStyle(color: Colors.white, fontSize: 12),
          ),
          Text(
            "${widget.bulanNama.toUpperCase()} ${widget.tahun}",
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
              fontSize: 16,
            ),
          ),
        ],
      ),
    );
  }

  Widget _ringkasanKartu(int totalIn, int totalOut) {
    return Row(
      children: [
        _kartuTotal("TOTAL IN", totalIn.toString(), AppColors.success),
        const SizedBox(width: 12),
        _kartuTotal("TOTAL OUT", totalOut.toString(), AppColors.error),
      ],
    );
  }

  Widget _kartuTotal(String label, String value, Color color) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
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
            Text(
              value,
              style: TextStyle(
                color: color,
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _cell(
    String text, {
    bool bold = false,
    Color color = Colors.black87,
    TextAlign align = TextAlign.center,
  }) {
    return Padding(
      padding: const EdgeInsets.all(12),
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
      child: Row(
        children: [
          Expanded(
            child: _btn(
              Icons.print,
              "PDF",
              AppColors.primary,
              () => _generatePDF(items),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: _btn(
              Icons.grid_on,
              "Excel",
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
      label: Text(label),
      style: ElevatedButton.styleFrom(
        backgroundColor: color,
        foregroundColor: Colors.white,
      ),
    );
  }
}
