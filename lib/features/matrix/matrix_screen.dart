// lib/features/matrix/matrix_screen.dart

import 'dart:async';
import 'dart:typed_data';

import 'package:flutter/cupertino.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/localization/content_catalog.dart';
import '../../core/localization/localized_content.dart';
import '../../core/localization/locale_controller.dart';
import '../../core/theme/vdp_theme.dart';
import '../../l10n/l10n.dart';
import '../../data/models/cetasika_model.dart';
import '../../data/models/citta_model.dart';
import '../../data/repositories/vdp_repository.dart';
import '../../shared/providers/progress_provider.dart';
import '../../shared/widgets/adaptive_dialog.dart';
import '../../shared/widgets/association_cell.dart';
import '../../shared/widgets/cetasika_header.dart';
import '../../shared/widgets/citta_row_header.dart';
import '../../shared/widgets/matrix_corner_header.dart';
import '../audio/providers/audio_player_provider.dart';
import '../audio/widgets/audio_controls_common.dart';
import '../audio/widgets/playlist_sheet.dart';
import '../detail/cetasika_detail_sheet.dart';
import '../detail/citta_detail_sheet.dart';
import '../home/home_tab_index.dart';
import '../settings/settings_screen.dart';
import 'matrix_assoc_table.dart';
import 'matrix_audio_session.dart';
import 'matrix_listen_hint.dart';

final selectedCittaProvider = StateProvider<String?>((ref) => null);
final selectedCetasikaProvider = StateProvider<String?>((ref) => null);
final dimmedCetasikasProvider = Provider<Set<String>>((ref) {
  final selected = ref.watch(selectedCetasikaProvider);
  if (selected == null) return {};
  return ref.read(vdpRepositoryProvider.notifier).getDimmedCetasikas(selected);
});

enum SearchType { citta, cetasika }

final matrixSearchQueryProvider = StateProvider<String>((ref) => '');
final matrixSearchTypeProvider =
    StateProvider<SearchType>((ref) => SearchType.citta);

final searchMatchedCittaIndicesProvider = Provider<Set<int>>((ref) {
  final query = ref.watch(matrixSearchQueryProvider).toLowerCase();
  final searchType = ref.watch(matrixSearchTypeProvider);
  if (query.isEmpty || searchType != SearchType.citta) return {};

  final cittas = ref.watch(cittasProvider);
  final contentLocale = ref.watch(localeSettingsProvider).contentLocale;
  final catalog = ref.watch(contentCatalogProvider(contentLocale)).maybeWhen(
        data: (value) => value,
        orElse: () => ContentCatalog.vietnamese,
      );
  final matches = <int>{};
  for (int i = 0; i < cittas.length; i++) {
    final localizedName = catalog.text(
      'cittas',
      cittas[i].id,
      'name',
      cittas[i].nameVietnamese,
    );
    if (localizedName.toLowerCase().contains(query) ||
        cittas[i].namePali.toLowerCase().contains(query)) {
      matches.add(i);
    }
  }
  return matches;
});

final searchMatchedCetasikaIndicesProvider = Provider<Set<int>>((ref) {
  final query = ref.watch(matrixSearchQueryProvider).toLowerCase();
  final searchType = ref.watch(matrixSearchTypeProvider);
  if (query.isEmpty || searchType != SearchType.cetasika) return {};

  final cetasikas = ref.watch(cetasikasProvider);
  final contentLocale = ref.watch(localeSettingsProvider).contentLocale;
  final catalog = ref.watch(contentCatalogProvider(contentLocale)).maybeWhen(
        data: (value) => value,
        orElse: () => ContentCatalog.vietnamese,
      );
  final matches = <int>{};
  for (int i = 0; i < cetasikas.length; i++) {
    final localizedName = catalog.text(
      'cetasikas',
      cetasikas[i].id,
      'name',
      cetasikas[i].nameVietnamese,
    );
    if (localizedName.toLowerCase().contains(query) ||
        cetasikas[i].namePali.toLowerCase().contains(query)) {
      matches.add(i);
    }
  }
  return matches;
});

class MatrixScreen extends ConsumerStatefulWidget {
  const MatrixScreen({super.key});

  @override
  ConsumerState<MatrixScreen> createState() => _MatrixScreenState();
}

class _MatrixScreenState extends ConsumerState<MatrixScreen> {
  final ScrollController _horizontalController = ScrollController();

  final ScrollController _verticalController1 = ScrollController();
  final ScrollController _verticalController2 = ScrollController();

  /// Flag ngăn vòng lặp gọi đệ quy khi 2 controller đồng bộ nhau
  bool _isSyncingScroll = false;

  Timer? _searchDebounceTimer;
  BhumiGroup? _filterBhumi = BhumiGroup.akusala;
  // High contrast/dark mode is app-wide and owned by settingsProvider.
  // Matrix widgets derive it from the active theme instead of maintaining a
  // second, screen-local mode that can get out of sync with Settings.
  // B1: nhận diện HC bằng extension isHighContrast (nền scaffold ==
  // hcBackground) — KHÔNG còn đoán qua brightness, vì dark mode thường
  // giờ có brightness.dark nhưng KHÔNG phải HC.
  bool get _isHC => context.isHighContrast;
  bool _forceLandscape = false;
  bool _searchExpanded = false;
  final TextEditingController _searchController = TextEditingController();
  final FocusNode _searchFocusNode = FocusNode();

  // ════════════════════════════════════════════════════════════
  //  CACHE DỮ LIỆU + BẢNG TRA O(1)  (P0-①)
  //  Danh sách hiển thị và bảng tra quan hệ [tâm][tâm sở] chỉ xây lại
  //  khi dữ liệu nguồn hoặc bộ lọc Bhumi ĐỔI — không bao giờ chạy trong
  //  lúc cuộn hay mỗi lần build thông thường.
  // ════════════════════════════════════════════════════════════
  List<CittaModel>? _cittasCache;
  List<CittaModel>? _cittasCacheSource;
  BhumiGroup? _cittasCacheFilter;
  List<CetasikaModel>? _cetasikasCache;
  List<CetasikaModel>? _cetasikasCacheSource;
  Uint8List? _assocCache;
  List<CittaModel>? _assocCacheRows;
  List<CetasikaModel>? _assocCacheCols;

  /// Danh sách Tâm đang hiển thị (đã lọc Bhumi) — cached theo
  /// (nguồn, bộ lọc) để không cấp phát `.where().toList()` mỗi build.
  List<CittaModel> _visibleCittas(VdpDataState state) {
    final source = state.cittas;
    if (_cittasCache != null &&
        identical(_cittasCacheSource, source) &&
        _cittasCacheFilter == _filterBhumi) {
      return _cittasCache!;
    }
    final list = _filterBhumi != null
        ? source.where((c) => c.bhumiGroup == _filterBhumi).toList()
        : source;
    _cittasCache = list;
    _cittasCacheSource = source;
    _cittasCacheFilter = _filterBhumi;
    return list;
  }

  /// 52 Tâm Sở sắp theo traditionalOrder — cached theo nguồn
  /// (trước đây `List.from + sort` chạy MỖI build).
  List<CetasikaModel> _sortedCetasikas(VdpDataState state) {
    final source = state.cetasikas;
    if (_cetasikasCache != null && identical(_cetasikasCacheSource, source)) {
      return _cetasikasCache!;
    }
    final list = List<CetasikaModel>.from(source)
      ..sort((a, b) => a.traditionalOrder.compareTo(b.traditionalOrder));
    _cetasikasCache = list;
    _cetasikasCacheSource = source;
    return list;
  }

