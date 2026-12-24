// Widget test: autoplay của tab Lộ Trình Tâm phải TỰ ĐỘNG TẠM DỪNG khi
// người dùng chuyển sang tab khác của HomeScreen (IndexedStack giữ widget
// còn sống nên Timer vẫn chạy ngầm nếu không có listener này) — và giữ
// nguyên vị trí sát-na.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vdp_app/features/home/home_tab_index.dart';
import 'package:vdp_app/features/vithi/providers/vithi_providers.dart';
import 'package:vdp_app/features/vithi/vithi_screen.dart';
import 'package:vdp_app/l10n/l10n.dart';

void main() {
  testWidgets(
      'autoplay pauses when the user leaves the Mind Process tab, keeping the step',
      (tester) async {
    // Màn hình cao để toàn bộ ListView (controls, strip, context card) được
    // build trong viewport — không phải scroll dò finder.
    tester.view.physicalSize = const Size(800, 1600);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          home: const VithiScreen(),
        ),
      ),
    );
    // Chờ allVithisProvider nạp xong (rootBundle) — spinner tắt là settle.
    await tester.pumpAndSettle();

    final container = ProviderScope.containerOf(
      tester.element(find.byType(VithiScreen)),
    );

    // Giả lập người dùng đang ở tab Lộ Trình Tâm.
    container.read(homeTabIndexProvider.notifier).state = kHomeTabMindProcess;
    await tester.pump();

    // Bật autoplay.
    final playButton = find.byIcon(Icons.play_arrow_rounded);
    expect(playButton, findsOneWidget);
    await tester.tap(playButton);
    await tester.pump();
    expect(container.read(playbackStateProvider), PlaybackState.playing);

    final indexBefore = container.read(activeStepIndexProvider);

    // Chuyển sang tab khác của HomeScreen.
    container.read(homeTabIndexProvider.notifier).state = kHomeTabMatrix;
    await tester.pump();

    // Tự động tạm dừng → paused, vị trí sát-na giữ nguyên, nút play quay lại.
    expect(container.read(playbackStateProvider), PlaybackState.paused);
    expect(container.read(activeStepIndexProvider), indexBefore);
    expect(find.byIcon(Icons.play_arrow_rounded), findsOneWidget);
    expect(find.byIcon(Icons.pause_rounded), findsNothing);
  });
}
