/// Opsi kloter aktif yang dapat dipilih pada form Stock Opname (Pure Dart).
class OpnameKloterOption {
  const OpnameKloterOption({
    required this.idKloter,
    required this.idBarang,
    required this.sku,
    required this.namaBarang,
    required this.namaKloter,
    required this.tanggalKedaluwarsa,
    required this.stokGudang,
    required this.stokDisplay,
  });

  final int idKloter;
  final int idBarang;
  final String sku;
  final String namaBarang;
  final String namaKloter;
  final DateTime tanggalKedaluwarsa;
  final int stokGudang;
  final int stokDisplay;

  int stokByLokasi(String lokasi) =>
      lokasi == 'gudang' ? stokGudang : stokDisplay;
}
