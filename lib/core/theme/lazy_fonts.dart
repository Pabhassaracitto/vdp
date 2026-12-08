// lib/core/theme/lazy_fonts.dart
//
// VDP | Web — tải font theo nhu cầu để trang mở nhanh.
//
// Flutter web tải TẤT CẢ font khai báo ở mục `flutter: fonts:` của
// pubspec.yaml TRƯỚC khi vẽ khung hình đầu tiên. Bộ Noto subset cho 17 hệ
// chữ nặng ~7,3 MB, nên trước đây người dùng nhìn trang trắng rất lâu dù chỉ
// đọc tiếng Việt/Anh (Sarabun đã đủ chữ Latin, tiếng Việt, Pāḷi và Thái).
//
// Nay pubspec chỉ khai báo font cần ngay (Sarabun + 2 font ký hiệu nhỏ); các
// font hệ chữ khác là asset thường và được nạp bằng [FontLoader]:
//   1. Font của ngôn ngữ giao diện / nội dung đang chọn — nạp trước khi rời
//      màn hình khởi động (tránh nháy ô vuông).
//   2. Các font còn lại — nạp lần lượt ở nền sau khi app đã hiện, để những
//      chỗ trộn nhiều hệ chữ (danh sách ngôn ngữ hiển thị tên bản địa) vẫn
//      đúng.
// Sau khi một font nạp xong, engine phát thông báo đổi font và chữ tự vẽ lại.
// Tên family giữ nguyên nên `VdpTheme` (fontFamily / fontFamilyFallback)
// không phải đổi.

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

abstract final class LazyFonts {
  static const String _dir = 'assets/fonts/subsets';

  /// Family → asset. Các family KHÔNG có ở đây (Sarabun, ký hiệu) được khai
  /// báo trong pubspec và luôn sẵn sàng ngay.
  static const Map<String, String> assets = {
    'NotoSansApp': '$_dir/NotoSansApp.ttf',
    'NotoSansArabicApp': '$_dir/NotoSansArabicApp.ttf',
    'NotoSansBengaliApp': '$_dir/NotoSansBengaliApp.ttf',
    'NotoSerifTibetanApp': '$_dir/NotoSerifTibetanApp.ttf',
    'NotoSansDevanagariApp': '$_dir/NotoSansDevanagariApp.ttf',
    'NotoSansMyanmarApp': '$_dir/NotoSansMyanmarApp.ttf',
    'NotoSansSinhalaApp': '$_dir/NotoSansSinhalaApp.ttf',
    'NotoSansKhmerApp': '$_dir/NotoSansKhmerApp.ttf',
    'NotoSansLaoApp': '$_dir/NotoSansLaoApp.ttf',
    'NotoSansTamilApp': '$_dir/NotoSansTamilApp.ttf',
    'NotoSansTeluguApp': '$_dir/NotoSansTeluguApp.ttf',
    'NotoSansThaiApp': '$_dir/NotoSansThaiApp.ttf',
    'NotoSansSCApp': '$_dir/NotoSansSCApp.ttf',
    'NotoSansTCApp': '$_dir/NotoSansTCApp.ttf',
    'NotoSansJPApp': '$_dir/NotoSansJPApp.ttf',
    'NotoSansKRApp': '$_dir/NotoSansKRApp.ttf',
  };

  static final Map<String, Future<void>> _loads = {};
  static Future<void>? _all;

  /// Family của hệ chữ dùng cho [languageCode] (+ [countryCode]), hoặc null
  /// nếu Sarabun đã đủ (vi, en, các ngôn ngữ Latin, Thái…).
  static String? familyFor(String languageCode, [String? countryCode]) {
    if (languageCode == 'zh') {
      return countryCode?.toUpperCase() == 'TW' ? 'NotoSansTCApp' : 'NotoSansSCApp';
    }
    return switch (languageCode) {
      'ar' => 'NotoSansArabicApp',
      'bn' => 'NotoSansBengaliApp',
      'bo' => 'NotoSerifTibetanApp',
      'hi' || 'mr' => 'NotoSansDevanagariApp',
      'my' => 'NotoSansMyanmarApp',
      'si' => 'NotoSansSinhalaApp',
      'km' => 'NotoSansKhmerApp',
      'lo' => 'NotoSansLaoApp',
      'ta' => 'NotoSansTamilApp',
      'te' => 'NotoSansTeluguApp',
      'th' => 'NotoSansThaiApp',
      'ja' => 'NotoSansJPApp',
      'ko' => 'NotoSansKRApp',
      'ru' || 'mn' => 'NotoSansApp',
      _ => null,
    };
  }

  /// Nạp (một lần) font [family]. Lỗi được nuốt — thiếu font chỉ làm chữ
  /// hiện bằng font dự phòng, không được làm hỏng app.
  static Future<void> ensure(String family) {
    final asset = assets[family];
    if (asset == null) return Future<void>.value();
    return _loads.putIfAbsent(family, () async {
      try {
        final loader = FontLoader(family)..addFont(rootBundle.load(asset));
        await loader.load();
      } catch (_) {
        _loads.remove(family); // cho phép thử lại lần sau
      }
    });
  }

  /// Font cho ngôn ngữ giao diện [uiLocale] và ngôn ngữ nội dung
  /// [contentLocale] (dạng `zh_TW`).
  static Future<void> ensureForLocales({
    Locale? uiLocale,
    String? contentLocale,
  }) {
    final families = <String>{};
    if (uiLocale != null) {
      final f = familyFor(uiLocale.languageCode, uiLocale.countryCode);
      if (f != null) families.add(f);
    }
    if (contentLocale != null && contentLocale.isNotEmpty) {
      final parts = contentLocale.split(RegExp(r'[-_]'));
      final f = familyFor(parts.first, parts.length > 1 ? parts[1] : null);
      if (f != null) families.add(f);
    }
    if (families.isEmpty) return Future<void>.value();
    return Future.wait(families.map(ensure)).then((_) {});
  }

  /// Nạp lần lượt mọi font còn lại (tuần tự để không tranh băng thông với
  /// dữ liệu bài học). Idempotent.
  static Future<void> ensureAll() {
    return _all ??= () async {
      for (final family in assets.keys) {
        await ensure(family);
      }
    }();
  }
}
