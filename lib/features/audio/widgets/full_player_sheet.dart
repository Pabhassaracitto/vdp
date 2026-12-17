// lib/features/audio/widgets/full_player_sheet.dart
//
// Bảng điều khiển đầy đủ (plan §5.3): transport ⏮/⏯/⏭, lặp xoay 3 chế độ,
// "Nghe lại ×N" cho học thuộc (H2), preset tốc độ (H3), vị trí mục/đoạn.

import 'package:flutter/material.dart' hide RepeatMode; // use audio RepeatMode
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/localization/content_catalog.dart';
import '../../../core/localization/localized_content.dart';
import '../../../data/models/study_module.dart';
import '../../../data/repositories/vdp_repository.dart';
import '../../../l10n/l10n.dart';
import '../data/study_module_playlist_builder.dart';
import '../providers/audio_player_provider.dart';
import 'audio_controls_common.dart';
import 'playlist_sheet.dart';

String _sleepTimerLabel(BuildContext context, DateTime? deadline) {
  if (deadline == null) return context.l10n.sleepTimer;
  final seconds = deadline.difference(DateTime.now()).inSeconds;
  final minutes = ((seconds.clamp(0, 86400) + 59) ~/ 60).clamp(1, 1440);
  return '${context.l10n.sleepTimer}: $minutes ${context.l10n.minutesShort}';
}

class FullPlayerSheet extends ConsumerWidget {
  const FullPlayerSheet({super.key, required this.color, required this.moduleId});

  final Color color;
  final String moduleId;

