class DokumenItem {
  final int? id;
  final int dokumenId;
  final int barangId;
  final int qty;

  DokumenItem({
    this.id,
    required this.dokumenId,
    required this.barangId,
    required this.qty,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'dokumen_id': dokumenId,
      'barang_id': barangId,
      'qty': qty,
    };
  }

  factory DokumenItem.fromMap(Map<String, dynamic> map) {
    return DokumenItem(
      id: map['id'],
      dokumenId: map['dokumen_id'],
      barangId: map['barang_id'],
      qty: map['qty'],
    );
  }
}
