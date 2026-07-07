import 'package:flutter/material.dart';

/// Central palette for Project 90.
///
/// The brand leans on a calm teal→green gradient (growth, forward motion)
/// with a warm amber accent for streaks. Everything else is near-neutral so
/// the content — not the chrome — carries the screen.
class AppColors {
  AppColors._();

  // Brand
  static const Color brand = Color(0xFF10B981); // emerald
  static const Color brandDeep = Color(0xFF0E9F6E);
  static const Color brandSoft = Color(0xFF34D399);
  static const Color accent = Color(0xFFF59E0B); // amber — streak / fire
  static const Color danger = Color(0xFFEF4444);
  static const Color info = Color(0xFF3B82F6);

  // Gradients
  static const List<Color> brandGradient = [Color(0xFF34D399), Color(0xFF059669)];
  static const List<Color> calmGradient = [Color(0xFF60A5FA), Color(0xFF3B82F6)];
  static const List<Color> duskGradient = [Color(0xFF6366F1), Color(0xFF8B5CF6)];

  // Light surfaces
  static const Color lightBg = Color(0xFFF7F8FA);
  static const Color lightSurface = Color(0xFFFFFFFF);
  static const Color lightSurfaceAlt = Color(0xFFF1F3F6);
  static const Color lightText = Color(0xFF0F172A);
  static const Color lightTextMuted = Color(0xFF64748B);
  static const Color lightBorder = Color(0xFFE7EAF0);

  // Dark surfaces
  static const Color darkBg = Color(0xFF0B0E13);
  static const Color darkSurface = Color(0xFF151A22);
  static const Color darkSurfaceAlt = Color(0xFF1D242E);
  static const Color darkText = Color(0xFFF3F5F8);
  static const Color darkTextMuted = Color(0xFF94A3B8);
  static const Color darkBorder = Color(0xFF262E3A);
}
