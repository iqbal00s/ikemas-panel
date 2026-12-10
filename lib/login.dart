import 'package:flutter/material.dart';
import 'main.dart';
import 'latar.dart';
import 'panel.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final emailC = TextEditingController();
  final passC = TextEditingController();
  bool gagal = false;

  @override
  void dispose() {
    emailC.dispose();
    passC.dispose();
    super.dispose();
  }

  void _masuk() {
    final email = emailC.text.trim().toLowerCase();
    final ok = email.contains('@') && passC.text.length >= 4;
    if (!ok) {
      setState(() => gagal = true);
      return;
    }
    // Sementara: email berawalan "admin" jadi Admin, lainnya Petugas.
    // Nanti peran dibaca dari akun di Firebase.
    final peran = email.startsWith('admin') ? Peran.admin : Peran.petugas;
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => PanelScreen(peran: peran)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: LatarBulat(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 460),
              child: Container(
                padding: const EdgeInsets.all(36),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(36),
                  border: Border.all(color: const Color(0xFFEFE9DC), width: 1.5),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 42,
                          height: 42,
                          decoration: BoxDecoration(
                            color: biru,
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: const Icon(
                            Icons.favorite_border,
                            color: Colors.white,
                          ),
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
                    ),
                    const SizedBox(height: 22),
                    const Text(
                      'Masuk untuk staf',
                      style: TextStyle(
                        fontSize: 30,
                        fontWeight: FontWeight.w800,
                        height: 1.15,
                      ),
                    ),
                    const SizedBox(height: 6),
                    const Text(
                      'Khusus admin dan petugas kesehatan. Warga memakai aplikasi IKEMAS di ponsel.',
                      style: TextStyle(fontSize: 14, color: teksPudar),
                    ),
                    const SizedBox(height: 22),
                    const Text(
                      'Email staf',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: teksPudar,
                      ),
                    ),
                    const SizedBox(height: 6),
                    TextField(
                      controller: emailC,
                      keyboardType: TextInputType.emailAddress,
                      decoration: dekorInput('nama@ikemas.app'),
                    ),
                    const SizedBox(height: 14),
                    const Text(
                      'Kata sandi',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: teksPudar,
                      ),
                    ),
                    const SizedBox(height: 6),
                    TextField(
                      controller: passC,
                      obscureText: true,
                      onSubmitted: (_) => _masuk(),
                      decoration: dekorInput('Minimal 4 karakter'),
                    ),
                    if (gagal) ...[
                      const SizedBox(height: 14),
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFFD9CF),
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: const Text(
                          'Login gagal. Email atau kata sandi salah.',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: Color(0xFF7A2A14),
                          ),
                        ),
                      ),
                    ],
                    const SizedBox(height: 18),
                    SizedBox(
                      width: double.infinity,
                      height: 52,
                      child: FilledButton(
                        style: FilledButton.styleFrom(
                          backgroundColor: biru,
                          shape: const StadiumBorder(),
                        ),
                        onPressed: _masuk,
                        child: const Text(
                          'Masuk',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 18),
                    const Center(
                      child: Text(
                        'Akun dibuat oleh admin. Tidak ada pendaftaran mandiri.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w600,
                          color: teksPudar,
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    const Center(
                      child: Text(
                        'Coba: admin@ikemas.app atau petugas@ikemas.app\n(kata sandi bebas, minimal 4 karakter)',
                        textAlign: TextAlign.center,
                        style: TextStyle(fontSize: 12, color: teksPudar),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}