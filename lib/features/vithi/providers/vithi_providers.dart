// lib/features/vithi/providers/vithi_providers.dart

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../data/models/citta_model.dart';
import '../../../data/models/vithi_model.dart';
import '../../../data/repositories/vdp_repository.dart';
import '../../../core/navigation/app_deep_link.dart';
import '../../../data/repositories/vithi_repository.dart';
import '../utils/vithi_cetasika_diff.dart';
import '../utils/vithi_javana_transition.dart';
import '../utils/vithi_moment.dart';

/// Hash route shared by the web preview, for example
/// `#/vithi?vithi=VT_Y_MON&moment=9`. Empty on native and ordinary test runs.
final requestedVithiDeepLinkProvider = StateProvider<AppDeepLink?>(
  (ref) => kIsWeb ? AppDeepLink.parse(Uri.base.fragment) : null,
);

/// ID of the cognitive process currently shown by the player.
///
/// Selection must use the model ID, rather than just [VithiDvara], because the
/// bundled data includes multiple five-door processes (for different object
/// strengths).
final selectedVithiIdProvider = StateProvider<String?>(
  (ref) => ref.read(requestedVithiDeepLinkProvider)?.vithiId,
);

/// Zero-based index in the expanded, visual sequence of moments.
final activeStepIndexProvider = StateProvider<int>((ref) {
  final moment = ref.read(requestedVithiDeepLinkProvider)?.moment;
  return moment == null ? 0 : moment - 1;
});

/// Exact citta chosen for a Javana moment. Beta links such as
/// `#/vithi?javana=009` are normalized to the shared data's `CI_009` ID. The
/// resolver still validates the selection against the current step.
final selectedJavanaCittaIdProvider = StateProvider<String?>(
  (ref) => ref.read(requestedVithiDeepLinkProvider)?.javanaId,
);

/// State exposed to the playback controls.
enum PlaybackState { idle, playing, paused }

final playbackStateProvider = StateProvider<PlaybackState>(
  (ref) => PlaybackState.idle,
);

/// All bundled cognitive-process models.
final allVithisProvider = FutureProvider<List<VithiModel>>((ref) async {
  final repo = ref.read(vithiRepositoryProvider);
  return repo.loadAll();
});

/// The process currently displayed by the player.
final currentVithiProvider = Provider<AsyncValue<VithiModel?>>((ref) {
  final allAsync = ref.watch(allVithisProvider);
  final selectedId = ref.watch(selectedVithiIdProvider);

  return allAsync.whenData((vithis) {
    if (vithis.isEmpty) return null;
    if (selectedId == null) return vithis.first;

    for (final vithi in vithis) {
      if (vithi.id == selectedId) return vithi;
    }
    return vithis.first;
  });
});

/// Expanded moments, including seven distinct Javana tiles where applicable.
final currentVithiMomentsProvider = Provider<List<VithiMoment>>((ref) {
  final current = ref.watch(currentVithiProvider);
  return current.whenOrNull(
        data: (vithi) =>
            vithi == null ? const <VithiMoment>[] : VithiMomentSequence.fromVithi(vithi),
      ) ??
      const <VithiMoment>[];
});

/// The expanded moment being studied, or null while data is loading / an index
/// is temporarily outside the current process after switching selections.
final activeVithiMomentProvider = Provider<VithiMoment?>((ref) {
  final moments = ref.watch(currentVithiMomentsProvider);
  final index = ref.watch(activeStepIndexProvider);
  if (index < 0 || index >= moments.length) return null;
  return moments[index];
});

/// Compatibility provider for consumers that only need the compact source
/// step. The player itself uses [activeVithiMomentProvider] to preserve the
/// occurrence number of repeated stages such as Javana 1–7.
final activeStepProvider = Provider<VithiStep?>((ref) {
  return ref.watch(activeVithiMomentProvider)?.step;
});

// ── Tâm sở theo sát-na ──────────────────────────────────────────────────────
//
// Toàn bộ phép tính tập tâm sở + diff nằm ở utils/vithi_cetasika_diff.dart
// (pure Dart, unit-test bằng dữ liệu cittas.json thật); providers ở đây chỉ
// nối dữ liệu repository với moment đang chọn.

