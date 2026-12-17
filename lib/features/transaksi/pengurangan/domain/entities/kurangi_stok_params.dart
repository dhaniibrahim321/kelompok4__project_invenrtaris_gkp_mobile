class KurangiStokParams {
  const KurangiStokParams({
    required this.idKloter,
    required this.alasan,
    required this.lokasi,
    required this.jumlah,
    required this.tanggal,
    this.catatan,
  });

  final int idKloter;
  final String alasan;
  final String lokasi;
  final int jumlah;
  final DateTime tanggal;
  final String? catatan;
}

class KurangiStokResult {
  const KurangiStokResult({
    required this.idLog,
    required this.idKloter,
    required this.alasan,
    required this.lokasi,
    required this.stokGudang,
    required this.stokDisplay,
  });

  final int idLog;
  final int idKloter;
  final String alasan;
  final String lokasi;
  final int stokGudang;
  final int stokDisplay;
}
