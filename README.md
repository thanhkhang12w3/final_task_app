# 📋 Task Manager App

Ứng dụng quản lý công việc xây dựng bằng **Flutter**, có đăng ký/đăng nhập, gọi API lấy dữ liệu và trích dẫn động lực, lưu trữ cục bộ bằng `shared_preferences`, và giao diện dark mode tối giản, sang trọng.

## ✨ Tính năng

- **Đăng ký / Đăng nhập** — tài khoản và mật khẩu được lưu trực tiếp trên máy bằng `shared_preferences`, không cần backend.
- **Danh sách công việc** — hiển thị dạng `ListView`, mỗi task có Checkbox để đánh dấu hoàn thành.
- **Thêm công việc** — màn hình riêng với `TextFormField` có validation (không cho để trống, tối thiểu 3 ký tự), dùng `Navigator.pop` trả dữ liệu về màn hình chính.
- **Xoá công việc bằng vuốt (swipe-to-delete)** — vuốt task sang trái, có hộp thoại xác nhận và nút **Hoàn tác** sau khi xoá.
- **Trích dẫn động lực ngẫu nhiên** — gọi API mỗi khi mở app, tự quản lý trạng thái Loading / Success / Error.
- **Lưu trữ cục bộ** — toàn bộ task được lưu xuống `shared_preferences`, mở lại app không bị mất dữ liệu.
- **Named Routes** — điều hướng giữa các màn hình qua route name thay vì gọi trực tiếp constructor.

## 🛠️ Công nghệ sử dụng

| Thư viện | Mục đích |
|---|---|
| [`dio`](https://pub.dev/packages/dio) | Gọi API (todos & trích dẫn ngẫu nhiên) |
| [`shared_preferences`](https://pub.dev/packages/shared_preferences) | Lưu tài khoản và danh sách task trên máy |

## 🌐 API sử dụng

Dữ liệu lấy từ [DummyJSON](https://dummyjson.com):

- `GET https://dummyjson.com/todos` — lấy danh sách công việc mẫu cho lần đầu mở app
- `GET https://dummyjson.com/quotes/random` — lấy một câu trích dẫn ngẫu nhiên

## 📂 Cấu trúc thư mục

```
lib/
├── main.dart                    # Entry point, cấu hình Named Routes
├── theme/
│   └── app_theme.dart           # Bảng màu & theme dùng chung toàn app
├── models/
│   ├── task.dart                # Model Task (id, title, isCompleted)
│   └── quote.dart                # Model Quote (quote, author)
├── services/
│   ├── api_service.dart          # Gọi API bằng Dio
│   ├── auth_service.dart         # Đăng ký / đăng nhập qua shared_preferences
│   └── storage_service.dart      # Lưu / đọc danh sách task qua shared_preferences
├── screens/
│   ├── login_screen.dart         # Màn hình đăng nhập
│   ├── register_screen.dart      # Màn hình đăng ký
│   ├── task_list_screen.dart     # Màn hình chính: danh sách công việc
│   └── add_task_screen.dart      # Màn hình thêm công việc mới
└── widgets/
    ├── quote_banner.dart         # Card hiển thị trích dẫn ngẫu nhiên
    └── task_tile.dart            # Item hiển thị 1 task với Checkbox
```

## 🚀 Bắt đầu

### Yêu cầu

- [Flutter SDK](https://flutter.dev/docs/get-started/install) >= 3.0.0
- Một thiết bị/giả lập (Android, iOS) hoặc trình duyệt để chạy thử

### Cài đặt

```bash
# Clone repository
git clone https://github.com/thanhkhang12w3/final_task_app.git
cd task_manager_app

# Cài dependencies
flutter pub get

# Chạy ứng dụng
flutter run
```

## 📱 Luồng sử dụng

1. Mở app → màn hình **Đăng ký** để tạo tài khoản (nếu chưa có) → quay lại **Đăng nhập**.
2. Đăng nhập đúng tài khoản đã đăng ký → chuyển sang **Task List**.
3. Lần đầu mở, app gọi API lấy sẵn vài công việc mẫu; những lần sau đọc thẳng từ bộ nhớ máy.
4. Tick Checkbox để đánh dấu hoàn thành, vuốt sang trái để xoá (có xác nhận + hoàn tác).
5. Nhấn nút **+** để thêm công việc mới.

## ⚠️ Lưu ý

Đây là ứng dụng phục vụ mục đích học tập/demo. Mật khẩu hiện đang lưu dạng plain text trong `shared_preferences` để đơn giản hoá luồng đăng ký/đăng nhập không cần backend. Trong ứng dụng thực tế, cần băm mật khẩu (hash) hoặc xác thực qua API/backend thật trước khi đưa vào production.

## 📄 License

Dự án phục vụ mục đích học tập.
