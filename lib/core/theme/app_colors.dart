import 'package:flutter/material.dart';

/// Token warna resmi GRIDMATCH sesuai DESIGN_SYSTEM.md (Light-First Tactical Game UI).
abstract final class AppColors {
  // Surface & Neutral (Dominan Putih Bersih)
  static const Color bgCanvas = Color(0xFFF4F6F9);
  static const Color bgSurface = Color(0xFFFFFFFF);
  static const Color subSurface = Color(0xFFF8FAFC);
  static const Color bgHeader = Color(0xFF0F172A);
  static const Color hudSurface = Color(0xFF1E293B);
  static const Color hudBorder = Color(0xFF334155);
  static const Color hudSubText = Color(0xFFCBD5E1);
  static const Color borderSubtle = Color(0xFFE2E8F0);
  static const Color cardBevel = Color(0xFFCBD5E1);
  static const Color courtSurface = Color(0xFFECFDF5);
  static const Color textPrimary = Color(0xFF0F172A);
  static const Color textSecondary = Color(0xFF475569);

  // Warna Semantik Tombol Tagging — Goal & Scoring
  static const Color goalPrimary = Color(0xFFF59E0B);
  static const Color goalSoft = Color(0xFFFEF3C7);
  static const Color goalShadow = Color(0xFFD97706);

  // Warna Semantik Tombol Tagging — Attack & Chances
  static const Color attackPrimary = Color(0xFF2563EB);
  static const Color attackSoft = Color(0xFFDBEAFE);
  static const Color attackShadow = Color(0xFF1D4ED8);

  // Warna Semantik Tombol Tagging — Defense & Pressure
  static const Color defensePrimary = Color(0xFF475569);
  static const Color defenseSoft = Color(0xFFE2E8F0);
  static const Color defenseShadow = Color(0xFF334155);

  // Warna Semantik Tombol Tagging — Restarts / Set Pieces
  static const Color restartPrimary = Color(0xFF059669);
  static const Color restartSoft = Color(0xFFD1FAE5);
  static const Color restartShadow = Color(0xFF047857);

  // Warna Semantik Tombol Tagging — Fouls, Cards & Turnover
  static const Color foulPrimary = Color(0xFFE11D48);
  static const Color foulSoft = Color(0xFFFFE4E6);
  static const Color foulShadow = Color(0xFFBE123C);
  static const Color yellowCard = Color(0xFFEAB308);
  static const Color redCard = Color(0xFFDC2626);

  // Warna Semantik Tombol Tagging — Special Situations / GK
  static const Color specialPrimary = Color(0xFF7C3AED);
  static const Color specialSoft = Color(0xFFEDE9FE);
  static const Color specialShadow = Color(0xFF6D28D9);

  // Indikator Tim & Kontrol Sistem
  static const Color homeToggle = Color(0xFF0EA5E9);
  static const Color opponentToggle = Color(0xFFF97316);
  static const Color clockActive = Color(0xFF10B981);
  static const Color clockPause = Color(0xFFF59E0B);
  static const Color undoBackground = Color(0xFFFFFFFF);
  static const Color undoBorder = Color(0xFFCBD5E1);
  static const Color undoIcon = Color(0xFF334155);
  static const Color starHighlight = Color(0xFFF59E0B);

  // Warna Coret Video (Telestration Overlay)
  static const Color telestrationYellow = Color(0xFFFACC15);
  static const Color telestrationRed = Color(0xFFEF4444);
  static const Color telestrationWhite = Color(0xFFFFFFFF);

  // Token Bevel/Lip Pendukung untuk Tombol & Kartu Taktil
  static const Color primaryLip = Color(0xFF1D4ED8);
  static const Color launchLip = Color(0xFF047857);
  static const Color scoringLip = Color(0xFFD97706);
  static const Color defenseLip = Color(0xFF334155);
  static const Color foulLip = Color(0xFFBE123C);
  static const Color specialLip = Color(0xFF6D28D9);
  static const Color homeLip = Color(0xFF0284C7);
  static const Color opponentLip = Color(0xFFEA580C);
  static const Color offlineDot = Color(0xFF10B981);
}
