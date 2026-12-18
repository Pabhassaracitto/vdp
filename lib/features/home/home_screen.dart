// lib/features/home/home_screen.dart
// Màn hình chính với Bottom Navigation

import 'dart:async';

import 'package:flutter/cupertino.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/repositories/vdp_repository.dart';
import '../../l10n/l10n.dart';
import '../matrix/matrix_screen.dart';
import '../paticca/presentation/screens/paticca_screen.dart';
import '../settings/settings_screen.dart';
import '../study/study_screen.dart';
import '../vithi/vithi_screen.dart';
import 'home_tab_index.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen>
    with RouteAware, HomeTabsVisibilitySync {
  bool _showTimeoutWarning = false;
  Timer? _timeoutTimer;

  @override
  void initState() {
    super.initState();
    _timeoutTimer = Timer(const Duration(seconds: 10), () {
      if (mounted) setState(() => _showTimeoutWarning = true);
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // VDP | Issue Web: báo cho thanh nghe nổi biết NavigationBar 5 tab có đang
    // thật sự hiển thị (route này ở trên cùng) để nó nhường chỗ.
    syncHomeTabsVisibility();
  }

  @override
  void dispose() {
    unsyncHomeTabsVisibility();
    _timeoutTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // VDP | Issue đa nền tảng: tự đồng bộ MỖI LẦN HomeScreen build — đọc
    // LẠI route.isCurrent tại đây để tự chữa homeTabsVisibleProvider nếu
    // giá trị ghi trì hoãn (microtask) trước đó bị cũ/kẹt. Provider đổi →
    // thanh nghe nổi toàn app rebuild theo đúng trạng thái thật.
    syncHomeTabsVisibility();

    final tabs = [
      _TabItem(
        icon: Icons.grid_view,
        label: context.l10n.navMatrix,
        widget: const MatrixScreen(),
      ),
      _TabItem(
        icon: Icons.school,
        label: context.l10n.navStudy,
        widget: const StudyScreen(),
      ),
      _TabItem(
        icon: Icons.account_tree,
        label: context.l10n.navConditions,
        widget: const PaticcaScreen(),
      ),
      _TabItem(
        icon: Icons.timeline,
        label: context.l10n.navMindProcess,
        widget: const VithiScreen(),
      ),
      _TabItem(
        icon: Icons.settings,
        label: context.l10n.navSettings,
        widget: const SettingsScreen(),
      ),
    ];
    final tab = ref.watch(homeTabIndexProvider);
    final dataState = ref.watch(vdpRepositoryProvider);

    if (dataState.status == DataLoadStatus.loading ||
        dataState.status == DataLoadStatus.initial) {
      return _LoadingScreen(showWarning: _showTimeoutWarning);
    }

    if (dataState.status == DataLoadStatus.error) {
      return _ErrorScreen(message: context.l10n.unknownError);
    }

    if (dataState.status == DataLoadStatus.validationFailed) {
      return _ErrorScreen(message: context.l10n.invalidDataDescription);
    }

    // A2 — thanh tab ADAPTIVE: iOS/macOS dùng CupertinoTabBar (HIG: cao
    // 49pt, icon + nhãn, không pill indicator); các nền tảng khác giữ
    // NavigationBar M3. Cùng một handler cho cả hai: bấm lại tab hiện
    // tại = go-to-top (P0-C).
    void onSelect(int i) {
      // B2: rung chọn nhẹ khi đổi tab / bấm lại tab (feedback tức thì).
      HapticFeedback.selectionClick().ignore();
      if (i == tab) {
        // P0-C: bấm lại đúng tab đang mở → go-to-top (quy ước chuẩn,
        // thay mini-FAB cũ). Chỉ tick; màn hình tự lắng nghe.
        ref.read(homeTabReTapTickProvider.notifier).state++;
      } else {
        ref.read(homeTabIndexProvider.notifier).state = i;
      }
    }

    final scheme = Theme.of(context).colorScheme;
    final bool cupertinoBar = defaultTargetPlatform == TargetPlatform.iOS ||
        defaultTargetPlatform == TargetPlatform.macOS;

    return Scaffold(
      body: IndexedStack(
        index: tab,
        children: tabs.map((t) => t.widget).toList(),
      ),
      bottomNavigationBar: cupertinoBar
          ? CupertinoTabBar(
              currentIndex: tab,
              onTap: onSelect,
              backgroundColor: scheme.surface,
              activeColor: scheme.primary,
              inactiveColor: scheme.onSurfaceVariant,
              items: [
                for (final t in tabs)
                  BottomNavigationBarItem(icon: Icon(t.icon), label: t.label),
              ],
            )
          : NavigationBar(
              selectedIndex: tab,
              onDestinationSelected: onSelect,
              // B1: để colorScheme quyết định cho CẢ BA theme — trắng
              // (sáng), đen (HC), nâu-tối (dark); indicator/icon chọn tự
              // theo primary của từng theme.
              backgroundColor: scheme.surface,
              indicatorColor: scheme.primary.withOpacity(0.12),
              destinations: tabs
                  .map((t) => NavigationDestination(
                        icon: Icon(t.icon),
                        label: t.label,
                        selectedIcon: Icon(t.icon),
                      ))
                  .toList(),
            ),
    );
  }
}

class _TabItem {
  final IconData icon;
  final String label;
  final Widget widget;
  const _TabItem(
      {required this.icon, required this.label, required this.widget});
}

// ─── Loading Screen ───────────────────────────────────────────────────────────

class _LoadingScreen extends StatelessWidget {
  final bool showWarning;
  const _LoadingScreen({this.showWarning = false});

  @override
  Widget build(BuildContext context) {
    // B1: nền lấy từ theme (sáng/tối/HC) — bỏ đoán brightness.
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 100,
              height: 100,
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.primary.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              alignment: Alignment.center,
              child: const Text('☸', style: TextStyle(fontSize: 52)),
            ),
            const SizedBox(height: 24),
            Text(
              context.l10n.appName,
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.w900,
                color: Theme.of(context).colorScheme.primary,
              ),
            ),
            Text(
              context.l10n.appTagline,
              style: TextStyle(
                fontSize: 14,
                color: Theme.of(context)
                    .colorScheme
                    .onSurface
                    .withOpacity(0.75),
              ),
            ),
            const SizedBox(height: 40),
            SizedBox(
              width: 40,
              height: 40,
              child: CircularProgressIndicator(
                strokeWidth: 3,
                color: Theme.of(context).colorScheme.secondary,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              context.l10n.loadingDoctrineData,
              style: TextStyle(
                color: Theme.of(context)
                    .colorScheme
                    .onSurface
                    .withOpacity(0.6),
                fontSize: 13,
              ),
            ),
            if (showWarning) ...[
              const SizedBox(height: 24),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 40),
                child: Text(
                  context.l10n.loadingTakingLonger,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    // Sáng: cam đậm; tối/HC: cam sáng — theo brightness
                    // CHỈ để chọn tông màu (không phải nhận diện HC).
                    color: Theme.of(context).brightness == Brightness.dark
                        ? Colors.orange.shade300
                        : Colors.orange.shade700,
                    fontSize: 12,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

// ─── Error Screen ─────────────────────────────────────────────────────────────

class _ErrorScreen extends StatelessWidget {
  final String message;
  const _ErrorScreen({required this.message});

  @override
  Widget build(BuildContext context) {
    // B1: mọi màu theo colorScheme — errorContainer/onErrorContainer có
    // sẵn tông đúng cho cả sáng, tối lẫn HC (HC dùng ColorScheme.dark).
    final scheme = Theme.of(context).colorScheme;
    return Scaffold(
      body: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.error_outline, color: scheme.error, size: 64),
            const SizedBox(height: 20),
            Text(
              context.l10n.invalidData,
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: scheme.error,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              context.l10n.invalidDataDescription,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: scheme.onSurface.withOpacity(0.6),
                fontSize: 14,
                height: 1.6,
              ),
            ),
            const SizedBox(height: 24),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: scheme.errorContainer,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: scheme.error.withOpacity(0.5)),
              ),
              child: Text(
                message,
                style: TextStyle(
                  fontSize: 12,
                  color: scheme.onErrorContainer,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