  /// Bảng tra quan hệ O(1): index phẳng `row * nCols + col` →
  /// `AssociationType.index` (0=always, 1=sometimes, 2=never; mặc định
  /// never). Thay cho `_getAssocType()` trước đây — từng ô từng build
  /// duyệt linear ~52 phần tử (≈164.000 so sánh chuỗi + 6.292 iterable
  /// tạm mỗi lần dựng bảng). Xây bằng [buildAssociationTable] (pure,
  /// có test riêng); cache theo danh sách row/col — chỉ xây lại khi
  /// danh sách hiển thị đổi.
  Uint8List _assocTable(List<CittaModel> rows, List<CetasikaModel> cols) {
    if (_assocCache != null &&
        identical(_assocCacheRows, rows) &&
        identical(_assocCacheCols, cols)) {
      return _assocCache!;
    }
    final table = buildAssociationTable(rows, cols);
    _assocCache = table;
    _assocCacheRows = rows;
    _assocCacheCols = cols;
    return table;
  }

  @override
  void initState() {
    super.initState();
    _verticalController1.addListener(_onLeftScroll);
    _verticalController2.addListener(_onRightScroll);
  }

  // ─── Đồng bộ: kéo cột trái → phải theo ───
  void _onLeftScroll() {
    if (_isSyncingScroll) return;
    if (!_verticalController2.hasClients) return;
    _isSyncingScroll = true;
    _verticalController2.jumpTo(
      _verticalController1.offset.clamp(
        0.0,
        _verticalController2.position.maxScrollExtent,
      ),
    );
    _isSyncingScroll = false;
  }

  // ─── Đồng bộ: kéo ma trận phải → cột trái theo ───
  void _onRightScroll() {
    if (_isSyncingScroll) return;
    if (!_verticalController1.hasClients) return;
    _isSyncingScroll = true;
    _verticalController1.jumpTo(
      _verticalController2.offset.clamp(
        0.0,
        _verticalController1.position.maxScrollExtent,
      ),
    );
    _isSyncingScroll = false;
  }

  /// P0-C: cuộn về đầu bảng — gọi khi người dùng nhấn lại ĐÚNG tab đang
  /// mở (quy ước go-to-top chuẩn của iOS/Android, thay cho mini-FAB trước
  /// đây từng chiếm góc phải-đáy và chồng lên thanh nghe nổi). Không cần
  /// animateTo controller2 vì listener _onLeftScroll tự đồng bộ.
  void _scrollMatrixToTop() {
    if (!mounted || !_verticalController1.hasClients) return;
    _verticalController1.animateTo(
      0,
      duration: const Duration(milliseconds: 500),
      curve: Curves.easeInOut,
    );
  }

