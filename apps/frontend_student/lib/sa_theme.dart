import 'package:flutter/material.dart';

class SaColors {
  // Màu thương hiệu & bề mặt
  static const primary = Color(0xFF165DFF);
  static const primaryDark = Color(0xFF0E42D2);
  static const primarySoft = Color(0xFFEBF2FF);
  static const background = Color(0xFFF8FAFC);
  static const surface = Color(0xFFFFFFFF);
  static const border = Color(0xFFE2E8F0);

  // Chữ & đường phân cách
  static const textPrimary = Color(0xFF0F172A);
  static const textSecondary = Color(0xFF64748B);

  // Trạng thái: Thành công / hợp lệ / có mặt
  static const successBg = Color(0xFFDCFCE7);
  static const successText = Color(0xFF166534);

  // Trạng thái: Đang diễn ra
  static const activeBg = Color(0xFFCCFBF1);
  static const activeText = Color(0xFF0F766E);

  // Trạng thái: Cảnh báo / tới muộn / lệch vị trí
  static const warningBg = Color(0xFFFEF3C7);
  static const warningText = Color(0xFF92400E);

  // Trạng thái: Lỗi / vắng / không hợp lệ
  static const dangerBg = Color(0xFFFEE2E2);
  static const dangerText = Color(0xFF991B1B);

  // Trạng thái: Chưa mở / đã đóng / vô hiệu hóa
  static const disabledBg = Color(0xFFF1F5F9);
  static const disabledText = Color(0xFF64748B);

  // Nút Đăng xuất
  static const logoutBg = Color(0xFFFEF2F2);
  static const logoutFg = Color(0xFFDC2626);
}

ThemeData buildSaTheme() {
  return ThemeData(
    useMaterial3: true,
    fontFamily: 'Be Vietnam Pro',
    scaffoldBackgroundColor: SaColors.background,
    colorScheme: ColorScheme.fromSeed(
      seedColor: SaColors.primary,
      primary: SaColors.primary,
      surface: SaColors.surface,
    ),
    textTheme: const TextTheme(
      titleLarge: TextStyle(
        fontSize: 20,
        fontWeight: FontWeight.w700,
        color: SaColors.textPrimary,
      ),
      titleMedium: TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.w700,
        color: SaColors.textPrimary,
      ),
      bodyLarge: TextStyle(
        fontSize: 15,
        fontWeight: FontWeight.w500,
        color: SaColors.textPrimary,
      ),
      bodyMedium: TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.w400,
        color: SaColors.textPrimary,
      ),
      bodySmall: TextStyle(
        fontSize: 12,
        fontWeight: FontWeight.w400,
        color: SaColors.textSecondary,
      ),
      labelMedium: TextStyle(
        fontSize: 12,
        fontWeight: FontWeight.w600,
        color: SaColors.textSecondary,
      ),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        minimumSize: const Size.fromHeight(48),
        backgroundColor: SaColors.primary,
        foregroundColor: SaColors.surface,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
        ),
        textStyle: const TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w700,
        ),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        minimumSize: const Size(0, 46),
        foregroundColor: SaColors.textPrimary,
        side: const BorderSide(color: SaColors.border),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
        ),
        textStyle: const TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w600,
        ),
      ),
    ),
  );
}