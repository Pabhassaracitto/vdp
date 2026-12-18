// lib/features/audio/widgets/global_audio_bubble.dart
//
// VDP | Audio V1.9.2 §1 — "pop âm thanh toàn app": trước bản này, điều khiển
// nghe (MiniPlayerBar) chỉ sống BÊN TRONG ModuleDetailScreen của đúng module
// đang nghe — rời màn hình đó (vào module khác, về Trang chủ, mở Cài đặt…)
// là mất hẳn mọi điều khiển dù audio vẫn chạy nền. Widget này được vẽ MỘT
// LẦN ở gốc cây widget (xem `main.dart`) nên luôn hiển thị bất kể người dùng
// đang ở màn hình nào, với 4 khả năng mà yêu cầu đã nêu:
//   • "Đến nơi đang phát": điều hướng về đúng module (tab Học) hoặc đúng
//     phần (Liên kết/Duyên hệ) của tab Nhân Duyên đang đọc.
//   • Tạm dừng / tiếp tục ngay tại chỗ (không cần mở lại màn hình).
//   • "Ẩn": thu nhỏ thành một nút tròn nhỏ — phiên vẫn chạy nền.
//   • "Đóng": tắt hẳn phiên nghe.
//
// Widget này nằm ngoài Navigator thật (bên trong `MaterialApp.builder`) nên
// điều hướng qua [rootNavigatorKey] thay vì `Navigator.of(context)` — xem ghi
// chú trong `core/navigation/app_navigator.dart`.
//
// VDP | Issue Web (desktop web): vì nằm NGOÀI Navigator, bubble KHÔNG được
// Scaffold của HomeScreen bảo vệ — đáy của nó trùm lên NavigationBar 5 tab
// (che vùng bấm), và subtree này không có Overlay ancestor nên bất kỳ
// Tooltip nào dưới nó cũng hỏng khi hover chuột (treo input đến khi reload
// trang — xem flutter/flutter#142465, #193566). Vì vậy:
//   1. Bubble nâng đáy lên `navBarHeight + kAudioBubbleBottomMargin` khi các
//      tab home đang hiển thị (homeTabsVisibleProvider), neo đáy như cũ trên
//      các route đẩy lên — xem `features/home/home_tab_index.dart`;
//   2. A3: TRẢ LẠI Tooltip cho chuột (desktop/web) — bubble TỰ có overlay
//      riêng (_BubbleOverlay) nên tooltip không còn treo input ngoài
//      Navigator; Semantics vẫn đầy đủ cho mobile/screen reader.
//
// VDP | Issue đa nền tảng (mobile/Android): provider ở trên được đồng bộ
// qua RouteAware + ghi TRÌ HOÃN ra microtask — trên desktop-web mọi thứ
// đúng, nhưng trên mobile có thể bị "kẹt false" (giá trị capture giữa pop
// animation, bàn phím/orientation đổi MediaQuery làm didChangeDependencies
// ghi đè, sự kiện route bị lỡ…) → thanh tụt xuống đáy và CHE NavigationBar
// 5 tab. Vì vậy bubble có THÊM lớp bảo vệ cấp navigator: nếu root
// navigator chỉ còn ĐÚNG MỘT route hiện diện thì route đáy (HomeScreen)
// chắc chắn đang ở trên cùng — truy cập trực tiếp
// `rootNavigatorKey.currentState.canPop()`, luôn đúng TỨC THỜI, không phụ
// thuộc bất kỳ sự kiện/microtask nào. Khi có route đẩy lên thì fallback
// về provider như cũ (route đẩy có thể không có NavigationBar).

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/navigation/app_navigator.dart';
import '../../../core/localization/content_catalog.dart';
import '../../../core/localization/localized_content.dart';
import '../../../data/models/study_module.dart';
import '../../../data/repositories/vdp_repository.dart';
import '../../../l10n/l10n.dart';
import '../../home/home_tab_index.dart';
import '../../paticca/presentation/providers/paticca_providers.dart';
import '../../paticca/presentation/screens/paticca_screen.dart';
import '../../study/module_detail_screen.dart';
import '../data/study_module_playlist_builder.dart';
import '../providers/audio_player_provider.dart';
import 'audio_controls_common.dart';