  Future<void> _toggleOrientation() async {
    final goLandscape = !_forceLandscape;
    await SystemChrome.setPreferredOrientations(
      goLandscape
          ? [DeviceOrientation.landscapeLeft, DeviceOrientation.landscapeRight]
          : [DeviceOrientation.portraitUp],
    );
    await Future.delayed(const Duration(milliseconds: 400));
    if (mounted) {
      setState(() => _forceLandscape = goLandscape);
      if (goLandscape) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('📱 ${context.l10n.rotationHint}'),
            duration: const Duration(seconds: 3),
          ),
        );
      }
    }
  }

  @override
  void dispose() {
    SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
    _verticalController1.removeListener(_onLeftScroll);
    _verticalController2.removeListener(_onRightScroll);
    _horizontalController.dispose();
    _verticalController1.dispose();
    _verticalController2.dispose();
    _searchDebounceTimer?.cancel();
    _searchController.dispose();
    _searchFocusNode.dispose();
    super.dispose();
  }

  // ════════════════════════════════════════════════════════════
  //  LISTENING (VDP 0.10.2) — 121 Tâm & 52 Tâm Sở
  //  Dùng lại engine nghe chung của app (audioPlayerProvider): nhấn giữ
  //  hàng/cột để nghe từ mục đó, nút tai nghe ở góc bảng để nghe cả danh
  //  sách. Thanh nghe nổi toàn app điều khiển phiên như mọi tab khác.
  //
  //  VDP 0.10.3 (góp ý §1 + §2): cử chỉ nhấn giữ được GIỚI THIỆU một lần
  //  bằng tấm hướng dẫn ở đầu bảng; và ngay sau khi phát, một SnackBar cho
  //  người dùng đổi nhanh giữa "chỉ mục này" ↔ "tịnh tiến" mà không phải đi
  //  tìm — ngoài ra chip chế độ nghe nằm trong hàng lọc và cấp 2 của thanh
  //  nghe nổi toàn app.
  // ════════════════════════════════════════════════════════════

  /// Sau khi bắt đầu nghe từ một mục: đánh dấu cử chỉ đã được khám phá và
  /// mời đổi chế độ nghe ngay tại chỗ (1 mục ↔ tịnh tiến).
  void _afterListenStarted(String title) {
    ref.read(matrixListenHintSeenProvider.notifier).markSeen();
    final mode = ref.read(audioPlayerProvider).playMode;
    final isSingle = mode == AudioPlayMode.singleOnce ||
        mode == AudioPlayMode.singleLoop;
    final quickMode =
        isSingle ? AudioPlayMode.sequenceOnce : AudioPlayMode.singleOnce;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('🎧 $title'),
          duration: const Duration(seconds: 4),
          action: SnackBarAction(
            label: playModeLabel(context, quickMode),
            onPressed: () async {
              await ref.read(audioPlayerProvider.notifier).setPlayMode(quickMode);
              if (!mounted) return;
              var state = ref.read(audioPlayerProvider);
              // Đang dừng ở cuối mục (chế độ "chỉ mục này" vừa đọc xong):
              // đổi sang tịnh tiến là nghe tiếp luôn, không bắt bấm play lần nữa.
              if (!state.isPlaying && state.currentTrack != null) {
                await ref
                    .read(audioPlayerProvider.notifier)
                    .playFrom(state.currentTrack!.id);
                if (!mounted) return;
                state = ref.read(audioPlayerProvider);
              }
              if (!mounted) return;
              ScaffoldMessenger.of(context)
                ..hideCurrentSnackBar()
                ..showSnackBar(
                  SnackBar(
                    content: Text(
                      '${context.l10n.playModeTitle}: '
                      '${playModeLabel(context, state.playMode)}',
                    ),
                    duration: const Duration(seconds: 2),
                  ),
                );
            },
          ),
        ),
      );
  }

  /// Tấm chọn chế độ nghe — mở từ chip "chế độ" trong hàng lọc.
  Future<void> _showPlayModeSheet() {
    return showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (sheetCtx) => Container(
        decoration: BoxDecoration(
          color: Theme.of(sheetCtx).colorScheme.surface,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
        ),
        padding: const EdgeInsets.fromLTRB(20, 14, 20, 24),
        child: SafeArea(
          top: false,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 36,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Theme.of(sheetCtx).dividerColor,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 14),
              Text(
                sheetCtx.l10n.playModeTitle,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 12),
              PlayModeSelector(
                color: Theme.of(sheetCtx).colorScheme.primary,
              ),
              const SizedBox(height: 6),
            ],
          ),
        ),
      ),
    );
  }

  /// Phát từ một Tâm cụ thể (nhấn giữ hàng Tâm).
  Future<void> _listenFromCitta(CittaModel citta) async {
    // P0-C: rung chọn nhẹ khi cử chỉ nhấn giữ-để-nghe kích hoạt — tín hiệu
    // xúc giác tức thời cho cử chỉ vốn "vô hình" (HIG: feedback must be felt).
    // .ignore(): môi trường test thiếu plugin rung — không được để lỗi
    // async làm hỏng phiên nghe hay test.
    HapticFeedback.selectionClick().ignore();
    await MatrixAudioSession.prepare(context, ref,
        axis: MatrixAudioAxis.citta);
    if (!mounted) return;
    await ref
        .read(audioPlayerProvider.notifier)
        .playFrom(MatrixAudioSession.trackId(MatrixAudioAxis.citta, citta.id));
    if (!mounted) return;
    _afterListenStarted(citta.localizedName(context));
  }

  /// Phát từ một Tâm Sở cụ thể (nhấn giữ cột Tâm Sở).
  Future<void> _listenFromCetasika(CetasikaModel cetasika) async {
    // P0-C: rung chọn nhẹ khi cử chỉ nhấn giữ-để-nghe kích hoạt.
    HapticFeedback.selectionClick().ignore();
    await MatrixAudioSession.prepare(context, ref,
        axis: MatrixAudioAxis.cetasika);
    if (!mounted) return;
    await ref.read(audioPlayerProvider.notifier).playFrom(
        MatrixAudioSession.trackId(MatrixAudioAxis.cetasika, cetasika.id));
    if (!mounted) return;
    _afterListenStarted(cetasika.localizedName(context));
  }

  /// Nút tai nghe ở góc bảng: nghe cả danh sách của một trục; nếu phiên đó
  /// đang phát thì mở sheet danh sách phát để xem/tua.
  Future<void> _toggleAxisListening(MatrixAudioAxis axis) async {
    // P0-C: rung chọn nhẹ — cùng tín hiệu với nhấn giữ hàng/cột.
    HapticFeedback.selectionClick().ignore();
    final audio = ref.read(audioPlayerProvider);
    final sid = MatrixAudioSession.sessionId(axis);
    final isThisSession = audio.moduleId == sid && audio.hasSession;
    if (isThisSession && audio.isPlaying) {
      await PlaylistSheet.show(
        context,
        color: Theme.of(context).colorScheme.primary,
        moduleId: sid,
      );
      return;
    }
    await MatrixAudioSession.prepare(context, ref, axis: axis);
    if (!mounted) return;
    final canResume =
        ref.read(audioPlayerProvider).moduleId == sid &&
        ref.read(audioPlayerProvider).canResume;
    await ref
        .read(audioPlayerProvider.notifier)
        .playAll(resume: canResume);
  }

  void _closeSearch() {
    _searchFocusNode.unfocus();
    _searchController.clear();
    ref.read(matrixSearchQueryProvider.notifier).state = '';
    setState(() => _searchExpanded = false);
  }

  Widget _searchIconButton() {
    return IconButton(
      icon: const Icon(Icons.search),
      onPressed: () {
        setState(() => _searchExpanded = true);
        _searchFocusNode.requestFocus();
      },
      tooltip: context.l10n.searchCittaCetasika,
    );
  }

  // ════════════════════════════════════════════════════════════
  //  BUILD
  // ════════════════════════════════════════════════════════════

  @override
  Widget build(BuildContext context) {
    // P0-C: nhấn lại ĐÚNG tab đang mở → cuộn về đầu (quy ước go-to-top
    // chuẩn iOS/Android — thay cho mini-FAB cũ). ref.listen không gây
    // rebuild màn hình, chỉ chạy callback khi tick đổi.
    ref.listen<int>(homeTabReTapTickProvider, (prev, next) {
      if (prev != next) _scrollMatrixToTop();
    });

    final dataState = ref.watch(vdpRepositoryProvider);
    final isLandscape =
        MediaQuery.of(context).orientation == Orientation.landscape;

    if (!dataState.isReady) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    // P0-①: danh sách hiển thị + sắp thứ tự — cached, không phân bổ
    // lại mỗi build như trước.
    final cittas = _visibleCittas(dataState);
    final cetasikas = _sortedCetasikas(dataState);

    // VDP 0.10.2: thanh tìm kiếm sống trong AppBar (thay vì một hàng riêng
    // chiếm ~56px diện tích bảng) — tab này cần mọi pixel có được.
    final query = ref.watch(matrixSearchQueryProvider);
    final searchType = ref.watch(matrixSearchTypeProvider);
    // P0-④: KHÔNG watch audioPlayerProvider ở đây nữa — mọi phần phụ thuộc
    // trạng thái nghe (lọc/chế độ nghe, ô góc, icon đang phát ở header) đã
    // tách thành widget riêng tự watch. Thay đổi track đang đọc vì thế
    // KHÔNG còn build lại thân bảng 6.292 ô.

    return Scaffold(
      appBar: AppBar(
        title: _searchExpanded
            ? _buildAppBarSearchField()
            : Semantics(
                label: context.l10n.matrixSemantics(cittas.length),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      context.l10n.matrixTitle,
                      style: const TextStyle(fontSize: 18),
                    ),
                    // Khi còn bộ lọc tìm kiếm hoạt động, dòng phụ hiển thị
                    // truy vấn thay vì tagline — báo hiệu rõ bảng đang được
                    // lọc mà không tốn thêm không gian dọc.
                    Text(
                      query.isNotEmpty ? '"$query"' : context.l10n.appTagline,
                      style: TextStyle(
                        fontSize: 12,
                        // AppBar luôn nền tối ở cả 2 theme (nâu đậm / HC đen)
                        // — lấy màu chữ chuẩn của AppBar thay vì onPrimary
                        // (HC theme đặt onPrimary = đen, sẽ tàng hình).
                        color: query.isNotEmpty
                            ? (AppBarTheme.of(context).foregroundColor ??
                                Colors.white)
                            : Colors.white70,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
        actions: [
          if (_searchExpanded) ...[
            // Thu gọn mọi nút khác khi đang gõ — nhường chỗ cho ô tìm kiếm.
            Padding(
              padding: const EdgeInsetsDirectional.only(end: 8),
              child: SegmentedButton<SearchType>(
                showSelectedIcon: false,
                style: SegmentedButton.styleFrom(
                  visualDensity: VisualDensity.compact,
                  // AppBar nền tối ở cả 2 theme — chốt màu chữ trắng thay vì
                  // để M3 tự chọn theo colorScheme (HC sẽ ra chữ đen).
                  backgroundColor: Colors.white.withValues(alpha: 0.15),
                  foregroundColor: Colors.white70,
                  selectedForegroundColor: Colors.white,
                  selectedBackgroundColor: Colors.white.withValues(alpha: 0.28),
                ),
                segments: [
                  ButtonSegment(
                    value: SearchType.citta,
                    label: Text(
                      context.l10n.citta,
                      style: const TextStyle(fontSize: 12),
                    ),
                  ),
                  ButtonSegment(
                    value: SearchType.cetasika,
                    label: Text(
                      context.l10n.cetasika,
                      style: const TextStyle(fontSize: 12),
                    ),
                  ),
                ],
                selected: {searchType},
                onSelectionChanged: (selection) => ref
                    .read(matrixSearchTypeProvider.notifier)
                    .state = selection.first,
              ),
            ),
            IconButton(
              icon: const Icon(Icons.close),
              onPressed: _closeSearch,
              tooltip: context.l10n.close,
            ),
          ] else ...[
            // Chấm nhỏ báo hiệu bộ lọc tìm kiếm vẫn đang hoạt động.
            if (query.isNotEmpty)
              Badge(
                smallSize: 9,
                offset: const Offset(-3, 5),
                child: _searchIconButton(),
              )
            else
              _searchIconButton(),
            IconButton(
              icon: Icon(
                _forceLandscape
                    ? Icons.stay_current_portrait
                    : Icons.stay_current_landscape,
              ),
              onPressed: _toggleOrientation,
              tooltip: context.l10n.rotateScreen,
            ),
            IconButton(
              icon: Icon(
                _isHC ? Icons.contrast : Icons.contrast_outlined,
              ),
              onPressed: () {
                final settings = ref.read(settingsProvider);
                ref.read(settingsProvider.notifier).state = settings.copyWith(
                  highContrastMode: !settings.highContrastMode,
                );
              },
              tooltip: context.l10n.highContrast,
            ),
            IconButton(
              icon: const Icon(Icons.info_outline),
              onPressed: () => _showHelp(context),
              tooltip: context.l10n.help,
            ),
          ],
        ],
      ),
      body: Column(
        children: [
          // P0-④: hàng lọc là widget riêng tự watch audio — chip "chế độ
          // nghe" cập nhật độc lập, không kéo theo build lại bảng.
          _MatrixFilterBar(
            filter: _filterBhumi,
            onChanged: (bhumi) => setState(() => _filterBhumi = bhumi),
            onOpenPlayModes: _showPlayModeSheet,
          ),
          if (dataState.hasValidationWarnings &&
              !ref.read(progressProvider.notifier).warningDismissed)
            _buildWarningBanner(dataState),
          if (!isLandscape) _buildLegend(),
          // Góp ý 0.10.3 §1: cử chỉ nhấn giữ vô hình với người mới — tấm
          // hướng dẫn chỉ hiện đúng một lần cho mỗi cài đặt (xem
          // matrix_listen_hint.dart). Ở landscape thì gọn còn một hàng chữ
          // để không lấy đất của bảng. Widget gate tự watch provider nên
          // dismiss không cần build lại trang (P0-④).
          _ListenHintGate(
            compact: isLandscape,
            onOpenModes: _showPlayModeSheet,
          ),
          Expanded(
            child: _buildMatrix(context, cittas, cetasikas),
          ),
        ],
      ),
      // P0-C: ĐÃ BỎ mini-FAB "lên đầu trang" — nó giành góc phải-đáy với
      // thanh nghe nổi toàn app (hai lớp floating chồng nhau khi đang nghe
      // + đang cuộn). Thay bằng quy ước chuẩn: nhấn lại tab đang mở để
      // cuộn về đầu (ref.listen ở đầu build()).
    );
  }

  // ════════════════════════════════════════════════════════════
  //  SEARCH (trong AppBar — VDP 0.10.2)
  //  Trước đây thanh tìm kiếm chiếm nguyên một hàng của body (~56px ở
  //  portrait). Giờ nó nằm ngay trong tiêu đề AppBar: đóng gọn thành một
  //  icon kính lúp, mở ra thành ô nhập liệu thay thế tiêu đề — bảng
  //  Tương Ứng nhận lại toàn bộ không gian dọc đã mất.
  // ════════════════════════════════════════════════════════════

  Widget _buildAppBarSearchField() {
    final query = ref.watch(matrixSearchQueryProvider);
    // Chữ trắng cố định: trường nằm trên AppBar nền tối ở cả light lẫn HC.
    const fieldColor = Colors.white;
    return TextField(
      controller: _searchController,
      focusNode: _searchFocusNode,
      autofocus: true,
      textInputAction: TextInputAction.search,
      onSubmitted: (_) => _searchFocusNode.unfocus(),
      decoration: InputDecoration(
        hintText: context.l10n.searchCittaCetasika,
        hintStyle: const TextStyle(
          fontSize: 14,
          color: Colors.white70,
        ),
        isDense: true,
        prefixIcon: const Icon(Icons.search, size: 20),
        prefixIconConstraints: const BoxConstraints(
          minWidth: 36,
          minHeight: 36,
        ),
        suffixIcon: query.isNotEmpty
            ? IconButton(
                icon: const Icon(Icons.clear, size: 20),
                onPressed: () {
                  _searchController.clear();
                  ref.read(matrixSearchQueryProvider.notifier).state = '';
                },
                tooltip: context.l10n.clearSearch,
              )
            : null,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 12,
          vertical: 10,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(24),
          borderSide: BorderSide.none,
        ),
        filled: true,
        fillColor: Colors.white.withValues(alpha: 0.18),
      ),
      style: const TextStyle(fontSize: 14, color: fieldColor),
      onChanged: (val) {
        _searchDebounceTimer?.cancel();
        _searchDebounceTimer = Timer(const Duration(milliseconds: 300), () {
          ref.read(matrixSearchQueryProvider.notifier).state = val;
          final searchType = ref.read(matrixSearchTypeProvider);
          final matchedCittas = ref.read(searchMatchedCittaIndicesProvider);
          final matchedCetasikas =
              ref.read(searchMatchedCetasikaIndicesProvider);
          // Đúng kích thước ô theo hướng màn hình — trước đây hardcode
          // 44.0 nên landscape (ô 30px) cuộn nhầm vị trí.
          final cellSize = MediaQuery.of(context).orientation ==
                  Orientation.landscape
              ? 30.0
              : 44.0;
          if (searchType == SearchType.citta) {
            _scrollToFirstMatch(matchedCittas, _verticalController1, cellSize);
          } else {
            _scrollToFirstMatch(
                matchedCetasikas, _horizontalController, cellSize);
          }
        });
      },
    );
  }

  void _scrollToFirstMatch(
    Set<int> matchedIndices,
    ScrollController ctrl,
    double cellSize,
  ) {
    if (matchedIndices.isEmpty) return;
    if (!ctrl.hasClients) return;
    final firstIdx = matchedIndices.reduce((a, b) => a < b ? a : b);
    final offset = (firstIdx * cellSize).clamp(
      0.0,
      ctrl.position.maxScrollExtent,
    );
    ctrl.animateTo(
      offset,
      duration: const Duration(milliseconds: 400),
      curve: Curves.easeInOut,
    );
  }

  // ════════════════════════════════════════════════════════════
  //  LEGEND
  // ════════════════════════════════════════════════════════════

  Widget _buildLegend() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      color: Colors.transparent,
      child: Row(
        children: [
          Text(
            context.l10n.legend,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: _isHC ? HCColors.textPrimary : null,
            ),
          ),
          const SizedBox(width: 12),
          _legendItem(
            VdpSymbols.always,
            context.l10n.associationAlways,
            VdpColors.always,
          ),
          const SizedBox(width: 16),
          _legendItem(
            VdpSymbols.sometimes,
            context.l10n.associationSometimes,
            VdpColors.sometimes,
          ),
          const SizedBox(width: 16),
          _legendItem(
            VdpSymbols.never,
            context.l10n.associationNever,
            VdpColors.never,
          ),
        ],
      ),
    );
  }

  Widget _legendItem(String sym, String label, Color color) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(sym, style: TextStyle(color: color, fontSize: 16)),
        const SizedBox(width: 4),
        Text(
          label,
          style: TextStyle(
            fontSize: 13,
            color: _isHC ? HCColors.textSecondary : Colors.grey.shade700,
          ),
        ),
      ],
    );
  }

  // ════════════════════════════════════════════════════════════
  //  WARNING BANNER
  // ════════════════════════════════════════════════════════════

  Widget _buildWarningBanner(VdpDataState dataState) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      color: _isHC ? HCColors.background : Colors.orange.shade50,
      child: Row(
        children: [
          Icon(
            Icons.warning_amber,
            color: _isHC ? HCColors.textPrimary : Colors.orange.shade700,
            size: 18,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              context.l10n.dataWarningsCount(
                dataState.validationResult!.warnings.length,
              ),
              style: TextStyle(
                fontSize: 12,
                color: _isHC ? HCColors.textPrimary : Colors.orange.shade900,
              ),
            ),
          ),
          TextButton(
            onPressed: () => _showWarnings(dataState),
            child: Text(
              context.l10n.dataWarningTitle,
              style: const TextStyle(fontSize: 12),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.close, size: 16),
            onPressed: () {
              ref.read(progressProvider.notifier).dismissWarning();
              setState(() {});
            },
            tooltip: context.l10n.hide,
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
          ),
        ],
      ),
    );
  }

  // ════════════════════════════════════════════════════════════
  //  MATRIX — Trung tâm của tính năng M2-T7
  //
  //  P0 (chống giật lag cuộn bảng 6.292 ô):
  //   ① Thân bảng đọc bảng tra O(1) `_assocTable` thay vì duyệt linear
  //      trong `_getAssocType` cho từng ô từng build;
  //   ② Thân bảng là SliverGrid ảo hóa 2D — chỉ build/layout ô trong
  //      viewport + cacheExtent (~15% số ô) thay vì đủ 121 × 52;
  //   ③ Ô được làm nhẹ trong association_cell.dart;
  //   ④ Ô góc / hàng / cột / hàng lọc / thân bảng tách thành widget
  //      riêng, tự watch provider — đổi trạng thái nghe KHÔNG build lại
  //      thân bảng;
  //   ⑤ RepaintBoundary quanh từng vùng — cuộn một vùng không repaint
  //      vùng khác.
  // ════════════════════════════════════════════════════════════

  Widget _buildMatrix(
    BuildContext context,
    List<CittaModel> cittas,
    List<CetasikaModel> cetasikas,
  ) {
    final isLandscape =
        MediaQuery.of(context).orientation == Orientation.landscape;
    final double cellSize = isLandscape ? 30.0 : 44.0;
    final double headerWidth = isLandscape ? 130.0 : 200.0;
    final double cetasikaHeaderHeight = isLandscape ? 60.0 : 110.0;
    final double matrixWidth = cetasikas.length * cellSize;
    // P0-①: bảng tra O(1) — chỉ xây lại khi danh sách hiển thị đổi.
    final assocTable = _assocTable(cittas, cetasikas);
    final bool hc = _isHC;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: headerWidth,
          child: Column(
            children: [
              // Ô góc tự watch audio (P0-④) — cờ "đang phát" cập nhật
              // độc lập với thân bảng.
              _CornerHeader(
                width: headerWidth,
                height: cetasikaHeaderHeight,
                isHighContrast: hc,
                // VDP 0.10.2: tai nghe ở góc bảng — nghe cả danh sách
                // Tâm (góc dưới, trục dọc) / Tâm Sở (góc trên, trục ngang).
                onListenCetasikas: () =>
                    _toggleAxisListening(MatrixAudioAxis.cetasika),
                onListenCittas: () =>
                    _toggleAxisListening(MatrixAudioAxis.citta),
              ),

              // ── Danh sách Tâm (cuộn dọc — đã ảo hóa bằng builder) ──
              // RepaintBoundary (P0-⑤): cuộn thân bảng bên phải không
              // repaint cột Tâm bên trái.
              Expanded(
                child: RepaintBoundary(
                  child: ListView.builder(
                    controller: _verticalController1,
                    // physics mặc định — cho phép cuộn tự nhiên
                    itemCount: cittas.length,
                    itemBuilder: (_, i) {
                      final citta = cittas[i];
                      return _CittaRowTile(
                        citta: citta,
                        index: i,
                        width: headerWidth,
                        cellSize: cellSize,
                        useHighContrast: hc,
                        onOpenDetail: () => _showCittaDetail(context, citta),
                        // Nhấn giữ hàng Tâm → nghe từ Tâm này (VDP 0.10.2).
                        onListen: () => _listenFromCitta(citta),
                      );
                    },
                  ),
                ),
              ),
            ],
          ),
        ),
        Expanded(
          // RepaintBoundary (P0-⑤): cách ly vùng bảng phải với các lớp
          // repaint phía trên (lọc/chú giải/thanh nghe nổi…).
          child: RepaintBoundary(
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              controller: _horizontalController,
              child: SizedBox(
                width: matrixWidth,
                child: Column(
                  children: [
                    // RepaintBoundary (P0-⑤): cuộn DỌC không repaint
                    // hàng tiêu đề 52 Tâm Sở.
                    RepaintBoundary(
                      child: SizedBox(
                        height: cetasikaHeaderHeight,
                        child: Row(
                          children: cetasikas.asMap().entries.map((entry) {
                            final colIdx = entry.key;
                            final cs = entry.value;
                            return _CetasikaHeaderTile(
                              cetasika: cs,
                              index: colIdx,
                              cellSize: cellSize,
                              headerHeight: cetasikaHeaderHeight,
                              useHighContrast: hc,
                              onOpenDetail: () =>
                                  _showCetasikaDetail(context, cs),
                              // Nhấn giữ cột Tâm Sở → nghe từ Tâm Sở này.
                              onListen: () => _listenFromCetasika(cs),
                            );
                          }).toList(),
                        ),
                      ),
                    ),
                    // ── Thân ma trận: SliverGrid ảo hóa 2D (P0-②) ──
                    // Chỉ ~viewport + cacheExtent ô được build/layout;
                    // kéo ngang vẫn chạy qua cuộn ngang chung của ô phải.
                    Expanded(
                      child: _MatrixGridBody(
                        cittas: cittas,
                        cetasikas: cetasikas,
                        assocTable: assocTable,
                        controller: _verticalController2,
                        cellSize: cellSize,
                        useHighContrast: hc,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  void _showCittaDetail(BuildContext ctx, CittaModel citta) {
    showModalBottomSheet(
      context: ctx,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => CittaDetailSheet(citta: citta),
    );
  }

  void _showCetasikaDetail(BuildContext ctx, CetasikaModel cetasika) {
    showModalBottomSheet(
      context: ctx,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => CetasikaDetailSheet(cetasika: cetasika),
    );
  }

  void _showHelp(BuildContext ctx) {
    // A2 — hộp thoại thích ứng: CupertinoAlertDialog trên iOS/macOS.
    showAdaptiveAlertDialog<void>(
      context: ctx,
      title: ctx.l10n.matrixHelpTitle,
      content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                '📖 ${ctx.l10n.howToRead}',
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              Text(ctx.l10n.matrixHelpRead),
              const SizedBox(height: 12),
              Text(
                '✦ ${ctx.l10n.symbols}',
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              Text(ctx.l10n.matrixHelpSymbols),
              const SizedBox(height: 12),
              Text(
                '💡 ${ctx.l10n.tips}',
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              Text(ctx.l10n.matrixHelpTips),
              const SizedBox(height: 12),
              Text(
                '🔊 ${ctx.l10n.listenAll}',
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              Text(ctx.l10n.matrixListenHelpBody),
            ],
          ),
        ),
      actions: [
        AdaptiveDialogAction.run(
          ctx.l10n.playModeTitle,
          (dialogContext) {
            Navigator.pop(dialogContext);
            _showPlayModeSheet();
          },
          icon: const Icon(Icons.hearing_rounded, size: 18),
        ),
        AdaptiveDialogAction.pop(ctx.l10n.understood, null),
      ],
    );
  }

  void _showWarnings(VdpDataState dataState) {
    // A2 — hộp thoại thích ứng: CupertinoAlertDialog trên iOS/macOS.
    showAdaptiveAlertDialog<void>(
      context: context,
      title: context.l10n.dataWarningTitle,
      content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: dataState.validationResult!.warnings
                .map(
                  (w) => Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('⚠️ '),
                        Expanded(
                          child: Text(
                            '${context.l10n.dataWarningTitle} (${w.code})',
                            style: const TextStyle(fontSize: 13),
                          ),
                        ),
                      ],
                    ),
                  ),
                )
                .toList(),
          ),
        ),
      actions: [
        AdaptiveDialogAction.pop(context.l10n.close, null),
      ],
    );
  }
}

/// Tấm hướng dẫn "nhấn giữ để nghe" của tab Bảng Tương Ưng (góp ý 0.10.3 §1).
///
/// Cử chỉ nhấn giữ không thể tự lộ ra, nên lần đầu mở bảng app nói thẳng:
/// nhấn giữ hàng Tâm / cột Tâm Sở để nghe từ mục đó, và có thể chọn chế độ
/// nghe (1 mục / tịnh tiến / lặp) ngay trên thanh nghe nổi. Người dùng bấm
/// "Đã hiểu" hoặc tự nhấn giữ nghe lần đầu là tấm này biến mất vĩnh viễn.
class _MatrixListenHintCard extends StatelessWidget {
  const _MatrixListenHintCard({
    required this.onDismiss,
    required this.onOpenModes,
    this.compact = false,
  });

  final VoidCallback onDismiss;
  final VoidCallback onOpenModes;

  /// Landscape: một hàng chữ gọn thay vì thẻ 3 dòng, nhường đất cho bảng.
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = theme.colorScheme.primary;
    final body = Text(
      context.l10n.matrixListenHelpBody,
      style: TextStyle(
        // P0-C: sàn cỡ chữ — 12.5 (compact/landscape) / 13 (chính).
        fontSize: compact ? 12.5 : 13,
        height: 1.3,
        color: theme.textTheme.bodyMedium?.color,
      ),
    );

    return Semantics(
      container: true,
      label: '${context.l10n.matrixListenFromHint}. '
          '${context.l10n.matrixListenHelpBody}',
      child: Container(
        margin: EdgeInsets.fromLTRB(12, compact ? 2 : 4, 12, compact ? 4 : 8),
        padding: EdgeInsets.fromLTRB(12, compact ? 6 : 10, 6, compact ? 6 : 10),
        decoration: BoxDecoration(
          color: color.withOpacity(0.08),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: color.withOpacity(0.35)),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: EdgeInsets.only(top: compact ? 0 : 2),
              child: Icon(
                Icons.touch_app_rounded,
                size: compact ? 16 : 20,
                color: color,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: compact
                  ? body
                  : Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          context.l10n.matrixListenFromHint,
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w800,
                            color: color,
                          ),
                        ),
                        const SizedBox(height: 4),
                        body,
                        const SizedBox(height: 6),
                        // Mở tấm chọn chế độ nghe ngay từ hướng dẫn — người
                        // mới biết ngay "à, còn chọn được 1 mục hay tịnh tiến".
                        Wrap(
                          spacing: 8,
                          runSpacing: 4,
                          children: [
                            ActionChip(
                              avatar: Icon(
                                Icons.hearing_rounded,
                                size: 16,
                                color: color,
                              ),
                              label: Text(
                                context.l10n.playModeTitle,
                                style: const TextStyle(fontSize: 12),
                              ),
                              onPressed: onOpenModes,
                            ),
                          ],
                        ),
                      ],
                    ),
            ),
            Semantics(
              button: true,
              label: context.l10n.understood,
              child: TextButton(
                onPressed: onDismiss,
                child: Text(
                  context.l10n.understood,
                  style: const TextStyle(fontSize: 12),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ══════════════════════════════════════════════════════════════
//  WIDGETS TÁCH RIÊNG (P0-④ cô lập rebuild + P0-② ảo hóa)
//
//  Trước đây MỌI thứ (hàng lọc, ô góc, 121 hàng tiêu đề, 52 cột
//  tiêu đề, 6.292 ô) nằm trong cùng một build() của _MatrixScreenState
//  và build() có ref.watch(audioPlayerProvider) — mỗi sự kiện âm thanh
//  (đổi track, đổi từ đang đọc…) build lại toàn bảng. Giờ mỗi vùng
//  tự watch đúng provider nó cần:
//    • _MatrixFilterBar  → audio (chip chế độ nghe)
//    • _CornerHeader     → audio (cờ trục đang phát)
//    • _CittaRowTile     → audio + chọn + tìm kiếm
//    • _CetasikaHeaderTile → audio + chọn + dim + tìm kiếm
//    • _MatrixGridBody   → chọn + dim + tìm kiếm (KHÔNG audio — ô lưới
//                          không có trạng thái "đang phát")
//    • _ListenHintGate   → matrixListenHintSeenProvider
// ══════════════════════════════════════════════════════════════

/// Hàng lọc Bhumi + chip "chế độ nghe" (tách từ _buildBhumiFilter cũ).
class _MatrixFilterBar extends ConsumerWidget {
  const _MatrixFilterBar({
    required this.filter,
    required this.onChanged,
    required this.onOpenPlayModes,
  });

  final BhumiGroup? filter;
  final ValueChanged<BhumiGroup?> onChanged;
  final VoidCallback onOpenPlayModes;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final audio = ref.watch(audioPlayerProvider);
    final isMatrixSession = audio.hasSession &&
        (audio.sourceKind == AudioSourceKind.matrixCitta ||
            audio.sourceKind == AudioSourceKind.matrixCetasika);
    // B1: nhận diện HC đúng bản chất (không phải brightness).
    final isHC = context.isHighContrast;

    Widget chip(BhumiGroup? bhumi, String label, String symbol) {
      final sel = filter == bhumi;
      final c = bhumi == null ? VdpColors.primary : bhumi.name.bhumiColor;
      return Padding(
        padding: const EdgeInsetsDirectional.only(end: 8),
        child: FilterChip(
          label: Text(
            '$symbol $label',
            style: TextStyle(
              color: isHC ? HCColors.textPrimary : null,
            ),
          ),
          selected: sel,
          onSelected: (_) => onChanged(bhumi),
          backgroundColor: isHC ? HCColors.surface : null,
          selectedColor: c.withValues(alpha: 0.3),
          checkmarkColor: c,
          side: BorderSide(
            color: sel
                ? c
                : (isHC ? HCColors.textMuted : Colors.grey.shade300),
          ),
        ),
      );
    }

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      child: Row(
        children: [
          // Góp ý 0.10.3 §2: khi đang có phiên nghe Bảng Tương Ưng, hàng lọc
          // mở đầu bằng chip CHẾ ĐỘ NGHE — bấm là đổi giữa "chỉ 1 mục",
          // "lặp mục này", "tịnh tiến", "tịnh tiến · lặp".
          if (isMatrixSession)
            Padding(
              padding: const EdgeInsetsDirectional.only(end: 8),
              child: ActionChip(
                avatar: Icon(
                  playModeIcon(audio.playMode),
                  size: 16,
                  color: Theme.of(context).colorScheme.primary,
                ),
                label: Text(
                  playModeLabel(context, audio.playMode),
                  style: const TextStyle(fontSize: 12),
                ),
                onPressed: onOpenPlayModes,
              ),
            ),
          chip(null, context.l10n.allFilters, '🌐'),
          chip(
            BhumiGroup.akusala,
            context.l10n.unwholesome,
            VdpSymbols.akusala,
          ),
          chip(BhumiGroup.ahetuka, context.l10n.rootless, '⬜'),
          chip(
            BhumiGroup.sobhanaKamavacara,
            context.l10n.senseSphereBeautiful,
            VdpSymbols.sobhanaKama,
          ),
          chip(
            BhumiGroup.rupavacara,
            context.l10n.formSphere,
            VdpSymbols.rupavacara,
          ),
          chip(
            BhumiGroup.arupavacara,
            context.l10n.formlessSphere,
            VdpSymbols.arupavacara,
          ),
          chip(
            BhumiGroup.lokuttara,
            context.l10n.supramundane,
            VdpSymbols.lokuttara,
          ),
        ],
      ),
    );
  }
}

/// Cổng tấm hướng dẫn "nhấn giữ để nghe" — tự watch provider nên dismiss
/// chỉ build lại tấm này, không build lại trang (P0-④).
class _ListenHintGate extends ConsumerWidget {
  const _ListenHintGate({
    required this.compact,
    required this.onOpenModes,
  });

  final bool compact;
  final VoidCallback onOpenModes;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final seen = ref.watch(matrixListenHintSeenProvider);
    // Đúng hành vi cũ: chỉ hiện khi provider chắc chắn là false.
    if (seen != false) return const SizedBox.shrink();
    return _MatrixListenHintCard(
      compact: compact,
      onDismiss: () =>
          ref.read(matrixListenHintSeenProvider.notifier).markSeen(),
      onOpenModes: onOpenModes,
    );
  }
}

