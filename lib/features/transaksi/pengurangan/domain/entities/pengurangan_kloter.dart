class PenguranganKloter {
  const PenguranganKloter({
    required this.id,
    required this.idBarang,
    required this.namaKloter,
    required this.tanggalKedaluwarsa,
    this.lokasiRak,
    required this.stokGudang,
    required this.stokDisplay,
  });

  final int id;
  final int idBarang;
  final String namaKloter;
  final DateTime tanggalKedaluwarsa;
  final String? lokasiRak;
  final int stokGudang;
  final int stokDisplay;

  int get totalStok => stokGudang + stokDisplay;

  int stokPadaLokasi(String lokasi) =>
      lokasi == 'gudang' ? stokGudang : stokDisplay;
}
