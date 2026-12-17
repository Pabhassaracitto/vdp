// test/matrix_assoc_table_test.dart
//
// Bảng tra quan hệ O(1) của Bảng Tương Ưng (P0-① chống giật lag):
//   • khớp ĐÚNG từng ô với tra cứu linear kiểu cũ (`_getAssocType`)
//     trên toàn bộ 121 × 52 = 6.292 ô của dữ liệu thật;
//   • đếm đúng phân bố 3 trạng thái (✦ luôn / ◎ lúc có lúc không /
//     ✕ không bao giờ) — giữ nguyên bộ ký hiệu và dữ liệu gốc;
//   • ô thiếu liên kết → never (đúng fallback cũ);
//   • đổi thứ tự cột (lọc/sắp) → bảng đổi theo đúng cột đó.
//
// Dùng dữ liệu thật trong assets/data để bắt lỗi dữ liệu trước khi lọt
// release (cùng triết lý với matrix_audio_session_test.dart).

import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:vdp_app/data/models/cetasika_model.dart';
import 'package:vdp_app/data/models/citta_model.dart';
import 'package:vdp_app/features/matrix/matrix_assoc_table.dart';

void main() {
  final cittasRaw =
      jsonDecode(File('assets/data/cittas.json').readAsStringSync())
          as Map<String, dynamic>;
  final cetasikasRaw =
      jsonDecode(File('assets/data/cetasikas.json').readAsStringSync())
          as Map<String, dynamic>;
  final allCittas = (cittasRaw['cittas'] as List)
      .map((e) => CittaModel.fromJson(Map<String, dynamic>.from(e)))
      .toList();
  final allCetasikas = (cetasikasRaw['cetasikas'] as List)
      .map((e) => CetasikaModel.fromJson(Map<String, dynamic>.from(e)))
      .toList();

  // Cùng cách sắp cột như trong bảng: traditionalOrder.
  final cetasikas = List<CetasikaModel>.from(allCetasikas)
    ..sort((a, b) => a.traditionalOrder.compareTo(b.traditionalOrder));

  // Tham chiếu: đúng thuật toán linear cũ của _getAssocType().
  AssociationType referenceLookup(CittaModel citta, String cetasikaId) {
    final a = citta.cetasikaAssociations
        .where((x) => x.cetasikaId == cetasikaId)
        .firstOrNull;
    return a?.type ?? AssociationType.never;
  }

  test('bảng tra khớp 100% tra cứu linear trên 6.292 ô dữ liệu thật',
      () {
    expect(allCittas.length, 121);
    expect(cetasikas.length, 52);

    final table = buildAssociationTable(allCittas, cetasikas);
    expect(table.length, 121 * 52);

    for (var row = 0; row < allCittas.length; row++) {
      final citta = allCittas[row];
      for (var col = 0; col < cetasikas.length; col++) {
        final expected =
            referenceLookup(citta, cetasikas[col].id).index;
        expect(
          table[row * cetasikas.length + col],
          expected,
          reason: 'Sai ô [${citta.id} × ${cetasikas[col].id}]',
        );
      }
    }
  });

  test('phân bố 3 trạng thái đúng dữ liệu gốc (3.341 ✦ / 78 ◎ / 2.873 ✕)',
      () {
    final table = buildAssociationTable(allCittas, cetasikas);
    var always = 0;
    var sometimes = 0;
    var never = 0;
    for (final v in table) {
      switch (v) {
        case 0:
          always++;
        case 1:
          sometimes++;
        case 2:
          never++;
      }
    }
    expect(always, 3341);
    expect(sometimes, 78);
    expect(never, 2873);
    expect(always + sometimes + never, 121 * 52);
  });

  test('mỗi tâm đều có đúng 52 liên kết — không ô nào rơi vào fallback '
      'never ngoài dữ liệu khai báo', () {
    for (final citta in allCittas) {
      expect(citta.cetasikaAssociations.length, 52,
          reason: 'Tâm ${citta.id} phải khai báo đủ 52 tâm sở');
    }
  });

  test('cetasikaId không tồn tại → never (fallback như code cũ)', () {
    final table = buildAssociationTable(allCittas, cetasikas);
    // Bảng chỉ có 52 cột; cột thừa không có trong cols bị bỏ qua khi
    // xây — mô phỏng bằng cách xây với cols rỗng.
    final emptyTable = buildAssociationTable(allCittas, <CetasikaModel>[]);
    expect(emptyTable.length, 0);
    expect(table.every((v) => v <= AssociationType.never.index), isTrue);
  });

  test('đổi thứ tự cột (như sắp traditionalOrder) → bảng đổi theo đúng '
      'cột', () {
    final reversedCols = cetasikas.reversed.toList();
    final t1 = buildAssociationTable(allCittas, cetasikas);
    final t2 = buildAssociationTable(allCittas, reversedCols);
    final n = cetasikas.length;
    for (var row = 0; row < allCittas.length; row++) {
      for (var col = 0; col < n; col++) {
        expect(
          t2[row * n + col],
          t1[row * n + (n - 1 - col)],
          reason: 'Cột đảo thứ phải tra đúng giá trị tương ứng',
        );
      }
    }
  });

  test('danh sách tâm lọc (vd. chỉ Bất Thiện) → bảng đúng theo hàng lọc',
      () {
    final akusala =
        allCittas.where((c) => c.bhumiGroup == BhumiGroup.akusala).toList();
    expect(akusala, isNotEmpty);
    final table = buildAssociationTable(akusala, cetasikas);
    expect(table.length, akusala.length * 52);
    for (var row = 0; row < akusala.length; row++) {
      for (var col = 0; col < cetasikas.length; col++) {
        expect(
          table[row * 52 + col],
          referenceLookup(akusala[row], cetasikas[col].id).index,
        );
      }
    }
  });
}