/// Ô góc bảng — tự watch audio để 2 cờ "trục đang phát" cập nhật độc
/// lập với thân bảng (P0-④).
class _CornerHeader extends ConsumerWidget {
  const _CornerHeader({
    required this.width,
    required this.height,
    required this.isHighContrast,
    required this.onListenCetasikas,
    required this.onListenCittas,
  });

  final double width;
  final double height;
  final bool isHighContrast;
  final VoidCallback onListenCetasikas;
  final VoidCallback onListenCittas;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final audio = ref.watch(audioPlayerProvider);
    final src = audio.sourceKind;
    final axisPlaying = audio.isPlaying &&
        (src == AudioSourceKind.matrixCitta ||
            src == AudioSourceKind.matrixCetasika);
    return MatrixCornerHeader(
      width: width,
      height: height,
      isHighContrast: isHighContrast,
      onListenCetasikas: onListenCetasikas,
      onListenCittas: onListenCittas,
      isCetasikaAxisPlaying:
          axisPlaying && src == AudioSourceKind.matrixCetasika,
      isCittaAxisPlaying: axisPlaying && src == AudioSourceKind.matrixCitta,
    );
  }
}

/// Một hàng tiêu đề Tâm bên trái (logic y hệt itemBuilder cũ, nay là
/// widget tự watch — ListView.builder chỉ build ~15 hàng đang thấy).
// ── A1 — menu ngữ cảnh khi nhấn giữ hàng/cột ─────────────────────────
// Trước đây long-press nghe "âm thầm" hoàn toàn (chỉ có tấm hướng dẫn
// một lần). Nay gesture mở ra một menu THẤY ĐƯỢC với hành động chính
// "Nghe từ đây" (chuỗi l10n có sẵn listenFromHere — không thêm key).
// Dùng showMenu cho MỌI nền tảng: tin cậy được, không chiếm gesture của
// onTap chọn/chi tiết (CupertinoContextMenu tự gắn recognizer vào child
// — rủi ro nuốt tap khi chưa test được trên máy thật).
Future<void> _showListenMenu(BuildContext context, VoidCallback onListen) async {
  HapticFeedback.selectionClick().ignore();
  final box = context.findRenderObject() as RenderBox;
  final offset = box.localToGlobal(Offset.zero);
  final selected = await showMenu<String>(
    context: context,
    // Góc trên-trái của item — showMenu tự kẹp trong màn hình.
    position: RelativeRect.fromLTRB(
      offset.dx,
      offset.dy,
      MediaQuery.sizeOf(context).width - offset.dx - box.size.width,
      MediaQuery.sizeOf(context).height - offset.dy - box.size.height,
    ),
    items: [
      PopupMenuItem<String>(
        value: 'listen',
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.headphones_rounded, size: 20),
            const SizedBox(width: 8),
            Text(context.l10n.listenFromHere),
          ],
        ),
      ),
    ],
  );
  if (selected == 'listen') onListen();
}

