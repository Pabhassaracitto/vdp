// lib/features/home/home_tab_index.dart
//
// VDP 0.10.2 — index của tab đang mở trong thanh điều hướng dưới cùng của
// HomeScreen. Tách thành provider công khai (thay vì private trong
// home_screen.dart) để các tiện ích ngoài cây HomeScreen — tiêu biểu là
// thanh nghe nổi toàn app (GlobalAudioBubble) — có thể đưa người dùng quay
// về đúng tab gốc của phiên nghe, ví dụ tab Bảng Tương Ưng khi đang nghe
// playlist 121 Tâm / 52 Tâm Sở.

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/navigation/app_deep_link.dart';
import '../../core/navigation/app_navigator.dart';

/// Index tab Bảng Tương Ưng — tab đầu tiên trong BottomNavigationBar.
const int kHomeTabMatrix = 0;

/// Index tab Lộ Trình Tâm — tab thứ tư trong BottomNavigationBar ([VithiScreen]).
///
/// Các tiện ích ngoài cây HomeScreen (VD: VithiScreen) dùng hằng này để biết
/// mình có đang được người dùng nhìn thấy hay không — ví dụ tự tạm dừng
/// autoplay khi chuyển sang tab khác mà không cần RouteObserver.
const int kHomeTabMindProcess = 3;

/// StateProvider công khai cho tab đang chọn ở HomeScreen.
///
/// Web deep link `#/vithi` mở thẳng Lộ Trình Tâm; các route khác giữ tab
/// Bảng Tương Ưng như trước. Parser là pure Dart nên có thể kiểm tra mà không
/// cần browser, và `Uri.base.fragment` rỗng trên mobile/test.
final homeTabIndexProvider = StateProvider<int>((ref) {
  final link = kIsWeb ? AppDeepLink.parse(Uri.base.fragment) : null;
  return link?.isVithi == true ? kHomeTabMindProcess : kHomeTabMatrix;
});

/// VDP | Issue Web — route đáy (HomeScreen, chứa NavigationBar 5 tab) có đang
/// ở TRÊN CÙNG của root Navigator hay không, tức các tab đang thật sự hiển
/// thị và nhận chạm. Cần phân biệt "HomeScreen còn trong cây widget" (luôn
/// đúng — route dưới không bị dispose khi có route đẩy lên) với "HomeScreen
/// đang nhìn thấy được"; chỉ cái sau mới có NavigationBar cần nhường chỗ.
///
/// Thanh nghe nổi toàn app (`GlobalAudioBubble`) watch provider này để nâng
/// đáy lên `navBarHeight + margin` khi true — không bao giờ đè vùng bấm của
/// các tab (bug desktop-web: bubble ở sát đáy che mất NavigationBar 80px).
///
/// VDP | Issue đa nền tảng: giá trị này có thể trễ/kẹt trên mobile (ghi
/// trì hoãn ra microtask giữa các sự kiện route), nên ngoài provider, bubble
/// còn có lớp bảo vệ trực tiếp từ `rootNavigatorKey.currentState.canPop()`
/// (chỉ còn 1 route = home đang ở trên cùng) — xem global_audio_bubble.dart;
/// và HomeScreen tự re-sync mỗi lần build để tự chữa provider.
final homeTabsVisibleProvider = StateProvider<bool>((ref) => false);

/// VDP | Issue Web — mixin cho `ConsumerState` của màn hình các tab gốc
/// (HomeScreen): đồng bộ [homeTabsVisibleProvider] theo vòng đờ route của nó
/// qua [rootRouteObserver].
///
/// Cách dùng — thêm vào khai báo State (thứ tự các mixin quan trọng, mixin
/// này phải đứng SAU [RouteAware] vì nó ghi đè các callback của RouteAware):
/// ```dart
/// class _HomeScreenState extends ConsumerState<HomeScreen>
///     with RouteAware, HomeTabsVisibilitySync { ... }
/// ```
/// rồi gọi [syncHomeTabsVisibility] trong `didChangeDependencies` và
/// [unsyncHomeTabsVisibility] trong `dispose` (trước `super.dispose()`).
///
/// Lưu ý: mọi ghi vào provider đều được TRÌ HOÃN ra microtask sau pha build
/// (Riverpod cấm sửa provider trong widget life-cycle) — vì vậy trạng thái
/// trong provider trễ hơn sự kiện route một nhịp frame, điều này vô hại cho
/// thanh nghe nổi.
mixin HomeTabsVisibilitySync<T extends ConsumerStatefulWidget>
    on ConsumerState<T>, RouteAware {
  /// Gọi trong `didChangeDependencies`: đăng ký với [rootRouteObserver] và
  /// ghi trạng thái hiện tại (`route.isCurrent` là sự thật tức thởi, tự khôi
  /// phục được cả khi lỡ một callback điều hướng nào đó).
  void syncHomeTabsVisibility() {
    final route = ModalRoute.of(context);
    if (route == null) {
      _writeHomeTabsVisibility(false);
      return;
    }
    rootRouteObserver.subscribe(this, route);
    _writeHomeTabsVisibility(route.isCurrent);
  }

  /// Gọi trong `dispose` (trước khi huỷ tài nguyên khác): gỡ đăng ký và báo
  /// các tab không còn hiển thị.
  void unsyncHomeTabsVisibility() {
    rootRouteObserver.unsubscribe(this);
    _writeHomeTabsVisibility(false);
  }

  @override
  void didPushNext() => _writeHomeTabsVisibility(false);

  @override
  void didPopNext() => _writeHomeTabsVisibility(true);

  /// Chỉ ghi khi giá trị đổi — tránh vòng rebuild thừa giữa provider và các
  /// widget đang watch nó (GlobalAudioBubble).
  ///
  /// Ghi bị TRÌ HOÃN: `didChangeDependencies` (và đôi khi các callback route)
  /// chạy trong buildScope của Navigator, nơi Riverpod ném "Tried to modify a
  /// provider while the widget tree was building" nếu sửa provider đồng bộ.
  /// Microtask sau đó chỉ ghi khi màn hình còn trong cây widget (`mounted`) —
  /// nếu nó đã rởi cây (ví dụ bị pop/thay route), các tab hiển nhiên không
  /// hiển thị, và bản ghi mới nhất của chính màn hình đó trước lúc rởi cây
  /// (didPushNext/dispose → false) đã theo kịp thứ tự microtask.
  void _writeHomeTabsVisibility(bool visible) {
    Future<void>.microtask(() {
      if (!mounted) return;
      final notifier = ref.read(homeTabsVisibleProvider.notifier);
      if (notifier.state != visible) {
        notifier.state = visible;
      }
    });
  }
}
