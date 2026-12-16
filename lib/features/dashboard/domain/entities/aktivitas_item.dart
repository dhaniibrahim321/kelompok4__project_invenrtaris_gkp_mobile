/// Entitas item aktivitas terbaru dari view `v_aktivitas_terbaru` (Pure Dart).
class AktivitasItem {
  const AktivitasItem({
    required this.idLog,
    required this.jenis,
    required this.idBarang,
    required this.sku,
    required this.namaBarang,
    required this.idKloter,
    required this.namaKloter,
    required this.jumlah,
    required this.lokasi,
    this.status,
    required this.tanggal,
    this.catatan,
    required this.namaPetugas,
    required this.createdAt,
  });

  final String idLog;
  final String jenis;
  final int idBarang;
  final String sku;
  final String namaBarang;
  final int idKloter;
  final String namaKloter;
  final int jumlah;
  final String lokasi;
  final String? status;
  final DateTime tanggal;
  final String? catatan;
  final String namaPetugas;
  final DateTime createdAt;
}
