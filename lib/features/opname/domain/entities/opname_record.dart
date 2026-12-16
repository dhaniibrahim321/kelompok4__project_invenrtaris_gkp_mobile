/// Entitas riwayat Stock Opname (Pure Dart).
class OpnameRecord {
  const OpnameRecord({
    required this.id,
    required this.idKloter,
    required this.sku,
    required this.namaBarang,
    required this.namaKloter,
    required this.lokasi,
    required this.tanggalOpname,
    required this.stokSistem,
    required this.stokFisik,
    required this.selisih,
    required this.status,
    this.catatan,
    required this.namaPetugas,
    required this.createdAt,
  });

  final int id;
  final int idKloter;
  final String sku;
  final String namaBarang;
  final String namaKloter;
  final String lokasi;
  final DateTime tanggalOpname;
  final int stokSistem;
  final int stokFisik;
  final int selisih;
  final String status;
  final String? catatan;
  final String namaPetugas;
  final DateTime createdAt;
}