/// A1 — nền tảng dùng CupertinoContextMenu cho nhấn giữ hàng/cột.
bool get _isCupertinoMenuPlatform =>
    defaultTargetPlatform == TargetPlatform.iOS ||
    defaultTargetPlatform == TargetPlatform.macOS;

/// A1 — bọc tile bằng CupertinoContextMenu trên iOS/macOS (menu sheet
/// native, haptic có sẵn); các nền tảng khác giữ showMenu trong InkWell.
/// CupertinoContextMenuAction KHÔNG tự đóng menu → tự pop rồi mới nghe.
Widget _wrapListenContextMenu(BuildContext context, Widget child, VoidCallback onListen) {
  if (!_isCupertinoMenuPlatform) return child;
  return CupertinoContextMenu(
    actions: [
      CupertinoContextMenuAction(
        onPressed: () {
          Navigator.pop(context);
          onListen();
        },
        // iOS không có leadingIcon trong CupertinoContextMenuAction (stable
        // hiện tại) → đặt icon ngay trong child.
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.headphones_rounded, size: 20),
            const SizedBox(width: 8),
            Text(context.l10n.listenFromHere),
          ],
        ),
      ),
    ],
    child: child,
  );
}

class _CittaRowTile extends ConsumerWidget {
  const _CittaRowTile({
    required this.citta,
    required this.index,
    required this.width,
    required this.cellSize,
    required this.useHighContrast,
    required this.onOpenDetail,
    required this.onListen,
  });

