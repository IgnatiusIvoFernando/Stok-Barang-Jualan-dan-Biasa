import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:stok_barang/view/widgets/app_drawer.dart';
import 'package:stok_barang/view/laporan/tabel_dokumen.dart';
import 'package:stok_barang/controller/dokumen_controller.dart';
import '../../theme/app_colors.dart';

class DokumenStokPage extends StatefulWidget {
  const DokumenStokPage({super.key});

  @override
  State<DokumenStokPage> createState() => _DokumenStokPageState();
}

class _DokumenStokPageState extends State<DokumenStokPage> {
  final DokumenController _dokumenController = DokumenController();
  List<Map<String, dynamic>> _saldoPeriode = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadPeriodeDariDatabase();
  }

  Future<void> _loadPeriodeDariDatabase() async {
    setState(() => _isLoading = true);
    try {
      // Mengambil daftar bulan & tahun yang ada transaksi stoknya
      final hasilQuery = await _dokumenController.getPeriodeDokumen();
      setState(() {
        _saldoPeriode = hasilQuery;
        _isLoading = false;
      });
    } catch (e) {
      debugPrint('Error: $e');
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Riwayat Per Periode',
          style: TextStyle(color: AppColors.white),
        ),
        backgroundColor: AppColors.primary,
        elevation: 0,
        iconTheme: const IconThemeData(color: AppColors.white),
      ),
      drawer: const AppDrawer(selectedMenu: 'dokumen'),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _saldoPeriode.isEmpty
          ? _buildEmptyState()
          : ListView.builder(
              padding: const EdgeInsets.symmetric(vertical: 12),
              itemCount: _saldoPeriode.length,
              itemBuilder: (context, index) {
                final periode = _saldoPeriode[index];
                // Konversi angka bulan ke Nama
                final bulanNama = DateFormat(
                  'MMMM',
                  'id',
                ).format(DateTime(2024, int.parse(periode['bulan_angka'])));
                final tahun = periode['tahun'];

                return _itemPeriode(
                  bulanNama,
                  tahun,
                  periode['bulan_angka'],
                  periode['jumlah_transaksi'],
                );
              },
            ),
    );
  }

  Widget _itemPeriode(
    String bulan,
    String tahun,
    String bulanAngka,
    int jumlah,
  ) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      child: ListTile(
        tileColor: AppColors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
          side: const BorderSide(color: AppColors.primary, width: 2),
        ),
        leading: const Icon(Icons.calendar_month, color: AppColors.tertiary),
        title: Text(
          'Periode $bulan $tahun',
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Text('$jumlah Dokumen Transaksi'),
        trailing: const Icon(Icons.chevron_right, color: AppColors.secondary),
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => TabelDokumenStokPage(
                bulan: bulanAngka,
                bulanNama: bulan,
                tahun: tahun,
              ),
            ),
          ).then((_) => _loadPeriodeDariDatabase());
        },
      ),
    );
  }

  Widget _buildEmptyState() {
    return const Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.inbox_outlined, size: 60, color: AppColors.disabled),
          SizedBox(height: 12),
          Text('Belum ada riwayat periode stok'),
        ],
      ),
    );
  }
}
