import 'database_helper.dart';
import '../models/profil_perusahaan.dart';

class ProfilController {
  final DatabaseHelper _dbHelper = DatabaseHelper();

  // ================= SAVE (INSERT / UPDATE SINGLE ROW) =================
  Future<void> simpanProfil(ProfilPerusahaan profil) async {
    final db = await _dbHelper.database;

    final result = await db.query('profil_perusahaan');

    if (result.isEmpty) {
      await db.insert('profil_perusahaan', profil.toMap());
    } else {
      int idExisting = result.first['id'] as int;

      Map<String, dynamic> dataUpdate = profil.toMap();
      dataUpdate.remove('id');

      await db.update(
        'profil_perusahaan',
        dataUpdate,
        where: 'id = ?',
        whereArgs: [idExisting],
      );
    }
  }

  // ================= READ =================
  Future<ProfilPerusahaan?> getProfil() async {
    final db = await _dbHelper.database;
    final result = await db.query('profil_perusahaan', limit: 1);

    if (result.isEmpty) return null;
    return ProfilPerusahaan.fromMap(result.first);
  }

  // ================= DELETE (OPTIONAL) =================
  Future<void> hapusProfil() async {
    final db = await _dbHelper.database;
    await db.delete('profil_perusahaan');
  }
}
