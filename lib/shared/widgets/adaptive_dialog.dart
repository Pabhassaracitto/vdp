// lib/shared/widgets/adaptive_dialog.dart
//
// Hộp thoại THÍCH ỨNG theo nền tảng (C→B→A — giai đoạn A).
// Trước đây toàn bộ 14 hộp thoại trong app đều là AlertDialog (Material) —
// trên iOS/macOS vẫn hiện giao diện Android. Helper này chuẩn hóa một lần:
//   - iOS/macOS → CupertinoAlertDialog + CupertinoDialogAction (HIG);
//   - Android/desktop → AlertDialog + TextButton/FilledButton (Material 3).
// Không thêm chuỗi l10n mới — mọi nhãn do trang gọi cung cấp.

import 'dart:async';

import 'package:flutter/cupertino.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

/// Một nút hành động của [showAdaptiveAlertDialog].
class AdaptiveDialogAction {
  const AdaptiveDialogAction({
    required this.label,
    required this.invoke,
    this.icon,
    this.destructive = false,
    this.prominent = false,
  });

  /// Đóng hộp thoại và trả [value] cho người gọi (null = đóng thuần).
  factory AdaptiveDialogAction.pop(
    String label,
    Object? value, {
    Widget? icon,
    bool destructive = false,
    bool prominent = false,
  }) {
    return AdaptiveDialogAction(
      label: label,
      icon: icon,
      destructive: destructive,
      prominent: prominent,
      invoke: (dialogContext) => Navigator.pop(dialogContext, value),
    );
  }

  /// Chạy side-effect do người gọi định nghĩa — tự quyết định cách đóng
  /// (và có đóng hay không, ví dụ nút "Copy link" giữ hộp thoại mở).
  factory AdaptiveDialogAction.run(
    String label,
    FutureOr<void> Function(BuildContext dialogContext) onInvoke, {
    Widget? icon,
    bool destructive = false,
    bool prominent = false,
  }) {
    return AdaptiveDialogAction(
      label: label,
      icon: icon,
      destructive: destructive,
      prominent: prominent,
      invoke: onInvoke,
    );
  }

  final String label;
  final Widget? icon;

  /// Đỏ cảnh báo (Material: FilledButton đỏ; Cupertino: destructiveAction).
  final bool destructive;

  /// Nút chính (Material: FilledButton; Cupertino: defaultAction — in đậm).
  final bool prominent;

  final FutureOr<void> Function(BuildContext dialogContext) invoke;
}

bool get _isCupertinoPlatform =>
    defaultTargetPlatform == TargetPlatform.iOS ||
    defaultTargetPlatform == TargetPlatform.macOS;

/// Hiển thị hộp thoại thích ứng với [title] / [icon] / [content] /
/// [actions]. Trả về giá trị mà nút đã pop (null nếu đóng thuần).
Future<T?> showAdaptiveAlertDialog<T>({
  required BuildContext context,
  required String title,
  Widget? icon,
  Widget? content,
  required List<AdaptiveDialogAction> actions,
  bool barrierDismissible = true,
}) {
  if (_isCupertinoPlatform) {
    return showCupertinoDialog<T>(
      context: context,
      barrierDismissible: barrierDismissible,
      builder: (dialogContext) => CupertinoAlertDialog(
        title: Text(title),
        content: (icon == null && content == null)
            ? null
            : Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (icon != null) ...[icon, const SizedBox(height: 8)],
                    if (content != null) content,
                  ],
                ),
              ),
        actions: [
          for (final action in actions)
            CupertinoDialogAction(
              isDestructiveAction: action.destructive,
              isDefaultAction: action.prominent,
              onPressed: () => action.invoke(dialogContext),
              child: _labeled(action),
            ),
        ],
      ),
    );
  }
  return showDialog<T>(
    context: context,
    barrierDismissible: barrierDismissible,
    builder: (dialogContext) => AlertDialog(
      icon: icon,
      title: Text(title),
      content: content,
      actions: [
        for (final action in actions) _materialButton(action, dialogContext),
      ],
    ),
  );
}

/// Route thích ứng cho widget hộp thoại TÙY BIẾN (editor nhiều trường,
/// đếm ký tự…) — giữ nguyên giao diện bên trong, chỉ đổi animation route
/// (slide-cupertino trên iOS, fade-material trên Android).
Future<T?> showPlatformDialog<T>({
  required BuildContext context,
  required WidgetBuilder builder,
  bool barrierDismissible = true,
}) {
  if (_isCupertinoPlatform) {
    return showCupertinoDialog<T>(
      context: context,
      barrierDismissible: barrierDismissible,
      builder: builder,
    );
  }
  return showDialog<T>(
    context: context,
    barrierDismissible: barrierDismissible,
    builder: builder,
  );
}

Widget _labeled(AdaptiveDialogAction action) {
  if (action.icon == null) return Text(action.label);
  return Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      action.icon!,
      const SizedBox(width: 6),
      Text(action.label),
    ],
  );
}

Widget _materialButton(
  AdaptiveDialogAction action,
  BuildContext dialogContext,
) {
  final onPressed = () => action.invoke(dialogContext);
  if (action.destructive) {
    return FilledButton(
      style: FilledButton.styleFrom(backgroundColor: Colors.red),
      onPressed: onPressed,
      child: _labeled(action),
    );
  }
  if (action.prominent) {
    return FilledButton(onPressed: onPressed, child: _labeled(action));
  }
  return TextButton(onPressed: onPressed, child: _labeled(action));
}