/// Lookup nhanh CittaModel theo id — dữ liệu lấy từ tab Bảng Tương Ưng
/// (cittasProvider), không nhân bản dữ liệu.
final vithiCittaByIdProvider = Provider<Map<String, CittaModel>>((ref) {
  return {for (final citta in ref.watch(cittasProvider)) citta.id: citta};
});

/// Tập tâm sở (cố định / tùy chọn) của sát-na hiện hành.
final activeMomentCetasikaSetProvider = Provider<CetasikaSet>((ref) {
  final moment = ref.watch(activeVithiMomentProvider);
  if (moment == null) return CetasikaSet.empty;
  return cetasikaSetForMoment(
    moment,
    ref.watch(vithiCittaByIdProvider),
    selectedJavanaCittaId: ref.watch(selectedJavanaCittaIdProvider),
  );
});

/// Comparison card data for Voṭṭhapana/Xác Định → Javana #1, independent of
/// which moment the learner is currently inspecting.
final javanaTransitionProvider = Provider<VithiJavanaTransition?>((ref) {
  return javanaTransitionForMoments(
    ref.watch(currentVithiMomentsProvider),
    ref.watch(vithiCittaByIdProvider),
    selectedJavanaCittaId: ref.watch(selectedJavanaCittaIdProvider),
  );
});

/// So sánh +/- của sát-na hiện hành với sát-na liền trước (null ở sát-na đầu).
final cetasikaDiffProvider = Provider<CetasikaMomentDiff>((ref) {
  final current = ref.watch(activeMomentCetasikaSetProvider);
  final moments = ref.watch(currentVithiMomentsProvider);
  if (moments.isEmpty) {
    return diffCetasikaSets(current: current, previous: null);
  }
  final index =
      safeStepIndex(ref.watch(activeStepIndexProvider), moments.length);
  if (index <= 0) {
    return diffCetasikaSets(current: current, previous: null);
  }
  final previous = cetasikaSetForMoment(
    moments[index - 1],
    ref.watch(vithiCittaByIdProvider),
    selectedJavanaCittaId: ref.watch(selectedJavanaCittaIdProvider),
  );
  return diffCetasikaSets(current: current, previous: previous);
});

/// Bật/tắt chế độ so sánh +/- với sát-na trước (mặc định tắt — giữ màn hình
/// ban đầu gọn).
final cetasikaCompareModeProvider = StateProvider<bool>((ref) => false);

/// Preference của thanh tâm sở. Khóa riêng để không trộn với các setting khác.
const kCetasikaStripExpandedPreferenceKey = 'vdp_cetasika_strip_expanded';

/// Mở rộng/thu gọn lưới 52 tâm sở.
///
/// Lần đầu chưa có preference thì MỞ để người dùng thấy tính năng. Sau đó mọi
/// lựa chọn của người dùng được lưu và khôi phục; đặc biệt, thu gọn không bị
/// buộc mở lại ở lần mở app kế tiếp.
class CetasikaStripExpandedNotifier extends StateNotifier<bool> {
  CetasikaStripExpandedNotifier() : super(true);

  bool _userChanged = false;

  /// Đọc preference đã lưu. Provider gọi một lần khi tạo notifier; test có thể
  /// gọi trực tiếp để chờ thao tác SharedPreferences hoàn tất.
  Future<void> load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      if (!_userChanged) {
        state = prefs.getBool(kCetasikaStripExpandedPreferenceKey) ?? true;
      }
    } catch (_) {
      // Không có bộ nhớ (ví dụ môi trường test thuần Dart): giữ mặc định MỞ.
    }
  }

  Future<void> setExpanded(bool value) async {
    _userChanged = true;
    state = value;
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(kCetasikaStripExpandedPreferenceKey, value);
    } catch (_) {
      // Lưu là best-effort; không làm tính năng xem tâm sở bị crash.
    }
  }
}

final cetasikaStripExpandedProvider =
    StateNotifierProvider<CetasikaStripExpandedNotifier, bool>((ref) {
  return CetasikaStripExpandedNotifier()..load();
});
