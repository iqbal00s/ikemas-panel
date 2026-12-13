import 'dart:math';

enum Peran { admin, petugas }

class Akun {
  final String nama;
  final String email;
  final String sandi;
  final Peran peran;
  String status; // 'aktif' atau 'nonaktif'
  Akun(this.nama, this.email, this.sandi, this.peran, {this.status = 'aktif'});
}

class Undangan {
  final String nama;
  final String wa;
  final String kode;
  final String batas;
  String status; // 'menunggu', 'terpakai', atau 'kedaluwarsa'
  Undangan(
    this.nama,
    this.wa,
    this.kode,
    this.batas, {
    this.status = 'menunggu',
  });
}

class Penduduk {
  final String nama;
  final String nik;
  final String wa;
  final String dusun;
  const Penduduk(this.nama, this.nik, this.wa, this.dusun);
}

// Data sementara, hilang saat halaman dimuat ulang.
// Nanti diganti dengan database.
final List<Akun> daftarAkun = [
  Akun('Admin Kelurahan', 'admin@ikemas.app', '123456', Peran.admin),
  Akun('Petugas Kesehatan', 'petugas@ikemas.app', '123456', Peran.petugas),
  Akun('Nurhayati', 'nurhayati@ikemas.app', '123456', Peran.petugas),
];

final List<Undangan> daftarUndangan = [
  Undangan('Dewi Lestari', '081234567890', 'K7M2-QX4P', '16 Des'),
  Undangan(
    'Budi Santoso',
    '081298765432',
    'B3NF-81ZD',
    '10 Des',
    status: 'terpakai',
  ),
];

final List<Penduduk> daftarPenduduk = [
  const Penduduk('Siti Aminah', '7100000000000001', '081200000001', 'Dusun 1'),
  const Penduduk('Andi Pratama', '7100000000000002', '081200000002', 'Dusun 2'),
  const Penduduk('Ratna Dewi', '7100000000000003', '081200000003', 'Dusun 3'),
];

// Membuat kode undangan acak, contoh: K7M2-QX4P
String buatKode() {
  const huruf = 'ABCDEFGHJKMNPQRSTUVWXYZ23456789';
  final acak = Random();
  String bagian() =>
      List.generate(4, (_) => huruf[acak.nextInt(huruf.length)]).join();
  return '${bagian()}-${bagian()}';
}

// Tanggal 3 hari dari sekarang, contoh: 16 Des
String tanggalBatas() {
  const bulan = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'Mei',
    'Jun',
    'Jul',
    'Agu',
    'Sep',
    'Okt',
    'Nov',
    'Des',
  ];
  final d = DateTime.now().add(const Duration(days: 3));
  return '${d.day} ${bulan[d.month - 1]}';
}
