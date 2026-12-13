import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'main.dart';
import 'latar.dart';
import 'login.dart';
import 'data.dart';

class Kegiatan {
  final String judul;
  final String info;
  final int kategori;
  const Kegiatan(this.judul, this.info, this.kategori);
}

class HasilMcu {
  final String nama;
  final String info;
  final bool normal;
  const HasilMcu(this.nama, this.info, this.normal);
}

const namaKategori = [
  'Puskesmas Keliling',
  'Posyandu',
  'Donor Darah',
  'Pemeriksaan Berkala',
];
const ikonKategori = [
  Icons.local_shipping_outlined,
  Icons.groups_outlined,
  Icons.water_drop_outlined,
  Icons.monitor_heart_outlined,
];
const warnaKategori = [
  Color(0xFFDCEBFF),
  Color(0xFFFFE7A3),
  Color(0xFFFFD9CF),
  Color(0xFFE3DDFF),
];

// Tab 0-2 untuk semua staf. Tab 3-4 hanya untuk admin.
const judulTab = [
  [
    'Ringkasan',
    'Gambaran singkat kegiatan dan hasil MCU di Kelurahan Kalalang.',
  ],
  ['Kegiatan', 'Tambah, umumkan, dan hapus kegiatan kesehatan.'],
  [
    'Input hasil MCU',
    'Masukkan hasil pemeriksaan. Warga melihatnya setelah login.',
  ],
  ['Data penduduk', 'Tambah dan kelola data penduduk Kelurahan Kalalang.'],
  ['Akun petugas', 'Kelola petugas dan kirim undangan pendaftaran.'],
];

class PanelScreen extends StatefulWidget {
  final Peran peran;
  const PanelScreen({super.key, required this.peran});

  @override
  State<PanelScreen> createState() => _PanelScreenState();
}

class _PanelScreenState extends State<PanelScreen> {
  int tab = 0;
  bool offline = false;
  int antre = 0; // jumlah data yang antre saat offline

  bool get admin => widget.peran == Peran.admin;

  // ----- data contoh -----
  final List<Kegiatan> kegiatan = [
    const Kegiatan('Puskesmas Keliling', 'Sabtu, 28 Nov · Balai Kelurahan', 0),
    const Kegiatan(
      'Posyandu Balita dan Lansia',
      'Selasa, 1 Des · Posyandu dusun',
      1,
    ),
    const Kegiatan(
      'Donor Darah bersama PMI',
      'Minggu, 13 Des · Balai Kelurahan',
      2,
    ),
    const Kegiatan(
      'Pemeriksaan Kesehatan Berkala',
      'Rabu, 16 Des · Balai Kelurahan',
      3,
    ),
  ];
  final List<HasilMcu> hasil = [
    const HasilMcu('Siti Aminah', 'Tensi 120/80 · Gula 95 · Kemarin', true),
    const HasilMcu(
      'Andi Pratama',
      'Tensi 138/90 · Gula 110 · 2 hari lalu',
      false,
    ),
  ];

  // ----- isian formulir -----
  final judulC = TextEditingController();
  final tanggalC = TextEditingController();
  final tempatC = TextEditingController();
  int kategoriForm = 0;
  bool kirimNotif = true;

  int wargaForm = 0;
  final tensiC = TextEditingController();
  final gulaC = TextEditingController();
  final beratC = TextEditingController();
  final tinggiC = TextEditingController();
  bool normalForm = true;

  final pdNamaC = TextEditingController();
  final pdNikC = TextEditingController();
  final pdWaC = TextEditingController();
  final pdDusunC = TextEditingController();

  final undNamaC = TextEditingController();
  final undWaC = TextEditingController();

  @override
  void dispose() {
    for (final c in [
      judulC,
      tanggalC,
      tempatC,
      tensiC,
      gulaC,
      beratC,
      tinggiC,
      pdNamaC,
      pdNikC,
      pdWaC,
      pdDusunC,
      undNamaC,
      undWaC,
    ]) {
      c.dispose();
    }
    super.dispose();
  }

  // ----- pesan singkat di bawah layar -----
  void _pesan(String isi, {bool ok = true}) {
    final m = ScaffoldMessenger.of(context);
    m.hideCurrentSnackBar();
    m.showSnackBar(
      SnackBar(
        content: Text(isi, style: const TextStyle(fontWeight: FontWeight.w700)),
        behavior: SnackBarBehavior.floating,
        width: 560,
        backgroundColor: ok ? biruTua : const Color(0xFFB3321A),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      ),
    );
  }