  final CittaModel citta;

  /// Chỉ mục 0-based trong danh sách hiển thị (displayIndex = index + 1).
  final int index;
  final double width;
  final double cellSize;
  final bool useHighContrast;
  final VoidCallback onOpenDetail;
  final VoidCallback onListen;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isSel = ref.watch(selectedCittaProvider) == citta.id;
    final searchType = ref.watch(matrixSearchTypeProvider);
    final matched = ref.watch(searchMatchedCittaIndicesProvider);
    final isMatch = matched.contains(index);
    final isDimmed = searchType == SearchType.citta &&
        matched.isNotEmpty &&
        !isMatch;
    final audio = ref.watch(audioPlayerProvider);
    final isListening = audio.sourceKind == AudioSourceKind.matrixCitta &&
        audio.currentSectionId ==
            MatrixAudioSession.trackId(MatrixAudioAxis.citta, citta.id);

    Widget child = GestureDetector(
      onTap: () {
        ref.read(selectedCittaProvider.notifier).state = isSel ? null : citta.id;
        if (!isSel) onOpenDetail();
      },
      // A1: nhấn giữ → menu ngữ cảnh "Nghe từ đây" (thay cho nghe âm thầm).
      // iOS/macOS: CupertinoContextMenu bọc ngoài (xem _wrapListenContextMenu).
      onLongPress: _isCupertinoMenuPlatform
          ? null
          : () => _showListenMenu(context, onListen),
      child: CittaRowHeader(
        citta: citta,
        isSelected: isSel,
        width: width,
        height: cellSize,
        displayIndex: index + 1,
        useHighContrast: useHighContrast,
        isListening: isListening,
      ),
    );

