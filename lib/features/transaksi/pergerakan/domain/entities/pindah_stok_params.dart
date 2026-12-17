class PindahStokParams {
  const PindahStokParams({
    required this.idKloter,
    required this.jumlahPindah,
    required this.tanggalPindah,
    this.letakRak,
    this.catatan,
  });

  final int idKloter;
  final int jumlahPindah;
  final DateTime tanggalPindah;
  final String? letakRak;
  final String? catatan;
}

class PindahStokResult {
  const PindahStokResult({
    required this.idLog,
    required this.idKloter,
    required this.stokGudang,
    required this.stokDisplay,
  });

  final int idLog;
  final int idKloter;
  final int stokGudang;
  final int stokDisplay;
}