/// Khoảng hở tối thiểu giữa đáy thanh nghe nổi và đáy màn hình (px) — hành vi
/// gốc trên mọi màn hình không có thanh tab ("nổi trên inset hệ thống").
const double kAudioBubbleBottomMargin = 10;

/// Key của dạng thanh đầy đủ — dùng bởi test/global_audio_bubble_web_test.dart
/// để kiểm tra hình học (đáy bubble không đè NavigationBar).
const Key kGlobalAudioBubbleBarKey = Key('globalAudioBubbleBar');

/// Key của nút tròn khôi phục (dạng đã Ẩn) — cùng mục đích.
const Key kGlobalAudioBubbleRestoreKey = Key('globalAudioBubbleRestore');

class GlobalAudioBubble extends ConsumerStatefulWidget {
  const GlobalAudioBubble({super.key});

  @override
  ConsumerState<GlobalAudioBubble> createState() => _GlobalAudioBubbleState();
}

class _GlobalAudioBubbleState extends ConsumerState<GlobalAudioBubble> {
  /// Cấp 2 của thanh nghe (VDP 0.10.3): mở ra để chọn chế độ nghe (1 mục /
  /// tịnh tiến / lặp) + tốc độ + tua mục NGAY TẠI CHỖ, không cần mở sheet.
  /// Mặc định gọn — thanh 1 hàng như trước, chỉ cao lên khi người dùng mở.
  bool _expanded = false;

  /// Điều hướng về đúng nơi đang phát — dùng `rootNavigatorKey` vì widget
  /// này không có Navigator tổ tiên (xem ghi chú đầu file).
  void _goToSource(WidgetRef ref, AudioPlayerState state) {
    final navigator = rootNavigatorKey.currentState;
    if (navigator == null) return;
    switch (state.sourceKind) {
      case AudioSourceKind.study:
        final id = state.moduleId;
        if (id == null) return;
        final modules = kStudyModules
            .map((m) => StudyModule.fromJson(Map<String, dynamic>.from(m)))
            .toList();
        StudyModule? module;
        for (final m in modules) {
          if (m.id == id) {
            module = m;
            break;
          }
        }
        if (module == null) return;
        navigator.push(
          MaterialPageRoute(builder: (_) => ModuleDetailScreen(moduleData: module!)),
        );
      case AudioSourceKind.paticcaList:
      case AudioSourceKind.paticcaPaccaya:
        ref.read(paticcaFlowchartStateProvider.notifier).switchTab(
              state.sourceKind == AudioSourceKind.paticcaPaccaya
                  ? PaticcaViewTab.paccaya
                  : PaticcaViewTab.list,
            );
        navigator.push(MaterialPageRoute(builder: (_) => const PaticcaScreen()));
      case AudioSourceKind.matrixCitta:
      case AudioSourceKind.matrixCetasika:
        // VDP 0.10.2: phiên nghe Bảng Tương Ưng — về tab đầu (Matrix) của
        // HomeScreen, pop mọi màn hình đang chồng lên về tận gốc.
        ref.read(homeTabIndexProvider.notifier).state = kHomeTabMatrix;
        navigator.popUntil((route) => route.isFirst);
    }
  }

  Future<void> _goToModule(
      BuildContext context, WidgetRef ref, String targetId) async {
    final modules = kStudyModules
        .map((m) => StudyModule.fromJson(Map<String, dynamic>.from(m)))
        .toList();
    StudyModule? target;
    for (final m in modules) {
      if (m.id == targetId) {
        target = m;
        break;
      }
    }
    if (target == null) return;
    final repoState = ref.read(vdpRepositoryProvider);
    if (repoState.status == DataLoadStatus.loading ||
        repoState.status == DataLoadStatus.initial) {
      return;
    }
    final tracks = buildStudyModuleTracks(
      context,
      module: target,
      dataState: repoState,
    );
    if (tracks.isEmpty) return;
    final localeTag = context.contentCatalog.locale;
    await ref.read(audioPlayerProvider.notifier).prepareModule(
          moduleId: target.id,
          moduleTitle: target.localizedTitle(context),
          contentLocaleTag: localeTag,
          tracks: tracks,
        );
    await ref.read(audioPlayerProvider.notifier).playAll(resume: false);
  }

