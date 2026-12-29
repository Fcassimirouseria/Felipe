import 'package:flutter/material.dart';

/// Identidade visual: tons quentes e contorno marrom, iguais aos desenhos.
abstract final class Cores {
  static const traco = Color(0xFF4A2F27);
  static const ceu = Color(0xFFBDE6FA);
  static const creme = Color(0xFFFFF6E5);
  static const sol = Color(0xFFFFC83D);
  static const grama = Color(0xFF7FCB6B);
  static const coral = Color(0xFFFF6F59);
}

ThemeData criarTema() => ThemeData(
      colorScheme: ColorScheme.fromSeed(seedColor: Cores.coral),
      scaffoldBackgroundColor: Cores.ceu,
      textTheme: const TextTheme(
        titleLarge: TextStyle(fontSize: 26, fontWeight: FontWeight.w800, color: Cores.traco),
        titleMedium: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: Cores.traco),
      ),
    );
