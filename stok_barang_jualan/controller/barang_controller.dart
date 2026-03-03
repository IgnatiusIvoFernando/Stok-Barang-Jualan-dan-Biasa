import 'package:sqflite/sqflite.dart';
import '../models/barang.dart';
import 'database_helper.dart';

class BarangController {
  final DatabaseHelper _dbHelper = DatabaseHelper();

  // ================= CREATE =================
  Future<int> insert(Barang barang) async {
    final db = await _dbHelper.database;
    return await db.insert(
      'barang',
      barang.toMap(),
      conflictAlgorithm: ConflictAlgorithm.ignore,
    );
  }

  // ================= TOTAL KEUNTUNGAN =================
  Future<double> hitungTotalKeuntungan() async {
    final db = await _dbHelper.database;

    final result = await db.rawQuery(
      'SELECT SUM(harga * keuntungan) as total FROM barang',
    );

    if (result.isNotEmpty && result.first['total'] != null) {
      return double.parse(result.first['total'].toString());
    }
    return 0.0;
  }

  // ================= READ ALL =================
  Future<List<Barang>> getAll() async {
    final db = await _dbHelper.database;
    final result = await db.query('barang', orderBy: 'id DESC');
    return result.map((e) => Barang.fromMap(e)).toList();
  }

  // ================= READ BY ID =================
  Future<Barang?> getById(int id) async {
    final db = await _dbHelper.database;
    final result = await db.query('barang', where: 'id = ?', whereArgs: [id]);

    if (result.isEmpty) return null;
    return Barang.fromMap(result.first);
  }

  // ================= UPDATE =================
  Future<int> update(Barang barang) async {
    final db = await _dbHelper.database;
    return await db.update(
      'barang',
      barang.toMap(),
      where: 'id = ?',
      whereArgs: [barang.id],
    );
  }

  // ================= MANUAL STOK ADJUSTMENT =================
  Future<void> tambahStok(int id, int jumlah, {DatabaseExecutor? txn}) async {
    final db = txn ?? await _dbHelper.database;

    await db.rawUpdate('UPDATE barang SET stok = stok + ? WHERE id = ?', [
      jumlah,
      id,
    ]);
  }

  Future<void> kurangiStok(int id, int jumlah, {DatabaseExecutor? txn}) async {
    final db = txn ?? await _dbHelper.database;

    await db.rawUpdate('UPDATE barang SET stok = stok - ? WHERE id = ?', [
      jumlah,
      id,
    ]);
  }

  // ================= DELETE =================
  Future<void> delete(int id) async {
    final db = await _dbHelper.database;

    await db.transaction((txn) async {
      await txn.delete('dokumen_item', where: 'barang_id = ?', whereArgs: [id]);

      await txn.delete('barang', where: 'id = ?', whereArgs: [id]);
    });
  }

  // ==== Cek Nama ====
  Future<bool> checkNamaExist(String nama) async {
    final db = await _dbHelper.database;
    final List<Map<String, dynamic>> result = await db.query(
      'barang',
      where: 'LOWER(nama) = ?', // Menggunakan LOWER agar tidak case sensitive
      whereArgs: [nama.toLowerCase()],
    );
    return result.isNotEmpty;
  }
}
