// lib/features/matrix/matrix_assoc_table.dart
//
// BẢNG TRA QUAN HỆ TÂM × TÂM SỞ — O(1) (P0-① chống giật lag bảng).
//
// Trước đây mỗi ô của bảng 121 × 52 = 6.292 ô gọi
// `citta.cetasikaAssociations.where(...).firstOrNull` — mỗi lần build là
// ~164.000 so sánh chuỗi + 6.292 iterable tạm. Quan hệ giữa các tâm và
// tâm sở là DỮ LIỆU TĨNH, nên nạp MỘT LẦN thành mảng chỉ số phẳng:
//
//   index = row * cols.length + col  →  AssociationType.index
//     0 = always (✦), 1 = sometimes (◎), 2 = never (✕)
//
// Ô không có liên kết (hoặc dữ liệu thiếu) mặc định = never — đúng
// ngữ nghĩa cũ của `_getAssocType`. Hàm thuần (pure), không cache bên
// trong: tầng cache (chỉ xây lại khi danh sách hiển thị đổi) nằm ở
// `_MatrixScreenState`; test dùng trực tiếp hàm này.

import 'dart:typed_data';

import '../../data/models/cetasika_model.dart';
import '../../data/models/citta_model.dart';

/// Xây bảng tra phẳng cho đúng bộ (rows × cols) đang hiển thị.
///
/// [cols] xác định CỘT (thứ tự cột của bảng) — giá trị tra được chỉ phụ
/// thuộc thứ tự này; [rows] quyết định số hàng. Chi phí: O(rows × assoc)
/// một lần, sau đó mọi đọc là O(1) và không cấp phát bộ nhớ tạm.
Uint8List buildAssociationTable(
  List<CittaModel> rows,
  List<CetasikaModel> cols,
) {
  final colIndex = <String, int>{
    for (var i = 0; i < cols.length; i++) cols[i].id: i,
  };
  final table = Uint8List(rows.length * cols.length)
    ..fillRange(0, rows.length * cols.length, AssociationType.never.index);
  for (var r = 0; r < rows.length; r++) {
    final base = r * cols.length;
    for (final a in rows[r].cetasikaAssociations) {
      final c = colIndex[a.cetasikaId];
      if (c != null) table[base + c] = a.type.index;
    }
  }
  return table;
}
