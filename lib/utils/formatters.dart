/// Fungsi bantu untuk memformat angka menjadi format mata uang Rupiah.
String formatRupiah(int nominal) {
  final String angka = nominal.toString();
  final StringBuffer hasil = StringBuffer();
  int hitung = 0;

  // Sisipkan titik setiap 3 digit dari belakang
  for (int i = angka.length - 1; i >= 0; i--) {
    hasil.write(angka[i]);
    hitung++;
    if (hitung % 3 == 0 && i != 0) {
      hasil.write('.');
    }
  }

  return 'Rp ${hasil.toString().split('').reversed.join()}';
}
