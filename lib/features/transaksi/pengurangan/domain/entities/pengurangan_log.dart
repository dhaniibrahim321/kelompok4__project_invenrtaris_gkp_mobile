class PenguranganLog {
  const PenguranganLog({
    required this.id,
    required this.idKloter,
    required this.namaKloter,
    required this.sku,
    required this.namaBarang,
    required this.satuan,
    required this.alasan,
    required this.lokasi,
    required this.jumlah,
    required this.tanggal,
    this.catatan,
    required this.namaPetugas,
    required this.createdAt,
  });

  final int id;
  final int idKloter;
  final String namaKloter;
  final String sku;
  final String namaBarang;
  final String satuan;
  final String alasan;
  final String lokasi;
  final int jumlah;
  final DateTime tanggal;
  final String? catatan;
  final String namaPetugas;
  final DateTime createdAt;
}