    if (isMatch) {
      child = Container(
        decoration: const BoxDecoration(
          border: Border(
            left: BorderSide(
              color: Color(0xFFFFD700),
              width: 3,
            ),
          ),
        ),
        child: child,
      );
    }

    if (isDimmed) child = Opacity(opacity: 0.35, child: child);
    return _wrapListenContextMenu(context, child, onListen);
  }
}

/// Một cột tiêu đề Tâm Sở (logic y hệt map() cũ, nay là widget tự
/// watch — Row chỉ dựng 52 cột và chỉ build lại cột khi cần).
class _CetasikaHeaderTile extends ConsumerWidget {
  const _CetasikaHeaderTile({
    required this.cetasika,
    required this.index,
    required this.cellSize,
    required this.headerHeight,
    required this.useHighContrast,
    required this.onOpenDetail,
    required this.onListen,
  });

  final CetasikaModel cetasika;

  /// Chỉ mục 0-based (displayIndex = index + 1).
  final int index;
  final double cellSize;
  final double headerHeight;
  final bool useHighContrast;
  final VoidCallback onOpenDetail;
  final VoidCallback onListen;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isSel = ref.watch(selectedCetasikaProvider) == cetasika.id;
    final dimmed = ref.watch(dimmedCetasikasProvider);
    final searchType = ref.watch(matrixSearchTypeProvider);
    final matched = ref.watch(searchMatchedCetasikaIndicesProvider);
    final isMatch = matched.contains(index);
    final isSearchDim = searchType == SearchType.cetasika &&
        matched.isNotEmpty &&
        !isMatch;
    final isDim = dimmed.contains(cetasika.id);
    final audio = ref.watch(audioPlayerProvider);
    final isListening = audio.sourceKind == AudioSourceKind.matrixCetasika &&
        audio.currentSectionId ==
            MatrixAudioSession.trackId(MatrixAudioAxis.cetasika, cetasika.id);

