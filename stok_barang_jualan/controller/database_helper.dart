import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class DatabaseHelper {
  static final DatabaseHelper _instance = DatabaseHelper._internal();
  factory DatabaseHelper() => _instance;
  DatabaseHelper._internal();

  static Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, 'stok_barang.db');

    return await openDatabase(
      path,
      version: 1,
      onCreate: _createTables,
      onOpen: (db) async {
        // WAJIB: Mengaktifkan Foreign Key agar CASCADE dan RESTRICT berfungsi
        await db.execute('PRAGMA foreign_keys = ON');
      },
    );
  }

  Future _createTables(Database db, int version) async {
    // 1. Tabel Master Barang
    await db.execute('''
    CREATE TABLE barang (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      nama TEXT NOT NULL UNIQUE,
      deskripsi TEXT,
      harga INTEGER NOT NULL,
      stok INTEGER NOT NULL DEFAULT 0,
      foto_path TEXT,
      created_at TEXT DEFAULT CURRENT_TIMESTAMP,
      updated_at TEXT
    )
    ''');

    // 2. Tabel Header Dokumen (Masuk/Keluar)
    await db.execute('''
    CREATE TABLE dokumen_stok (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      jenis TEXT NOT NULL, -- 'masuk' atau 'keluar'
      judul TEXT NOT NULL,
      tanggal TEXT NOT NULL,
      keterangan TEXT,
      pembeli TEXT,
      created_at TEXT DEFAULT CURRENT_TIMESTAMP
    )
    ''');

    // 3. Tabel Detail Dokumen (Item-item di dalam dokumen)
    await db.execute('''
    CREATE TABLE dokumen_item (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      dokumen_id INTEGER NOT NULL,
      barang_id INTEGER NOT NULL,
      qty INTEGER NOT NULL,
      harga INTEGER NOT NULL,
      diskon INTEGER DEFAULT 0,
      subtotal INTEGER NOT NULL,
      FOREIGN KEY (dokumen_id) 
        REFERENCES dokumen_stok (id) 
        ON DELETE CASCADE, -- Jika dokumen dihapus, item otomatis hilang
      FOREIGN KEY (barang_id) 
        REFERENCES barang (id) 
        ON DELETE RESTRICT -- Barang tidak bisa dihapus jika ada di transaksi
    )
    ''');

    await db.execute('''
    CREATE TABLE profil_perusahaan (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      nama_perusahaan TEXT,
      jenis_industri TEXT,
      negara TEXT,
      provinsi TEXT,
      kota TEXT,
      alamat TEXT,
      foto_path TEXT
    )
    ''');

    // 4. Penambahan Index untuk mempercepat pencarian data besar
    await db.execute('CREATE INDEX idx_dokumen_jenis ON dokumen_stok(jenis)');
    await db.execute('CREATE INDEX idx_detail_dokumen_id ON dokumen_item(dokumen_id)');

    // CATATAN: Trigger dihapus dari sini agar logika stok
    // sepenuhnya ditangani oleh DokumenController (Dart).
  }

  Future<void> close() async {
    if (_database != null && _database!.isOpen) {
      await _database!.close();
    }
  }
}