  // ----- aksi umum -----
  void _pilihTab(int i) => setState(() => tab = i);

  void _gantiJaringan() {
    if (offline) {
      final n = antre;
      setState(() {
        offline = false;
        antre = 0;
      });
      _pesan(
        n > 0
            ? 'Kembali online. $n data tersinkron dan notifikasi ke warga dikirim.'
            : 'Kembali online.',
      );
    } else {
      setState(() => offline = true);
      _pesan('Mode offline. Input tetap tersimpan di perangkat dan antre.');
    }
  }

  void _keluar() {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => const LoginScreen()),
    );
  }

  // ----- kegiatan -----
  void _simpanKegiatan() {
    if (judulC.text.trim().isEmpty) {
      _pesan('Nama kegiatan belum diisi.', ok: false);
      return;
    }
    if (kegiatan.length >= 8) {
      _pesan('Daftar contoh penuh. Hapus satu kegiatan dulu.', ok: false);
      return;
    }
    final tanggal = tanggalC.text.trim().isEmpty
        ? 'Tanggal menyusul'
        : tanggalC.text.trim();
    final tempat = tempatC.text.trim().isEmpty
        ? 'Balai Kelurahan'
        : tempatC.text.trim();
    setState(() {
      kegiatan.add(
        Kegiatan(judulC.text.trim(), '$tanggal · $tempat', kategoriForm),
      );
      if (offline) antre++;
    });
    judulC.clear();
    tanggalC.clear();
    tempatC.clear();
    if (offline) {
      _pesan(
        'Kegiatan tersimpan di perangkat. Menunggu sinkron, warga belum diberi tahu.',
      );
    } else {
      _pesan(
        kirimNotif
            ? 'Kegiatan tersimpan. Notifikasi WA dan aplikasi dijadwalkan ke warga yang setuju.'
            : 'Kegiatan tersimpan tanpa notifikasi.',
      );
    }
  }

  void _hapusKegiatan(int i) {
    setState(() => kegiatan.removeAt(i));
    _pesan('Kegiatan dihapus.');
  }

  // ----- hasil MCU -----
  void _simpanMcu() {
    if (daftarPenduduk.isEmpty) {
      _pesan(
        'Belum ada data penduduk. Minta admin menambahkannya dulu.',
        ok: false,
      );
      return;
    }
    if (tensiC.text.trim().isEmpty || gulaC.text.trim().isEmpty) {
      _pesan('Isi minimal tekanan darah dan gula darah.', ok: false);
      return;
    }
    final idx = wargaForm >= daftarPenduduk.length ? 0 : wargaForm;
    final nama = daftarPenduduk[idx].nama;
    setState(() {
      hasil.insert(
        0,
        HasilMcu(
          nama,
          'Tensi ${tensiC.text.trim()} · Gula ${gulaC.text.trim()} · Baru saja',
          normalForm,
        ),
      );
      if (hasil.length > 5) hasil.removeLast();
      if (offline) antre++;
    });
    tensiC.clear();
    gulaC.clear();
    beratC.clear();
    tinggiC.clear();
    _pesan(
      offline
          ? 'Hasil $nama tersimpan di perangkat. Menunggu sinkron, warga belum diberi tahu.'
          : 'Hasil $nama tersimpan. Warga diberi tahu untuk membuka aplikasi.',
    );
  }

  // ----- data penduduk (admin) -----
  void _tambahPenduduk() {
    final nama = pdNamaC.text.trim();
    final nik = pdNikC.text.trim();
    if (nama.isEmpty) {
      _pesan('Nama lengkap belum diisi.', ok: false);
      return;
    }
    if (!RegExp(r'^[0-9]{16}$').hasMatch(nik)) {
      _pesan('NIK harus 16 digit angka.', ok: false);
      return;
    }
    if (daftarPenduduk.any((p) => p.nik == nik)) {
      _pesan('NIK sudah terdaftar.', ok: false);
      return;
    }
    final dusun = pdDusunC.text.trim().isEmpty ? '-' : pdDusunC.text.trim();
    setState(() {
      daftarPenduduk.insert(0, Penduduk(nama, nik, pdWaC.text.trim(), dusun));
      if (offline) antre++;
    });
    pdNamaC.clear();
    pdNikC.clear();
    pdWaC.clear();
    pdDusunC.clear();
    _pesan(
      offline
          ? '$nama ditambahkan di perangkat. Menunggu sinkron.'
          : '$nama ditambahkan ke data penduduk.',
    );
  }

  void _hapusPenduduk(Penduduk p) {
    setState(() => daftarPenduduk.remove(p));
    _pesan('${p.nama} dihapus dari data penduduk.');
  }

  String _nikTersamar(String nik) {
    final akhir = nik.length >= 4 ? nik.substring(nik.length - 4) : nik;
    return '••••••••••••$akhir';
  }

  // ----- undangan petugas (admin) -----
  void _buatUndangan() {
    final nama = undNamaC.text.trim();
    final wa = undWaC.text.replaceAll(RegExp(r'[^0-9]'), '');
    if (nama.isEmpty || wa.length < 9) {
      _pesan('Isi nama dan nomor WhatsApp yang benar.', ok: false);
      return;
    }
    if (offline) {
      _pesan(
        'Membuat undangan butuh internet. Kembali online dulu.',
        ok: false,
      );
      return;
    }
    setState(() {
      daftarUndangan.insert(
        0,
        Undangan(nama, undWaC.text.trim(), buatKode(), tanggalBatas()),
      );
    });
    undNamaC.clear();
    undWaC.clear();
    _pesan('Undangan dibuat untuk $nama. Kirim kodenya lewat WhatsApp.');
  }

  String _isiPesanUndangan(Undangan u) {
    return 'Halo ${u.nama}, Anda diundang menjadi Petugas Kesehatan IKEMAS Kalalang. '
        'Daftar di panel IKEMAS dengan kode ${u.kode}. Kode berlaku sampai ${u.batas}.';
  }

  void _salinPesan(Undangan u) {
    Clipboard.setData(ClipboardData(text: _isiPesanUndangan(u)));
    _pesan('Pesan undangan untuk ${u.nama} disalin.');
  }

  void _kirimWa(Undangan u) {
    // Sementara hanya contoh. Nanti dibuka ke WhatsApp memakai paket url_launcher.
    _pesan('Membuka WhatsApp ke ${u.wa} dengan pesan terisi (contoh).');
  }

  void _gantiAktif(Akun a, bool nilai) {
    setState(() => a.status = nilai ? 'aktif' : 'nonaktif');
  }

  // ----- tampilan utama -----
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _sidebar(),
          Expanded(
            child: LatarBulat(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(40, 30, 40, 90),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _header(),
                    if (offline) _bannerOffline(),
                    const SizedBox(height: 26),
                    _isiTab(),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _isiTab() {
    switch (tab) {
      case 1:
        return _halamanKegiatan();
      case 2:
        return _halamanMcu();
      case 3:
        return admin ? _halamanPenduduk() : _ringkasan();
      case 4:
        return admin ? _halamanAkun() : _ringkasan();
      default:
        return _ringkasan();
    }
  }

  // ----- sidebar -----
  Widget _sidebar() {
    return Container(
      width: 264,
      color: biruTua,
      padding: const EdgeInsets.fromLTRB(18, 26, 18, 26),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: biru,
                  borderRadius: BorderRadius.circular(13),
                ),
                child: const Icon(Icons.favorite_border, color: Colors.white),
              ),
              const SizedBox(width: 12),
              const Text(
                'IKEMAS',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 19,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1.2,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          const Text(
            'Panel petugas · Kalalang',
            style: TextStyle(fontSize: 12, color: Color(0xFF9DB9DD)),
          ),
          const SizedBox(height: 28),
          _nav(Icons.dashboard_outlined, 'Ringkasan', 0),
          _nav(Icons.event_outlined, 'Kegiatan', 1),
          _nav(Icons.monitor_heart_outlined, 'Input hasil MCU', 2),
          if (admin) ...[
            _nav(Icons.badge_outlined, 'Data penduduk', 3),
            _nav(Icons.groups_outlined, 'Akun petugas', 4),
          ],
          const Spacer(),
          _nav(Icons.logout, 'Keluar', -1),
        ],
      ),
    );
  }

  Widget _nav(IconData ikon, String label, int i) {
    final aktif = tab == i;
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Material(
        color: aktif ? biruMuda : Colors.transparent,
        borderRadius: BorderRadius.circular(23),
        child: InkWell(
          borderRadius: BorderRadius.circular(23),
          onTap: () => i == -1 ? _keluar() : _pilihTab(i),
          child: Container(
            height: 46,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                Icon(
                  ikon,
                  size: 20,
                  color: aktif ? biruTua : const Color(0xFFCFE0F5),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    label,
                    style: TextStyle(
                      fontSize: 14.5,
                      fontWeight: FontWeight.w700,
                      color: aktif ? biruTua : const Color(0xFFCFE0F5),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ----- header -----
  Widget _header() {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                judulTab[tab][0],
                style: const TextStyle(
                  fontSize: 32,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                judulTab[tab][1],
                style: const TextStyle(fontSize: 14, color: teksPudar),
              ),
            ],
          ),
        ),
        const SizedBox(width: 16),
        _chipJaringan(),
        const SizedBox(width: 10),
        Container(
          height: 42,
          padding: const EdgeInsets.fromLTRB(7, 0, 18, 0),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(21),
            border: Border.all(color: garis, width: 1.5),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              CircleAvatar(
                radius: 14,
                backgroundColor: biru,
                child: Text(
                  admin ? 'A' : 'P',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Text(
                admin ? 'Admin Kelurahan' : 'Petugas Kesehatan',
                style: const TextStyle(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _chipJaringan() {
    final label = offline
        ? 'Offline${antre > 0 ? ' · $antre menunggu sinkron' : ''}'
        : 'Online · tersinkron';
    return Tooltip(
      message: 'Klik untuk simulasi online atau offline',
      child: Material(
        color: offline ? const Color(0xFFFBF3DC) : biruMuda,
        shape: StadiumBorder(
          side: BorderSide(
            color: offline ? const Color(0xFFF2D98A) : const Color(0xFFB9D3F2),
            width: 1.5,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: _gantiJaringan,
          child: Container(
            height: 42,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 9,
                  height: 9,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: offline
                        ? const Color(0xFFE0A100)
                        : const Color(0xFF2F80ED),
                  ),
                ),
                const SizedBox(width: 9),
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                    color: offline ? const Color(0xFF6B4A00) : biruTua,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _bannerOffline() {
    return Container(
      margin: const EdgeInsets.only(top: 18),
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
      decoration: BoxDecoration(
        color: const Color(0xFFFBF3DC),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFF2D98A), width: 1.5),
      ),
      child: const Row(
        children: [
          Icon(Icons.wifi_off, color: Color(0xFF6B4A00)),
          SizedBox(width: 12),
          Expanded(
            child: Text(
              'Anda sedang offline. Data tetap bisa diinput dan disimpan di perangkat ini. Notifikasi ke warga baru dikirim setelah tersinkron, jadi jangan bersihkan data browser sebelum itu.',
              style: TextStyle(
                fontSize: 13.5,
                fontWeight: FontWeight.w700,
                height: 1.45,
                color: Color(0xFF6B4A00),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ----- bagian kecil yang dipakai berulang -----
  Widget _kartu(Widget isi) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: const Color(0xFFEFE9DC), width: 1.5),
      ),
      child: isi,
    );
  }

  // Dua kartu berdampingan; kalau layar sempit, ditumpuk
  Widget _dua(Widget a, Widget b, {int fa = 1, int fb = 1}) {
    return LayoutBuilder(
      builder: (context, k) {
        if (k.maxWidth >= 820) {
          return Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(flex: fa, child: a),
              const SizedBox(width: 18),
              Expanded(flex: fb, child: b),
            ],
          );
        }
        return Column(children: [a, const SizedBox(height: 18), b]);
      },
    );
  }

  Widget _judulKartu(String t) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Text(
        t,
        style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w800),
      ),
    );
  }

  Widget _label(String t) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Text(
        t,
        style: const TextStyle(
          fontSize: 12.5,
          fontWeight: FontWeight.w700,
          color: teksPudar,
        ),
      ),
    );
  }

  Widget _field(String label, TextEditingController c, String hint) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _label(label),
        TextField(controller: c, decoration: dekorInput(hint)),
      ],
    );
  }

  Widget _chip(
    String label,
    bool dipilih,
    VoidCallback ditekan, {
    bool peringatan = false,
  }) {
    final warnaAktif = peringatan ? oranye : biru;
    return Material(
      color: dipilih ? warnaAktif : Colors.white,
      shape: StadiumBorder(
        side: BorderSide(
          color: dipilih ? warnaAktif : const Color(0xFFB9D3F2),
          width: 1.5,
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: ditekan,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          child: Text(
            label,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: dipilih && !peringatan ? Colors.white : teks,
            ),
          ),
        ),
      ),
    );
  }

  Widget _bubble(IconData ikon, Color warna, {double ukuran = 44}) {
    return Container(
      width: ukuran,
      height: ukuran,
      decoration: BoxDecoration(
        color: warna,
        borderRadius: BorderRadius.circular(ukuran * 0.36),
      ),
      child: Icon(ikon, size: ukuran * 0.45, color: biruTua),
    );
  }

  Widget _baris({Widget? depan, required Widget isi, Widget? belakang}) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: krem,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: const Color(0xFFEFE9DC), width: 1.5),
      ),
      child: Row(
        children: [
          if (depan != null) ...[depan, const SizedBox(width: 14)],
          Expanded(child: isi),
          if (belakang != null) ...[const SizedBox(width: 10), belakang],
        ],
      ),
    );
  }

  Widget _dua2(String judul, String sub) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          judul,
          style: const TextStyle(fontSize: 14.5, fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 2),
        Text(sub, style: const TextStyle(fontSize: 12.5, color: teksPudar)),
      ],
    );
  }

  Widget _kosong(String teksKosong) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(22),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: const Color(0xFFB9D3F2), width: 1.5),
      ),
      child: Text(
        teksKosong,
        style: const TextStyle(fontWeight: FontWeight.w700),
      ),
    );
  }

  Widget _tag(String teksTag, Color latar, Color tulisan) {
    return Container(
      height: 26,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: latar,
        borderRadius: BorderRadius.circular(13),
      ),
      child: Text(
        teksTag,
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w800,
          color: tulisan,
        ),
      ),
    );
  }

  Widget _tagMcu(bool normal) {
    return _tag(
      normal ? 'Normal' : 'Perlu kontrol',
      normal ? biruMuda : const Color(0xFFFFD9CF),
      normal ? biruTua : const Color(0xFF7A2A14),
    );
  }

  Widget _tagUndangan(String status) {
    switch (status) {
      case 'terpakai':
        return _tag('Terpakai', const Color(0xFFEFE9DC), teksPudar);
      case 'kedaluwarsa':
        return _tag(
          'Kedaluwarsa',
          const Color(0xFFFFD9CF),
          const Color(0xFF7A2A14),
        );
      default:
        return _tag('Menunggu', biruMuda, biruTua);
    }
  }

  Widget _tombolBesar(
    String label,
    VoidCallback ditekan, {
    Color warna = oranye,
    Color teksWarna = teks,
  }) {
    return SizedBox(
      width: double.infinity,
      height: 48,
      child: FilledButton(
        style: FilledButton.styleFrom(
          backgroundColor: warna,
          foregroundColor: teksWarna,
          shape: const StadiumBorder(),
        ),
        onPressed: ditekan,
        child: Text(
          label,
          style: const TextStyle(fontSize: 14.5, fontWeight: FontWeight.w800),
        ),
      ),
    );
  }

  Widget _tombolKecil(
    String label,
    VoidCallback ditekan, {
    bool utama = false,
  }) {
    return OutlinedButton(
      style: OutlinedButton.styleFrom(
        shape: const StadiumBorder(),
        foregroundColor: utama ? biru : teksPudar,
        side: BorderSide(color: utama ? biru : garis, width: 1.5),
        minimumSize: const Size(0, 34),
        padding: const EdgeInsets.symmetric(horizontal: 14),
      ),
      onPressed: ditekan,
      child: Text(
        label,
        style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w800),
      ),
    );
  }

  // ===================== RINGKASAN =====================
  Widget _ringkasan() {
    return Column(
      children: [
        Row(
          children: [
            _stat(
              Icons.event_outlined,
              warnaKategori[0],
              '${kegiatan.length}',
              'Kegiatan aktif',
            ),
            const SizedBox(width: 14),
            _stat(
              Icons.groups_outlined,
              warnaKategori[1],
              '${daftarPenduduk.length}',
              'Penduduk terdata',
            ),
            const SizedBox(width: 14),
            _stat(
              Icons.monitor_heart_outlined,
              warnaKategori[3],
              '${40 + hasil.length}',
              'Hasil MCU masuk',
            ),
            const SizedBox(width: 14),
            _stat(
              Icons.chat_outlined,
              warnaKategori[2],
              '310',
              'Pesan WA bulan ini',
            ),
          ],
        ),
        const SizedBox(height: 22),
        _dua(
          _kartu(
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _judulKartu('Aktivitas terbaru'),
                _baris(
                  depan: _bubble(Icons.check, warnaKategori[0], ukuran: 38),
                  isi: _dua2(
                    'Kegiatan "Puskesmas Keliling" diumumkan',
                    'Notifikasi WA dan aplikasi terkirim',
                  ),
                  belakang: const Text(
                    '08.12',
                    style: TextStyle(fontSize: 12, color: teksPudar),
                  ),
                ),
                _baris(
                  depan: _bubble(
                    Icons.monitor_heart_outlined,
                    warnaKategori[3],
                    ukuran: 38,
                  ),
                  isi: _dua2(
                    'Hasil MCU Siti Aminah disimpan',
                    'Oleh petugas Nurhayati',
                  ),
                  belakang: const Text(
                    'Kemarin',
                    style: TextStyle(fontSize: 12, color: teksPudar),
                  ),
                ),
                _baris(
                  depan: _bubble(
                    Icons.groups_outlined,
                    warnaKategori[1],
                    ukuran: 38,
                  ),
                  isi: _dua2(
                    'Posyandu Balita dan Lansia dijadwalkan',
                    'Selasa, 1 Des · Posyandu dusun',
                  ),
                  belakang: const Text(
                    '2 hari lalu',
                    style: TextStyle(fontSize: 12, color: teksPudar),
                  ),
                ),
              ],
            ),
          ),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(22),
            decoration: BoxDecoration(
              color: biru,
              borderRadius: BorderRadius.circular(28),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Mulai cepat',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Umumkan kegiatan baru atau masukkan hasil pemeriksaan warga.',
                  style: TextStyle(
                    color: biruMuda,
                    fontSize: 13.5,
                    height: 1.5,
                  ),
                ),
                const SizedBox(height: 18),
                _tombolBesar('Tambah kegiatan', () => _pilihTab(1)),
                const SizedBox(height: 10),
                _tombolBesar(
                  'Input hasil MCU',
                  () => _pilihTab(2),
                  warna: biruTua,
                  teksWarna: Colors.white,
                ),
                if (admin) ...[
                  const SizedBox(height: 10),
                  _tombolBesar(
                    'Tambah penduduk',
                    () => _pilihTab(3),
                    warna: biruMuda,
                    teksWarna: biruTua,
                  ),
                ],
              ],
            ),
          ),
          fa: 13,
          fb: 10,
        ),
      ],
    );
  }

  Widget _stat(IconData ikon, Color warna, String angka, String label) {
    return Expanded(
      child: _kartu(
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _bubble(ikon, warna),
            const SizedBox(height: 14),
            Text(
              angka,
              style: const TextStyle(fontSize: 34, fontWeight: FontWeight.w800),
            ),
            Text(
              label,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: teksPudar,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ===================== KEGIATAN =====================
  Widget _halamanKegiatan() {
    final form = _kartu(
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _judulKartu('Tambah kegiatan'),
          _field('Nama kegiatan', judulC, 'Contoh: Posyandu Balita'),
          const SizedBox(height: 14),
          _label('Kategori'),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (int i = 0; i < namaKategori.length; i++)
                _chip(
                  namaKategori[i],
                  kategoriForm == i,
                  () => setState(() => kategoriForm = i),
                ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: _field(
                  'Tanggal dan jam',
                  tanggalC,
                  'Sabtu, 19 Des · 08.00',
                ),
              ),
              const SizedBox(width: 12),
              Expanded(child: _field('Tempat', tempatC, 'Balai Kelurahan')),
            ],
          ),
          const SizedBox(height: 18),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            decoration: BoxDecoration(
              color: biruMuda,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              children: [
                Switch(
                  value: kirimNotif,
                  activeTrackColor: biru,
                  onChanged: (v) => setState(() => kirimNotif = v),
                ),
                const SizedBox(width: 10),
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Kirim notifikasi ke warga',
                        style: TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w700,
                          color: biruTua,
                        ),
                      ),
                      Text(
                        'WhatsApp dan aplikasi, hanya ke warga yang setuju',
                        style: TextStyle(fontSize: 12, color: biruTua),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          _tombolBesar('Simpan dan umumkan', _simpanKegiatan),
        ],
      ),
    );

    final daftar = _kartu(
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _judulKartu('Daftar kegiatan'),
          if (kegiatan.isEmpty) _kosong('Belum ada kegiatan'),
          for (int i = 0; i < kegiatan.length; i++)
            _baris(
              depan: _bubble(
                ikonKategori[kegiatan[i].kategori],
                warnaKategori[kegiatan[i].kategori],
              ),
              isi: _dua2(kegiatan[i].judul, kegiatan[i].info),
              belakang: _tombolKecil('Hapus', () => _hapusKegiatan(i)),
            ),
        ],
      ),
    );

    return _dua(form, daftar, fa: 10, fb: 11);
  }

  // ===================== INPUT HASIL MCU =====================
  Widget _halamanMcu() {
    final idx = wargaForm >= daftarPenduduk.length ? 0 : wargaForm;
    final form = _kartu(
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _judulKartu('Hasil pemeriksaan baru'),
          _label('Pilih warga'),
          if (daftarPenduduk.isEmpty)
            _kosong('Belum ada data penduduk. Minta admin menambahkannya.')
          else
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (int i = 0; i < daftarPenduduk.length; i++)
                  _chip(
                    daftarPenduduk[i].nama,
                    idx == i,
                    () => setState(() => wargaForm = i),
                  ),
              ],
            ),
          const SizedBox(height: 16),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: _field('Tekanan darah', tensiC, '120/80 mmHg')),
              const SizedBox(width: 12),
              Expanded(child: _field('Gula darah', gulaC, '95 mg/dL')),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: _field('Berat badan', beratC, '58 kg')),
              const SizedBox(width: 12),
              Expanded(child: _field('Tinggi badan', tinggiC, '160 cm')),
            ],
          ),
          const SizedBox(height: 16),
          _label('Kesimpulan'),
          Row(
            children: [
              _chip(
                'Normal',
                normalForm,
                () => setState(() => normalForm = true),
              ),
              const SizedBox(width: 8),
              _chip(
                'Perlu kontrol',
                !normalForm,
                () => setState(() => normalForm = false),
                peringatan: true,
              ),
            ],
          ),
          const SizedBox(height: 16),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: const Color(0xFFFBF3DC),
              borderRadius: BorderRadius.circular(20),
            ),
            child: const Text(
              'Warga menerima pesan pendek: "Ada hasil baru, buka aplikasi IKEMAS." Isi hasil tidak dikirim lewat WhatsApp.',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                height: 1.5,
              ),
            ),
          ),
          const SizedBox(height: 18),
          _tombolBesar('Simpan hasil', _simpanMcu),
        ],
      ),
    );

    final terakhir = _kartu(
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _judulKartu('Terakhir diinput'),
          for (final h in hasil)
            _baris(isi: _dua2(h.nama, h.info), belakang: _tagMcu(h.normal)),
        ],
      ),
    );

    return _dua(form, terakhir, fa: 11, fb: 10);
  }

  // ===================== DATA PENDUDUK (admin) =====================
  Widget _halamanPenduduk() {
    final form = _kartu(
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _judulKartu('Tambah penduduk'),
          _field('Nama lengkap', pdNamaC, 'Contoh: Siti Aminah'),
          const SizedBox(height: 14),
          _field('NIK (16 digit)', pdNikC, '7100000000000000'),
          const SizedBox(height: 14),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: _field('Nomor WhatsApp', pdWaC, '0812xxxxxxxx')),
              const SizedBox(width: 12),
              Expanded(child: _field('Dusun', pdDusunC, 'Dusun 1')),
            ],
          ),
          const SizedBox(height: 18),
          _tombolBesar(
            'Tambah penduduk',
            _tambahPenduduk,
            warna: biru,
            teksWarna: Colors.white,
          ),
          const SizedBox(height: 14),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: biruMuda,
              borderRadius: BorderRadius.circular(20),
            ),
            child: const Text(
              'Penduduk yang ditambahkan langsung muncul sebagai pilihan warga di menu Input hasil MCU. NIK hanya ditampilkan sebagian.',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                height: 1.5,
                color: biruTua,
              ),
            ),
          ),
        ],
      ),
    );

    final daftar = _kartu(
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _judulKartu('Daftar penduduk (${daftarPenduduk.length})'),
          if (daftarPenduduk.isEmpty) _kosong('Belum ada penduduk'),
          for (final p in daftarPenduduk)
            _baris(
              depan: CircleAvatar(
                radius: 22,
                backgroundColor: warnaKategori[p.nama.length % 4],
                child: Text(
                  p.nama.substring(0, 1).toUpperCase(),
                  style: const TextStyle(
                    fontWeight: FontWeight.w800,
                    color: biruTua,
                  ),
                ),
              ),
              isi: _dua2(p.nama, 'NIK ${_nikTersamar(p.nik)} · ${p.dusun}'),
              belakang: _tombolKecil('Hapus', () => _hapusPenduduk(p)),
            ),
        ],
      ),
    );

    return _dua(form, daftar, fa: 10, fb: 11);
  }

  // ===================== AKUN PETUGAS (admin) =====================
  Widget _halamanAkun() {
    final petugasList = daftarAkun
        .where((a) => a.peran == Peran.petugas)
        .toList();

    final daftar = _kartu(
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _judulKartu('Akun petugas'),
          if (petugasList.isEmpty) _kosong('Belum ada petugas'),
          for (int i = 0; i < petugasList.length; i++)
            _baris(
              depan: CircleAvatar(
                radius: 22,
                backgroundColor: warnaKategori[i % 4],
                child: Text(
                  petugasList[i].nama.substring(0, 1).toUpperCase(),
                  style: const TextStyle(
                    fontWeight: FontWeight.w800,
                    color: biruTua,
                  ),
                ),
              ),
              isi: _dua2(
                petugasList[i].nama,
                'Petugas Kesehatan · ${petugasList[i].status == 'aktif' ? 'Aktif' : 'Nonaktif'}',
              ),
              belakang: Switch(
                value: petugasList[i].status == 'aktif',
                activeTrackColor: biru,
                onChanged: (v) => _gantiAktif(petugasList[i], v),
              ),
            ),
        ],
      ),
    );

    final form = _kartu(
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Undang petugas',
            style: TextStyle(fontSize: 19, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 6),
          const Text(
            'Petugas tidak bisa mendaftar sendiri. Buat kode undangan sekali pakai, lalu kirim lewat WhatsApp.',
            style: TextStyle(fontSize: 13.5, height: 1.5, color: teksPudar),
          ),
          const SizedBox(height: 16),
          _field('Nama calon petugas', undNamaC, 'Contoh: Dewi Lestari'),
          const SizedBox(height: 14),
          _field('Nomor WhatsApp', undWaC, '0812xxxxxxxx'),
          const SizedBox(height: 18),
          _tombolBesar(
            'Buat undangan',
            _buatUndangan,
            warna: biru,
            teksWarna: Colors.white,
          ),
          const SizedBox(height: 14),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: biruMuda,
              borderRadius: BorderRadius.circular(20),
            ),
            child: const Text(
              'Kode berlaku 3 hari dan hangus setelah dipakai. Admin tidak memakai kode.',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                height: 1.5,
                color: biruTua,
              ),
            ),
          ),
        ],
      ),
    );

    final terkirim = _kartu(
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _judulKartu('Undangan terkirim'),
          if (daftarUndangan.isEmpty) _kosong('Belum ada undangan'),
          for (final u in daftarUndangan.take(4))
            _baris(
              isi: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          u.nama,
                          style: const TextStyle(
                            fontSize: 14.5,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      _tagUndangan(u.status),
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'Kode ${u.kode} · sampai ${u.batas}',
                    style: const TextStyle(fontSize: 12.5, color: teksPudar),
                  ),
                  if (u.status == 'menunggu') ...[
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        _tombolKecil('Salin pesan', () => _salinPesan(u)),
                        _tombolKecil(
                          'Kirim lewat WhatsApp',
                          () => _kirimWa(u),
                          utama: true,
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
        ],
      ),
    );

    return Column(
      children: [_dua(daftar, form), const SizedBox(height: 18), terkirim],
    );
  }
}
