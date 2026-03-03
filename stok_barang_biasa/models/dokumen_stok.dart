enum JenisDokumen { masuk, keluar }

class DokumenStok {
  final int? id;
  final JenisDokumen jenis;
  final String judul;
  final DateTime tanggal;
  final String? keterangan;
  final DateTime? createdAt;

  DokumenStok({
    this.id,
    required this.jenis,
    required this.judul,
    required this.tanggal,
    this.keterangan,
    this.createdAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'jenis': jenis.name,
      'judul': judul,
      'tanggal': tanggal.toIso8601String(),
      'keterangan': keterangan,
    };
  }

  factory DokumenStok.fromMap(Map<String, dynamic> map) {
    return DokumenStok(
      id: map['id'] as int?,
      jenis: JenisDokumen.values.byName(map['jenis']),
      judul: map['judul'],
      tanggal: DateTime.parse(map['tanggal']),
      keterangan: map['keterangan'],
      createdAt: map['created_at'] != null
          ? DateTime.parse(map['created_at'])
          : null,
    );
  }
}
