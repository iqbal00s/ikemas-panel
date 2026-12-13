import 'package:flutter/material.dart';
import 'main.dart';
import 'latar.dart';
import 'panel.dart';
import 'data.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  bool daftar = false; // false = form Masuk, true = form Daftar akun
  final namaC = TextEditingController();
  final emailC = TextEditingController();
  final passC = TextEditingController();
  final kodeC = TextEditingController();
  Peran peranPilih = Peran.petugas;
  String? pesanGagal;
  String? pesanOk;

  @override
  void dispose() {
    namaC.dispose();
    emailC.dispose();
    passC.dispose();
    kodeC.dispose();
    super.dispose();
  }

  void _ganti(bool keDaftar) {
    setState(() {
      daftar = keDaftar;
      pesanGagal = null;
      pesanOk = null;
    });
  }

  void _masuk() {
    final email = emailC.text.trim().toLowerCase();
    Akun? ketemu;
    for (final a in daftarAkun) {
      if (a.email == email && a.sandi == passC.text) {
        ketemu = a;
        break;
      }
    }
    if (ketemu == null) {
      setState(() {
        pesanOk = null;
        pesanGagal = 'Login gagal. Email atau kata sandi salah.';
      });
      return;
    }
    if (ketemu.status == 'nonaktif') {
      setState(() {
        pesanOk = null;
        pesanGagal = 'Login gagal. Akun Anda dinonaktifkan oleh admin.';
      });
      return;
    }
    final peran = ketemu.peran;
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => PanelScreen(peran: peran)),
    );
  }

  void _gagalDaftar(String alasan) {
    setState(() {
      pesanOk = null;
      pesanGagal = 'Registrasi gagal. $alasan';
    });
  }

  void _daftar() {
    final nama = namaC.text.trim();
    final email = emailC.text.trim().toLowerCase();
    final kd = kodeC.text.trim().toUpperCase();

    if (nama.isEmpty) return _gagalDaftar('Nama lengkap belum diisi.');
    if (!email.contains('@')) return _gagalDaftar('Email tidak valid.');
    if (passC.text.length < 6) {
      return _gagalDaftar('Kata sandi minimal 6 karakter.');
    }
    if (daftarAkun.any((a) => a.email == email)) {
      return _gagalDaftar('Email sudah terdaftar.');
    }

    // Hanya petugas yang wajib memakai kode undangan dari admin.
    Undangan? undangan;
    if (peranPilih == Peran.petugas) {
      for (final u in daftarUndangan) {
        if (u.kode == kd) {
          undangan = u;
          break;
        }
      }
      if (undangan == null) {
        return _gagalDaftar('Kode undangan salah. Minta kode ke admin.');
      }
      if (undangan.status == 'terpakai') {
        return _gagalDaftar('Kode undangan sudah dipakai.');
      }
      if (undangan.status == 'kedaluwarsa') {
        return _gagalDaftar('Kode undangan sudah kedaluwarsa.');
      }
    }

    daftarAkun.add(Akun(nama, email, passC.text, peranPilih));
    if (undangan != null) undangan.status = 'terpakai';

    setState(() {
      daftar = false;
      pesanGagal = null;
      pesanOk = 'Registrasi berhasil. Silakan masuk dengan akun Anda.';
    });
    namaC.clear();
    passC.clear();
    kodeC.clear();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: LatarBulat(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 480),
              child: Container(
                padding: const EdgeInsets.fromLTRB(36, 32, 36, 32),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(36),
                  border: Border.all(
                    color: const Color(0xFFEFE9DC),
                    width: 1.5,
                  ),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _logo(),
                    const SizedBox(height: 20),
                    _segmen(),
                    const SizedBox(height: 20),
                    Text(
                      daftar ? 'Daftar akun staf' : 'Masuk untuk staf',
                      style: const TextStyle(
                        fontSize: 30,
                        fontWeight: FontWeight.w800,
                        height: 1.15,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      daftar
                          ? 'Pilih peran Anda. Petugas Kesehatan memerlukan kode undangan dari admin.'
                          : 'Khusus admin dan petugas kesehatan. Warga memakai aplikasi IKEMAS di ponsel.',
                      style: const TextStyle(fontSize: 14, color: teksPudar),
                    ),
                    const SizedBox(height: 18),
                    if (pesanOk != null) _kotakPesan(pesanOk!, ok: true),
                    if (daftar) ..._formDaftar() else ..._formMasuk(),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  // ----- bagian-bagian layar -----
  Widget _logo() {
    return Row(
      children: [
        Container(
          width: 42,
          height: 42,
          decoration: BoxDecoration(
            color: biru,
            borderRadius: BorderRadius.circular(14),
          ),
          child: const Icon(Icons.favorite_border, color: Colors.white),
        ),
        const SizedBox(width: 12),
        const Text(
          'IKEMAS',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w800,
            letterSpacing: 1.2,
          ),
        ),
      ],
    );
  }

  Widget _segmen() {
    Widget tab(String label, bool aktif, VoidCallback ditekan) {
      return Expanded(
        child: Material(
          color: aktif ? biru : Colors.transparent,
          borderRadius: BorderRadius.circular(22),
          child: InkWell(
            borderRadius: BorderRadius.circular(22),
            onTap: ditekan,
            child: Container(
              height: 44,
              alignment: Alignment.center,
              child: Text(
                label,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w800,
                  color: aktif ? Colors.white : biruTua,
                ),
              ),
            ),
          ),
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: biruMuda,
        borderRadius: BorderRadius.circular(26),
      ),
      child: Row(
        children: [
          tab('Masuk', !daftar, () => _ganti(false)),
          tab('Daftar akun', daftar, () => _ganti(true)),
        ],
      ),
    );
  }

  Widget _label(String t) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Text(
        t,
        style: const TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w700,
          color: teksPudar,
        ),
      ),
    );
  }

  Widget _kotakPesan(String isi, {required bool ok}) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: ok ? biruMuda : const Color(0xFFFFD9CF),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Text(
        isi,
        style: TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w700,
          height: 1.45,
          color: ok ? biruTua : const Color(0xFF7A2A14),
        ),
      ),
    );
  }

  Widget _tombol(String label, VoidCallback ditekan) {
    return SizedBox(
      width: double.infinity,
      height: 52,
      child: FilledButton(
        style: FilledButton.styleFrom(
          backgroundColor: biru,
          shape: const StadiumBorder(),
        ),
        onPressed: ditekan,
        child: Text(
          label,
          style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800),
        ),
      ),
    );
  }

  // ----- form Masuk -----
  List<Widget> _formMasuk() {
    return [
      _label('Email staf'),
      TextField(
        controller: emailC,
        keyboardType: TextInputType.emailAddress,
        decoration: dekorInput('nama@ikemas.app'),
      ),
      const SizedBox(height: 12),
      _label('Kata sandi'),
      TextField(
        controller: passC,
        obscureText: true,
        onSubmitted: (_) => _masuk(),
        decoration: dekorInput('Kata sandi'),
      ),
      if (pesanGagal != null) ...[
        const SizedBox(height: 12),
        _kotakPesan(pesanGagal!, ok: false),
      ],
      const SizedBox(height: 16),
      _tombol('Masuk', _masuk),
      const SizedBox(height: 10),
      Center(
        child: TextButton(
          onPressed: () => _ganti(true),
          child: const Text(
            'Belum punya akun? Daftar di sini',
            style: TextStyle(fontWeight: FontWeight.w800),
          ),
        ),
      ),
      const SizedBox(height: 4),
      const Center(
        child: Text(
          'Coba: admin@ikemas.app atau petugas@ikemas.app\n(kata sandi 123456)',
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 12, height: 1.5, color: teksPudar),
        ),
      ),
    ];
  }

  // ----- form Daftar akun -----
  List<Widget> _formDaftar() {
    return [
      _label('Daftar sebagai'),
      Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: _kartuPeran(
              Peran.admin,
              Icons.admin_panel_settings_outlined,
              'Admin',
              'Kelola penduduk, akun, dan semua data',
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: _kartuPeran(
              Peran.petugas,
              Icons.medical_services_outlined,
              'Petugas Kesehatan',
              'Kegiatan dan hasil MCU saja',
            ),
          ),
        ],
      ),
      const SizedBox(height: 14),
      _label('Nama lengkap'),
      TextField(
        controller: namaC,
        decoration: dekorInput('Contoh: Dewi Lestari'),
      ),
      const SizedBox(height: 12),
      _label('Email'),
      TextField(
        controller: emailC,
        keyboardType: TextInputType.emailAddress,
        decoration: dekorInput('nama@ikemas.app'),
      ),
      const SizedBox(height: 12),
      _label('Kata sandi'),
      TextField(
        controller: passC,
        obscureText: true,
        decoration: dekorInput('Minimal 6 karakter'),
      ),
      const SizedBox(height: 12),
      if (peranPilih == Peran.petugas) ...[
        _label('Kode undangan dari admin'),
        TextField(
          controller: kodeC,
          textCapitalization: TextCapitalization.characters,
          onSubmitted: (_) => _daftar(),
          decoration: dekorInput('Contoh: K7M2-QX4P'),
        ),
      ] else
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: const Color(0xFFFBF3DC),
            borderRadius: BorderRadius.circular(16),
          ),
          child: const Text(
            'Admin tidak memerlukan kode undangan.',
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              height: 1.45,
            ),
          ),
        ),
      if (pesanGagal != null) ...[
        const SizedBox(height: 12),
        _kotakPesan(pesanGagal!, ok: false),
      ],
      const SizedBox(height: 16),
      _tombol('Daftar', _daftar),
      const SizedBox(height: 10),
      Center(
        child: TextButton(
          onPressed: () => _ganti(false),
          child: const Text(
            'Sudah punya akun? Masuk',
            style: TextStyle(fontWeight: FontWeight.w800),
          ),
        ),
      ),
      const SizedBox(height: 4),
      const Center(
        child: Text(
          'Petugas: coba kode K7M2-QX4P (sekali pakai). Admin: tanpa kode.',
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 12, height: 1.5, color: teksPudar),
        ),
      ),
    ];
  }

  Widget _kartuPeran(Peran p, IconData ikon, String judul, String sub) {
    final dipilih = peranPilih == p;
    return Material(
      color: dipilih ? biruMuda : Colors.white,
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: () => setState(() {
          peranPilih = p;
          pesanGagal = null;
        }),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: dipilih ? biru : garis, width: 1.5),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(ikon, color: dipilih ? biru : teksPudar),
              const SizedBox(height: 8),
              Text(
                judul,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 2),
              Text(sub, style: const TextStyle(fontSize: 12, color: teksPudar)),
            ],
          ),
        ),
      ),
    );
  }
}
