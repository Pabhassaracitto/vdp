{{flutter_js}}
{{flutter_build_config}}

// VDP | Web — khởi động Flutter.
//
// CanvasKit (renderer) được tải từ CDN mặc định của Flutter
// (www.gstatic.com/flutter-canvaskit/<engineRevision>/), đúng phiên bản engine
// của bản build nên không lệch với main.dart.js. Đo thực tế (mạng 3G/4G giả
// lập): CDN nén Brotli ~1,5 MB, còn bản `canvaskit/` cùng thư mục trên GitHub
// Pages chỉ nén gzip ~2 MB → CDN nhanh hơn ~2,5 giây trên 3G.
//
// Nếu khởi động lỗi / quá lâu, index.html hiện nút "Tải lại" và
// "Xoá cache & tải lại" thay vì để màn hình trắng.
_flutter.loader.load();
