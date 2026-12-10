import 'package:flutter/material.dart';
import 'login.dart';

// ---------- Warna (sama dengan aplikasi warga) ----------
const biru = Color(0xFF1D5FBF);
const biruTua = Color(0xFF0B2F5C);
const biruMuda = Color(0xFFDCEBFF);
const krem = Color(0xFFFBF8F1);
const teks = Color(0xFF1B2B27);
const teksPudar = Color(0xFF4F605B);
const oranye = Color(0xFFF26B4E);
const garis = Color(0xFFE4DDCF);

// Gaya kotak isian yang dipakai di semua formulir
InputDecoration dekorInput(String hint) {
  OutlineInputBorder kotak(Color warna) => OutlineInputBorder(
    borderRadius: BorderRadius.circular(16),
    borderSide: BorderSide(color: warna, width: 1.5),
  );
  return InputDecoration(
    hintText: hint,
    filled: true,
    fillColor: Colors.white,
    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
    enabledBorder: kotak(garis),
    focusedBorder: kotak(biru),
  );
}

void main() => runApp(const PanelApp());

class PanelApp extends StatelessWidget {
  const PanelApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'IKEMAS Panel',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: biru),
        scaffoldBackgroundColor: krem,
      ),
      home: const LoginScreen(),
    );
  }
}