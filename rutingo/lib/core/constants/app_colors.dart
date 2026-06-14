import 'package:flutter/material.dart';

/// Kumpulan warna untuk aplikasi RutinGo
/// Disesuaikan dengan prototype: indigo gelap + violet accent
class AppColors {
  // ── Primary ──────────────────────────────────────────
  static const Color primary        = Color(0xFF1E1B4B); // indigo gelap
  static const Color accent         = Color(0xFF7C3AED); // violet
  static const Color accentLight    = Color(0xFFA78BFA); // violet terang

  // ── Semantic ─────────────────────────────────────────
  static const Color success        = Color(0xFF10B981);
  static const Color successBg      = Color(0xFFECFDF5);
  static const Color successText    = Color(0xFF065F46);

  static const Color warning        = Color(0xFFF59E0B);
  static const Color warningBg      = Color(0xFFFFFBEB);
  static const Color warningText    = Color(0xFF92400E);

  static const Color danger         = Color(0xFFEF4444);
  static const Color dangerBg       = Color(0xFFFEF2F2);
  static const Color dangerText     = Color(0xFF991B1B);

  // ── Background ───────────────────────────────────────
  static const Color surface        = Color(0xFFF5F4FF); // lavender terang
  static const Color cardSurface    = Color(0xFFFFFFFF);
  static const Color neutralBg      = Color(0xFFF1F0F0);

  // ── Text ─────────────────────────────────────────────
  static const Color textPrimary    = Color(0xFF1A1D2E);
  static const Color textSecondary  = Color(0xFF6B6B9A);
  static const Color textHint       = Color(0xFFB0B0C8);

  // ── Kategori ─────────────────────────────────────────
  static const Color bgTidur        = Color(0xFFEDE9FF); // ungu
  static const Color icTidur        = Color(0xFF7C3AED);

  static const Color bgMakan        = Color(0xFFFEF3C7); // kuning
  static const Color icMakan        = Color(0xFFD97706);

  static const Color bgOlahraga     = Color(0xFFD1FAE5); // hijau
  static const Color icOlahraga     = Color(0xFF059669);

  static const Color bgKerja        = Color(0xFFDBEAFE); // biru
  static const Color icKerja        = Color(0xFF2563EB);

  static const Color bgBelajar      = Color(0xFFFCE7F3); // pink
  static const Color icBelajar      = Color(0xFFDB2777);

  static const Color bgLainnya      = Color(0xFFF1F0F0); // abu
  static const Color icLainnya      = Color(0xFF6B7280);

  // ── Alias lama (agar tidak ada breaking change) ──────
  static const Color bgSpiritual    = bgTidur;
  static const Color bgFitness      = bgOlahraga;
  static const Color bgHealth       = bgMakan;
  static const Color bgWork         = bgKerja;

  // ── Gradient ─────────────────────────────────────────
  static const Color gradientPrimaryStart = Color(0xFF1E1B4B);
  static const Color gradientPrimaryEnd   = Color(0xFF7C3AED);
  static const Color gradientWarmStart    = Color(0xFFFCA5A5);
  static const Color gradientWarmEnd      = Color(0xFFFCD34D);

  // ── Border ───────────────────────────────────────────
  static const Color border         = Color(0xFFE5E4F0);
  static const Color borderLight    = Color(0xFFF0EFF8);

  // ── Dark mode ────────────────────────────────────────
  static const Color darkBg         = Color(0xFF121212);
  static const Color darkCard       = Color(0xFF1E1E1E);
  static const Color darkText       = Color(0xFFFFFFFF);
}