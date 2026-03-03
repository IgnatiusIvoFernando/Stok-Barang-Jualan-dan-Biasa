import '../models/dokumen_stok.dart';
import '../models/dokumen_item.dart';
import 'barang_controller.dart';
import 'database_helper.dart';

class DokumenController {
  final DatabaseHelper _dbHelper = DatabaseHelper();

  // ================= CREATE HEADER DOKUMEN =================
  Future<int> insertDokumen(DokumenStok dokumen) async {
    final db = await _dbHelper.database;
    return await db.insert('dokumen_stok', dokumen.toMap());
  }

  // ================= TAMBAH ITEM & UPDATE STOK (TRANSACTION) =================
  Future<void> tambahItem(DokumenItem item, JenisDokumen jenis) async {
    final db = await _dbHelper.database;
    final BarangController barangController = BarangController();

    await db.transaction((txn) async {
      await txn.insert('dokumen_item', item.toMap());

      if (jenis == JenisDokumen.masuk) {
        await barangController.tambahStok(item.barangId, item.qty, txn: txn);
      } else {
        await barangController.kurangiStok(item.barangId, item.qty, txn: txn);
      }
    });
  }
  // ================= DELETE DOKUMEN & ROLLBACK STOK =================
  Future<void> deleteDokumen(int dokumenId, JenisDokumen jenis) async {
    final db = await _dbHelper.database;

    await db.transaction((txn) async {
      // PERBAIKAN: Nama tabel disesuaikan menjadi 'dokumen_item'
      final List<Map<String, dynamic>> items = await txn.query(
        'dokumen_item',
        where: 'dokumen_id = ?',
        whereArgs: [dokumenId],
      );

      for (var item in items) {
        int qty = item['qty'];
        int barangId = item['barang_id'];

        if (jenis == JenisDokumen.masuk) {
          await txn.rawUpdate(
            'UPDATE barang SET stok = stok - ? WHERE id = ?',
            [qty, barangId],
          );
        } else {
          await txn.rawUpdate(
            'UPDATE barang SET stok = stok + ?, keuntungan = keuntungan - ? WHERE id = ?',
            [qty, qty, barangId],
          );
        }
      }

      await txn.delete(
        'dokumen_stok',
        where: 'id = ?',
        whereArgs: [dokumenId],
      );
    });
  }

  // ================= READ DATA UNTUK LIST =================
  Future<List<DokumenStok>> getDokumenByJenis(JenisDokumen jenis) async {
    final db = await _dbHelper.database;
    final result = await db.query(
      'dokumen_stok',
      where: 'jenis = ?',
      whereArgs: [jenis.name],
      orderBy: 'tanggal DESC',
    );
    return result.map((e) => DokumenStok.fromMap(e)).toList();
  }

  // ================= READ DATA UNTUK TABEL DETAIL (JOIN) =================
  // Fungsi ini wajib ada untuk TabelDokumenStokPage agar bisa muncul Nama Barang
  Future<List<Map<String, dynamic>>> getDetailBarang(int dokumenId) async {
    final db = await _dbHelper.database;
    return await db.rawQuery('''
      SELECT 
        di.*, 
        b.nama 
      FROM dokumen_item di
      JOIN barang b ON di.barang_id = b.id
      WHERE di.dokumen_id = ?
    ''', [dokumenId]);
  }

  Future<List<Map<String, dynamic>>> getSejarahBarangLengkap(int dokumenId) async {
    final db = await _dbHelper.database;

    // 1. Cari dulu barang_id yang ada di nota ini
    final List<Map<String, dynamic>> items = await db.query(
        'dokumen_item', where: 'dokumen_id = ?', whereArgs: [dokumenId], limit: 1
    );

    if (items.isEmpty) return [];
    int targetBarangId = items.first['barang_id'];

    // 2. Ambil SEMUA sejarah transaksi untuk barang tersebut (Kartu Stok)
    return await db.rawQuery('''
    SELECT 
      ds.judul, ds.tanggal, ds.jenis, 
      di.qty, di.harga
    FROM dokumen_item di
    JOIN dokumen_stok ds ON di.dokumen_id = ds.id
    WHERE di.barang_id = ?
    ORDER BY ds.tanggal DESC
  ''', [targetBarangId]);
  }
  Future<List<Map<String, dynamic>>> getPeriodeDokumen() async {
    final db = await _dbHelper.database;
    return await db.rawQuery('''
    SELECT 
      strftime('%m', tanggal) as bulan_angka,
      strftime('%Y', tanggal) as tahun,
      COUNT(id) as jumlah_transaksi
    FROM dokumen_stok
    GROUP BY tahun, bulan_angka
    ORDER BY tahun DESC, bulan_angka DESC
  ''');
  }

  Future<List<Map<String, dynamic>>> getDetailPerPeriode(String bulan, String tahun) async {
    final db = await _dbHelper.database;
    return await db.rawQuery('''
    SELECT 
      ds.tanggal,
      ds.jenis,
      ds.pembeli,
      ds.keterangan AS ket_doc,
      b.nama,
      di.qty,
      di.harga
    FROM dokumen_item di
    JOIN dokumen_stok ds ON di.dokumen_id = ds.id
    JOIN barang b ON di.barang_id = b.id
    WHERE strftime('%m', ds.tanggal) = ? AND strftime('%Y', ds.tanggal) = ?
    ORDER BY ds.tanggal DESC
  ''', [bulan, tahun]);
  }
}