  @override
  Widget build(BuildContext context) {
    // A3: mọi nội dung đi qua overlay riêng để Tooltip có chỗ vẽ.
    return _BubbleOverlay(child: _buildContent(context));
  }

  Widget _buildContent(BuildContext context) {
    final state = ref.watch(audioPlayerProvider);
    if (!state.hasSession) return const SizedBox.shrink();

    final notifier = ref.read(audioPlayerProvider.notifier);
    final theme = Theme.of(context);
    final color = theme.colorScheme.primary;

    // VDP | Issue Web (Cách A): khi route đáy (HomeScreen) đang ở trên cùng,
    // NavigationBar 5 tab đang nhận chạm — nâng bubble lên TRÊN toàn bộ chiều
    // cao của nó (+ margin như cũ) để không bao giờ đè vùng bấm của tab. Trên
    // các route đẩy lên (module detail…) không có thanh tab — neo đáy như cũ,
    // vẫn "nổi trên inset hệ thống" nhờ SafeArea. 80 là chiều cao mặc định
    // của NavigationBar (M3) khi theme không ghi đè.
    //
    // VDP | Issue đa nền tảng: NÂNG khi provider nói home đang hiển thị
    // HOẶC khi navigator chứng minh điều đó trực tiếp (chỉ còn 1 route =
    // home đang ở trên cùng). Lớp thứ hai tự chữa được trường hợp provider
    // kẹt false trên mobile — khi đó thanh vẫn nhường NavigationBar thay vì
    // che vùng bấm của các tab.
    // A2 — iOS/macOS: CupertinoTabBar cao 49pt (HIG) → neo đúng đáy thay
    // vì lệch ~31pt so với NavigationBar M3 (80pt).
    final navBarHeight = defaultTargetPlatform == TargetPlatform.iOS ||
            defaultTargetPlatform == TargetPlatform.macOS
        ? 49.0
        : theme.navigationBarTheme.height ?? 80.0;
    // watch UNCONDITIONAL trước — nếu để ref.watch nằm sau `||` thì short-
    // circuit sẽ bỏ qua nó khi homeRouteIsTop = true → mất subscription →
    // bubble không rebuild khi provider đổi (route đẩy lên bị trễ layout).
    final providerTabsVisible = ref.watch(homeTabsVisibleProvider);
    final nav = rootNavigatorKey.currentState;
    final homeRouteIsTop = nav != null && !nav.canPop();
    final tabsVisible = homeRouteIsTop || providerTabsVisible;
    final bottomGap =
        kAudioBubbleBottomMargin + (tabsVisible ? navBarHeight : 0.0);

    if (state.bubbleHidden) {
      return _RestoreHandle(
        color: color,
        isPlaying: state.isPlaying,
        bottomGap: bottomGap,
        onTap: notifier.showBubble,
      );
    }

    final track = state.currentTrack;
    final subtitle = track == null
        ? state.moduleTitle
        : '${state.moduleTitle} · ${state.currentTrackNumber}/${state.playlist.length}';
    final playMode = state.playMode;

    return SafeArea(
      child: Padding(
        padding: EdgeInsets.fromLTRB(12, 0, 12, bottomGap),
        // Key nằm trên Material (mép thị giác của thanh) chứ không phải
        // SafeArea/Padding bọc ngoài — render box của chúng gồm cả dải trống
        // bottomGap nên không dùng được để kiểm tra hình học trong test.
        child: Material(
          key: kGlobalAudioBubbleBarKey,
          elevation: 10,
          borderRadius: BorderRadius.circular(16),
          color: theme.colorScheme.surface,
          child: InkWell(
            borderRadius: BorderRadius.circular(16),
            onTap: () => _goToSource(ref, state),
            child: Semantics(
              button: true,
              label: context.l10n.audioFloatingGoTo,
              child: Container(
              padding: const EdgeInsets.fromLTRB(6, 6, 6, 6),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: color.withOpacity(0.35)),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // ── Cấp 1: thanh gọn (như trước 0.10.3) ────────────────
                  Row(
                children: [
                  Semantics(
                    button: true,
                    label: state.isPlaying ? context.l10n.pauseAudio : context.l10n.playAudio,
                    // A3: `tooltip:` TRỞ LẠI — gốc lỗi cũ (bubble ngoài
                    // Navigator) đã được _BubbleOverlay giải quyết.
                    child: IconButton.filled(
                      tooltip: state.isPlaying
                          ? context.l10n.pauseAudio
                          : context.l10n.playAudio,
                      // B2: rung khi play/pause; B1: fg = onPrimary — trên
                      // dark (primary nâu-sáng) màu trắng sẽ không đủ tương
                      // phản, HC (primary vàng) cũng vậy.
                      onPressed: () {
                        HapticFeedback.selectionClick().ignore();
                        notifier.togglePlayPause();
                      },
                      style: IconButton.styleFrom(
                        backgroundColor: color,
                        foregroundColor: theme.colorScheme.onPrimary,
                      ),
                      // P0-C: vùng bấm tối thiểu 44×44 (HIG) — mặc định
                      // IconButton chỉ ~40, visualDensity compact còn nhỏ hơn.
                      constraints:
                          const BoxConstraints(minWidth: 44, minHeight: 44),
                      icon: Icon(state.isPlaying ? Icons.pause_rounded : Icons.play_arrow_rounded),
                    ),
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Row(
                          children: [
                            Icon(Icons.headphones_rounded, size: 13, color: color),
                            const SizedBox(width: 4),
                            Expanded(
                              child: Text(
                                context.l10n.nowPlaying,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
                              ),
                            ),
                          ],
                        ),
                        Text(
                          track?.title ?? subtitle,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600),
                        ),
                      ],
                    ),
                  ),
                  // ── Nút mở cấp 2: chế độ nghe + tốc độ + tua mục ──────
                  // Một nút gọn để mở/đóng; nhãn Semantics nói rõ đang mở
                  // hay đang đóng (thanh không dùng Tooltip — xem ghi chú
                  // Issue Web ở đầu file).
                  Semantics(
                    button: true,
                    label: _expanded
                        ? context.l10n.audioBubbleCollapse
                        : context.l10n.audioBubbleExpand,
                    child: IconButton(
                      tooltip: _expanded
                          ? context.l10n.audioBubbleCollapse
                          : context.l10n.audioBubbleExpand,
                      onPressed: () {
                        // B2: rung khi mở/đóng cấp 2.
                        HapticFeedback.selectionClick().ignore();
                        setState(() => _expanded = !_expanded);
                      },
                      // P0-C: vùng bấm ≥44 (HIG).
                      constraints:
                          const BoxConstraints(minWidth: 44, minHeight: 44),
                      icon: Icon(
                        _expanded
                            ? Icons.expand_more_rounded
                            : Icons.expand_less_rounded,
                      ),
                    ),
                  ),
                  // A3: các nút ở 2 đầu thanh TRỞ LẠI Tooltip — bubble tự
                  // có overlay riêng (_BubbleOverlay), không còn treo input.
                  // Semantics giữ nguyên cho mobile.
                  Semantics(
                    button: true,
                    label: context.l10n.audioFloatingHide,
                    child: IconButton(
                      tooltip: context.l10n.audioFloatingHide,
                      onPressed: notifier.hideBubble,
                      // P0-C: vùng bấm ≥44 (HIG).
                      constraints:
                          const BoxConstraints(minWidth: 44, minHeight: 44),
                      icon: const Icon(Icons.keyboard_arrow_down_rounded),
                    ),
                  ),
                  Semantics(
                    button: true,
                    label: context.l10n.audioFloatingClose,
                    child: IconButton(
                      tooltip: context.l10n.audioFloatingClose,
                      onPressed: notifier.closeSession,
                      // P0-C: vùng bấm ≥44 (HIG).
                      constraints:
                          const BoxConstraints(minWidth: 44, minHeight: 44),
                      icon: const Icon(Icons.close_rounded),
                    ),
                  ),
                ],
                  ),

                  // ── Cấp 2 (mở rộng): điều khiển đầy đủ tại chỗ ─────────
                  // Góp ý 0.10.3: "có chỗ để người dùng chọn nghe 1 mục hay
                  // tịnh tiến, có lặp hay hết là dừng" — 4 chip chế độ nghe
                  // nằm ngay trên thanh, cộng tua mục + tốc độ. Thanh chỉ cao
                  // thêm khi người dùng mở, nên không chiếm màn hình.
                  AnimatedSize(
                    duration: const Duration(milliseconds: 180),
                    curve: Curves.easeOut,
                    alignment: Alignment.bottomCenter,
                    child: _expanded
                        ? _ExpandedControls(
                            color: color,
                            playMode: playMode,
                            speed: state.speed,
                            hasPreviousLesson: state.hasPreviousModule,
                            hasNextLesson: state.hasNextModule,
                            onPrevious: notifier.previous,
                            onNext: notifier.next,
                            onPreviousLesson: state.hasPreviousModule
                                ? () => _goToModule(context, ref, state.previousModuleId!)
                                : null,
                            onNextLesson: state.hasNextModule
                                ? () => _goToModule(context, ref, state.nextModuleId!)
                                : null,
                            onSpeed: notifier.setSpeed,
                          )
                        : const SizedBox.shrink(),
                  ),
                ],
              ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Cấp 2 của thanh nghe nổi (VDP 0.10.3) — tua mục + Bài trước/kế, chọn chế độ
/// nghe (4 lựa chọn), và tốc độ; mọi thứ áp dụng ngay cho phiên đang phát.
class _ExpandedControls extends StatelessWidget {
  const _ExpandedControls({
    required this.color,
    required this.playMode,
    required this.speed,
    required this.hasPreviousLesson,
    required this.hasNextLesson,
    required this.onPrevious,
    required this.onNext,
    this.onPreviousLesson,
    this.onNextLesson,
    required this.onSpeed,
  });

  final Color color;
  final AudioPlayMode playMode;
  final double speed;
  final bool hasPreviousLesson;
  final bool hasNextLesson;
  final VoidCallback onPrevious;
  final VoidCallback onNext;
  final VoidCallback? onPreviousLesson;
  final VoidCallback? onNextLesson;
  final ValueChanged<double> onSpeed;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Divider(height: 14, color: color.withOpacity(0.2)),
        Row(
          children: [
            // Bài trước (module) — chỉ cho phiên study, disable khi ở đầu lộ trình
            // A3: Tooltip trở lại — overlay riêng trong _BubbleOverlay.
            Semantics(
              button: true,
              enabled: hasPreviousLesson,
              label: 'Bài trước',
              child: IconButton(
                tooltip: 'Bài trước',
                onPressed: onPreviousLesson,
                iconSize: 20,
                // P0-C: vùng bấm ≥44 (HIG).
                constraints:
                    const BoxConstraints(minWidth: 44, minHeight: 44),
                visualDensity: VisualDensity.compact,
                icon: const Icon(Icons.first_page_rounded),
              ),
            ),
            Semantics(
              button: true,
              label: context.l10n.previousTrack,
              child: IconButton(
                tooltip: context.l10n.previousTrack,
                onPressed: onPrevious,
                iconSize: 22,
                // P0-C: vùng bấm ≥44 (HIG).
                constraints:
                    const BoxConstraints(minWidth: 44, minHeight: 44),
                visualDensity: VisualDensity.compact,
                icon: const Icon(Icons.skip_previous_rounded),
              ),
            ),
            Semantics(
              button: true,
              label: context.l10n.next,
              child: IconButton(
                tooltip: context.l10n.next,
                onPressed: onNext,
                iconSize: 22,
                // P0-C: vùng bấm ≥44 (HIG).
                constraints:
                    const BoxConstraints(minWidth: 44, minHeight: 44),
                visualDensity: VisualDensity.compact,
                icon: const Icon(Icons.skip_next_rounded),
              ),
            ),
            Semantics(
              button: true,
              enabled: hasNextLesson,
              label: 'Bài kế',
              child: IconButton(
                tooltip: 'Bài kế',
                onPressed: onNextLesson,
                iconSize: 20,
                // P0-C: vùng bấm ≥44 (HIG).
                constraints:
                    const BoxConstraints(minWidth: 44, minHeight: 44),
                visualDensity: VisualDensity.compact,
                icon: const Icon(Icons.last_page_rounded),
              ),
            ),
            const SizedBox(width: 4),
            Expanded(
              child: Align(
                alignment: AlignmentDirectional.centerStart,
                child: Wrap(
                  spacing: 6,
                  runSpacing: 4,
                  children: [
                    for (final preset in kSpeedPresets)
                      ChoiceChip(
                        showCheckmark: false,
                        // P0-C: padding thay visualDensity.compact — chip
                        // phải cao ≥40 chứ không được co lại còn ~28.
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 12),
                        label: Text(
                          formatSpeed(preset),
                          style: const TextStyle(fontSize: 13),
                        ),
                        selected: (speed - preset).abs() < 0.001,
                        selectedColor: color.withOpacity(0.2),
                        onSelected: (_) {
                          // B2: rung khi chọn tốc độ.
                          HapticFeedback.selectionClick().ignore();
                          onSpeed(preset);
                        },
                      ),
                  ],
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 2),
          child: Row(
            children: [
              Icon(playModeIcon(playMode), size: 15, color: color),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  '${context.l10n.playModeTitle}: '
                  '${playModeLabel(context, playMode)}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: theme.textTheme.bodySmall?.color,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 6),
        SizedBox(
          width: double.infinity,
          child: PlayModeSelector(color: color, dense: true, showHint: false),
        ),
        const SizedBox(height: 4),
      ],
    );
  }
}

/// Dạng thu nhỏ khi người dùng bấm "Ẩn" — một chấm tròn nhỏ ở góc, không che
/// nội dung, bấm để hiện lại thanh đầy đủ.
class _RestoreHandle extends StatelessWidget {
  const _RestoreHandle({
    required this.color,
    required this.isPlaying,
    required this.bottomGap,
    required this.onTap,
  });

  final Color color;
  final bool isPlaying;

  /// Khoảng hở dưới — khi các tab home đang hiển thị, giá trị này đã gồm cả
  /// chiều cao NavigationBar (VDP | Issue Web: handle cũng không được đè vùng
  /// bấm của các tab).
  final double bottomGap;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: AlignmentDirectional.bottomEnd,
      child: SafeArea(
        child: Padding(
          // +4 so với thanh đầy đủ: giữ đúng nhịp thụt của bản gốc (14 = 10+4).
          padding: EdgeInsets.fromLTRB(0, 0, 14, bottomGap + 4),
          // A3: Tooltip trở lại — _BubbleOverlay cho bubble overlay riêng.
          child: Tooltip(
            message: context.l10n.audioFloatingRestore,
            child: Semantics(
              button: true,
              label: context.l10n.audioFloatingRestore,
              child: Material(
                key: kGlobalAudioBubbleRestoreKey,
                color: color,
                shape: const CircleBorder(),
                elevation: 8,
                child: InkWell(
                  customBorder: const CircleBorder(),
                  onTap: onTap,
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Icon(
                      isPlaying ? Icons.graphic_eq_rounded : Icons.headphones_rounded,
                      // B1: fg theo onPrimary (trắng = primary nâu ở theme
                      // sáng; tương phản đủ ở dark/HC).
                      color: Theme.of(context).colorScheme.onPrimary,
                      size: 22,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ── A3 — overlay riêng cho Tooltip của bubble ─────────────────────────
// Bubble nằm NGOÀI subtree của Navigator nên Tooltip cũ không có overlay
// ancestor → hover chuột treo input (flutter/flutter#142465). Đây là
// Overlay CỦA BUBBLE: Tooltip tìm thấy nó qua Overlay.of(context) và
// vẽ entry tooltip vào đây (entry do Tooltip tự dọn khi unmount).
// Overlay trong suốt, nén theo constraint full-screen của Align → tooltip
// vẫn vào đúng vị trí; nội dung đi qua entry nên mọi rebuild của bubble
// đều được đẩy vào overlay bằng markNeedsBuild.
class _BubbleOverlay extends StatefulWidget {
  const _BubbleOverlay({required this.child});

  final Widget child;

  @override
  State<_BubbleOverlay> createState() => _BubbleOverlayState();
}

class _BubbleOverlayState extends State<_BubbleOverlay> {
  late final OverlayEntry _entry;
  Widget? _latest;

  @override
  void initState() {
    super.initState();
    _latest = widget.child;
    _entry = OverlayEntry(builder: (_) => _latest!);
  }

  @override
  void didUpdateWidget(covariant _BubbleOverlay oldWidget) {
    super.didUpdateWidget(oldWidget);
    _latest = widget.child;
    _entry.markNeedsBuild();
  }

  @override
  Widget build(BuildContext context) => Overlay(initialEntries: [_entry]);
}
