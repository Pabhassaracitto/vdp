{{flutter_js}}
{{flutter_build_config}}

// VDP | Web — tránh màn hình trắng khi mở (lại) trang.
//
// Bootstrap mặc định của Flutter tải CanvasKit (renderer) từ CDN
// https://www.gstatic.com/flutter-canvaskit/<engineRevision>/. Khi mạng chặn
// hoặc tải chậm gstatic (gặp trên một số mạng di động), hoặc trình duyệt giữ
// cache lệch phiên bản giữa main.dart.js và renderer sau một lần deploy mới,
// Flutter không khởi tạo được và trang chỉ còn nền trắng.
//
// `flutter build web` đã chép sẵn thư mục `canvaskit/` cùng bản build, nên trỏ
// renderer về đó: luôn cùng phiên bản với main.dart.js của chính lần deploy
// này và không phụ thuộc CDN bên ngoài. (Cùng cách sửa với In4Up IN4-109.)
_flutter.loader.load({
  config: {
    canvasKitBaseUrl: "canvaskit/",
  },
});
