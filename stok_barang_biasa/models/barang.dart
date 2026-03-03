class Barang {
  final int? id;
  final String nama;
  final int stok;
  final String? fotoPath;
  final String deskripsi;

  Barang({
    this.id,
    required this.nama,
    required this.stok,
    required this.deskripsi,
    this.fotoPath,
  });

  factory Barang.fromMap(Map<String, dynamic> map) {
    return Barang(
      id: map['id'],
      nama: map['nama'],
      stok: map['stok'],
      deskripsi: map['deskripsi'] ?? '',
      fotoPath: map['foto_path'],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'nama': nama,
      'stok': stok,
      'deskripsi': deskripsi,
      'foto_path': fotoPath,
    };
  }
}