  static Future<void> show(
    BuildContext context, {
    required Color color,
    required String moduleId,
  }) {
    return showModalBottomSheet<void>(
      context: context,
      // B3: sheet được cao tới ~85% màn hình (thay vì bị chặn nửa màn)
      // và tự cuộn khi nội dung dài — nội dung cũ giờ vừa đủ, nhưng máy
      // nhỏ/font to (textScale) sẽ tràn nếu không có giới hạn này.
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => FullPlayerSheet(color: color, moduleId: moduleId),
    );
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
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(audioPlayerProvider);
    final notifier = ref.read(audioPlayerProvider.notifier);
    final theme = Theme.of(context);
    final track = state.currentTrack;
    final cueCount = track?.cues.length ?? 0;

    return Container(
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
      ),
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 28),
      // B3: chặn chiều cao ~85% màn hình + cuộn khi tràn (máy nhỏ,
      // textScale lớn) — trước đây Column.fixed có thể overflow.
      constraints: BoxConstraints(
        maxHeight: MediaQuery.sizeOf(context).height * 0.85,
      ),
      child: SingleChildScrollView(
        child: SafeArea(
          top: false,
          child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // ── Kéo thả + tiêu đề ─────────────────────────────────────────
            Container(
              width: 36,
              height: 4,
              decoration: BoxDecoration(
                color: theme.dividerColor,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 14),
            Text(
              state.moduleTitle,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: theme.textTheme.bodySmall?.color,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              track?.title ?? '',
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 4),
            Semantics(
              liveRegion: true,
              label: '${state.currentTrackNumber}/${state.playlist.length}'
                  ' · ${state.currentCueIndex + 1}/$cueCount',
              child: Text(
                '${state.currentTrackNumber}/${state.playlist.length}'
                ' · ${state.currentCueIndex + 1}/$cueCount',
                style: TextStyle(
                  fontSize: 12,
                  color: color,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            const SizedBox(height: 18),

            // ── Transport: Bài trước / ⏮ / ⏯ / ⏭ / Bài kế (phương án nhẹ) ─
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Bài trước (module) — chỉ cho phiên study
                Semantics(
                  button: true,
                  enabled: state.hasPreviousModule,
                  label: 'Bài trước',
                  child: IconButton(
                    onPressed: state.hasPreviousModule
                        ? () => _goToModule(context, ref, state.previousModuleId!)
                        : null,
                    iconSize: 28,
                    tooltip: 'Bài trước',
                    icon: const Icon(Icons.first_page_rounded),
                  ),
                ),
                const SizedBox(width: 6),
                Tooltip(
                  message: context.l10n.previousTrack,
                  child: Semantics(
                    button: true,
                    label: context.l10n.previousTrack,
                    child: IconButton(
                      onPressed: notifier.previous,
                      iconSize: 32,
                      icon: const Icon(Icons.skip_previous_rounded),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Semantics(
                  button: true,
                  label: state.isPlaying
                      ? context.l10n.pauseAudio
                      : context.l10n.playAudio,
                  child: IconButton.filled(
                    tooltip: state.isPlaying
                        ? context.l10n.pauseAudio
                        : context.l10n.playAudio,
                    onPressed: notifier.togglePlayPause,
                    iconSize: 40,
                    style: IconButton.styleFrom(
                      backgroundColor: color,
                      // B1: fg theo onPrimary — trắng chỉ đúng khi primary
                      // là nâu đậm (theme sáng); dark/HC cần màu tối.
                      foregroundColor: theme.colorScheme.onPrimary,
                      padding: const EdgeInsets.all(14),
                    ),
                    icon: Icon(
                      state.isPlaying
                          ? Icons.pause_rounded
                          : Icons.play_arrow_rounded,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Tooltip(
                  message: context.l10n.next,
                  child: Semantics(
                    button: true,
                    label: context.l10n.next,
                    child: IconButton(
                      onPressed: notifier.next,
                      iconSize: 32,
                      icon: const Icon(Icons.skip_next_rounded),
                    ),
                  ),
                ),
                const SizedBox(width: 6),
                // Bài kế (module)
                Semantics(
                  button: true,
                  enabled: state.hasNextModule,
                  label: 'Bài kế',
                  child: IconButton(
                    onPressed: state.hasNextModule
                        ? () => _goToModule(context, ref, state.nextModuleId!)
                        : null,
                    iconSize: 28,
                    tooltip: 'Bài kế',
                    icon: const Icon(Icons.last_page_rounded),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),

            // ── Chế độ nghe (0.10.3) + Nghe lại ×N (học thuộc — H2) ───────
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(playModeIcon(state.playMode), size: 16, color: color),
                const SizedBox(width: 6),
                Text(
                  context.l10n.playModeTitle,
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                    color: theme.textTheme.bodySmall?.color,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            PlayModeSelector(color: color),
            const SizedBox(height: 4),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Tooltip(
                  message: context.l10n.listenAgain,
                  child: Semantics(
                    button: true,
                    label: state.repeatTimesLeft == null
                        ? context.l10n.listenAgain
                        : '${context.l10n.listenAgain} ×'
                            '${state.repeatTimesLeft! + 1}',
                    child: TextButton.icon(
                      onPressed: notifier.cycleListenAgain,
                      icon: Icon(
                        Icons.replay_rounded,
                        color: state.repeatTimesLeft == null
                            ? theme.iconTheme.color?.withOpacity(0.45)
                            : color,
                      ),
                      label: Text(
                        state.repeatTimesLeft == null
                            ? '${context.l10n.listenAgain} ×'
                            : '${context.l10n.listenAgain} ×'
                                '${state.repeatTimesLeft! + 1}',
                        style: const TextStyle(fontSize: 12.5),
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),

            // ── Hẹn giờ tắt (thuộc phiên nghe, không thuộc sheet) ─────────
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  _sleepTimerLabel(context, state.sleepTimerEndsAt),
                  style: TextStyle(
                    color: state.sleepTimerEndsAt == null ? null : color,
                    fontWeight: state.sleepTimerEndsAt == null
                        ? FontWeight.normal
                        : FontWeight.w700,
                  ),
                ),
                const SizedBox(width: 8),
                PopupMenuButton<int?>(
                  tooltip: context.l10n.sleepTimer,
                  onSelected: (minutes) => notifier.setSleepTimer(
                    minutes == null ? null : Duration(minutes: minutes),
                  ),
                  itemBuilder: (_) => [
                    PopupMenuItem<int?>(
                      value: null,
                      child: Text(context.l10n.sleepTimerOff),
                    ),
                    for (final minutes in const [15, 30, 60])
                      PopupMenuItem<int?>(
                        value: minutes,
                        child: Text('$minutes ${context.l10n.minutesShort}'),
                      ),
                  ],
                  child: Icon(
                    state.sleepTimerEndsAt == null
                        ? Icons.timer_outlined
                        : Icons.timer,
                    color: state.sleepTimerEndsAt == null ? null : color,
                  ),
                ),
              ],
            ),
            // ── Tốc độ ────────────────────────────────────────────────────
            Wrap(
              alignment: WrapAlignment.center,
              spacing: 8,
              runSpacing: 4,
              children: [
                for (final preset in kSpeedPresets)
                  ChoiceChip(
                    label: Text(formatSpeed(preset)),
                    selected: (state.speed - preset).abs() < 0.001,
                    selectedColor: color.withOpacity(0.2),
                    onSelected: (_) {
                      // B2: rung khi chọn tốc độ.
                      HapticFeedback.selectionImpact().ignore();
                      notifier.setSpeed(preset);
                    },
                  ),
              ],
            ),
            const SizedBox(height: 10),

            // ── Mở danh sách nghe ─────────────────────────────────────────
            TextButton.icon(
              onPressed: () {
                Navigator.of(context).pop();
                PlaylistSheet.show(context, color: color, moduleId: moduleId);
              },
              icon: const Icon(Icons.queue_music_rounded),
              label: Text(
                '${context.l10n.listeningQueue} (${state.playlist.length})',
                style: const TextStyle(fontSize: 12.5),
              ),
            ),
          ],
          ),
        ),
      ),
    );
  }
}
