class DokumenItem {
  final int? id;
  final int dokumenId;
  final int barangId;
  final int qty;
  final int harga;
  final int diskon;
  final int subtotal;

  DokumenItem({
    this.id,
    required this.dokumenId,
    required this.barangId,
    required this.qty,
    required this.harga,
    this.diskon = 0,
  }) : subtotal = (harga * qty) - diskon;

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'dokumen_id': dokumenId,
      'barang_id': barangId,
      'qty': qty,
      'harga': harga,
      'diskon': diskon,
      'subtotal': subtotal,
    };
  }

  factory DokumenItem.fromMap(Map<String, dynamic> map) {
    return DokumenItem(
      id: map['id'],
      dokumenId: map['dokumen_id'],
      barangId: map['barang_id'],
      qty: map['qty'],
      harga: map['harga'],
      diskon: map['diskon'] ?? 0,
    );
  }
}