    Widget child = GestureDetector(
      onTap: () {
        ref.read(selectedCetasikaProvider.notifier).state =
            isSel ? null : cetasika.id;
        if (!isSel) onOpenDetail();
      },
      // A1: nhấn giữ → menu ngữ cảnh "Nghe từ đây" (thay cho nghe âm thầm).
      // iOS/macOS: CupertinoContextMenu bọc ngoài (xem _wrapListenContextMenu).
      onLongPress: _isCupertinoMenuPlatform
          ? null
          : () => _showListenMenu(context, onListen),
      child: CetasikaHeader(
        cetasika: cetasika,
        isSelected: isSel,
        isDimmed: isDim || isSearchDim,
        width: cellSize,
        height: headerHeight,
        displayIndex: index + 1,
        useHighContrast: useHighContrast,
        isListening: isListening,
      ),
    );

    if (isMatch) {
      child = Container(
        decoration: const BoxDecoration(
          border: Border(
            top: BorderSide(
              color: Color(0xFFFFD700),
              width: 3,
            ),
          ),
        ),
        child: child,
      );
    }

    if (isSearchDim) child = Opacity(opacity: 0.35, child: child);
    return _wrapListenContextMenu(context, child, onListen);
  }
}

/// THÂN BẢNG (P0-② ảo hóa 2D + P0-① đọc bảng tra O(1)):
///
/// Thay cho `SingleChildScrollView → Column → List.generate(121) →
/// Row → List.generate(52)` (đủ 6.292 AssociationCell được build + layout
/// MỖI pass layout — nút thắt chính), giờ là SliverGrid với
/// `crossAxisCount = 52`, `childAspectRatio = 1.0`:
///   • chỉ ~viewport + cacheExtent (~20 hàng) ô được dựng;
///   • mỗi ô là AssociationCell đã làm nhẹ;
///   • loại ô lấy từ `assocTable[row * 52 + col]` — O(1), 0 phân bổ;
///   • KỂT NỐI NGANG vẫn chạy qua SingleChildScrollView ngang của ô
///     phải như cũ (grid nằm trong SizedBox(width = 52 × cellSize));
///   • KHÔNG watch audio — đổi track đang nghe không build lại lưới.
class _MatrixGridBody extends ConsumerWidget {
  const _MatrixGridBody({
    required this.cittas,
    required this.cetasikas,
    required this.assocTable,
    required this.controller,
    required this.cellSize,
    required this.useHighContrast,
  });

  final List<CittaModel> cittas;
  final List<CetasikaModel> cetasikas;
  final Uint8List assocTable;
  final ScrollController controller;
  final double cellSize;
  final bool useHighContrast;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selectedCitta = ref.watch(selectedCittaProvider);
    final selectedCetasika = ref.watch(selectedCetasikaProvider);
    final dimmed = ref.watch(dimmedCetasikasProvider);
    final searchType = ref.watch(matrixSearchTypeProvider);
    final matchedCittas = ref.watch(searchMatchedCittaIndicesProvider);
    final matchedCetasikas = ref.watch(searchMatchedCetasikaIndicesProvider);

    final nCols = cetasikas.length;
    final nRows = cittas.length;

    // P0-C: ngữ nghĩa cho từng ô (VoiceOver/TalkBack) — nhờ lưới đã ảo hóa
    // nên chỉ ~viewport + cacheExtent ô được dựng; tên 121 + 52 và nhãn 3
    // trạng thái tra một lần mỗi build, KHÔNG l10n per-ô như trước (khi đó
    // 6.292 node mới là gánh nặng). Ô đang thấy đọc được thành một câu:
    // "Tâm X — Tâm Sở Y: trạng thái liên hệ".
    final cittaNames = [
      for (final c in cittas) c.localizedName(context),
    ];
    final cetasikaNames = [
      for (final c in cetasikas) c.localizedName(context),
    ];
    final typeNames = [
      context.l10n.associationAlways,
      context.l10n.associationSometimes,
      context.l10n.associationNever,
    ];

    return RepaintBoundary(
      child: CustomScrollView(
        controller: controller,
        slivers: [
          SliverGrid(
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              // 52 cột cố định — chiều ngang mỗi ô = (52 × cellSize) / 52
              // = cellSize, khớp tuyệt đối với hàng tiêu đề phía trên.
              crossAxisCount: nCols < 1 ? 1 : nCols,
              childAspectRatio: 1.0,
            ),
            delegate: SliverChildBuilderDelegate(
              (context, index) {
                final rowIdx = index ~/ nCols;
                final colIdx = index % nCols;
                final citta = cittas[rowIdx];
                final cs = cetasikas[colIdx];
                return AssociationCell(
                  // Bảng tra O(1) — trước đây là _getAssocType() duyệt
                  // linear 52 phần tử cho MỖI ô MỖI lần build.
                  type: AssociationType.values[assocTable[index]],
                  // P0-C: nhãn ngữ nghĩa một câu (đã precompute tên ở trên).
                  semanticsLabel:
                      '${cittaNames[rowIdx]} — ${cetasikaNames[colIdx]}: '
                      '${typeNames[assocTable[index]]}',
                  isCittaHighlighted: selectedCitta == citta.id,
                  isCetasikaHighlighted: selectedCetasika == cs.id,
                  isDimmed: dimmed.contains(cs.id) ||
                      (searchType == SearchType.cetasika &&
                          matchedCetasikas.isNotEmpty &&
                          !matchedCetasikas.contains(colIdx)) ||
                      (searchType == SearchType.citta &&
                          matchedCittas.isNotEmpty &&
                          !matchedCittas.contains(rowIdx)),
                  size: cellSize,
                  useHighContrast: useHighContrast,
                );
              },
              childCount: nRows * nCols,
            ),
          ),
        ],
      ),
    );
  }
}
